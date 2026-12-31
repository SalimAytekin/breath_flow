import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../features/body/domain/body_regions.dart';
import '../../features/body/domain/journey_v2/volume.dart' show volumeGroups;
import '../glass/evenly_glass.dart';
import 'anatomy_map.dart';
import 'muscle_sheet.dart';

/// Dönen vücudun gösterilmediği yerde kasların haftası: çizim beden (çok çalışan daha parlak)
/// ve satır satır. Bedende dokunulan kas anlatılır; satırın ne açacağı [onRow]'dadır.
class MuscleOverview extends StatelessWidget {
  final Map<String, double> sets;

  /// Gösterilecek satırlar; null ise bütün kaslar.
  final List<String>? groups;

  /// Verilmezse satır da kası anlatır.
  final ValueChanged<BodyRegion>? onRow;

  /// Sayılar örnek: açılan pencerede kişinin haftası gibi yazılmaz.
  final bool example;
  final double height;
  const MuscleOverview({super.key, required this.sets, this.groups, this.onRow, this.example = false, this.height = 320});

  @override
  Widget build(BuildContext context) {
    void open(String g) => showMuscleSheet(context, g, sets: example ? null : sets[g]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnatomyMap(height: height, glow: AnatomyMap.ofSets(sets), onGroup: open),
        const SizedBox(height: 14),
        MuscleGrid(sets: sets, groups: groups, onTap: onRow ?? (r) => open(r.group)),
      ],
    );
  }
}

/// Kas gruplarının haftalık seti; çubuk, en çok çalışan kasa göredir. Hedef çizgisi
/// bilerek yok: kısa seansla çalışan kişiyi, planına uyduğu halde geride gösterir.
class MuscleGrid extends StatelessWidget {
  final Map<String, double> sets;

  /// Gösterilecek kaslar; null ise hepsi.
  final List<String>? groups;
  /// Verilirse kasa dokunmak bölgesini açar.
  final ValueChanged<BodyRegion>? onTap;
  const MuscleGrid({super.key, required this.sets, this.groups, this.onTap});

  Widget _tappable(String group, Widget child) {
    if (onTap == null) return MergeSemantics(child: child);
    final region = BodyRegion.values.firstWhere((r) => r.group == group);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GlassTouch(
          onTap: () => onTap!(region),
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 48), child: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: child)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final most = sets.values.fold<double>(1, math.max);
    return LayoutBuilder(
      builder: (context, c) {
        final cols = glassRoomy(context, c.maxWidth, 290) ? 2 : 1;
        final w = (c.maxWidth - 26 * (cols - 1)) / cols;
        return Wrap(
          spacing: 26,
          runSpacing: onTap == null ? 16 : 2,
          children: [
            for (final g in groups ?? volumeGroups)
              SizedBox(
                width: w,
                child: _tappable(
                  g,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text('ev.progress.muscle.$g'.tr(), style: GlassType.strong(14))),
                          Text('${(sets[g] ?? 0).round()}', style: (sets[g] ?? 0).round() == 0 ? GlassType.soft : GlassType.strong(16)),
                          if (onTap != null) const Icon(Icons.chevron_right_rounded, size: 20, color: GlassColors.textSoft),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SizedBox(height: 8, child: CustomPaint(painter: _MusclePainter((sets[g] ?? 0) / most))),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MusclePainter extends CustomPainter {
  final double v;
  const _MusclePainter(this.v);

  @override
  void paint(Canvas canvas, Size size) {
    RRect bar(double r) => RRect.fromRectAndRadius(Rect.fromLTRB(0, 0, r, size.height), Radius.circular(size.height / 2));
    canvas.drawRRect(bar(size.width), Paint()..color = const Color(0x1FEDF7F0));
    final w = size.width * v.clamp(0.0, 1.0);
    if (w < 1) return;
    canvas.drawRRect(
      bar(math.max(w, size.height)),
      Paint()..shader = const LinearGradient(colors: [Color(0xFF4F8468), GlassColors.mint]).createShader(Rect.fromLTWH(0, 0, size.width, 1)),
    );
  }

  @override
  bool shouldRepaint(_MusclePainter old) => old.v != v;
}
