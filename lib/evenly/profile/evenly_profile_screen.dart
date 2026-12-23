import '../../features/coach/application/coach_dev.dart';
import '../../features/coach/ui/coach_dev_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:breathe_flow/constants/store_text.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../constants/app_strings.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/ui/body_labels.dart';
import '../../features/body/ui/body_info_screen.dart';
import '../../features/body/ui/body_tab.dart' show openBodyOnboarding;
import '../../features/body/ui/coach_message_widgets.dart' show JourneyReminderTile;
import '../../features/body/ui/journey_widgets.dart' show weekdayShort;
import '../../providers/auth_provider.dart';
import '../../providers/premium_provider.dart';
import '../../widgets/legal_dialogs.dart';
import '../account/account_gate_screen.dart';
import '../account/guest_mode.dart';
import '../mind/mind_favorites.dart';
import '../premium/evenly_paywall.dart';
import '../settings/coach_voice_screen.dart';
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/ev_sheet.dart';
import '../widgets/evenly_widgets.dart';
import 'package:breathe_flow/utils/locale_case.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Evenly profil ekranı: hesap, plan, hatırlatma, tercihler, destek ve
/// hesap işlemleri. Eski ProfileScreen'in yerini alır; servisler aynı.
class EvenlyProfileScreen extends StatelessWidget {
  const EvenlyProfileScreen({super.key});

