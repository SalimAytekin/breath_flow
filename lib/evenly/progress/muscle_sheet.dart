import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/count_text.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/domain/body_models.dart';
import '../../features/body/domain/journey_v2/volume.dart' show setShare;
import '../../features/body/ui/body_common.dart' show ExerciseTile;
import '../glass/evenly_glass.dart';
import '../widgets/ev_sheet.dart';
import 'anatomy_map.dart';

/// Kas gruplarının anatomik adları (her dilde aynı).
const muscleLatin = {
  'chest': ['Pectoralis major'],
  'back': ['Latissimus dorsi', 'Trapezius', 'Rhomboideus', 'Deltoideus posterior'],
  'shoulders': ['Deltoideus anterior', 'Deltoideus medius'],
  'biceps': ['Biceps brachii', 'Brachialis'],
  'triceps': ['Triceps brachii'],
  'quads': ['Rectus femoris', 'Vastus lateralis', 'Vastus medialis'],
  'hamstrings': ['Biceps femoris', 'Semitendinosus', 'Semimembranosus'],
  'glutes': ['Gluteus maximus', 'Gluteus medius'],
  'calves': ['Gastrocnemius', 'Soleus'],
  'core': ['Rectus abdominis', 'Obliquus externus', 'Erector spinae'],
};

/// Kasa dokununca: bedendeki yeri, anatomik adı, ne işe yaradığı ve onu
/// çalıştıran hareketler. [sets]: haftalık set (biliniyorsa).
Future<void> showMuscleSheet(BuildContext context, String group, {double? sets}) {
  final (front, back) = AnatomyMap.sidesOf(group);
  final gear = context.read<BodyProfile>().equipment;
  // Kası gerçekten çalıştıranlar: esneme ve mobilite burada sayılmaz.
  final all = context.read<BodyContent>().exerciseList.where((e) => setShare(e)[group] == 1).toList();
  bool can(Exercise e) => e.equipment.every((q) => q == Equipment.none || q == Equipment.wall || gear.contains(q));
  // Elindeki ekipmanla yapabildikleri önce, kolaydan zora.
  all.sort((a, b) => can(a) != can(b) ? (can(a) ? -1 : 1) : a.level.compareTo(b.level));
  return showEvSheet<void>(
    context,
    title: 'ev.progress.muscle.$group'.tr(),
    subtitle: muscleLatin[group]!.join(' · '),
    builder:
        (_) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnatomyMap(glow: AnatomyMap.ofGroup(group), front: front, back: back, height: 320),
              const SizedBox(height: 18),
              Text('ev.muscleInfo.$group'.tr(), style: GlassType.body),
              if (sets != null && sets.round() > 0) ...[
                const SizedBox(height: 10),
                Text(countText('ev.muscleInfo.sets', sets.round()), style: GlassType.strong(16).copyWith(color: GlassColors.mintText)),
              ],
              if (all.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text('ev.muscleInfo.moves'.tr(), style: GlassType.section),
                const SizedBox(height: 4),
                for (final e in all.take(4)) ExerciseTile(exercise: e),
              ],
            ],
          ),
        ),
  );
}
