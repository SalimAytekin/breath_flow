import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../constants/store_text.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/domain/body_models.dart';
import '../../features/body/ui/body_common.dart' show journeyPlan;
import '../../models/premium_trigger.dart';
import '../../providers/auth_provider.dart';
import '../../providers/premium_provider.dart';
import '../../services/billing_analytics.dart';
import '../../services/payment_service.dart';
import '../../widgets/legal_dialogs.dart';
import '../access/free_tier.dart';
import '../account/account_gate_screen.dart' show AccountPrompt;
import '../account/guest_mode.dart';
import '../assets/evenly_assets.dart';
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Evenly Premium ekranı. Satın alma eski akışla aynı yoldan gider
/// ([PremiumProvider.purchasePremium]); yalnızca görünüm ve metin yeni.
class EvenlyPaywall extends StatefulWidget {
  /// Pencerenin nereden açıldığı (ör. `journey`, `coach`, `intro`). Yalnız
  /// özellik adıdır; Analytics'te hangi kilidin satın almaya götürdüğünü ölçer.
  final String source;
  const EvenlyPaywall({super.key, this.source = 'other'});

  /// Kilitli bir özelliğe dokunarak gelindiyse o özellik öne çıkar.
  static int? featureFor(String source) => switch (source) {
    'coach' => 0,
    'journey' => 1,
    'kcal' || 'progress' => 2,
    'program' || 'custom_session' => 3,
    'breath' || 'sounds' || 'mind' || 'sleep_insights' || 'journal' => 4,
    _ => null,
  };

  static Future<void> open(BuildContext context, {String source = 'other'}) =>
      Navigator.of(context).push(EvPageRoute(builder: (_) => EvenlyPaywall(source: source)));

  @override
  State<EvenlyPaywall> createState() => _EvenlyPaywallState();
}

class _Plan {
  final String productId;
  final PremiumOfferType offer;
  final String nameKey;
  final String periodKey;
  final bool best;
  const _Plan(this.productId, this.offer, this.nameKey, this.periodKey, {this.best = false});
}

class _EvenlyPaywallState extends State<EvenlyPaywall> {
  // Eşleme eski diyalogla aynı: aylık = specificFeature, yıllık = bundleOffer.
  static const _plans = [
    _Plan('premium_yearly', PremiumOfferType.bundleOffer, 'ev.pay.yearly', 'ev.pay.perYear', best: true),
    _Plan('premium_monthly', PremiumOfferType.specificFeature, 'ev.pay.monthly', 'ev.pay.perMonth'),
  ];
  int _sel = 0; // yıllık varsayılan
  bool _busy = false;
  bool _bought = false;
  bool _reloading = false;

