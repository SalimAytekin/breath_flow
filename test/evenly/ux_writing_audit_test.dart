import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/evenly/mind/breath_setup_screen.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/checkpoint_screen.dart';
import 'package:breathe_flow/features/body/ui/custom_session_screen.dart';
import 'package:breathe_flow/features/body/ui/exercise_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/library_screen.dart';
import 'package:breathe_flow/features/body/ui/program_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

/// İçerik ve arayüz metni denetiminin (UX_WRITING_AUDIT_FINAL.md) regresyonları.
const _files = {'tr': 'tr-TR', 'en': 'en-US', 'de': 'de-DE', 'es': 'es-ES'};
const _locales = [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')];
const _sizes = [Size(320, 640), Size(360, 800), Size(412, 915), Size(430, 932)];

Map<String, String> _flat(Map<String, dynamic> m, [String p = '']) => {
  for (final e in m.entries)
    if (e.value is Map<String, dynamic>) ..._flat(e.value as Map<String, dynamic>, '$p${e.key}.') else '$p${e.key}': '${e.value}',
};

String _longest(String lang) {
  int len(Exercise e) => e.steps.of(lang).join().length + (e.physioNote?.of(lang).length ?? 0);
  return (uxContent.exerciseList.toList()..sort((a, b) => len(b).compareTo(len(a)))).first.id;
}

void main() {
  final all = {
    for (final f in _files.entries) f.key: _flat(jsonDecode(File('assets/translations/${f.value}.json').readAsStringSync()) as Map<String, dynamic>),
  };

  setUpAll(() async {
    await uxSetUpAll();
    const fonts = {500: 'Medium', 600: 'SemiBold', 700: 'Bold', 800: 'ExtraBold'};
    for (final e in fonts.entries) {
      final bytes = File('google_fonts/Manrope-${e.value}.ttf').readAsBytesSync();
      await (FontLoader('Manrope_${e.key}')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  group('metinler', () {
    test('dört dilde aynı anahtarlar ve aynı sayıda parametre', () {
      final tr = all['tr']!;
      final named = RegExp(r'\{[a-zA-Z]*\}');
      List<String> params(String s) => named.allMatches(s).map((m) => m[0]!).toList()..sort();
      for (final l in ['en', 'de', 'es']) {
        expect(all[l]!.keys.toSet(), tr.keys.toSet(), reason: l);
        for (final k in tr.keys) {
          expect(params(all[l]![k]!), params(tr[k]!), reason: '$l $k');
        }
      }
    });

    test('anlamı yanlış olan metinler geri gelmedi', () {
      expect(all['tr']!['ev.coach.fault.noTurn'] ?? all['tr']!.values.join('\n'), isNot(contains('Baş dönmesi (rotasyon)')));
      final joined = {for (final l in all.keys) l: all[l]!.entries.where((e) => e.key.startsWith('ev.')).map((e) => e.value).join('\n')};
      expect(joined['tr'], isNot(contains('Menteşe yerine')));
      expect(joined['tr'], isNot(contains('kalça menteşesi')));
      expect(joined['de'], isNot(contains('Oberkörper einrollen')));
      expect(joined['es'], isNot(contains('Sube el tronco')));
      expect(joined['tr'], isNot(contains('AI Hareket Koçu')));
      expect(joined['tr'], isNot(contains('AI Koç ')));
    });

    test('nefes açıklamaları kesin sağlık iddiası içermez', () {
      const claims = {
        'tr': ['sinir sistemini', 'stresi azaltır', 'kalp atış', 'enerji kazandırır'],
        'en': ['nervous system', 'reduces stress', 'heart rate', 'with energy'],
        'de': ['Nervensystem', 'reduziert Stress', 'Herzfrequenz', 'mit Energie'],
        'es': ['sistema nervioso', 'reduce el estrés', 'frecuencia cardíaca', 'de energía'],
      };
      for (final l in claims.entries) {
        for (final e in all[l.key]!.entries.where((e) => e.key.startsWith('exercise_') && e.key.endsWith('_desc'))) {
          for (final c in l.value) {
            expect(e.value, isNot(contains(c)), reason: '${l.key} ${e.key}');
          }
        }
      }
    });

    test('nefes adımlarındaki saniye, uygulanan süreyle aynı', () {
      final src = File('lib/data/breathing_exercises_loader.dart').readAsStringSync();
      expect(MindCatalog.exercises(), hasLength(12));
      expect(src, contains('duration'));
      for (final e in MindCatalog.exercises()) {
        final base = all['tr']!.entries.where((x) => x.value == e.name || e.name == x.key).map((x) => x.key).first;
        for (final (i, s) in e.steps.indexed) {
          for (final l in all.keys) {
            final t = all[l]![base.replaceFirst(RegExp(r'_name$'), '_step${i + 1}')]!;
            expect(RegExp(r'\((\d+)').firstMatch(t)?.group(1), '${s.duration}', reason: '$l $base ${i + 1}');
          }
        }
      }
    });

    test('program metinlerinde çeviri terimleri kalmadı', () {
      for (final p in uxContent.programs) {
        final t = '${p.name.of('tr')} ${p.description.of('tr')} ${p.sessions.map((s) => s.name.of('tr')).join(' ')}'.toLowerCase();
        for (final w in ['menteşe', 'rumen', 'derin karın', 'ölü böcek', 'kuş köpek']) {
          expect(t, isNot(contains(w)), reason: p.id);
        }
      }
    });
  });

  // Değişen metinleri taşıyan ekranlar: 4 dil × 4 boyut × 3 yazı ölçeği.
  final screens = <String, Widget Function(String lang)>{
    'hareket ayrıntısı (en uzun metin)': (l) => ExerciseDetailScreen(exercise: uxContent.exercise(_longest(l))!),
    'program ayrıntısı': (_) => ProgramDetailScreen(program: uxContent.programs.firstWhere((p) => p.id == 'dumbbell_strength')),
    'kütüphane': (_) => const LibraryScreen(),
    'kendi seansın': (_) => const CustomSessionScreen(firstExerciseId: 'dumbbell_single_leg_rdl'),
    'kontrol testi': (_) => const CheckpointScreen(week: 0),
    'nefes hazırlığı': (_) => BreathSetupScreen(exercise: MindCatalog.exercises().firstWhere((e) => e.steps.length == 4)),
    'seans özeti': (_) {
      final ex = uxContent.exerciseList.take(4);
      return SessionSummaryScreen(
        session: BuiltSession(
          title: const LText({'tr': 'Tüm vücut', 'en': 'Full body', 'de': 'Ganzer Körper', 'es': 'Cuerpo entero'}),
          items: [for (final e in ex) BuiltItem(exercise: e, block: BlockKind.main, sets: 1, dosage: e.dosage, restSeconds: 10)],
        ),
        seconds: 620,
        workSeconds: 400,
        completedItems: 4,
      );
    },
  };

  for (final s in screens.entries) {
    for (final l in _locales) {
      testWidgets('taşma ve ham anahtar yok: ${s.key} · ${l.languageCode}', (t) async {
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(() => t.binding.setSurfaceSize(null));
        for (final size in _sizes) {
          for (final scale in const [1.0, 1.3, 1.5]) {
            t.platformDispatcher.textScaleFactorTestValue = scale;
            await pumpUx(t, KeyedSubtree(key: UniqueKey(), child: s.value(l.languageCode)), locale: l, size: size);
            await t.pump(const Duration(seconds: 1));
            final where = '${s.key} ${l.languageCode} ${size.width}×$scale';
            expect(t.takeException(), isNull, reason: where);
            for (final x in t.widgetList<Text>(find.byType(Text))) {
              expect(x.data ?? '', isNot(matches(RegExp(r'^(ev\.|exercise_|sound_)'))), reason: where);
            }
            await t.pumpWidget(const SizedBox());
          }
        }
      });
    }
  }
}
