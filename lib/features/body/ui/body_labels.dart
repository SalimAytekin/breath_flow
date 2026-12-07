import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../domain/body_models.dart';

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

String areaLabel(String area) {
  final key = 'ev.area.$area';
  final v = key.tr();
  return v == key ? area : v;
}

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
  final base = d.type == DosageType.reps ? 'ev.unit.reps'.tr(args: ['${d.amount}']) : 'ev.unit.sec'.tr(args: ['${d.amount}']);
  return d.perSide ? 'ev.unit.perSide'.tr(args: [base]) : base;
}

String minutesLabel(int m) => 'ev.unit.min'.tr(args: ['$m']);
