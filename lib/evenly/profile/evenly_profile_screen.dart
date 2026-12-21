import '../../features/coach/application/coach_dev.dart';
import '../../features/coach/ui/coach_dev_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../constants/app_strings.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/ui/body_labels.dart';
import '../../features/body/ui/body_tab.dart' show openBodyOnboarding;
import '../../features/body/ui/coach_message_widgets.dart' show JourneyReminderTile;
import '../../features/body/ui/journey_widgets.dart' show weekdayShort;
import '../../providers/auth_provider.dart';
import '../../providers/premium_provider.dart';
import '../../widgets/legal_dialogs.dart';
import '../mind/mind_favorites.dart';
import '../premium/evenly_paywall.dart';
import '../settings/coach_voice_screen.dart';
import '../theme/evenly_theme.dart';
import '../widgets/ev_coach.dart';
import '../widgets/evenly_widgets.dart';
import 'package:breathe_flow/utils/locale_case.dart';

/// Evenly profil ekranı: hesap, plan, hatırlatma, tercihler, destek ve
/// hesap işlemleri. Eski ProfileScreen'in yerini alır; servisler aynı.
class EvenlyProfileScreen extends StatelessWidget {
  const EvenlyProfileScreen({super.key});

  static const contactEmail = 'dxdiag.app@gmail.com';

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<PremiumProvider>().isPremiumUser;
    final profile = context.watch<BodyProfile>();
    return EvPage(
      title: 'ev.profile.title'.tr(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 40),
        children: [
          _AccountHeader(premium: premium),
          if (!premium) ...[const SizedBox(height: 12), const _PremiumCard()],
          _Section('ev.profile.plan'.tr()),
          _PlanCard(profile: profile),
          const SizedBox(height: 10),
          const JourneyReminderTile(),
          const SizedBox(height: 10),
          EvCard(
            padding: const EdgeInsets.fromLTRB(16, 6, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('ev.progress.weightBackup'.tr(), style: EvenlyText.bodyStrong)),
                    Switch(value: profile.metricsConsent, activeColor: EvenlyColors.move, onChanged: profile.setMetricsConsent),
                  ],
                ),
                Text((profile.metricsConsent ? 'ev.progress.weightBackupOn' : 'ev.progress.weightPrivate').tr(), style: EvenlyText.small),
              ],
            ),
          ),
          _Section('ev.profile.prefs'.tr()),
          _Group(children: [
            _Row(
              icon: Icons.favorite_border_rounded,
              title: 'ev.fav.title'.tr(),
              onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const MindFavoritesScreen())),
            ),
            _Row(icon: Icons.translate_rounded, title: 'ev.profile.language'.tr(), value: AppStrings.languageNativeName, onTap: () => _language(context)),
            _Row(
              icon: Icons.record_voice_over_outlined,
              title: 'ev.voice.setting'.tr(),
              onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const CoachVoiceScreen())),
            ),
            ListenableBuilder(
              listenable: CoachDevSettings.instance..load(),
              builder: (context, _) => CoachDevSettings.instance.enabled
                  ? _Row(
                      icon: Icons.bug_report_outlined,
                      title: 'Kamera koçu · geliştirici',
                      onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const CoachDevScreen())),
                    )
                  : const SizedBox.shrink(),
            ),
          ]),
          _Section('ev.profile.support'.tr()),
          _Group(children: [
            _Row(icon: Icons.health_and_safety_outlined, title: 'ev.profile.safety'.tr(), onTap: () => _safety(context)),
            _Row(icon: Icons.mail_outline_rounded, title: 'ev.profile.contact'.tr(), onTap: () => _contact(context)),
            _Row(icon: Icons.shield_outlined, title: 'ev.profile.privacy'.tr(), onTap: () => showPrivacyPolicyDialog(context)),
            _Row(icon: Icons.description_outlined, title: 'ev.profile.terms'.tr(), onTap: () => showTermsOfUseDialog(context)),
            _Row(icon: Icons.info_outline_rounded, title: 'ev.profile.about'.tr(), value: AppStrings.version, onTap: () => _about(context)),
          ]),
          _Section('ev.profile.account'.tr()),
          _Group(children: [
            _Row(icon: Icons.restore_rounded, title: 'ev.pay.restore'.tr(), onTap: () => _restore(context)),
            _Row(icon: Icons.logout_rounded, title: 'ev.profile.logout'.tr(), onTap: () => _logout(context)),
            _Row(icon: Icons.delete_outline_rounded, title: 'ev.profile.delete'.tr(), danger: true, onTap: () => _delete(context)),
          ]),
        ],
      ),
    );
  }

  // ── eylemler ──

  static Future<void> _language(BuildContext context) async {
    const langs = [
      (Locale('tr', 'TR'), 'Türkçe'),
      (Locale('en', 'US'), 'English'),
      (Locale('es', 'ES'), 'Español'),
      (Locale('de', 'DE'), 'Deutsch'),
    ];
    final current = context.locale;
    final picked = await showModalBottomSheet<Locale>(
      context: context,
      backgroundColor: EvenlyColors.surfaceHigh,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (l, name) in langs)
              ListTile(
                title: Text(name, style: EvenlyText.bodyStrong),
                trailing: l.languageCode == current.languageCode ? const Icon(Icons.check_rounded, color: EvenlyColors.move) : null,
                onTap: () => Navigator.pop(c, l),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null && context.mounted) await context.setLocale(picked);
  }

  static void _safety(BuildContext context) {
    Navigator.of(context).push(EvPageRoute(
      builder: (_) => EvPage(
        title: 'ev.profile.safety'.tr(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
          children: [
            Text('ev.safety.intro'.tr(), style: EvenlyText.body),
            const SizedBox(height: 18),
            for (final k in ['s1', 's2', 's3', 's4', 's5'])
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.check_circle_outline_rounded, size: 20, color: EvenlyColors.move)),
                    const SizedBox(width: 10),
                    Expanded(child: Text('ev.safety.$k'.tr(), style: EvenlyText.body.copyWith(color: EvenlyColors.text))),
                  ],
                ),
              ),
          ],
        ),
      ),
    ));
  }

  static void _contact(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: EvenlyColors.surfaceHigh,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ev.profile.contact'.tr(), style: EvenlyText.subheading),
              const SizedBox(height: 8),
              Text('ev.profile.contactBody'.tr(), style: EvenlyText.body),
              const SizedBox(height: 14),
              EvCard(
                padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                child: Row(
                  children: [
                    const Icon(Icons.mail_outline_rounded, color: EvenlyColors.move, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(child: SelectableText(contactEmail)),
                    IconButton(
                      tooltip: 'ev.profile.copy'.tr(),
                      icon: const Icon(Icons.copy_rounded, size: 20),
                      onPressed: () {
                        Clipboard.setData(const ClipboardData(text: contactEmail));
                        Navigator.pop(c);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ev.profile.copied'.tr())));
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _about(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: EvenlyColors.surfaceHigh,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/evenly/brand/mark.png', width: 56, height: 56, excludeFromSemantics: true),
              const SizedBox(height: 10),
              Text('Evenly', style: EvenlyText.title),
              // Geliştirici araçları: sürüme 7 kez dokunuş (kamera koçu testleri).
              // Mağaza derlemesinde dokunma kilidi yok (geliştirici araçları derlemede yok).
              CoachDevSettings.buildAllowed
                  ? _DevUnlockTap(child: Text(AppStrings.version, style: EvenlyText.small))
                  : Text(AppStrings.version, style: EvenlyText.small),
              const SizedBox(height: 12),
              Text('ev.profile.aboutBody'.tr(), style: EvenlyText.body, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> _restore(BuildContext context) async {
    final premium = context.read<PremiumProvider>();
    final m = ScaffoldMessenger.of(context);
    m.showSnackBar(SnackBar(content: Text('ev.pay.restoring'.tr())));
    await premium.restorePurchases();
    m.showSnackBar(SnackBar(content: Text((premium.isPremiumUser ? 'ev.pay.restored' : 'ev.pay.noSub').tr())));
  }

  static Future<void> _logout(BuildContext context) async {
    final ok = await _confirm(context, title: 'ev.profile.logoutTitle'.tr(), body: 'ev.profile.logoutBody'.tr(), action: 'ev.profile.logout'.tr());
    if (ok != true || !context.mounted) return;
    final auth = context.read<AuthProvider>();
    Navigator.of(context).popUntil((r) => r.isFirst);
    await auth.signOut();
  }

  static Future<void> _delete(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final google = auth.isGoogleOnly;
    final password = TextEditingController();
    String? error;
    bool busy = false;
    final done = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          backgroundColor: EvenlyColors.surfaceHigh,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EvenlySpace.radiusCard)),
          title: Text('ev.profile.deleteTitle'.tr(), style: EvenlyText.subheading),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ev.profile.deleteBody'.tr(), style: EvenlyText.body),
              const SizedBox(height: 12),
              Text((google ? 'ev.profile.deleteGoogle' : 'ev.profile.deletePassword').tr(), style: EvenlyText.small),
              if (!google) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: password,
                  obscureText: true,
                  enabled: !busy,
                  style: EvenlyText.body.copyWith(color: EvenlyColors.text),
                  decoration: InputDecoration(hintText: 'ev.profile.password'.tr(), errorText: error),
                ),
              ] else if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!, style: EvenlyText.small.copyWith(color: EvenlyColors.danger)),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: busy ? null : () => Navigator.pop(c, false), child: Text('ev.common.cancel'.tr())),
            TextButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (!google && password.text.isEmpty) return;
                      set(() {
                        busy = true;
                        error = null;
                      });
                      final ok = google ? await auth.deleteAccountWithGoogle() : await auth.deleteAccount(password.text);
                      if (!c.mounted) return;
                      if (ok) {
                        Navigator.pop(c, true);
                      } else {
                        set(() {
                          busy = false;
                          error = auth.errorMessage;
                        });
                      }
                    },
              child: busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text('ev.profile.deleteConfirm'.tr(), style: const TextStyle(color: EvenlyColors.danger, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
    password.dispose();
    if (done == true && context.mounted) {
      final m = ScaffoldMessenger.of(context);
      Navigator.of(context).popUntil((r) => r.isFirst);
      m.showSnackBar(SnackBar(content: Text('ev.profile.deleted'.tr())));
    }
  }

  static Future<bool?> _confirm(BuildContext context, {required String title, required String body, required String action}) =>
      showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: EvenlyColors.surfaceHigh,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EvenlySpace.radiusCard)),
          title: Text(title, style: EvenlyText.subheading),
          content: Text(body, style: EvenlyText.body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text('ev.common.cancel'.tr())),
            TextButton(onPressed: () => Navigator.pop(c, true), child: Text(action, style: const TextStyle(color: EvenlyColors.danger))),
          ],
        ),
      );
}

