import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../access/evenly_access.dart';
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import 'evenly_paywall.dart';

/// Sekmelerin sağ üstündeki Premium düğmesi. Yalnız premium olmayana görünür;
/// premium ekranını "topbar" kaynağıyla açar.
class EvPremiumButton extends StatelessWidget {
  /// Koyu cam üstünde amber (Bugün). Diğer sekmeler cam sisteme geçince tek hâl kalır.
  final bool glass;
  const EvPremiumButton({super.key, this.glass = false});

  @override
  Widget build(BuildContext context) {
    bool premium;
    try {
      premium = context.watch<EvenlyAccess>().isPremium;
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }
    if (premium) return const SizedBox.shrink();
    if (glass) {
      return Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Semantics(
          button: true,
          label: 'ev.pay.topButton'.tr(),
          excludeSemantics: true,
          onTap: () => EvenlyPaywall.open(context, source: 'topbar'),
          child: GlassPanel(
            tone: GlassTone.dark,
            radius: GlassSpace.touch / 2,
            shadow: false,
            padding: const EdgeInsets.fromLTRB(12, 0, 15, 0),
            onTap: () => EvenlyPaywall.open(context, source: 'topbar'),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: GlassSpace.touch),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.workspace_premium_rounded, size: 19, color: GlassColors.amber),
                const SizedBox(width: 6),
                Text('ev.pay.topButton'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.amber)),
              ]),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Semantics(
        button: true,
        label: 'ev.pay.topButton'.tr(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => EvenlyPaywall.open(context, source: 'topbar'),
            borderRadius: BorderRadius.circular(22),
            child: Ink(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(colors: [EvenlyColors.breathSoft, EvenlyColors.breath]),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.workspace_premium_rounded, size: 18, color: EvenlyColors.background),
                const SizedBox(width: 6),
                Text(
                  'ev.pay.topButton'.tr(),
                  style: EvenlyText.bodyStrong.copyWith(color: EvenlyColors.background, fontSize: 14),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