  @override
  void initState() {
    super.initState();
    PaymentService.instance.paywallSource = widget.source;
    BillingAnalytics.log(BillingAnalytics.paywallViewed, {'source': widget.source});
    // Fiyatlar Play'den gelir; ilk açılışta henüz gelmediyse yeniden sor.
    PaymentService.instance.ensureProducts().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    if (!_bought) BillingAnalytics.log(BillingAnalytics.paywallDismissed, {'source': widget.source});
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() => _reloading = true);
    await PaymentService.instance.reloadProducts();
    if (mounted) setState(() => _reloading = false);
  }

  /// Fiyatlar Play'den geldi mi (gelmediyse satın alma kapalı, yeniden dene).
  bool get _pricesReady => _plans.every((p) => PaymentService.instance.basePlanOf(p.productId) != null);

  /// Yıllık: toplam ödeme ve aylık karşılığı (yalnız Play fiyatından).
  String? _yearlyTotal(_Plan p) {
    if (p.productId != 'premium_yearly') return null;
    final y = PaymentService.instance.basePlanOf('premium_yearly');
    if (y == null || y.rawPrice <= 0) return null;
    final f = NumberFormat.currency(locale: context.locale.toString(), symbol: y.currencySymbol);
    return 'ev.pay.yearTotal'.tr(args: [y.price, f.format(y.rawPrice / 12)]);
  }

  /// Yıllık planın karşılaştırması: aylık fiyatın 12 katı (üstü çizili) ve
  /// tasarruf yüzdesi. Uydurma "eski fiyat" değil, gerçek aylık planla
  /// karşılaştırma; iki fiyat da Play'den gelmezse gösterilmez.
  ({String was, int percent})? _yearlyCompare(_Plan p) {
    if (p.productId != 'premium_yearly') return null;
    final y = PaymentService.instance.basePlanOf('premium_yearly');
    final m = PaymentService.instance.basePlanOf('premium_monthly');
    if (y == null || m == null || y.currencyCode != m.currencyCode || m.rawPrice <= 0) return null;
    final full = m.rawPrice * 12;
    if (y.rawPrice >= full) return null;
    final f = NumberFormat.currency(locale: context.locale.toString(), symbol: y.currencySymbol);
    return (was: f.format(full), percent: ((1 - y.rawPrice / full) * 100).floor());
  }

  /// Ücretsiz deneme gün sayısı (kullanıcı uygunsa ve plan deneme sunuyorsa).
  int? _trialDays(_Plan p) => PaymentService.instance.trialDaysOf(p.productId); // gerçek süre; uydurulmaz

  /// Premium özellikleri (2026-12-13 sırası). Yalnız uygulamada olanlar;
  /// başlık kazanımı, alt satır özelliği anlatır.
  static const _features = [
    (Icons.center_focus_strong_rounded, 'ev.pay.p1', 'ev.pay.p1Sub'),
    (Icons.route_rounded, 'ev.pay.p2', 'ev.pay.p2Sub'),
    (Icons.insights_rounded, 'ev.pay.p3', 'ev.pay.p3Sub'),
    (Icons.dashboard_customize_rounded, 'ev.pay.p4', 'ev.pay.p4Sub'),
    (Icons.air_rounded, 'ev.pay.p5', 'ev.pay.p5Sub'),
  ];

  /// Ücretsiz ve Premium karşılaştırması. Sayılar [FreeTier]'dan gelir.
  static List<(String, String, String)> _compare() => [
    ('ev.pay.cmpJourney'.tr(), 'ev.pay.cmpJourneyFree'.tr(args: ['${FreeTier.journeySessions}']), 'ev.pay.cmpUnlimited'.tr()),
    ('ev.pay.cmpCoach'.tr(), 'ev.pay.cmpCoachFree'.tr(args: ['${FreeTier.coachInitialSessions}']), 'ev.pay.cmpUnlimited'.tr()),
    ('ev.pay.cmpPrograms'.tr(), 'ev.pay.cmpSome'.tr(), 'ev.pay.cmpAll'.tr()),
    ('ev.pay.cmpCustom'.tr(), 'ev.pay.cmpCustomFree'.tr(args: ['${FreeTier.customSessions}']), 'ev.pay.cmpUnlimited'.tr()),
    ('ev.pay.cmpKcal'.tr(), 'ev.pay.cmpKcalFree'.tr(args: ['${FreeTier.kcalFreeSessions}']), 'ev.pay.cmpAll'.tr()),
    ('ev.pay.cmpMind'.tr(), 'ev.pay.cmpSome'.tr(), 'ev.pay.cmpAll'.tr()),
  ];

  /// Kullanıcının ilk (en önemli) hedefi; onboarding yapılmadıysa null.
  Goal? _goal(BuildContext context) {
    try {
      final g = context.watch<BodyProfile>().goals;
      return g.isEmpty ? null : g.first;
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// Kişinin kendi planı ve şimdiye kadar yaptığı; hepsi kendi kayıtları.
  ({int weeks, int days, int minutes, int sessions, int spent})? _plan(BuildContext context) {
    try {
      final p = context.watch<BodyProfile>(), g = context.watch<BodyProgress>();
      if (!p.onboardingDone) return null;
      final weeks = journeyPlan(context).totalWeeks;
      return (weeks: weeks, days: p.daysPerWeek, minutes: p.minutes, sessions: g.bodySessions, spent: g.bodyMinutes);
    } on ProviderNotFoundException {
      return null;
    }
  }

  int? get _highlight => EvenlyPaywall.featureFor(widget.source);

  /// Öne çıkan özellik başta, diğerleri karar verilen sırada.
  List<(IconData, String, String)> _ordered() {
    final h = _highlight;
    if (h == null) return _features;
    return [
      _features[h],
      for (var i = 0; i < _features.length; i++)
        if (i != h) _features[i],
    ];
  }

  String _price(_Plan p) {
    // Uydurma fiyat gösterilmez: Play'den gelmediyse boş çizgi.
    return PaymentService.instance.basePlanOf(p.productId)?.price ?? '—';
  }

  void _snack(String key, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(key.tr()), backgroundColor: error ? EvenlyColors.danger : null));
  }

  Future<void> _buy() async {
    final premium = context.read<PremiumProvider>();
    final plan = _plans[_sel];
    setState(() => _busy = true);
    try {
      premium.trackUserAction('premium_purchase_attempted', {
        'offerType': plan.offer.name,
        'planType': plan.best ? 'yearly' : 'monthly',
        'source': widget.source,
      });
      final ok = await premium.purchasePremium(plan.offer);
      if (!mounted) return;
      if (ok) {
        _bought = true;
        Navigator.of(context).pop();
        _snack(premium.isTestMode ? 'ev.pay.testDone' : 'ev.pay.started');
      } else {
        _snack('ev.pay.cannotStart', error: true);
      }
    } catch (_) {
      _snack('ev.pay.cannotStart', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final premium = context.read<PremiumProvider>();
    setState(() => _busy = true);
    _snack('ev.pay.restoring');
    await premium.restorePurchases();
    if (!mounted) return;
    setState(() => _busy = false);
    if (premium.isPremiumUser) {
      Navigator.of(context).pop();
      _snack('ev.pay.restored');
    } else {
      _snack('ev.pay.noSub');
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = context.watch<AuthProvider>().isAuthenticated;
    final guest = !context.watch<AuthProvider>().isSignedIn;
    final already = context.watch<PremiumProvider>().isPremiumUser;
    final goal = _goal(context);
    final trial = _trialDays(_plans[_sel]);
    final plan = _plan(context);
    return EvPage(
      title: '',
      behindBar: true,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!already && guest)
            // Misafir: satın alma hesap ister; önce hesap adımı.
            EvButton('ev.account.title'.tr(), onPressed: () => GuestMode.openGate(context, AccountPrompt.paywall))
          else if (!already && !_pricesReady) ...[
            Text('ev.pay.pricesFailed'.tr(), style: GlassType.soft, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            EvButton('ev.pay.retry'.tr(), kind: EvButtonKind.secondary, icon: Icons.refresh_rounded, onPressed: _reloading ? null : _reload),
          ] else ...[
            // Düğmeye basmadan önce ne ödeneceği hep görünür.
            if (!already) ...[
              Text(
                trial != null
                    ? 'ev.pay.trialLine'.tr(args: ['$trial', _price(_plans[_sel])])
                    : '${_plans[_sel].nameKey.tr()} · ${_price(_plans[_sel])} · ${_plans[_sel].periodKey.tr()}',
                style: GlassType.strong(14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
            ],
            EvButton(
              already ? 'ev.pay.already'.tr() : (trial != null ? 'ev.pay.ctaTrial'.tr(args: ['$trial']) : 'ev.pay.cta'.tr()),
              kind: EvButtonKind.breath,
              onPressed: already || !signedIn || _busy ? null : _buy,
            ),
          ],
          if (!signedIn) ...[const SizedBox(height: 6), Text('ev.pay.signIn'.tr(), style: GlassType.soft, textAlign: TextAlign.center)],
          // Kapatıp ücretsiz devam etmek her zaman açıkça görünür.
          if (!already) EvTextButton('ev.pay.continueFree'.tr(), onPressed: () => Navigator.of(context).maybePop()),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          EvSceneHeader(
            (goal == null ? EvenlyAssets.onboardingHero : EvenlyAssets.goal(goal.name)).path,
            height: EvSceneHeader.fit(context),
            alignment: goal == null ? const Alignment(0, -0.8) : Alignment.center,
            textFrom: 0.6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.pay.title'.tr(), style: GlassType.strong(16).copyWith(color: GlassColors.amber)),
                const SizedBox(height: 4),
                Text(goal == null ? 'ev.pay.heroDefault'.tr() : 'ev.pay.hero.${goal.name}'.tr(), style: GlassType.hero),
                const SizedBox(height: 8),
                Text('ev.pay.heroSub'.tr(), style: GlassType.body.copyWith(fontSize: 16)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 22),
                if (plan != null) ...[
                  _YourPlan(weeks: plan.weeks, days: plan.days, minutes: plan.minutes, sessions: plan.sessions, spent: plan.spent),
                  const SizedBox(height: 26),
                ],
                Text('ev.pay.whyTitle'.tr(), style: GlassType.section),
                const SizedBox(height: 14),
                for (final (i, (icon, title, sub)) in _ordered().indexed)
                  _Benefit(icon: icon, title: title.tr(), sub: sub.tr(), highlighted: i == 0 && _highlight != null),
                const SizedBox(height: 14),
                Text('ev.pay.choosePlan'.tr(), style: GlassType.section),
                const SizedBox(height: 12),
                for (var i = 0; i < _plans.length; i++) ...[
                  _PlanCard(
                    name: _plans[i].nameKey.tr(),
                    price: _price(_plans[i]),
                    was: _yearlyCompare(_plans[i])?.was,
                    saveText: _yearlyCompare(_plans[i]) == null ? null : 'ev.pay.save'.tr(args: ['${_yearlyCompare(_plans[i])!.percent}']),
                    period: [
                      _trialDays(_plans[i]) != null
                          ? 'ev.pay.trialLine'.tr(args: ['${_trialDays(_plans[i])}', _price(_plans[i])])
                          : (_yearlyTotal(_plans[i]) == null ? _plans[i].periodKey.tr() : null),
                      if (_yearlyTotal(_plans[i]) != null) _yearlyTotal(_plans[i])!,
                    ].whereType<String>().join('\n'),
                    best: _plans[i].best,
                    selected: _sel == i,
                    onTap: () => setState(() => _sel = i),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                // Yenileme koşulu planların hemen altında.
                Text(trial != null ? storeText('ev.pay.legalTrial', args: ['$trial']) : storeText('ev.pay.legal'), style: GlassType.body),
                const SizedBox(height: 26),
                _CompareTable(rows: _compare()),
                const SizedBox(height: 22),
                const _TrustList(),
                const SizedBox(height: 14),
                Text('ev.pay.resultsVary'.tr(), style: GlassType.soft),
                const SizedBox(height: 14),
                EvTextButton('ev.pay.restore'.tr(), onPressed: _busy || !signedIn ? null : _restore),
                EvTextButton('ev.profile.terms'.tr(), onPressed: () => showTermsOfUseDialog(context)),
                EvTextButton('ev.profile.privacy'.tr(), onPressed: () => showPrivacyPolicyDialog(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kişinin kendi planı: kaç hafta, haftada kaç gün, kaç dakika ve bugüne kadarki emeği.
class _YourPlan extends StatelessWidget {
  final int weeks, days, minutes, sessions, spent;
  const _YourPlan({required this.weeks, required this.days, required this.minutes, required this.sessions, required this.spent});

  @override
  Widget build(BuildContext context) {
    Widget fact(int value, String key) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text('$value', style: GlassType.strong(30).copyWith(height: 1.1)), WordText(key.tr(), style: GlassType.soft)],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text('ev.pay.planTitle'.tr(), style: GlassType.section)),
        const SizedBox(height: 10),
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [fact(weeks, 'ev.pay.planWeeks'), fact(days, 'ev.pay.planDays'), fact(minutes, 'ev.pay.planMinutes')],
          ),
        ),
        if (sessions > 0) ...[
          const SizedBox(height: 10),
          Text(
            (sessions == 1 ? 'ev.pay.planDone1' : 'ev.pay.planDone').tr(args: [if (sessions > 1) '$sessions', '$spent']),
            style: GlassType.body.copyWith(color: GlassColors.mintText),
          ),
        ],
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String name;
  final String price;
  final String? was;
  final String? saveText;
  final String period;
  final bool best;
  final bool selected;
  final VoidCallback onTap;
  const _PlanCard({
    required this.name,
    required this.price,
    this.was,
    this.saveText,
    required this.period,
    required this.best,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: GlassTouch(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: selected ? const Color(0x2EEBB67E) : const Color(0x12EDF7F0),
            border: Border.all(color: selected ? GlassColors.amber : const Color(0x24EDF7F0), width: selected ? 2 : 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: selected ? GlassColors.amber : GlassColors.textSoft,
                  size: 24,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        children: [
                          Text(name, style: GlassType.strong(16)),
                          if (best) Text(saveText ?? 'ev.pay.best'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.amber)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(price, style: GlassType.strong(24)),
                          if (was != null) Text(was!, style: GlassType.soft.copyWith(decoration: TextDecoration.lineThrough)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(period, style: GlassType.soft),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;

  /// Kullanıcının kilidine dokunduğu özellik: en başta ve amber.
  final bool highlighted;
  const _Benefit({required this.icon, required this.title, required this.sub, this.highlighted = false});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 26, color: GlassColors.amber),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GlassType.strong(17).copyWith(color: highlighted ? GlassColors.amber : null)),
              const SizedBox(height: 2),
              Text(sub, style: GlassType.body),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Ücretsiz / Premium karşılaştırması: her satırda önce ücretsiz hak, sonra Premium.
class _CompareTable extends StatelessWidget {
  final List<(String, String, String)> rows;
  const _CompareTable({required this.rows});

  @override
  Widget build(BuildContext context) {
    Widget row(Widget a, Widget b, Widget c) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(flex: 5, child: a),
          const SizedBox(width: 8),
          Expanded(flex: 4, child: b),
          const SizedBox(width: 8),
          Expanded(flex: 4, child: c),
        ],
      ),
    );
    return Column(
      children: [
        row(
          const SizedBox(),
          WordText('ev.pay.cmpFree'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.textSoft)),
          WordText('ev.profile.premium'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.amber)),
        ),
        for (final (label, free, premium) in rows) ...[
          const Divider(height: 1, color: Color(0x1FEDF7F0)),
          row(
            WordText(label, style: GlassType.strong(14)),
            WordText(free, style: GlassType.soft),
            WordText(premium, style: GlassType.strong(14).copyWith(color: GlassColors.amber)),
          ),
        ],
      ],
    );
  }
}

/// Gerçek bilgiler (uydurma yorum veya kullanıcı sayısı yok).
class _TrustList extends StatelessWidget {
  const _TrustList();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (icon, key) in const [
        (Icons.medical_services_outlined, 'ev.pay.trustPhysio'),
        (Icons.event_available_rounded, 'ev.pay.trustCancel'),
        (Icons.lock_outline_rounded, 'ev.pay.trustPrivacy'),
      ])
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Icon(icon, size: 22, color: GlassColors.mint),
              const SizedBox(width: 14),
              Expanded(child: Text(key.tr(), style: GlassType.strong(15))),
            ],
          ),
        ),
    ],
  );
}
