import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';

void openSafety(BuildContext context) => Navigator.of(context).push(EvPageRoute(builder: (_) => const SafetyScreen()));

/// Güvenli kullanım: uyarıların tam listesi. Profilden ve seans önizlemesinden açılır.
class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EvPage(
      title: 'ev.profile.safety'.tr(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          Text('ev.safety.intro'.tr(), style: GlassType.body.copyWith(fontSize: 16)),
          const SizedBox(height: 18),
          for (final k in ['s1', 's2', 's3', 's4', 's5'])
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.check_circle_outline_rounded, size: 22, color: GlassColors.amber),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text('ev.safety.$k'.tr(), style: GlassType.body.copyWith(fontSize: 16, color: EvenlyColors.text))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Kısa uyarı ve tam listeye bağlantı (seans önizlemesi).
class SafetyLine extends StatelessWidget {
  const SafetyLine({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => openSafety(context),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Text.rich(
              TextSpan(
                text: '${'ev.ex.safety'.tr()} ',
                children: [TextSpan(text: 'ev.ex.safetyMore'.tr(), style: const TextStyle(decoration: TextDecoration.underline))],
              ),
              style: GlassType.soft,
            ),
          ),
        ),
      ),
    );
  }
}
