// Onaylanan Türkçe hareket adları: eski adla arama, kimlikle bağlı geçmiş ve
// küçük ekran + büyük yazıda kesilmeden görünme.
import 'dart:io';

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/progress/history_screen.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/library_search.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/exercise_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

/// kimlik: (önceki ad, onaylanan ad)
const _renamed = {
  'step_jack': ('Adımlı jack', 'Step Jack'),
  'jumping_jack': ('Jumping jack', 'Jumping Jack'),
  'high_knees': ('Yüksek diz', 'High Knees'),
  'butt_kicks': ('Topuk vuruşu', 'Topukları kalçaya çekme'),
  'incline_mountain_climber': ('Sandalyede dağcı', 'Incline Mountain Climber'),
  'mountain_climber': ('Dağcı', 'Mountain Climber'),
  'jump_squat': ('Sıçramalı squat', 'Jump Squat'),
  'step_back_burpee': ('Adımlı burpee', 'Step-Back Burpee'),
  'plank_jack': ('Plank jack', 'Plank Jack'),
  'shadow_boxing': ('Gölge boks', 'Gölge boksu'),
  'fast_feet': ('Hızlı ayaklar', 'Yerinde hızlı adımlar'),
  'sumo_squat': ('Sumo squat', 'Sumo Squat'),
  'tempo_squat': ('Tempolu squat', 'Tempo Squat'),
  'goblet_squat': ('Dambılla goblet squat', 'Goblet Squat'),
  'split_squat': ('Sabit lunge', 'Split Squat'),
  'reverse_lunge': ('Geri lunge', 'Reverse Lunge'),
  'side_lunge': ('Yan lunge', 'Side Lunge'),
  'bulgarian_split_squat': ('Bulgar squat', 'Bulgarian Split Squat'),
  'single_leg_glute_bridge': ('Tek bacak köprü', 'Tek bacakla kalça köprüsü'),
  'standing_hip_extension': ('Ayakta kalça açma', 'Ayakta kalça ekstansiyonu'),
  'calf_raise': ('Topuk kaldırma', 'Parmak ucuna yükselme'),
  'dumbbell_rdl': ('Dambılla Rumen deadlift', 'Dumbbell Romanian Deadlift'),
  'pike_push_up': ('Pike şınav', 'Pike şınavı'),
  'chair_dip': ('Sandalyede dips', 'Chair Dip'),
  'band_row': ('Bantla çekiş', 'Resistance Band Row'),
  'dumbbell_shoulder_press': ('Dambılla omuz pres', 'Dumbbell Shoulder Press'),
  'band_pull_apart': ('Bant açma', 'Band Pull-Apart'),
  'superman': ('Süperman', 'Superman'),
  'ytw_raise': ('Y-T-W kaldırma', 'Y-T-W egzersizi'),
  'incline_plank': ('Sandalyede plank', 'Sandalyede Plank'),
  'side_plank': ('Yan plank', 'Diz destekli Side Plank'),
  'dead_bug': ('Ölü böcek', 'Dead Bug'),
  'bird_dog': ('Kuş-köpek', 'Bird Dog'),
  'bicycle_crunch': ('Bisiklet mekik', 'Bicycle Crunch'),
  'leg_raise': ('Bacak kaldırma', 'Sırtüstü bacak kaldırma'),
  'shoulder_tap': ('Omuz dokunuşu', 'Shoulder Tap'),
  'plank_to_push_up': ("Plank'tan şınav pozisyonu", "Plank to Push-Up"),
  'standing_side_crunch': ('Ayakta yan karın', 'Standing Side Crunch'),
  'pallof_press': ('Bantla Pallof press', 'Pallof Press'),
  'neck_side_bend': ('Boyun yana eğme', 'Boynu yana eğme'),
  'chin_tuck': ('Çene içe çekme', 'Çeneyi geriye çekme'),
  'scapular_retraction': ('Kürek kemiği sıkıştırma', 'Kürek kemiklerini birbirine yaklaştırma'),
  'wall_angel': ('Duvar meleği', 'Wall Angel'),
  'open_book': ('Açılan kitap', 'Yan yatışta gövde rotasyonu'),
  'thoracic_extension_chair': ('Sandalyede sırt açma', 'Sandalyede üst sırt açma'),
  'hip_hinge_drill': ('Kalça menteşesi', 'Hip Hinge'),
  'wrist_mobility': ('Bilek açma', 'El bileği hareketleri'),
  'hamstring_stretch': ('Arka bacak esnetme', 'Arka uyluk esnetme'),
  'figure_four_stretch': ('Oturarak dört figürü', 'Oturarak kalça esnetme'),
  'standing_quad_stretch': ('Ayakta ön bacak esnetme', 'Ayakta ön uyluk esnetme'),
  'side_bend_stretch': ('Yana uzanma', 'Ayakta yana eğilme'),
  'single_leg_stand': ('Tek ayak denge (destekli)', 'Destekli tek ayak dengesi'),
  'tandem_stance': ('Tandem duruş', 'Tandem duruşu'),
  'single_leg_rdl': ('Tek bacak menteşe', 'Single-Leg Romanian Deadlift'),
  'clock_reach': ('Saat uzanışı', 'Saat yönlerine uzanma'),
  'farmer_carry_march': ("Dambılla yerinde taşıma", "Farmer's March"),
  'box_breathing': ('Kutu nefes', 'Kutu nefesi'),
  'towel_pull_apart': ('Havlu açma (izometrik)', 'Havluyla izometrik çekiş'),
  'prone_elbow_row': ('Yüzüstü dirsek kürek', 'Yüzüstü dirsek çekişi'),
  'seated_towel_row': ('Havlulu oturarak kürek', 'Oturarak havlu çekişi'),
  'wall_plank': ('Duvarda plank', 'Duvarda Plank'),
  'standing_bird_dog': ('Ayakta kuş-köpek', 'Destekli Standing Bird Dog'),
  'dumbbell_floor_press': ('Dambıl yer presi', 'Dumbbell Floor Press'),
  'dumbbell_reverse_lunge': ('Dambıllı geri lunge', 'Dumbbell Reverse Lunge'),
  'dumbbell_split_squat': ('Dambıllı split squat', 'Dumbbell Split Squat'),
  'dumbbell_sumo_squat': ('Dambıllı sumo squat', 'Dumbbell Sumo Squat'),
  'dumbbell_glute_bridge': ('Dambıllı köprü', 'Dumbbell Glute Bridge'),
  'dumbbell_single_leg_rdl': ('Dambıllı tek bacak Rumen deadlift', 'Single-Leg Dumbbell RDL'),
  'dumbbell_lateral_raise': ('Yana kaldırış', 'Dumbbell Lateral Raise'),
  'dumbbell_reverse_fly': ('Dambıllı ters açış', 'Dumbbell Reverse Fly'),
  'dumbbell_biceps_curl': ('Biceps curl', 'Dumbbell Biceps Curl'),
  'dumbbell_lying_triceps_extension': ('Yerde triceps açış', 'Lying Dumbbell Triceps Extension'),
  'dumbbell_suitcase_carry': ('Tek elle taşıma', 'Dumbbell Suitcase Carry'),
  'dumbbell_thruster': ('Dambıllı thruster', 'Dumbbell Thruster'),
  'dumbbell_calf_raise': ('Dambıllı parmak ucu yükselme', 'Dambılla parmak ucuna yükselme'),
  'barbell_deadlift': ('Halter deadlift', 'Barbell Deadlift'),
  'barbell_rdl': ('Halter Rumen deadlift', 'Barbell Romanian Deadlift'),
  'barbell_row': ('Halter eğilerek çekiş', 'Barbell Bent-Over Row'),
  'barbell_floor_press': ('Halter yer presi', 'Barbell Floor Press'),
  'barbell_glute_bridge': ('Halterli köprü', 'Barbell Glute Bridge'),
  'barbell_curl': ('Halter curl', 'Barbell Biceps Curl'),
  'quad_set': ('Dizi gergin tutma (quad set)', 'İzometrik kuadriseps egzersizi'),
  'short_arc_quad': ('Kısa açılı diz açma', 'Havlu destekli diz ekstansiyonu'),
  'hammer_curl': ('Hammer curl', 'Hammer Curl'),
  'concentration_curl': ('Konsantrasyon curl', 'Concentration Curl'),
  'band_biceps_curl': ('Bantla biceps curl', 'Resistance Band Biceps Curl'),
  'dumbbell_kickback': ('Dambıl kickback', 'Triceps Kickback'),
};

