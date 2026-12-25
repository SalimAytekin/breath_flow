import 'dart:io';
import 'dart:ui' as ui;

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/ui/player_picture.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../evenly/ux_harness.dart';

/// Tasarım prototipleri için görüntü altyapısı (yalnız test; uygulamaya girmez).
///
/// - Gerçek fontlar: proje kökündeki `google_fonts/` (Manrope) ve Flutter
///   SDK'daki Material Icons, `FontLoader` ile; aksi hâlde test fontu (Ahem)
///   kutular çizer.
/// - Gerçek görseller: `EvenlyAssets.init()` + pump'lar arasında `runAsync`
///   ile çözülen `precacheImage`; aksi hâlde yer tutucular görünür.
/// - Yakalama: `RepaintBoundary.toImage(pixelRatio: 2)`, 412×915 dp.
const protoSize = Size(412, 915);
/// `SCALE=3` ile telefon çözünürlüğünde (1236×2745) çizer.
final double protoPixelRatio = double.parse(Platform.environment['SCALE'] ?? '2');
Directory outDir = Directory('docs/review/design_alternatives');

/// Görüntüler yalnız `PROTO_WRITE=1` ile dosyaya yazılır.
final protoWrite = Platform.environment['PROTO_WRITE'] == '1';

/// Telefonun sistem çubukları (tüm varyantlarda aynı).
const protoSafeArea = EdgeInsets.only(top: 28, bottom: 16);

Future<void> protoSetUpAll() async {
  WidgetsApp.debugAllowBannerOverride = false;
  await uxSetUpAll();
  await _loadFonts();
  await EvenlyAssets.init();
}

Future<void> _loadFonts() async {
  final files = <int, String>{
    400: 'google_fonts/Manrope-Regular.ttf',
    500: 'google_fonts/Manrope-Medium.ttf',
    600: 'google_fonts/Manrope-SemiBold.ttf',
    700: 'google_fonts/Manrope-Bold.ttf',
    800: 'google_fonts/Manrope-ExtraBold.ttf',
  };
  ByteData read(String p) => ByteData.sublistView(File(p).readAsBytesSync());
  int nearest(int w) => files.keys.reduce((a, b) => (a - w).abs() <= (b - w).abs() ? a : b);
  // google_fonts aile adları: "Manrope_regular", "Manrope_500" … "Manrope_900".
  for (var w = 100; w <= 900; w += 100) {
    final family = w == 400 ? 'Manrope_regular' : 'Manrope_$w';
    await (FontLoader(family)..addFont(Future.value(read(files[nearest(w)]!)))).load();
  }
  final all = FontLoader('Manrope');
  for (final f in files.values) {
    all.addFont(Future.value(read(f)));
  }
  await all.load();
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/flutter';
  final icons = File('$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  final iconsLower = File('$sdk/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  final iconFile = icons.existsSync() ? icons : iconsLower;
  await (FontLoader('MaterialIcons')..addFont(Future.value(read(iconFile.path)))).load();
  final roboto = FontLoader('Roboto');
  for (final n in ['Regular', 'Medium', 'Bold']) {
    final f = File('$sdk/bin/cache/artifacts/material_fonts/Roboto-$n.ttf');
    if (f.existsSync()) roboto.addFont(Future.value(read(f.path)));
  }
  await roboto.load();
}

// ── Kullanıcı durumları (test/evenly/screens_layout_test.dart ile aynı) ──

/// 1) İlk açılış: onboarding yapılmamış, geçmiş yok, ücretsiz.
BodyProfile firstProfile() => BodyProfile();
BodyProgress firstProgress() => BodyProgress(persist: false);

/// 2) Yolculukta 5. hafta (2. gün), kontrol testi sonuçları var; Body için
/// iki favori hareket ve bir kayıtlı seans. Ücretsiz kullanıcı.
BodyProfile journeyProfile() {
  final p = BodyProfile()
    ..goals = [Goal.buildMuscle, Goal.loseWeight]
    ..onboardingDone = true
    ..daysPerWeek = 3
    ..minutes = 20;
  final now = DateTime.now();
  for (var i = 0; i < 5; i++) {
    BodyProfile.addWeightEntry(p.weightLog, WeightEntry(now.subtract(Duration(days: 28 - i * 7)), 84 - i * 0.6));
  }
  return p;
}

BodyProgress journeyProgress() {
  final now = DateTime.now();
  final p = BodyProgress(persist: false)
    ..activeProgramId = BodyProgress.journeyId
    ..journeyAt = now.subtract(const Duration(days: 30));
  p.completed[BodyProgress.journeyId] = 13; // 5. hafta, 2. gün
  p.checkpoints.addAll([
    CheckpointResult(
      at: now.subtract(const Duration(days: 1)),
      week: 4,
      values: {CheckTest.pushUp: 12, CheckTest.sitToStand: 13, CheckTest.plank: 45},
      pushUpVariant: PushUpVariant.wall,
    ),
    CheckpointResult(
      at: now.subtract(const Duration(days: 29)),
      week: 0,
      values: {CheckTest.pushUp: 8, CheckTest.sitToStand: 9, CheckTest.plank: 30},
      pushUpVariant: PushUpVariant.wall,
    ),
  ]);
  p.favorites.addAll(['squat', 'plank']);
  p.customSessions.add(CustomSession(
    id: 'c1',
    name: 'Akşam kuvvet ve esneme seansı',
    items: const [CustomItem(exerciseId: 'squat', sets: 3, amount: 12), CustomItem(exerciseId: 'plank', sets: 2, amount: 30)],
    updatedAt: DateTime(2026),
  ));
  return p;
}

enum ProtoState { first, journey }

extension ProtoStateX on ProtoState {
  String get file => this == ProtoState.first ? 'first' : 'week5';
  String get labelTr => this == ProtoState.first ? 'İlk açılış' : '5. hafta, yolculuk';
  BodyProfile profile() => this == ProtoState.first ? firstProfile() : journeyProfile();
  BodyProgress progress() => this == ProtoState.first ? firstProgress() : journeyProgress();
}

// ── Çizim ve yakalama ──

/// Hazır durumların yerine geçen kullanıcı verisi (her çizimde yeniden kurulur).
typedef ProtoData = (BodyProfile, BodyProgress) Function();

const _boundary = ValueKey('proto-boundary');

/// Ekranı telefon güvenli alanıyla çizer, görselleri çözer, animasyonları bitirir.
/// Açık klavyenin yüksekliği (yazı alanlı ekranların taşma denetimi).
double protoKeyboard = 0;

Future<void> pumpProto(WidgetTester t, Widget screen, ProtoState state, {Size size = protoSize, ProtoData? data, Locale locale = const Locale('tr', 'TR'), EvenlyAccess? access}) async {
  final d = data?.call();
  await pumpUx(
    t,
    RepaintBoundary(
      key: _boundary,
      child: Builder(
        builder: (c) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            size: size,
            padding: protoKeyboard > 0 ? protoSafeArea.copyWith(bottom: 0) : protoSafeArea,
            viewPadding: protoSafeArea,
            viewInsets: EdgeInsets.only(bottom: protoKeyboard),
          ),
          child: screen,
        ),
      ),
    ),
    profile: d?.$1 ?? state.profile(),
    progress: d?.$2 ?? state.progress(),
    size: size,
    locale: locale,
    access: access,
  );
  await settle(t);
}

