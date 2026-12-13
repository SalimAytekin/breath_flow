import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/domain/body_models.dart';
import '../../models/premium_trigger.dart';
import '../../providers/auth_provider.dart';
import '../../providers/premium_provider.dart';
import '../../services/billing_analytics.dart';
import '../../services/payment_service.dart';
import '../../widgets/legal_dialogs.dart';
import '../access/free_tier.dart';
import '../assets/evenly_assets.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';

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

  int? get _highlight => EvenlyPaywall.featureFor(widget.source);

  /// Öne çıkan özellik başta, diğerleri karar verilen sırada.
  List<(IconData, String, String)> _ordered() {
    final h = _highlight;
    if (h == null) return _features;
    return [_features[h], for (var i = 0; i < _features.length; i++) if (i != h) _features[i]];
  }

  String _price(_Plan p) {
    // Uydurma fiyat gösterilmez: Play'den gelmediyse boş çizgi.
    return PaymentService.instance.basePlanOf(p.productId)?.price ?? '—';
  }

  void _snack(String key, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(key.tr()),
      backgroundColor: error ? EvenlyColors.danger : null,
    ));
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
    final already = context.watch<PremiumProvider>().isPremiumUser;
    return EvPage(
      title: '',
      glow: EvenlyColors.breath,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!already && !_pricesReady) ...[
            Text('ev.pay.pricesFailed'.tr(), style: EvenlyText.small, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            EvButton('ev.pay.retry'.tr(), kind: EvButtonKind.secondary, icon: Icons.refresh_rounded, onPressed: _reloading ? null : _reload),
          ] else
            EvButton(
              already
                  ? 'ev.pay.already'.tr()
                  : (_trialDays(_plans[_sel]) != null ? 'ev.pay.ctaTrial'.tr(args: ['${_trialDays(_plans[_sel])}']) : 'ev.pay.cta'.tr()),
              kind: EvButtonKind.breath,
              onPressed: already || !signedIn || _busy ? null : _buy,
            ),
          if (!signedIn) ...[
            const SizedBox(height: 6),
            Text('ev.pay.signIn'.tr(), style: EvenlyText.small, textAlign: TextAlign.center),
          ],
          // Kapatıp ücretsiz devam etmek her zaman açıkça görünür.
          if (!already)
            TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text('ev.pay.continueFree'.tr(), style: EvenlyText.bodyStrong.copyWith(color: EvenlyColors.textBody)),
            ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 0, EvenlySpace.page, 24),
        children: [
          _Hero(goal: _goal(context)),
          const SizedBox(height: 22),
          Text('ev.pay.whyTitle'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 14),
          for (final (i, (icon, title, sub)) in _ordered().indexed)
            _Benefit(icon: icon, title: title.tr(), sub: sub.tr(), highlighted: i == 0 && _highlight != null),
          const SizedBox(height: 10),
          _CompareTable(rows: _compare()),
          const SizedBox(height: 18),
          const _TrustRow(),
          const SizedBox(height: 22),
          Text('ev.pay.choosePlan'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 10),
          for (var i = 0; i < _plans.length; i++) ...[
            _PlanCard(
              name: _plans[i].nameKey.tr(),
              price: _price(_plans[i]),
              was: _yearlyCompare(_plans[i])?.was,
              saveText: _yearlyCompare(_plans[i]) == null ? null : 'ev.pay.save'.tr(args: ['${_yearlyCompare(_plans[i])!.percent}']),
              period: [
                _trialDays(_plans[i]) != null
                    ? 'ev.pay.trialLine'.tr(args: ['${_trialDays(_plans[i])}', _price(_plans[i])])
                    : _plans[i].periodKey.tr(),
                if (_yearlyTotal(_plans[i]) != null) _yearlyTotal(_plans[i])!,
              ].join('\n'),
              best: _plans[i].best,
              selected: _sel == i,
              onTap: () => setState(() => _sel = i),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          Text('ev.pay.resultsVary'.tr(), style: EvenlyText.small, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            _trialDays(_plans[_sel]) != null ? 'ev.pay.legalTrial'.tr(args: ['${_trialDays(_plans[_sel])}']) : 'ev.pay.legal'.tr(),
            style: EvenlyText.small,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton(onPressed: _busy || !signedIn ? null : _restore, child: Text('ev.pay.restore'.tr())),
              TextButton(onPressed: () => showTermsOfUseDialog(context), child: Text('ev.profile.terms'.tr())),
              TextButton(onPressed: () => showPrivacyPolicyDialog(context), child: Text('ev.profile.privacy'.tr())),
            ],
          ),
        ],
      ),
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
  const _PlanCard({required this.name, required this.price, this.was, this.saveText, required this.period, required this.best, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: EvCard(
        onTap: onTap,
        radius: EvenlySpace.radiusTile,
        color: selected ? EvenlyColors.surfaceBreath : EvenlyColors.surface,
        borderColor: selected ? EvenlyColors.breath : EvenlyColors.line,
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? EvenlyColors.breath : EvenlyColors.textFaint),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(name, style: EvenlyText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      if (best) ...[const SizedBox(width: 8), Flexible(child: EvTag(saveText ?? 'ev.pay.best'.tr(), color: EvenlyColors.breath))],
                    ],
                  ),
                  Text(period, style: EvenlyText.small),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (was != null)
                  Text(was!, style: EvenlyText.small.copyWith(decoration: TextDecoration.lineThrough, color: EvenlyColors.textFaint)),
                Text(price, style: EvenlyText.subheading),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Üst bölüm: hedefe göre görsel ve başlık.
class _Hero extends StatelessWidget {
  final Goal? goal;
  const _Hero({required this.goal});

  @override
  Widget build(BuildContext context) {
    final g = goal;
    return ClipRRect(
      borderRadius: BorderRadius.circular(EvenlySpace.radiusCard),
      child: SizedBox(
        height: 230,
        child: Stack(fit: StackFit.expand, children: [
          if (g != null)
            EvArt(EvenlyAssets.goal(g.name), fallback: EvenlyColors.breath)
          else
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [EvenlyColors.surfaceBreath, EvenlyColors.surface],
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [EvenlyColors.background.withValues(alpha: 0.95), EvenlyColors.background.withValues(alpha: 0.15)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.workspace_premium_rounded, size: 18, color: EvenlyColors.breath),
                  const SizedBox(width: 6),
                  Text('EVENLY PREMIUM', style: EvenlyText.overline.copyWith(color: EvenlyColors.breath)),
                ]),
                const SizedBox(height: 8),
                Text(g == null ? 'ev.pay.heroDefault'.tr() : 'ev.pay.hero.${g.name}'.tr(), style: EvenlyText.title),
                const SizedBox(height: 6),
                Text('ev.pay.heroSub'.tr(), style: EvenlyText.body.copyWith(color: EvenlyColors.text)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final bool highlighted;
  const _Benefit({required this.icon, required this.title, required this.sub, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlighted ? EvenlyColors.surfaceBreath : EvenlyColors.surface,
        borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
        border: Border.all(color: highlighted ? EvenlyColors.breath.withValues(alpha: 0.6) : EvenlyColors.lineSoft),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: EvenlyColors.breath.withValues(alpha: 0.16), shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: EvenlyColors.breath),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EvenlyText.bodyStrong),
                const SizedBox(height: 2),
                Text(sub, style: EvenlyText.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ücretsiz / Premium karşılaştırma tablosu.
class _CompareTable extends StatelessWidget {
  final List<(String, String, String)> rows;
  const _CompareTable({required this.rows});

  @override
  Widget build(BuildContext context) {
    Widget head(String t, {Color? color}) =>
        Text(t, style: EvenlyText.overline.copyWith(color: color ?? EvenlyColors.textMuted), textAlign: TextAlign.center);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: BoxDecoration(
        color: EvenlyColors.surface,
        borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
        border: Border.all(color: EvenlyColors.lineSoft),
      ),
      child: Column(children: [
        Row(children: [
          const Expanded(flex: 5, child: SizedBox()),
          Expanded(flex: 4, child: head('ev.pay.cmpFree'.tr())),
          Expanded(flex: 4, child: head('Premium', color: EvenlyColors.breath)),
        ]),
        const SizedBox(height: 6),
        for (final (label, free, premium) in rows)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: EvenlyColors.lineSoft))),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(flex: 5, child: Text(label, style: EvenlyText.caption.copyWith(color: EvenlyColors.text))),
              Expanded(flex: 4, child: Text(free, style: EvenlyText.small, textAlign: TextAlign.center)),
              Expanded(
                flex: 4,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.check_circle_rounded, size: 16, color: EvenlyColors.breath),
                  const SizedBox(width: 4),
                  Flexible(child: Text(premium, style: EvenlyText.small.copyWith(color: EvenlyColors.breath, fontWeight: FontWeight.w800))),
                ]),
              ),
            ]),
          ),
      ]),
    );
  }
}

/// Güven satırı: gerçek bilgiler (uydurma yorum veya kullanıcı sayısı yok).
class _TrustRow extends StatelessWidget {
  const _TrustRow();

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String key) => Expanded(
          child: Column(children: [
            Icon(icon, size: 20, color: EvenlyColors.move),
            const SizedBox(height: 4),
            Text(key.tr(), style: EvenlyText.small, textAlign: TextAlign.center),
          ]),
        );
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      item(Icons.medical_services_outlined, 'ev.pay.trustPhysio'),
      item(Icons.event_busy_rounded, 'ev.pay.trustCancel'),
      item(Icons.lock_outline_rounded, 'ev.pay.trustPrivacy'),
    ]);
  }
}
