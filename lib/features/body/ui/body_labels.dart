import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../coach/application/coach_support.dart';
import '../domain/body_models.dart';
import '../domain/rep_style.dart';
import '../domain/session_builder.dart' show SessionLength;
import '../domain/session_options.dart';

/// Enum → çeviri anahtarı, ikon ve renk eşlemeleri. Metinler
/// `assets/translations/*.json` içindeki `ev.*` anahtarlarındadır.
extension GoalUi on Goal {
  String get label => 'ev.goal.$name'.tr();
  String get hint => 'ev.goalHint.$name'.tr();
  IconData get icon => switch (this) {
        Goal.loseWeight => Icons.local_fire_department_outlined,
        Goal.buildMuscle => Icons.fitness_center_rounded,
        Goal.posture => Icons.accessibility_new_rounded,
        Goal.flexibility => Icons.self_improvement_rounded,
        Goal.conditioning => Icons.favorite_border_rounded,
        Goal.balance => Icons.balance_rounded,
      };
}

extension CategoryUi on ExerciseCategory {
  String get label => 'ev.cat.$name'.tr();
  IconData get icon => switch (this) {
        ExerciseCategory.cardio => Icons.directions_run_rounded,
        ExerciseCategory.strength => Icons.fitness_center_rounded,
        ExerciseCategory.mobility => Icons.sync_alt_rounded,
        ExerciseCategory.flexibility => Icons.self_improvement_rounded,
        ExerciseCategory.balance => Icons.balance_rounded,
        ExerciseCategory.functional => Icons.chair_alt_outlined,
        ExerciseCategory.breathing => Icons.air_rounded,
      };
  Color get color => switch (this) {
        ExerciseCategory.cardio => const Color(0xFFE0A07A),
        ExerciseCategory.strength => EvenlyColors.move,
        ExerciseCategory.mobility => const Color(0xFF9FC7B8),
        ExerciseCategory.flexibility => const Color(0xFFC7B48F),
        ExerciseCategory.balance => const Color(0xFFB7C59A),
        ExerciseCategory.functional => const Color(0xFFA9B9C9),
        ExerciseCategory.breathing => EvenlyColors.breath,
      };
}

extension EquipmentUi on Equipment {
  String get label => 'ev.eq.$name'.tr();
  IconData get icon => switch (this) {
        Equipment.none => Icons.do_not_disturb_alt_rounded,
        Equipment.mat => Icons.crop_landscape_rounded,
        Equipment.chair => Icons.chair_alt_outlined,
        Equipment.wall => Icons.border_left_rounded,
        Equipment.dumbbell => Icons.fitness_center_rounded,
        Equipment.band => Icons.linear_scale_rounded,
        Equipment.barbell => Icons.horizontal_rule_rounded,
      };
}

extension PreferenceUi on MovementPreference {
  String get label => 'ev.pref.$name'.tr();
  String get hint => 'ev.prefHint.$name'.tr();
}

extension ExperienceUi on Experience {
  String get label => 'ev.exp.$name'.tr();
  String get hint => 'ev.expHint.$name'.tr();
}

extension PositionUi on Position {
  String get label => 'ev.pos.$name'.tr();
}

String levelLabel(int level) => 'ev.level.$level'.tr();

/// Çalışan kaslar, gündelik adlarıyla: "ön bacak, kalça".
String muscleLabels(Iterable<String> ids) => ids.map((m) => 'ev.muscle.$m'.tr()).toSet().join(', ');

String areaLabel(String area) {
  final key = 'ev.area.$area';
  final v = key.tr();
  return v == key ? area : v;
}

/// Kamera etiketi metni ve rengi (hareket detayındaki kamera kartı ve satır
/// ikonunun erişilebilirlik etiketi). Yalnız bu cihazda kamera koçu
/// açılabiliyorsa döner; desteklemeyen cihazda platform adı ("Android") ya da
/// "bu cihazda yok" gösterilmez (F6). Tek kaynak [coachSupportOf]; etiket
/// yalnız kameranın gerçekten ölçtüğü ana şeyi söyler (tekrar / tutuş / hareket süresi).
(String, Color)? coachTagOf(Exercise e) => switch (coachSupportOf(e)) {
      CoachSupport.none || CoachSupport.otherPlatform => null,
      CoachSupport.available => (
          switch (coachPrimaryMeasure(e)) {
            'hold' => 'ev.camera.tagHold'.tr(),
            'movement' => 'ev.camera.tagMovement'.tr(),
            _ => 'ev.camera.tagReps'.tr(),
          },
          EvenlyColors.coach
        ),
    };