  static const contactEmail = 'dxdiag.app@gmail.com';

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<PremiumProvider>().isPremiumUser;
    final profile = context.watch<BodyProfile>();
    final guest = !context.watch<AuthProvider>().isSignedIn;
    return EvPage(
      title: 'ev.profile.title'.tr(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 40),
        children: [
          guest ? const _GuestHeader() : _AccountHeader(premium: premium),
          if (!premium) ...[const SizedBox(height: 18), const _PremiumCard()],
          _Section('ev.profile.plan'.tr()),
          GlassGroup(
            dividerInset: 52,
            children: [
              _PlanRow(profile: profile),
              _Row(
                icon: Icons.accessibility_new_rounded,
                title: 'ev.bodyInfo.title'.tr(),
                subtitle: profile.weightKg == null ? 'ev.bodyInfo.empty'.tr() : '${profile.weightKg!.round()} kg',
                onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const BodyInfoScreen())),
              ),
              const Padding(padding: EdgeInsets.fromLTRB(16, 8, 8, 8), child: JourneyReminderTile()),
              // Hesapta saklama izni; misafirin hesabı yok.
              if (!guest)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_outlined, size: 22, color: GlassColors.textSoft),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ev.progress.weightBackup'.tr(), style: GlassType.strong(16)),
                            Text((profile.metricsConsent ? 'ev.progress.weightBackupOn' : 'ev.progress.weightPrivate').tr(), style: GlassType.soft),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Switch(value: profile.metricsConsent, activeColor: GlassColors.mint, onChanged: profile.setMetricsConsent),
                    ],
                  ),
                ),
            ],
          ),
          _Section('ev.profile.prefs'.tr()),
          ListenableBuilder(
            listenable: CoachDevSettings.instance..load(),
            builder:
                (context, _) => GlassGroup(
                  dividerInset: 52,
                  children: [
                    _Row(
                      icon: Icons.favorite_border_rounded,
                      title: 'ev.fav.title'.tr(),
                      onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const MindFavoritesScreen())),
                    ),
                    _Row(
                      icon: Icons.translate_rounded,
                      title: 'ev.profile.language'.tr(),
                      value: AppStrings.languageNativeName,
                      onTap: () => _language(context),
                    ),
                    _Row(
                      icon: Icons.record_voice_over_outlined,
                      title: 'ev.voice.setting'.tr(),
                      onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const CoachVoiceScreen())),
                    ),
                    if (CoachDevSettings.instance.enabled)
                      _Row(
                        icon: Icons.bug_report_outlined,
                        title: 'Kamera koçu · geliştirici',
                        onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const CoachDevScreen())),
                      ),
                  ],
                ),
          ),
          _Section('ev.profile.support'.tr()),
          GlassGroup(
            dividerInset: 52,
            children: [
              _Row(icon: Icons.health_and_safety_outlined, title: 'ev.profile.safety'.tr(), onTap: () => _safety(context)),
              _Row(icon: Icons.mail_outline_rounded, title: 'ev.profile.contact'.tr(), onTap: () => _contact(context)),
              _Row(icon: Icons.shield_outlined, title: 'ev.profile.privacy'.tr(), onTap: () => showPrivacyPolicyDialog(context)),
              _Row(icon: Icons.description_outlined, title: 'ev.profile.terms'.tr(), onTap: () => showTermsOfUseDialog(context)),
              _Row(icon: Icons.info_outline_rounded, title: 'ev.profile.about'.tr(), value: AppStrings.version, onTap: () => _about(context)),
            ],
          ),
          _Section('ev.profile.account'.tr()),
          GlassGroup(
            dividerInset: 52,
            children: [
              _Row(icon: Icons.restore_rounded, title: 'ev.pay.restore'.tr(), onTap: () => _restore(context)),
              if (!guest) _Row(icon: Icons.logout_rounded, title: 'ev.profile.logout'.tr(), onTap: () => _logout(context)),
            ],
          ),
          // Geri alınamayan eylem diğer satırlardan ayrı durur.
          if (!guest) ...[
            const SizedBox(height: 20),
            Center(child: EvTextButton('ev.profile.delete'.tr(), color: EvenlyColors.danger, onPressed: () => _delete(context))),
          ],
        ],
      ),
    );
  }

  // ── eylemler ──

  static Future<void> _language(BuildContext context) async {
    const langs = [(Locale('tr', 'TR'), 'Türkçe'), (Locale('en', 'US'), 'English'), (Locale('es', 'ES'), 'Español'), (Locale('de', 'DE'), 'Deutsch')];
    final current = context.locale;
    final picked = await showEvSheet<Locale>(
      context,
      title: 'ev.profile.language'.tr(),
      builder:
          (c) => SingleChildScrollView(
            child: Column(
              children: [
                for (final (l, name) in langs)
                  EvSheetOption(title: name, selected: l.languageCode == current.languageCode, onTap: () => Navigator.pop(c, l)),
              ],
            ),
          ),
    );
    if (picked != null && context.mounted) await context.setLocale(picked);
  }

  static void _safety(BuildContext context) {
    Navigator.of(context).push(
      EvPageRoute(
        builder:
            (_) => EvPage(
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
            ),
      ),
    );
  }

  static void _contact(BuildContext context) {
    showEvSheet<void>(
      context,
      title: 'ev.profile.contact'.tr(),
      builder:
          (c) => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('ev.profile.contactBody'.tr(), style: GlassType.body),
                const SizedBox(height: 16),
                SelectableText(contactEmail, style: GlassType.strong(17)),
                const SizedBox(height: 18),
                EvButton(
                  'ev.profile.copy'.tr(),
                  icon: Icons.copy_rounded,
                  onPressed: () {
                    Clipboard.setData(const ClipboardData(text: contactEmail));
                    Navigator.pop(c);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ev.profile.copied'.tr())));
                  },
                ),
              ],
            ),
          ),
    );
  }

  static void _about(BuildContext context) {
    showEvSheet<void>(
      context,
      builder:
          (c) => SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 10),
                Image.asset('assets/evenly/brand/mark.png', width: 64, height: 64, excludeFromSemantics: true),
                const SizedBox(height: 12),
                Text('Evenly', style: GlassType.hero),
                // Geliştirici araçları: sürüme 7 kez dokunuş (kamera koçu testleri).
                // Mağaza derlemesinde dokunma kilidi yok (geliştirici araçları derlemede yok).
                CoachDevSettings.buildAllowed
                    ? _DevUnlockTap(child: Text(AppStrings.version, style: GlassType.soft))
                    : Text(AppStrings.version, style: GlassType.soft),
                const SizedBox(height: 12),
                Text('ev.profile.aboutBody'.tr(), style: GlassType.body.copyWith(fontSize: 16), textAlign: TextAlign.center),
                const SizedBox(height: 14),
              ],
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
    final ok = await showEvConfirm(
      context,
      title: 'ev.profile.logoutTitle'.tr(),
      body: 'ev.profile.logoutBody'.tr(),
      action: 'ev.profile.logout'.tr(),
    );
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
      builder:
          (c) => StatefulBuilder(
            builder:
                (c, set) => EvDialog(
                  title: 'ev.profile.deleteTitle'.tr(),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(storeText('ev.profile.deleteBody'), style: GlassType.body),
                      const SizedBox(height: 14),
                      Text((google ? 'ev.profile.deleteGoogle' : 'ev.profile.deletePassword').tr(), style: GlassType.strong(15)),
                      if (!google) ...[
                        const SizedBox(height: 10),
                        TextField(
                          controller: password,
                          obscureText: true,
                          enabled: !busy,
                          style: GlassType.body.copyWith(fontSize: 16, color: EvenlyColors.text),
                          decoration: evFieldDecoration(hint: 'ev.profile.password'.tr(), icon: Icons.lock_outline_rounded),
                        ),
                      ],
                      if (error != null) ...[
                        const SizedBox(height: 8),
                        Text(error!, style: GlassType.strong(14).copyWith(color: EvenlyColors.danger)),
                      ],
                    ],
                  ),
                  actions: [
                    EvButton('ev.common.cancel'.tr(), kind: EvButtonKind.secondary, onPressed: busy ? null : () => Navigator.pop(c, false)),
                    if (busy)
                      const Padding(
                        padding: EdgeInsets.all(14),
                        child: Center(child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                      )
                    else
                      EvTextButton(
                        'ev.profile.deleteConfirm'.tr(),
                        color: EvenlyColors.danger,
                        onPressed: () async {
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
}

// ── parçalar ──

/// Misafir: kayıtların nerede olduğu ve hesap adımı.
class _GuestHeader extends StatelessWidget {
  const _GuestHeader();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      WordText('ev.account.guestTitle'.tr(), style: GlassType.cardTitle),
      const SizedBox(height: 4),
      Text('ev.account.guestSub'.tr(), style: GlassType.body),
      const SizedBox(height: 14),
      EvButton('ev.account.title'.tr(), onPressed: () => GuestMode.openGate(context, AccountPrompt.profile)),
      const SizedBox(height: 4),
      EvTextButton(
        'ev.onb.haveAccount'.tr(),
        onPressed: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const AccountGateScreen(login: true))),
      ),
    ],
  );
}

