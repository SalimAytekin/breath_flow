import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../access/evenly_access.dart';
import '../theme/evenly_theme.dart';
import 'evenly_paywall.dart';

/// Sekmelerin sağ üstündeki Premium düğmesi. Yalnız premium olmayana görünür;
/// premium ekranını "topbar" kaynağıyla açar.
class EvPremiumButton extends StatelessWidget {
  const EvPremiumButton({super.key});

  @override
  Widget build(BuildContext context) {
    bool premium;
    try {
      premium = context.watch<EvenlyAccess>().isPremium;
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }
    if (premium) return const SizedBox.shrink();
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
                boxShadow: [BoxShadow(color: EvenlyColors.breath.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 3))],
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
