// Mağaza adı geçen metinler platforma uyar: iPhone'da App Store, Android'de Google Play.
// iOS izin açıklamaları dört dilde de tamdır.
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/constants/store_text.dart';
import 'package:easy_localization/src/localization.dart'; // ignore: implementation_imports
import 'package:easy_localization/src/translations.dart'; // ignore: implementation_imports
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, String> _flat(Map<String, dynamic> m, [String p = '']) => {
  for (final e in m.entries)
    if (e.value is Map) ..._flat((e.value as Map).cast(), '$p${e.key}.') else '$p${e.key}': '${e.value}',
};

const _files = {'tr': 'tr-TR', 'en': 'en-US', 'de': 'de-DE', 'es': 'es-ES'};

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  _files.forEach((lang, file) {
    final raw = (jsonDecode(File('assets/translations/$file.json').readAsStringSync()) as Map).cast<String, dynamic>();
    final all = _flat(raw);
    final play = all.keys.where((k) => all[k]!.contains('Google Play')).toList();

    test('$lang: Google Play geçen her metnin App Store karşılığı var ve platforma göre seçilir', () {
      expect(play, hasLength(7));
      Localization.load(Locale(lang), translations: Translations(raw));
      for (final k in play) {
        final ios = all['${k}Ios'] ?? '';
        expect(ios, contains('App'), reason: k);
        expect(ios, contains('Store'), reason: k);
        expect(ios, isNot(contains('Google')), reason: k);
        expect('{}'.allMatches(ios).length, '{}'.allMatches(all[k]!).length, reason: k);
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        expect(storeText(k), all[k]);
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        expect(storeText(k), ios);
      }
    });

    test('$lang: iOS izin açıklamaları eksiksiz', () {
      final strings = File('ios/Runner/$lang.lproj/InfoPlist.strings').readAsStringSync();
      // Yalnız kamera istenir; mikrofon ve fotoğraf izni kullanılmadığı için kalktı.
      final needed = RegExp(r'<key>(NS\w+UsageDescription)</key>').allMatches(File('ios/Runner/Info.plist').readAsStringSync()).map((m) => m[1]!).toList();
      expect(needed, ['NSCameraUsageDescription']);
      for (final k in needed) {
        expect(RegExp('"$k" = "[^"]{20,}";').hasMatch(strings), isTrue, reason: k);
      }
      expect(File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(), contains('path = $lang.lproj/InfoPlist.strings'));
    });
  });

  test('kodda mağaza metni doğrudan okunmaz', () {
    final play = _flat((jsonDecode(File('assets/translations/tr-TR.json').readAsStringSync()) as Map).cast()).entries.where((e) => e.value.contains('Google Play'));
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final src = f.readAsStringSync();
      for (final e in play) {
        expect(src.contains("'${e.key}'.tr("), isFalse, reason: '${f.path}: ${e.key}');
      }
    }
  });
}
