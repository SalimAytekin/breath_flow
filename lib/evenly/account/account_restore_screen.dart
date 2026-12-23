import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../assets/evenly_assets.dart';
import '../glass/evenly_glass.dart';
import '../sync/account_sync.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';

/// Girişten hemen sonra: hesaptaki plan gelirken bekleme, misafir kaydının
/// kime ait olduğu sorusu ya da bağlantı hatası (bkz. [AccountPhase]).
class AccountRestoreScreen extends StatelessWidget {
  final AccountSync account;
  final VoidCallback onSignOut;
  const AccountRestoreScreen({super.key, required this.account, required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    final phase = account.phase;
    final (title, body) = switch (phase) {
      AccountPhase.askGuest => ('ev.restore.askTitle', 'ev.restore.askBody'),
      AccountPhase.askHealth => ('ev.restore.healthTitle', 'ev.restore.healthBody'),
      AccountPhase.failed => ('ev.restore.failTitle', 'ev.restore.failBody'),
      _ => ('ev.restore.title', 'ev.restore.body'),
    };
    return EvPage(
      title: '',
      showBack: false,
      behindBar: true,
      bottom: switch (phase) {
        AccountPhase.askGuest => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EvButton('ev.restore.keep'.tr(), onPressed: () => account.answerGuest(keep: true)),
            const SizedBox(height: 8),
            EvButton('ev.restore.drop'.tr(), kind: EvButtonKind.secondary, onPressed: () => account.answerGuest(keep: false)),
            const SizedBox(height: 4),
            EvTextButton('ev.restore.signOut'.tr(), onPressed: onSignOut),
          ],
        ),
        AccountPhase.askHealth => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EvButton('ev.restore.healthKeep'.tr(), onPressed: () => account.answerHealth(keep: true)),
            const SizedBox(height: 8),
            EvButton('ev.restore.healthDrop'.tr(), kind: EvButtonKind.secondary, onPressed: () => account.answerHealth(keep: false)),
            const SizedBox(height: 4),
            EvTextButton('ev.restore.signOut'.tr(), onPressed: onSignOut),
          ],
        ),
        AccountPhase.failed => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EvButton('ev.restore.retry'.tr(), onPressed: account.retry),
            const SizedBox(height: 4),
            EvTextButton('ev.restore.signOut'.tr(), onPressed: onSignOut),
          ],
        ),
        _ => null,
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          EvSceneHeader(
            EvenlyAssets.onboardingHero.path,
            height: EvSceneHeader.fit(context, share: 0.5, max: 460),
            textFrom: 0.72,
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title.tr(), style: GlassType.hero),
                  const SizedBox(height: 10),
                  Text(body.tr(), style: GlassType.body.copyWith(fontSize: 16)),
                  if (phase == AccountPhase.restoring || phase == AccountPhase.idle) ...[
                    const SizedBox(height: 26),
                    const SizedBox.square(dimension: 26, child: CircularProgressIndicator(strokeWidth: 2.6, color: GlassColors.mint)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: EvenlySpace.page),
        ],
      ),
    );
  }
}
