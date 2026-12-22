import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import 'session_pause.dart' show SafetyColors;

/// Güvenlik nedeniyle durdurulan seansın sonucu.
///
/// Önce uyarı, sonra seansın adı ve süresi. Koç görseli, kutlama, rozet, kalori, kilo
/// ve "Nasıl geçti?" burada yoktur; uyarı cam değil, opak zemindedir.
class SafetyStopView extends StatelessWidget {
  final String session;
  final String facts;

  /// Yalnız geçmişe hiçbir şey yazılmadığında.
  final String? note;
  final VoidCallback onDone;
  const SafetyStopView({super.key, required this.session, required this.facts, this.note, required this.onDone});

  @override
  Widget build(BuildContext context) => Theme(
    data: EvenlyTheme.dark,
    child: Scaffold(
      backgroundColor: SafetyColors.sheet,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(GlassSpace.page, 16, GlassSpace.page, 24),
                children: [
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: SafetyColors.surface,
                        borderRadius: BorderRadius.circular(GlassSpace.radiusCard),
                        border: Border.all(color: SafetyColors.edge),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.health_and_safety_outlined, size: 30, color: SafetyColors.accent),
                                const SizedBox(width: 12),
                                Expanded(child: Text('ev.summary.safetyTitle'.tr(), style: EvenlyText.title.copyWith(fontSize: 22))),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text('ev.pain.safetyMessage'.tr(), style: GlassType.strong(17).copyWith(height: 1.4)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(session, style: GlassType.strong(16)),
                        const SizedBox(height: 2),
                        Text(facts, style: EvenlyText.body),
                        if (note != null) ...[const SizedBox(height: 12), Text(note!, style: EvenlyText.body)],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(GlassSpace.page, 8, GlassSpace.page, 16),
              child: Semantics(
                button: true,
                child: Material(
                  color: const Color(0xFF26302B),
                  shape: const StadiumBorder(side: BorderSide(color: Color(0xFF55625B))),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onDone,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: EvenlySpace.buttonHeight),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: Center(
                          heightFactor: 1,
                          child: Text(
                            'ev.summary.done'.tr(),
                            style: EvenlyText.button.copyWith(color: EvenlyColors.text),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