/// Görselleri gerçekten çözer (runAsync) ve giriş animasyonlarını bitirir.
Future<void> settle(WidgetTester t) async {
  for (var round = 0; round < 3; round++) {
    await _settleFiles(t);
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate().toList()) {
        final img = e.widget as Image;
        if (_fromFile(img)) continue;
        try {
          await precacheImage(img.image, e);
        } catch (_) {}
      }
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 400));
    }
  }
}

bool _fromFile(Image i) => i.image is FileImage || (i.image is ResizeImage && (i.image as ResizeImage).imageProvider is FileImage);

/// Dosyadan gelen fotoğraflar: okuma testin sahte saatinde başlar, bu yüzden
/// beklemek yerine gerçek zaman ile kareler sırayla ilerletilir.
Future<void> _settleFiles(WidgetTester t) async {
  bool waiting() => find.byType(Image).evaluate().any(
    (e) => _fromFile(e.widget as Image) && find.descendant(of: find.byElementPredicate((x) => x == e), matching: find.byType(RawImage)).evaluate().any((r) => (r.widget as RawImage).image == null),
  );
  for (var i = 0; i < 60 && waiting(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
  }
}

/// Oynatıcının boyanmış pozları adım adım çözülür; hazır olana kadar bekler.
Future<void> settlePictures(WidgetTester t) async {
  bool ready() => t.stateList<PlayerPictureState>(find.byType(PlayerPicture)).every((s) => s.ready);
  for (var i = 0; i < 80 && !ready(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await t.pump();
  }
  expect(ready(), isTrue, reason: 'hareket görseli hazırlanamadı');
}

Future<File> capture(WidgetTester t, String name) async {
  await settlePictures(t);
  // Ekran görüntüsü iki pozun ya da iki sayının geçiş anına denk gelmesin.
  bool still() =>
      t.stateList<PlayerPictureState>(find.byType(PlayerPicture)).every((s) => s.settled) &&
      t.widgetList<Opacity>(find.descendant(of: find.byType(SessionPlayerView), matching: find.byType(Opacity))).every((o) => o.opacity > 0.98);
  for (var i = 0; i < 50 && !still(); i++) {
    await t.pump(const Duration(milliseconds: 60));
  }
  final boundary = t.renderObject<RenderRepaintBoundary>(find.byKey(_boundary));
  // Kök gezgindeki pencere (onay, kutlama) çerçevenin dışında çizilir: o zaman bütün ekran alınır.
  final outside = find.byType(Dialog).evaluate().length > find.descendant(of: find.byKey(_boundary), matching: find.byType(Dialog)).evaluate().length;
  final view = t.binding.renderViews.first;
  final bytes = await t.runAsync(() async {
    final ui.Image img =
        outside
            // ignore: invalid_use_of_protected_member
            ? await (view.debugLayer! as OffsetLayer).toImage(view.paintBounds, pixelRatio: protoPixelRatio / view.flutterView.devicePixelRatio)
            : await boundary.toImage(pixelRatio: protoPixelRatio);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    return data!.buffer.asUint8List();
  });
  final f = File('${outDir.path}/$name.png');
  // Tam test çalıştırması repodaki görüntüleri değiştirmesin: yazma isteğe bağlı.
  if (protoWrite) {
    outDir.createSync(recursive: true);
    f.writeAsBytesSync(bytes!);
  }
  return f;
}

/// En uzun dikey kaydırmanın kalan uzunluğu.
double _remainingScroll(WidgetTester t) {
  var best = 0.0;
  for (final e in find.byType(Scrollable).evaluate()) {
    final s = (e as StatefulElement).state as ScrollableState;
    if (s.position.axis != Axis.vertical) continue;
    final ext = s.position.maxScrollExtent;
    if (ext > best) best = ext;
  }
  return best;
}

/// Ekran yüksekliği ve tüm kaydırma görüntüsü.
Future<void> captureBoth(WidgetTester t, Widget Function() screen, ProtoState state, String name, {ProtoData? data, Size? size, Locale locale = const Locale('tr', 'TR')}) async {
  final base = size ?? protoSize;
  await pumpProto(t, screen(), state, data: data, size: base, locale: locale);
  await capture(t, name);
  var h = base.height;
  for (var i = 0; i < 5; i++) {
    final more = _remainingScroll(t);
    if (more < 1) break;
    h += more;
    await pumpProto(t, screen(), state, size: Size(base.width, h.ceilToDouble()), data: data, locale: locale);
  }
  await capture(t, '${name}_long');
  await t.binding.setSurfaceSize(protoSize);
}

/// Prototiplerde ortak koyu zemin (yalnız çizim; uygulama temasını değiştirmez).
ThemeData protoTheme() => EvenlyTheme.dark;

/// Ortasından bölünen kelimeler: yatayda sığmadığı için harfinden kırılan metinler.
/// Taşma hatası vermezler; büyük yazıda ve uzun Almanca kelimelerde ortaya çıkarlar.
List<String> brokenWords() {
  final out = <String>{};
  for (final e in find.bySubtype<RichText>().evaluate()) {
    final p = e.renderObject;
    if (p is! RenderParagraph || !p.hasSize || p.size.isEmpty) continue;
    // Flutter'ın takvimi uzun ay adını kendisi "…" ile kısaltır (dar ekran, İspanyolca).
    if (p.overflow == TextOverflow.ellipsis && find.ancestor(of: find.byElementPredicate((x) => x == e), matching: find.byType(DatePickerDialog)).evaluate().isNotEmpty) continue;
    if (p.size.width + 0.5 < p.getMinIntrinsicWidth(double.infinity) && p.softWrap && p.maxLines != 1) {
      out.add(p.text.toPlainText());
      final log = Platform.environment['BROKEN_LOG'];
      if (log != null) File(log).writeAsStringSync('${_madeAt(e)}\t${p.text.toPlainText()}\n', mode: FileMode.append);
    }
  }
  return out.toList();
}

/// Metnin uygulama kodunda yazıldığı satır.
String _madeAt(Element e) {
  final d = InspectorSerializationDelegate(service: WidgetInspectorService.instance);
  String? at(Element x) {
    final l = d.additionalNodeProperties(x.toDiagnosticsNode())['creationLocation'] as Map?;
    return l == null || !'${l['file']}'.contains('/breath_flow/lib/') ? null : '${'${l['file']}'.split('/breath_flow/').last}:${l['line']}';
  }

  var found = at(e);
  e.visitAncestorElements((a) => (found ??= at(a)) == null);
  return found ?? '?';
}