/// Varyasyonlarıyla birlikte değerlendirilecek; şimdilik aynı.
const _kept = {
  'box_squat': 'Sandalyeye dokunarak squat',
  'goblet_box_squat': 'Dambılla sandalyeye squat',
  'dumbbell_row': 'Dambılla çekiş',
  'supported_dumbbell_row': 'Destekli tek kol dambıl row',
};

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    const fonts = {500: 'Medium', 600: 'SemiBold', 700: 'Bold', 800: 'ExtraBold'};
    for (final e in fonts.entries) {
      final bytes = File('google_fonts/Manrope-${e.value}.ttf').readAsBytesSync();
      await (FontLoader('Manrope_${e.key}')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (c) async => c.method == 'getVoices' ? <Object>[] : 1,
    );
  });

  List<String> find_(String q) => searchLibrary(uxContent.exerciseList, const LibraryFilter(), q, 'tr').map((e) => e.id).toList();

  test('onaylanan adlar uygulanmış, dört ad korunmuş, adlar tekil', () {
    for (final e in _renamed.entries) {
      expect(uxContent.exercise(e.key)!.name.of('tr'), e.value.$2);
    }
    _kept.forEach((id, n) => expect(uxContent.exercise(id)!.name.of('tr'), n));
    final names = uxContent.exerciseList.map((e) => e.name.of('tr').toLowerCase()).toList();
    expect(names.toSet().length, names.length);
  });

  test('hem yeni hem eski adla bulunur', () {
    for (final e in _renamed.entries) {
      if (uxContent.exercise(e.key)!.isBreathing) continue; // Mind'da aranır
      expect(find_(e.value.$2).first, e.key, reason: e.value.$2);
      expect(find_(e.value.$1), contains(e.key), reason: e.value.$1);
    }
    for (final (q, id) in [
      ('farmers march', 'farmer_carry_march'),
      ('step back burpee', 'step_back_burpee'),
      ('ytw', 'ytw_raise'),
      ('yan plank', 'side_plank'),
    ]) {
      expect(find_(q), contains(id), reason: q);
    }
  });

  testWidgets('geçmiş kayıt kimlikle bağlıdır; yeni adla görünür', (t) async {
    addTearDown(() => t.binding.setSurfaceSize(null));
    final history = CoachHistory(persist: false)
      ..records.add(CoachSessionRecord(exerciseId: 'dumbbell_biceps_curl', at: DateTime.now(), summary: const {'reps': 12}));
    await pumpUx(t, ChangeNotifierProvider.value(value: history, child: const HistoryScreen()));
    await t.scrollUntilVisible(find.text('Dumbbell Biceps Curl'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Dumbbell Biceps Curl'), findsOneWidget);
  });

  // En uzun adlar ve en uzun tek sözcükler.
  List<Exercise> longest() {
    int word(Exercise e) => e.name.of('tr').split(' ').map((w) => w.length).reduce((a, b) => a > b ? a : b);
    final all = uxContent.exerciseList.where((e) => !e.isBreathing).toList();
    final byLength = [...all]..sort((a, b) => b.name.of('tr').length.compareTo(a.name.of('tr').length));
    final byWord = [...all]..sort((a, b) => word(b).compareTo(word(a)));
    return {...byLength.take(6), ...byWord.take(3)}.toList();
  }

  void whole(WidgetTester t, String name, String where) {
    expect(t.takeException(), isNull, reason: where);
    final hits = find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText().replaceAll('\u2060', '') == name).evaluate();
    expect(hits, isNotEmpty, reason: '$where: ad yok');
    for (final h in hits) {
      expect((h.renderObject! as RenderParagraph).didExceedMaxLines, isFalse, reason: '$where: ad kesildi');
    }
  }

  for (final size in const [Size(320, 640), Size(360, 800), Size(412, 915), Size(430, 932)]) {
    for (final scale in const [1.0, 1.3, 1.5]) {
      testWidgets('uzun adlar kesilmez: ${size.width.toInt()} x$scale', (t) async {
        t.platformDispatcher.textScaleFactorTestValue = scale;
        t.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(t.view.reset);
        addTearDown(() => t.binding.setSurfaceSize(null));
        // Bütün adlar liste satırında (kütüphane, önizleme, değiştirme).
        final all = uxContent.exerciseList.toList();
        await pumpUx(
          t,
          Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  for (final e in all) ExerciseTile(exercise: e, trailingText: '3 × 12 tekrar', trailing: const SizedBox(width: 48, height: 48)),
                ],
              ),
            ),
          ),
          size: size,
        );
        for (final e in all) {
          whole(t, e.name.of('tr'), 'satır ${e.id}');
        }
        for (final e in longest()) {
          await t.pumpWidget(const SizedBox());
          await pumpUx(t, ExerciseDetailScreen(exercise: e), size: size);
          whole(t, e.name.of('tr'), 'ayrıntı ${e.id}');
          await t.pumpWidget(const SizedBox());
          await pumpUx(
            t,
            SessionPlayerScreen(
              session: BuiltSession(
                title: const LText({'tr': 'Deneme', 'en': 'Trial'}),
                items: [BuiltItem(exercise: e, block: BlockKind.main, sets: 3, restSeconds: 40, dosage: e.dosage)],
              ),
            ),
            access: EvenlyAccess(premium: true),
            size: size,
          );
          whole(t, e.name.of('tr'), 'oynatıcı ${e.id}');
        }
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 2));
      });
    }
  }
}
