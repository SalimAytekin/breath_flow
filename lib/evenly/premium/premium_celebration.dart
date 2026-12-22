import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../glass/evenly_glass.dart';
import '../widgets/ev_celebration.dart';
import '../widgets/ev_sheet.dart';
import '../widgets/evenly_widgets.dart';

/// Satın alma onaylanınca bir kez açılan teşekkür penceresi: nelerin açıldığı.
/// Dışarı dokununca kapanmaz (kullanıcı görmeden kaybolmasın).
Future<void> showPremiumCelebration(BuildContext context) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0xCC060A08),
  builder:
      (c) => EvDialog(
        title: 'ev.pay.celebrateTitle'.tr(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ev.pay.celebrateBody'.tr(), style: GlassType.body),
            const SizedBox(height: 16),
            const Center(child: EvCelebration(size: 120, child: Icon(Icons.workspace_premium_rounded, color: GlassColors.amber, size: 64))),
            const SizedBox(height: 12),
            for (final k in const ['p1', 'p2', 'p3', 'p4', 'p5'])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.check_rounded, color: GlassColors.amber, size: 20)),
                    const SizedBox(width: 12),
                    Expanded(child: Text('ev.pay.$k'.tr(), style: GlassType.strong(15))),
                  ],
                ),
              ),
          ],
        ),
        actions: [EvButton('ev.pay.celebrateGo'.tr(), kind: EvButtonKind.breath, onPressed: () => Navigator.pop(c))],
      ),
);