class _AccountHeader extends StatelessWidget {
  final bool premium;
  const _AccountHeader({required this.premium});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final name =
        (user?.displayName?.trim().isNotEmpty ?? false) ? user!.displayName!.trim() : (user?.email?.split('@').first ?? 'ev.profile.guest'.tr());
    final photo = user?.photoURL;
    final initial = name.isEmpty ? 'E' : name.characters.first.upperIn(context);
    final fallback = Container(
      width: 68,
      height: 68,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFBDEBCB), Color(0xFF79BE95)]),
      ),
      child: Text(initial, style: GlassType.strong(28).copyWith(color: GlassColors.onMint)),
    );
    return Row(
      children: [
        if (photo != null && photo.isNotEmpty)
          ClipOval(child: Image.network(photo, width: 68, height: 68, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback))
        else
          fallback,
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: GlassType.cardTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (user?.email != null) Text(user!.email!, style: GlassType.soft, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Row(
                children: [
                  if (premium) ...[const Icon(Icons.workspace_premium_rounded, size: 18, color: GlassColors.amber), const SizedBox(width: 6)],
                  Flexible(
                    child: Text(
                      premium ? 'ev.profile.premium'.tr() : 'ev.profile.free'.tr(),
                      style: GlassType.strong(14).copyWith(color: premium ? GlassColors.amber : GlassColors.textSoft),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PremiumCard extends StatelessWidget {
  const _PremiumCard();

  @override
  Widget build(BuildContext context) => GlassPanel(
    tone: GlassTone.amber,
    onTap: () => EvenlyPaywall.open(context, source: 'profile'),
    child: Row(
      children: [
        const Icon(Icons.workspace_premium_rounded, color: GlassColors.amber, size: 30),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text('ev.pay.title'.tr(), style: GlassType.strong(17)), Text('ev.profile.premiumSub'.tr(), style: GlassType.soft)],
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.chevron_right_rounded, color: GlassColors.amber),
      ],
    ),
  );
}

/// Plan özeti; dokununca plan düzenleme (ya da ilk tanışma) açılır.
class _PlanRow extends StatelessWidget {
  final BodyProfile profile;
  const _PlanRow({required this.profile});

  @override
  Widget build(BuildContext context) {
    final ready = profile.onboardingDone;
    final days = profile.weekdays.map((d) => weekdayShort(context, d)).join(', ');
    return _Row(
      icon: Icons.tune_rounded,
      title: ready ? 'ev.profile.editPlan'.tr() : 'ev.onb.meetTitle'.tr(),
      subtitle:
          ready
              ? '${profile.goals.map((g) => g.label).join(' + ')}\n${'ev.onb.previewDays'.tr(args: ['${profile.weekdays.length}'])} · ${minutesLabel(profile.minutes)} · $days'
              : null,
      onTap: () => openBodyOnboarding(context),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section(this.title);

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.fromLTRB(2, 28, 2, 10), child: Semantics(header: true, child: Text(title, style: GlassType.section)));
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback onTap;
  const _Row({required this.icon, required this.title, this.subtitle, this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Dar ekranda büyük yazıda değer başlığı sıkıştırmasın: altına iner.
    final below = value != null && MediaQuery.sizeOf(context).width / (MediaQuery.textScalerOf(context).scale(16) / 16) < 250;
    return Semantics(
      button: true,
      child: GlassTouch(
        borderRadius: BorderRadius.zero,
        strength: 0.10,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 22, color: GlassColors.textSoft),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WordText(title, style: GlassType.strong(16)),
                    if (subtitle != null) WordText(subtitle!, style: GlassType.soft),
                    if (below) WordText(value!, style: GlassType.soft),
                  ],
                ),
              ),
              if (value != null && !below) ...[const SizedBox(width: 8), Text(value!, style: GlassType.soft)],
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
            ],
          ),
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
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(dev.unlocked ? 'Geliştirici araçları açıldı' : 'Geliştirici araçları kapatıldı')));
    },
    child: Padding(padding: const EdgeInsets.all(6), child: widget.child),
  );
}
