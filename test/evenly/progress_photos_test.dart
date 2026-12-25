import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/core/storage/device_only_store.dart';
import 'package:breathe_flow/core/storage/local_owner.dart';
import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/progress/photos/photo_capture_screen.dart';
import 'package:breathe_flow/evenly/progress/photos/photos_screen.dart';
import 'package:breathe_flow/evenly/progress/photos/progress_photos.dart';
import 'package:breathe_flow/evenly/sync/account_sync.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phone.dart';
import 'photo_fixtures.dart';
import 'ux_harness.dart';

List<String> _files(ProgressPhotos s) => [for (final f in Directory('${s.testDir!.path}/${ProgressPhotos.folder}').listSync()) f.uri.pathSegments.last]..sort();

/// Çekilip saklanan bir fotoğraf (dosyanın içeriği burada önemsiz).
Future<void> _shot(ProgressPhotos s, String id, {PhotoPose pose = PhotoPose.front}) async {
  final d = await s.draft();
  final f = File('${d!.parent.path}/$id.jpg')..writeAsStringSync('foto');
  expect(await s.keep(f, pose), isTrue);
}

void main() {
  setUpAll(uxSetUpAll);
  tearDown(() => LocalOwner.id = LocalOwner.guest);

  group('depo', () {
    test('saklanan döner, vazgeçilen çekim açılışta silinir', () async {
      final s = photoStore([(PhotoPose.front, 0)]);
      File('${s.testDir!.path}/${ProgressPhotos.folder}/999.jpg').writeAsStringSync('yarım');
      await s.load();
      expect(s.mine.single.id, '1000');
      expect(_files(s), ['1000.jpg']);

      await _shot(s, '2000', pose: PhotoPose.side);
      final again = ProgressPhotos()..testDir = s.testDir;
      await again.load();
      expect(again.mine.map((p) => p.pose), unorderedEquals([PhotoPose.front, PhotoPose.side]));
      expect(again.of(PhotoPose.side).single.id, '2000');
    });

    test('liste okunamazsa fotoğraflara dokunulmaz', () async {
      final s = photoStore([(PhotoPose.front, 0)]);
      const index = '${ProgressPhotos.indexFile}.json';
      final good = DeviceOnlyStore.memory![index]!;
      DeviceOnlyStore.memory![index] = '[bozuk';
      await s.load();
      expect(s.mine, isEmpty);
      expect(_files(s), ['1000.jpg']);
      // Bir anlık hataysa sonraki çekim eskileri ezmez.
      DeviceOnlyStore.memory![index] = good;
      await _shot(s, '2000');
      expect(s.mine.length, 2);
    });

    test('silince dosya da gider', () async {
      final s = photoStore([(PhotoPose.front, 0), (PhotoPose.front, 30), (PhotoPose.back, 0)]);
      await s.load();
      await s.remove(s.mine.first);
      expect(s.mine.length, 2);
      expect(_files(s).length, 2);
      await s.removeMine();
      expect(s.mine, isEmpty);
      expect(_files(s), isEmpty);
      expect(DeviceOnlyStore.memory!.keys.where((k) => k.startsWith('progress_photos')), isEmpty);
    });

    test('dosya yolu yalnız rakamdan oluşan adla kurulur', () {
      Map<String, String> j(String id) => {'id': id, 'pose': 'front', 'at': '2026-12-25T10:00:00', 'owner': 'a'};
      expect(ProgressPhoto.fromJson(j('123')), isNotNull);
      expect(ProgressPhoto.fromJson(j('../../x')), isNull);
      expect(ProgressPhoto.fromJson({...j('1'), 'pose': 'öbür'}), isNull);
    });

    test('hesap yedeğinde ve ölçümde fotoğrafın adı geçmez', () {
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
        final src = f.readAsStringSync();
        if (!src.contains('ProgressPhotos')) continue;
        expect(f.path, anyOf(contains('/progress/photos/'), endsWith('lib/main.dart')), reason: 'fotoğrafı okuyan başka bir yer');
      }
      for (final p in ['EvenlyPhotoCamera.kt', 'EvenlyPhotoCamera.swift']) {
        final src = [...Directory('android/app/src').listSync(recursive: true), ...Directory('ios/Runner').listSync(recursive: true)].whereType<File>().firstWhere((f) => f.path.endsWith(p)).readAsStringSync();
        expect(src, isNot(matches(RegExp('MediaStore|PHPhotoLibrary|UIImageWriteToSavedPhotosAlbum|http'))), reason: p);
      }
    });
  });

  group('hesaplar', () {
    late ProgressPhotos store;
    late Phone phone;
    Future<void> open() async {
      store = photoStore(const []);
      final dir = store.testDir;
      phone = Phone(GatedCloud(), extraScopes: [
        AccountScope(
          sync: () => store.accountScope.sync(),
          clear: () => store.accountScope.clear(),
          erase: () => store.accountScope.erase!(),
          hasData: () => store.accountScope.hasData!(),
          ready: () => store.accountScope.ready!(),
        ),
      ]);
      await phone.open();
      store = ProgressPhotos()..testDir = dir;
      await store.load();
    }

    test('misafirken çekilen, yeni hesaba geçer; çıkışta gizlenir, dönünce gelir', () async {
      await open();
      await phone.onboard();
      await _shot(store, '1');
      await phone.login('a', isNew: true);
      expect(store.mine.single.owner, 'a');

      await phone.logout();
      expect(LocalOwner.id, LocalOwner.guest);
      expect(store.mine, isEmpty, reason: 'çıkıştan sonra görünmez');
      expect(_files(store), ['1.jpg'], reason: 'sahibi dönene kadar durur');

      await phone.login('b', isNew: true);
      expect(store.mine, isEmpty, reason: 'başka hesap görmez');
      await _shot(store, '2');
      await phone.logout();

      await phone.login('a');
      expect(store.mine.single.id, '1');
    });

    test('hesap silinince yalnız onunkiler silinir', () async {
      await open();
      await phone.onboard();
      await phone.login('a', isNew: true);
      await _shot(store, '1');
      await phone.logout();
      await phone.login('b', isNew: true);
      await _shot(store, '2');
      await phone.logout(deleted: true);
      expect(_files(store), ['1.jpg']);
      await phone.login('a');
      expect(store.mine.single.id, '1');
    });

    test('kullanılmış hesaba girişte önce sorulur; "sana ait değilse" silinir', () async {
      await open();
      await phone.onboard();
      await phone.login('a', isNew: true);
      await phone.workout(0);
      await phone.sync.backup.sync();
      await phone.logout();
      await _shot(store, '5'); // misafir yalnız fotoğraf çekti
      await phone.login('a');
      expect(phone.sync.phase, AccountPhase.askGuest);
      expect(_files(store), ['5.jpg']);
      await phone.sync.answerGuest(keep: false);
      expect(_files(store), isEmpty);
      expect(store.mine, isEmpty);
    });
  });

  test('kilo yalnız yakın günden alınır', () {
    final now = DateTime(2026, 12, 25);
    final p = BodyProfile()
      ..weightLog.addAll([WeightEntry(now.subtract(const Duration(days: 30)), 90), WeightEntry(now.subtract(const Duration(days: 5)), 86), WeightEntry(now.subtract(const Duration(days: 1)), 85)]);
    expect(weightAround(p, now), 85);
    expect(weightAround(p, now.subtract(const Duration(days: 28))), 90);
    expect(weightAround(p, now.subtract(const Duration(days: 15))), isNull);
  });

  group('çekim', () {
    Future<(FakePhotoCamera, ProgressPhotos)> pump(WidgetTester t, {List<(PhotoPose, int)> shots = const [], bool works = true, bool captures = true}) async {
      final s = photoStore(shots), cam = FakePhotoCamera(works: works, captures: captures);
      await s.load();
      await pumpUx(
        t,
        Builder(
          builder: (c) => Scaffold(
            body: TextButton(onPressed: () => Navigator.of(c).push(MaterialPageRoute<PhotoPose>(builder: (_) => PhotoCaptureScreen(pose: PhotoPose.front, camera: cam))), child: const Text('aç')),
          ),
        ),
      );
      await t.tap(find.text('aç'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      return (cam, s);
    }

    Future<void> seconds(WidgetTester t, int n) async {
      for (var i = 0; i < n; i++) {
        await t.pump(const Duration(seconds: 1));
      }
      await t.pump();
    }

    Finder shutter() => find.bySemanticsLabel('ev.photo.shutter'.tr());

    testWidgets('on saniye sayar, saklanınca sıradaki duruşa geçer', (t) async {
      final (cam, s) = await pump(t);
      expect(cam.calls, ['front']);
      expect(find.text('ev.photo.tipFirst'.tr()), findsOneWidget);
      await t.tap(shutter());
      await t.pump();
      expect(find.text('10'), findsOneWidget);
      await seconds(t, 9);
      expect(find.text('1'), findsOneWidget);
      expect(cam.calls, ['front'], reason: 'erken çekilmez');
      await seconds(t, 1);
      expect(cam.calls, ['front', 'capture']);
      expect(s.mine, isEmpty, reason: '"Sakla" denmeden kayda girmez');
      await t.tap(find.text('ev.photo.keep'.tr()));
      await t.pump();
      await t.pump();
      expect(s.mine.single.pose, PhotoPose.front);
      expect(find.text('ev.photo.savedNext'.tr(args: ['ev.photo.side'.tr()])), findsOneWidget);
      await t.tap(find.text('ev.photo.done'.tr()));
      await seconds(t, 2);
      expect(find.text('aç'), findsOneWidget);
      expect(cam.calls.last, 'stop', reason: 'ekran kapanınca kamera kapanır');
      expect(_files(s).length, 1);
    });

    testWidgets('yeniden çek ve saklamadan çıkış dosya bırakmaz', (t) async {
      final (cam, s) = await pump(t);
      await t.tap(shutter());
      await seconds(t, 10);
      expect(_files(s).length, 1);
      await t.tap(find.text('ev.photo.again'.tr()));
      await t.pump();
      expect(_files(s), isEmpty);
      await t.tap(shutter());
      await seconds(t, 10);
      expect(_files(s).length, 1);
      await t.tap(find.byTooltip('ev.common.close'.tr()));
      await seconds(t, 2);
      expect(_files(s), isEmpty);
      expect(s.mine, isEmpty);
      expect(cam.calls.where((c) => c == 'capture').length, 2);
    });

    testWidgets('durdurunca ya da uygulama arkaya gidince çekilmez', (t) async {
      final (cam, _) = await pump(t);
      await t.tap(shutter());
      await seconds(t, 3);
      await t.tap(find.bySemanticsLabel('ev.photo.stop'.tr()));
      await seconds(t, 12);
      expect(cam.calls, ['front']);
      await t.tap(shutter());
      await seconds(t, 3);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await seconds(t, 12);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await seconds(t, 2);
      expect(cam.calls, ['front']);
    });

    testWidgets('önceki fotoğraf üstte soluk durur ve kapatılabilir', (t) async {
      await pump(t, shots: [(PhotoPose.front, 30)]);
      expect(find.byType(PhotoImage), findsOneWidget);
      expect(find.text('ev.photo.tipAgain'.tr()), findsOneWidget);
      await t.tap(find.bySemanticsLabel('ev.photo.ghostHide'.tr()));
      await t.pump();
      expect(find.byType(PhotoImage), findsNothing);
      expect(find.text('ev.photo.tipSame'.tr()), findsOneWidget);
    });

    testWidgets('kamera açılmaz ya da çekemezse bunu söyler', (t) async {
      final (cam, _) = await pump(t, works: false);
      expect(find.text('ev.live.cameraError'.tr()), findsOneWidget);
      await t.tap(shutter(), warnIfMissed: false);
      await seconds(t, 12);
      expect(cam.calls, ['front']);
      await t.tap(find.text('ev.live.retry'.tr()));
      await t.pump();
      expect(cam.calls, ['front', 'front']);
      await t.pumpWidget(const SizedBox());

      final (_, s) = await pump(t, captures: false);
      await t.tap(shutter());
      await seconds(t, 10);
      expect(find.text('ev.photo.failed'.tr()), findsOneWidget);
      expect(s.mine, isEmpty);
    });
  });

  group('sayfa', () {
    testWidgets('ilk ve son yan yana; bir ay dolmadan çekim düğmesi öne çıkmaz', (t) async {
      final s = photoStore([(PhotoPose.front, 3), (PhotoPose.front, 60), (PhotoPose.side, 40)]);
      await s.load();
      await pumpUx(t, const PhotosScreen(), size: const Size(412, 1600));
      expect(find.text('ev.photo.compare'.tr()), findsOneWidget);
      expect(find.text('ev.photo.gap'.tr(args: ['57'])), findsOneWidget);
      GlassButtonKind kind() => t.widget<GlassButton>(find.widgetWithText(GlassButton, 'ev.photo.take'.tr())).kind;
      expect(kind(), GlassButtonKind.quiet);
      await t.tap(find.text('ev.photo.side'.tr()));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('ev.photo.nextNow'.tr()), findsOneWidget);
      expect(kind(), GlassButtonKind.primary);
    });

    testWidgets('hepsini sil sorar; vazgeçince durur, onaylayınca gider', (t) async {
      final s = photoStore([(PhotoPose.front, 3), (PhotoPose.side, 3)]);
      await s.load();
      await pumpUx(t, const PhotosScreen(), size: const Size(412, 1600));
      final all = 'ev.photo.deleteAll'.tr();
      await t.tap(find.text(all));
      await t.pump(const Duration(milliseconds: 500));
      await t.tap(find.text('ev.common.cancel'.tr()));
      await t.pump(const Duration(milliseconds: 500));
      expect(s.mine.length, 2);
      await t.tap(find.text(all));
      await t.pump(const Duration(milliseconds: 500));
      await t.tap(find.text(all).last);
      await t.pump(const Duration(milliseconds: 500));
      await t.pump(const Duration(milliseconds: 500));
      expect(s.mine, isEmpty);
      expect(_files(s), isEmpty);
      expect(find.text('ev.photo.takeFirst'.tr()), findsOneWidget);
    });

    testWidgets('karşılaştırma çizgisi parmakla ve ekran okuyucuyla kayar', (t) async {
      final s = photoStore([(PhotoPose.front, 3), (PhotoPose.front, 60)]);
      await s.load();
      final h = t.ensureSemantics();
      await pumpUx(t, const PhotoCompareScreen(pose: PhotoPose.front));
      final slider = find.byWidgetPredicate((w) => w is Semantics && w.properties.slider == true);
      String value() => t.widget<Semantics>(slider).properties.value!;
      expect(value(), '50%');
      await t.drag(slider, const Offset(-120, 0));
      await t.pump();
      expect(int.parse(value().replaceAll('%', '')), lessThan(35));
      t.widget<Semantics>(slider).properties.onIncrease!();
      await t.pump();
      expect(int.parse(value().replaceAll('%', '')), greaterThan(20));
      h.dispose();
    });
  });

  test('duruş ve gizlilik metinleri dört dilde var', () {
    for (final l in ['tr-TR', 'en-US', 'de-DE', 'es-ES']) {
      final m = (jsonDecode(File('assets/translations/$l.json').readAsStringSync()) as Map)['ev']['photo'] as Map;
      expect(m['privacyBody'], isNotEmpty);
      for (final p in PhotoPose.values) {
        expect(m[p.name], isNotEmpty);
      }
    }
  });
}