/// Hareket satırındaki metinsiz kamera rozeti: yalnız kamera koçu bu cihazda
/// açılabiliyorsa küçük bir ikon; ekran okuyucu etiketi okur.
class CoachCameraBadge extends StatelessWidget {
  final Exercise exercise;
  const CoachCameraBadge({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    final tag = coachTagOf(exercise);
    if (tag == null) return const SizedBox.shrink();
    return Semantics(
      label: tag.$1,
      container: true,
      child: ExcludeSemantics(
        child: Container(
          key: const ValueKey('coach-camera-badge'),
          width: 22,
          height: 22,
          decoration: BoxDecoration(color: tag.$2.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(7)),
          child: Icon(Icons.videocam_outlined, size: 14, color: tag.$2),
        ),
      ),
    );
  }
}

/// Kart ve önizlemenin ortak sayım metni: "5 ana hareket · toplam 16 adım".
String sessionCountsLabel(SessionCounts c) {
  final main = c.mainMoves == 1 ? 'ev.count.main1'.tr() : 'ev.count.main'.tr(args: ['${c.mainMoves}']);
  if (!c.hasExtras) return main;
  return '$main · ${'ev.count.total'.tr(args: ['${c.totalItems}'])}';
}

/// "Kamera 3 hareketi izler" (tekil/çoğul ayrı).
String coachMovesLabel(int n) => n == 1 ? 'ev.player.coachMoves1'.tr() : 'ev.player.coachMoves'.tr(args: ['$n']);

/// Kameranın bu harekette ölçtükleri, okunur metin olarak.
List<String> coachMeasureLabels(Exercise e) => [
      for (final m in coachMeasuresOf(e))
        switch (m) {
          'reps' => 'ev.coach.measures.reps'.tr(),
          'range' => 'ev.coach.measures.range'.tr(),
          'hold' => 'ev.coach.measures.hold'.tr(),
          'movement' => 'ev.coach.measures.movement'.tr(),
          _ => 'ev.coach.measures.formBeta'.tr(),
        },
    ];

extension CameraUi on CameraStatus {
  String get label => 'ev.camera.$name'.tr();
  Color get color => switch (this) {
        CameraStatus.validated => EvenlyColors.move,
        CameraStatus.beta => EvenlyColors.coach,
        CameraStatus.inDevelopment => EvenlyColors.textFaint,
        CameraStatus.none => EvenlyColors.textFaint,
      };
}

/// "12 tekrar", "40 sn", "her taraf 8 tekrar" gibi doz metni.
String dosageLabel(Dosage d) {
  final unit = d.type == DosageType.time
      ? 'ev.unit.sec'
      : switch (d.style) {
          RepStyle.normal => 'ev.unit.reps',
          RepStyle.slow => 'ev.unit.slowReps',
          RepStyle.pause => 'ev.unit.pauseReps',
        };
  final base = unit == 'ev.unit.reps' ? countText(unit, d.amount) : unit.tr(args: ['${d.amount}']);
  return d.perSide ? 'ev.unit.perSide'.tr(args: [base]) : base;
}

/// "3 saniyede in, altta 1 saniye bekle"; normal biçimde null.
String? styleCue(Exercise e, RepStyle style) {
  final keys = styleCueKeys(e, style);
  return keys.isEmpty ? null : keys.map((k) => k.tr()).join(', ');
}

String minutesLabel(int m) => 'ev.unit.min'.tr(args: ['$m']);

/// Geçen gerçek süre: "45 sn", "1 dk 30 sn", "2 dk". Bir dakikaya yuvarlamaz
/// (UX V2 · D5); 0 ve altı "0 sn".
String elapsedLabel(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final m = s ~/ 60, r = s % 60;
  if (m == 0) return 'ev.unit.sec'.tr(args: ['$r']);
  if (r == 0) return minutesLabel(m);
  return '${minutesLabel(m)} ${'ev.unit.sec'.tr(args: ['$r'])}';
}


/// Ana antrenman kartında küçük "AI Koç destekli" etiketi. Kaynak: gerçek
/// kamera uygunluğu ([coachMovesIn] → [coachSupportOf]); bu cihazda kamera
/// koçu açılabilen hareket yoksa hiçbir şey çizilmez.
class CoachAvailableTag extends StatelessWidget {
  final Iterable<Exercise> exercises;
  const CoachAvailableTag({super.key, required this.exercises});

  @override
  Widget build(BuildContext context) {
    if (coachMovesIn(exercises) == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: EvenlyColors.coach.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: EvenlyColors.coach.withValues(alpha: 0.4)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.center_focus_strong_rounded, size: 14, color: EvenlyColors.coach),
            const SizedBox(width: 6),
            Flexible(child: Text('ev.today.coachTag'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.coach))),
          ]),
        ),
      ),
    );
  }
}

/// Süre seçeneğinin adı. Aynı seansı veren seçenekler birleştiyse "Standart ·
/// Uzun" yazılmaz: standart içeren grup ve tek seçenek "Önerilen" adını alır.
String lengthChoiceLabel(LengthChoice c, {bool single = false}) {
  if (single || (c.lengths.length > 1 && c.lengths.contains(SessionLength.standard))) return 'ev.length.recommended'.tr();
  return 'ev.length.${c.rep.name}'.tr();
}
