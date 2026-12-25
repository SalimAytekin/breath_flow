import 'dart:async';
import 'dart:io';

import 'package:breathe_flow/features/coach/application/coach_dev.dart';
import 'package:breathe_flow/features/coach/platform/pose_model_store.dart';
import 'package:breathe_flow/features/coach/platform/pose_stream.dart';
import 'package:breathe_flow/features/coach/ui/coach_dev_screen.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Poz modeli seçimi: MediaPipe dosyasının indirilmesi, native tarafa
/// iletilmesi ve geliştirici ekranı.
class _FakeStore extends PoseModelStore {
  final Set<PoseModel> have = {};
  Completer<void>? gate;
  bool fail = false;
  @override
  Future<String?> path(PoseModel m) async => have.contains(m) ? '/m/${m.id}.task' : null;
  @override
  Future<String> download(PoseModel m, {void Function(double)? onProgress}) async {
    onProgress?.call(0.42);
    await gate?.future;
    if (fail) throw const PoseModelDownloadException('İnternet bağlantısı kurulamadı ya da koptu.');
    have.add(m);
    return '/m/${m.id}.task';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('model dosyası', () {
    late Directory dir;
    late HttpServer server;
    late List<int> body;
    var requests = 0, status = 200;
    PoseModelStore store({String? hash}) => PoseModelStore(
      baseDir: () async => dir,
      // flutter_test'in sahte istemcisi yerine gerçek istemci (yalnız yerel sunucu).
      client: () => HttpOverrides.runWithHttpOverrides(HttpClient.new, _RealHttp()),
      files: {
        PoseModel.mediapipeFull: PoseModelFile('http://127.0.0.1:${server.port}/full.task', 50000, hash ?? '${sha256.convert(List.generate(50000, (i) => i % 251))}'),
      },
    );

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('pose_model');
      body = List.generate(50000, (i) => i % 251);
      requests = 0;
      status = 200;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((r) async {
        requests++;
        r.response.statusCode = status;
        r.response.add(body);
        await r.response.close();
      });
    });
    tearDown(() async {
      await server.close(force: true);
      dir.deleteSync(recursive: true);
    });

    test('bir kez iner, sonra telefondaki dosya kullanılır', () async {
      final s = store();
      expect(await s.path(PoseModel.mediapipeFull), isNull);
      final seen = <double>[];
      final p = await s.download(PoseModel.mediapipeFull, onProgress: seen.add);
      expect(File(p).lengthSync(), 50000);
      expect(seen.last, 1.0);
      expect(await s.path(PoseModel.mediapipeFull), p);
      expect(await s.download(PoseModel.mediapipeFull), p);
      expect(requests, 1);
    });

    test('bozuk, eksik ya da bulunamayan dosya kullanılmaz ve iz bırakmaz', () async {
      await expectLater(store(hash: '0' * 64).download(PoseModel.mediapipeFull), throwsA(isA<PoseModelDownloadException>()));
      body = body.sublist(0, 1000);
      await expectLater(store().download(PoseModel.mediapipeFull), throwsA(isA<PoseModelDownloadException>()));
      status = 404;
      await expectLater(store().download(PoseModel.mediapipeFull), throwsA(isA<PoseModelDownloadException>()));
      expect(await store().path(PoseModel.mediapipeFull), isNull);
      expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
    });

    test('resmî dosyalar sabit sürüm ve özetle tanımlı', () {
      final files = PoseModelStore.instance.files;
      expect(files.keys, PoseModel.values.where((m) => m.isMediaPipe));
      for (final f in files.values) {
        expect(f.url, allOf(startsWith('https://storage.googleapis.com/mediapipe-models/'), isNot(contains('latest'))));
        expect(f.sha256, hasLength(64));
      }
    });
  });

  group('native kanal', () {
    late _FakeStore store;
    final old = PoseModelStore.instance;
    Map? args;
    var opens = true;
    setUp(() {
      PoseModelStore.instance = store = _FakeStore();
      opens = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannelPoseSource.method, (c) async {
        args = c.arguments as Map;
        return {'textureId': 0, 'front': true, 'accurate': args!['accurate'], 'mediapipe': opens && args!['mediapipe'] != null};
      });
    });
    tearDown(() {
      PoseModelStore.instance = old;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannelPoseSource.method, null);
    });

    test('seçilen model açılır; açılamazsa gerçekten çalışan bildirilir', () async {
      final src = MethodChannelPoseSource();
      expect((await src.start()).model, PoseModel.mlkitBase);
      expect(args, {'lens': 'front', 'accurate': false});
      expect((await src.start(model: PoseModel.mlkitAccurate)).model, PoseModel.mlkitAccurate);

      store.have.add(PoseModel.mediapipeHeavy);
      expect((await src.start(model: PoseModel.mediapipeHeavy)).model, PoseModel.mediapipeHeavy);
      expect(args!['mediapipe'], '/m/mediapipe-heavy.task');
      // dosya yok
      expect((await src.start(model: PoseModel.mediapipeFull)).model, PoseModel.mlkitBase);
      // dosya var, native açamadı
      opens = false;
      expect((await src.start(model: PoseModel.mediapipeHeavy)).model, PoseModel.mlkitBase);
    });
  });

  group('geliştirici ekranı', () {
    late _FakeStore store;
    final old = PoseModelStore.instance;
    final dev = CoachDevSettings.instance;
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      PoseModelStore.instance = store = _FakeStore();
    });
    tearDown(() async {
      PoseModelStore.instance = old;
      await dev.update(model: PoseModel.mlkitBase);
    });

    testWidgets('MediaPipe\'a dokununca iner, sonra seçilir; inemezse eski model kalır', (t) async {
      await t.pumpWidget(const MaterialApp(home: CoachDevScreen()));
      await t.pump();
      for (final m in PoseModel.values) {
        expect(find.text(m.label), findsOneWidget);
      }
      expect(find.textContaining('dokununca 31 MB indirilir'), findsOneWidget);
      expect(find.textContaining('dokununca 9 MB indirilir'), findsOneWidget);

      store.fail = true;
      await t.tap(find.text('MediaPipe Full'));
      await t.pump();
      await t.pump();
      expect(find.textContaining('MediaPipe Full indirilemedi'), findsOneWidget);
      expect(dev.effectiveModel, PoseModel.mlkitBase);

      store
        ..fail = false
        ..gate = Completer();
      await t.tap(find.text('MediaPipe Heavy'));
      await t.pump();
      await t.pump();
      expect(find.text('İndiriliyor: %42'), findsOneWidget);
      expect(dev.effectiveModel, PoseModel.mlkitBase, reason: 'inmeden seçilmez');
      store.gate!.complete();
      await t.pump();
      await t.pump();
      expect(dev.effectiveModel, PoseModel.mediapipeHeavy);
      expect(find.textContaining('31 MB'), findsNothing);
      await t.pumpWidget(const SizedBox());
    });
  });
}

class _RealHttp extends HttpOverrides {}
