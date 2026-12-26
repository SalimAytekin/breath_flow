// Dört dilin bütünlüğü: anahtarlar, yer tutucular, İngilizce kalmış metinler
// ve hareket/program içeriği. Yeni metin bir dilde unutulursa burada kalır.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, String> _flat(Map<String, dynamic> m, [String p = '']) => {
  for (final e in m.entries)
    if (e.value is Map) ..._flat((e.value as Map).cast(), '$p${e.key}.') else '$p${e.key}': '${e.value}',
};

Map<String, String> _load(String l) => _flat((jsonDecode(File('assets/translations/$l.json').readAsStringSync()) as Map).cast());

/// Dilde gerçekten İngilizceyle aynı yazılan sözcükler (tek tek bakıldı).
const _sameWords = {
  'appname', 'evenly', 'evenly premium', 'premium', 'body', 'mind', 'pro', 'ok', 'beta', 'pause', 'timer', 'mixer', 'mix', 'start', //
  'neutral', 'ideal', 'status', 'minute', 'plank', 'y-t-w', 'cardio', 'core', 'pelvis', 'standard', 'version {}', 'tempo',
  'april', 'august', 'september', 'november', 'jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov',
  'support@breatheflow.app', 'box breathing', 'binaural beats', 'in mind', 'café',
};

/// Yalnız yer tutucu, sayı, simge ve birimden oluşan metin.
bool _unitOnly(String v) => v.replaceAll(RegExp(r'\{\w*\}|\b(min|h|m|s|kg|kcal|cm|R|L)\b|[^A-Za-zÀ-ÿ]'), '').isEmpty || RegExp(r'^[~\d{} ]*(min|h|m|s|kcal)?[~\d{} ]*(min|m)?$').hasMatch(v);

void main() {
  final tr = _load('tr-TR'), en = _load('en-US'), de = _load('de-DE'), es = _load('es-ES');
  final all = {'tr': tr, 'en': en, 'de': de, 'es': es};

  test('her anahtar dört dilde de var ve boş değil', () {
    final keys = {for (final l in all.values) ...l.keys};
    for (final l in all.entries) {
      expect(keys.difference(l.value.keys.toSet()), isEmpty, reason: '${l.key} eksik');
      expect([for (final e in l.value.entries) if (e.value.trim().isEmpty && e.key != 'ev.account.consent1') e.key], isEmpty, reason: '${l.key} boş');
    }
  });

  test('yer tutucu sayısı dört dilde aynı', () {
    int n(String? s) => RegExp(r'\{\w*\}').allMatches(s ?? '').length;
    for (final k in tr.keys) {
      for (final l in all.entries) {
        expect(n(l.value[k]), n(tr[k]), reason: '${l.key} $k: ${l.value[k]}');
      }
    }
  });

  test('Almanca ve İspanyolcada İngilizce kalmış metin yok', () {
    for (final l in {'de': de, 'es': es}.entries) {
      final left = [
        for (final e in l.value.entries)
          if (e.value == en[e.key] && !_sameWords.contains(e.value.toLowerCase()) && !_unitOnly(e.value)) '${e.key}: ${e.value}',
      ];
      expect(left, isEmpty, reason: l.key);
    }
  });

  test('diğer dillerde Türkçe harf kalmamış', () {
    for (final l in {'en': en, 'de': de, 'es': es}.entries) {
      expect([for (final e in l.value.entries) if (RegExp('[ğışİĞŞ]').hasMatch(e.value)) '${e.key}: ${e.value}'], isEmpty, reason: l.key);
    }
  });

  test('hareket ve program metinleri dört dilde eksiksiz', () {
    void walk(dynamic x, String path) {
      if (x is Map && x.containsKey('tr') && x.containsKey('en')) {
        for (final l in const ['tr', 'en', 'de', 'es']) {
          final v = x[l];
          expect(v, isNotNull, reason: '$path $l');
          if (v is List) {
            expect(v.length, (x['en'] as List).length, reason: '$path $l');
            expect(v.every((s) => '$s'.trim().isNotEmpty), isTrue, reason: '$path $l');
          } else {
            expect('$v'.trim(), isNotEmpty, reason: '$path $l');
          }
        }
      } else if (x is Map) {
        x.forEach((k, v) => walk(v, '$path.${x['id'] ?? ''}.$k'));
      } else if (x is List) {
        for (final v in x) {
          walk(v, path);
        }
      }
    }

    for (final f in const ['exercises', 'programs']) {
      walk(jsonDecode(File('assets/content/body/$f.json').readAsStringSync()), f);
    }
  });

  test('koddaki sabit dil tabloları dört dili de içerir', () {
    for (final f in const ['lib/features/body/domain/journey.dart', 'lib/features/body/domain/journey_v2/day_types.dart']) {
      for (final m in RegExp(r"LText\(\{[^}]*\}").allMatches(File(f).readAsStringSync())) {
        for (final l in const ["'tr'", "'en'", "'de'", "'es'"]) {
          expect(m.group(0), contains(l), reason: f);
        }
      }
    }
  });
}