// ── parçalar ──

class _AccountHeader extends StatelessWidget {
  final bool premium;
  const _AccountHeader({required this.premium});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!.trim()
        : (user?.email?.split('@').first ?? 'ev.profile.guest'.tr());
    final photo = user?.photoURL;
    final initial = name.isEmpty ? 'E' : name.characters.first.upperIn(context);
    final fallback = Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: EvenlyColors.surfaceMove,
        border: Border.all(color: EvenlyColors.move.withValues(alpha: 0.6), width: 2),
      ),
      child: Text(initial, style: EvenlyText.title.copyWith(color: EvenlyColors.move)),
    );
    return EvCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (photo != null && photo.isNotEmpty)
            ClipOval(
              child: Image.network(photo, width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback),
            )
          else
            fallback,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: EvenlyText.subheading, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (user?.email != null) Text(user!.email!, style: EvenlyText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                EvTag(
                  premium ? 'ev.profile.premium'.tr() : 'ev.profile.free'.tr(),
                  color: premium ? EvenlyColors.breath : EvenlyColors.textBody,
                  icon: premium ? Icons.workspace_premium_rounded : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumCard extends StatelessWidget {
  const _PremiumCard();

  @override
  Widget build(BuildContext context) {
    return EvCard(
      onTap: () => EvenlyPaywall.open(context, source: 'profile'),
      color: EvenlyColors.surfaceBreath,
      borderColor: EvenlyColors.breath.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: EvenlyColors.breath.withValues(alpha: 0.18), shape: BoxShape.circle),
            child: const Icon(Icons.workspace_premium_rounded, color: EvenlyColors.breath),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.pay.title'.tr(), style: EvenlyText.bodyStrong),
                Text('ev.profile.premiumSub'.tr(), style: EvenlyText.small),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_rounded, color: EvenlyColors.breath),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final BodyProfile profile;
  const _PlanCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    if (!profile.onboardingDone) {
      return EvCard(
        onTap: () => openBodyOnboarding(context),
        child: Row(
          children: [
            Expanded(child: Text('ev.onb.meetTitle'.tr(), style: EvenlyText.bodyStrong)),
            const Icon(Icons.arrow_forward_rounded, color: EvenlyColors.move),
          ],
        ),
      );
    }
    final days = profile.weekdays.map((d) => weekdayShort(context, d)).join(', ');
    return EvCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EvCoachAvatar(
                size: 40,
                fallback: Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: EvenlyColors.surfaceMove, shape: BoxShape.circle),
                  child: Image.asset('assets/evenly/brand/mark.png', excludeFromSemantics: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.goals.map((g) => g.label).join(' + '), style: EvenlyText.bodyStrong),
                    const SizedBox(height: 2),
                    Text('${'ev.onb.previewDays'.tr(args: ['${profile.weekdays.length}'])} · ${minutesLabel(profile.minutes)}', style: EvenlyText.small),
                    Text(days, style: EvenlyText.small),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          EvButton('ev.profile.editPlan'.tr(), kind: EvButtonKind.secondary, icon: Icons.tune_rounded, onPressed: () => openBodyOnboarding(context)),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
        child: Text(title.upperIn(context), style: EvenlyText.overline.copyWith(color: EvenlyColors.textMuted)),
      );
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});

  @override
  Widget build(BuildContext context) => EvCard(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const Divider(height: 1, indent: 52, color: EvenlyColors.lineSoft),
              children[i],
            ],
          ],
        ),
      );
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? value;
  final bool danger;
  final VoidCallback onTap;
  const _Row({required this.icon, required this.title, this.value, this.danger = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = danger ? EvenlyColors.danger : EvenlyColors.text;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: danger ? EvenlyColors.danger : EvenlyColors.textMuted),
            const SizedBox(width: 14),
            Expanded(child: Text(title, style: EvenlyText.body.copyWith(color: color, fontWeight: FontWeight.w600))),
            if (value != null) ...[
              Flexible(child: Text(value!, style: EvenlyText.small, maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 4),
            ],
            if (!danger) const Icon(Icons.chevron_right_rounded, color: EvenlyColors.textFaint),
          ],
        ),
      ),
    );
  }
}

class _DevUnlockTap extends StatefulWidget {
  final Widget child;
  const _DevUnlockTap({required this.child});
  @override
  State<_DevUnlockTap> createState() => _DevUnlockTapState();
}

class _DevUnlockTapState extends State<_DevUnlockTap> {
  int _taps = 0;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          if (++_taps < 7) return;
          _taps = 0;
          final dev = CoachDevSettings.instance;
          await dev.load();
          await dev.update(unlocked: !dev.unlocked);
          if (!context.mounted) return;
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(dev.unlocked ? 'Geliştirici araçları açıldı' : 'Geliştirici araçları kapatıldı')));
        },
        child: Padding(padding: const EdgeInsets.all(6), child: widget.child),
      );
}
