import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';

import '../../../evenly/account/account_gate_screen.dart';
import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../providers/user_preferences_provider.dart';
import '../application/body_state.dart';
import '../application/journey_reminder.dart';
import '../domain/body_models.dart';
import '../domain/journey.dart';
import '../domain/journey_v2/engine.dart' show JourneyUser;
import '../domain/journey_v2/screening.dart';
import 'body_common.dart';
import 'gains_widgets.dart';
import 'journey_v2_widgets.dart' show ScreeningQuestions, SeenToEnd, screeningConfirmLabel;
import '../../../core/analytics/analytics_service.dart';
import 'journey_widgets.dart';
import 'body_labels.dart';
import 'coach_message_widgets.dart' show applyJourneyReminder;
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// "Koçunla tanış": sağlık anketi değil, kişiselleştirme. Tıbbi soru yok;
/// kısa bir genel güvenlik bilgisi var. Sonunda ilk seansa yönlendirir.
class BodyOnboardingScreen extends StatefulWidget {
  /// Uygulamanın ilk ekranı olarak açıldıysa (geri dönülecek sayfa yok):
  /// bitince sayfa kapatılmaz, uygulama girişi hesap ekranına geçer.
  final bool root;

  /// Oturum açık (hesap var ama planı yok): "Hesabım var" gösterilmez.
  final bool signedIn;
  const BodyOnboardingScreen({super.key, this.root = false, this.signedIn = false});

  @override
  State<BodyOnboardingScreen> createState() => _BodyOnboardingScreenState();
}

class _BodyOnboardingScreenState extends State<BodyOnboardingScreen> {
  static const _steps = 8;
  static const _safetyStepIndex = 6;
  final _page = PageController();
  int _i = 0;

  final List<Goal> _goals = [];
  Experience _exp = Experience.newcomer;
  int _active = 0;
  int _minutes = 20;

  /// Seçilen antrenman günleri (1 = Pazartesi), sıralı.
  List<int> _weekdays = List.of(JourneyPlanner.defaultWeekdays(3));
  bool _daysTouched = false;
  int get _days => _weekdays.length;
  final Set<Equipment> _eq = {Equipment.none};
  final Set<MovementPreference> _prefs = {};

  /// Uygunluk taraması: "evet" denen sorular. Cevaplar saklanmaz; yalnızca sonuç cihazda tutulur.
  final Set<ScreeningQ> _screenYes = {};
  bool _cleared = false;

  /// Sağlık sorularının tamamı ekrana geldi; gelmeden onaylanamaz.
  bool _screenSeen = false;

  /// Kullanıcının gerçekten girdiği ölçüler; dokunulmayan varsayılan kaydedilmez.
  final Set<String> _entered = {};

  ScreeningResult get _screening {
    final r = evaluateScreening(_screenYes);
    return r == ScreeningResult.needsClearance && _cleared ? ScreeningResult.cleared : r;
  }

  Sex? _sex;
  int _age = 30;
  int _height = 168;
  int _weight = 70;
  int? _target;
  bool _remind = true;
  TimeOfDay _remindAt = const TimeOfDay(hour: 19, minute: 0);

  bool get _losing => _goals.contains(Goal.loseWeight);

  @override
  void initState() {
    super.initState();
    if (widget.root) AnalyticsService.instance.logEvent('onboarding_step', {'step': 1, 'of': _steps});
    final p = context.read<BodyProfile>();
    if (p.onboardingDone) {
      _goals.addAll(p.goals);
      _exp = p.experience;
      _active = p.activeDays;
      _minutes = p.minutes;
      _weekdays = List.of(p.weekdays);
      _daysTouched = true;
      _eq
        ..clear()
        ..addAll(p.equipment);
      _prefs.addAll(p.preferences);
    }
    _sex = p.sex;
    if (p.age != null) _age = p.age!.clamp(16, 100);
    if (p.heightCm != null) _height = p.heightCm!;
    if (p.weightKg != null) _weight = p.weightKg!.round();
    if (p.targetWeightKg != null) _target = p.targetWeightKg!.round();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  bool get _canNext => switch (_i) {
    1 => _goals.isNotEmpty,
    _safetyStepIndex => _screenSeen,
    3 => _days >= 2 && _days <= 6,
    _ => true,
  };

  void _go(int i) {
    // Kas hedefinde varsayılan 4 gün (kullanıcı seçmediyse).
    if (!_daysTouched && _goals.contains(Goal.buildMuscle) && _days == 3) _weekdays = List.of(JourneyPlanner.defaultWeekdays(4));
    setState(() => _i = i);
    // Tanıtım hunisi: yalnız adım numarası (cevaplar gönderilmez).
    if (widget.root) AnalyticsService.instance.logEvent('onboarding_step', {'step': i + 1, 'of': _steps});
    if (evReduceMotion(context)) {
      _page.jumpToPage(i);
    } else {
      _page.animateToPage(i, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  Future<void> _finish({required bool startNow}) async {
    if (widget.root) AnalyticsService.instance.logEvent('onboarding_complete', {'start_now': startNow ? 1 : 0});
    // İzin penceresi onboarding açıkken çıksın: profil kaydedilince bu ekran
    // kapanır (ilk açılışta uygulama girişi hesap ekranına geçer).
    await applyJourneyReminder(
      context,
      JourneyReminderPrefs(on: _remind, weekdays: _weekdays, hour: _remindAt.hour, minute: _remindAt.minute),
      minutes: _minutes,
    );
    if (!mounted) return;
    final profile = context.read<BodyProfile>();
    final progress = context.read<BodyProgress>();
    profile
      ..goals = List.of(_goals)
      ..experience = _exp
      ..activeDays = _active
      ..minutes = _minutes
      ..daysPerWeek = _days
      ..trainingDays = List.of(_weekdays)
      ..equipment = Set.of(_eq)
      ..preferences = Set.of(_prefs)
      ..onboardingDone = true;
    await profile.save();
    if (_sex != null || _entered.isNotEmpty || _target != null) {
      await profile.setMetrics(
        weightKg: _entered.contains('weight') ? _weight.toDouble() : null,
        heightCm: _entered.contains('height') ? _height : null,
        age: _entered.contains('age') ? _age : null,
        sex: _sex,
        targetWeightKg: _losing && _target != null ? _targetKg.toDouble() : null,
      );
    }
    // Herkes kişisel yolculuğuyla başlar; hazır programlar kütüphanede kalır.
    await progress.startJourney();
    await progress.setScreening(_screening.name);
    if (!mounted) return;
    if (widget.root) {
      await context.read<UserPreferencesProvider>().setIsFirstLaunch(false);
      return;
    }
    final nav = Navigator.of(context);
    nav.pop();
    if (startNow) openJourneySession(nav.context);
  }

  @override
  Widget build(BuildContext context) {
    final last = _i == _steps - 1;
    // Geri: önce bir önceki adım (cevaplar durur), ilk adımda sayfa.
    return PopScope(
      canPop: _i == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _go(_i - 1);
      },
      child: EvPage(
        title: '',
        behindBar: true,
        showBack: !widget.root || _i > 0,
        actions: [
          if (_i > 0)
            Padding(padding: const EdgeInsets.only(right: 12), child: Text('ev.onb.step'.tr(args: ['$_i', '${_steps - 1}']), style: GlassType.soft)),
        ],
        bottom: last ? _finishButtons() : _nextButton(),
        child: Column(
          children: [
            AnimatedSize(
              duration: evReduceMotion(context) ? const Duration(milliseconds: 1) : const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child:
                  _i == 0
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                        padding: EdgeInsets.fromLTRB(EvenlySpace.page, MediaQuery.paddingOf(context).top + EvPage.barHeight, EvenlySpace.page, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            GlassTrack(value: _i / (_steps - 1)),
                            if (_i >= 2 && !last) _PlanPreview(goals: _goals, days: _days, minutes: _minutes, equipment: _eq),
                          ],
                        ),
                      ),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                children: [_intro(), _goalsStep(), _experienceStep(), _timeStep(), _gearStep(), _aboutYouStep(), _safetyStep(), _readyStep()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nextButton() => widget.root && _i == 0 && !widget.signedIn
      ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _forwardButton(),
            const SizedBox(height: 4),
            EvTextButton('ev.onb.haveAccount'.tr(), onPressed: _login),
          ],
        )
      : _forwardButton();

  /// Mevcut hesap: tanışma soruları doldurulmadan giriş. Plan hesaptan gelir.
  void _login() => Navigator.of(context).push(EvPageRoute(builder: (_) => const AccountGateScreen(login: true)));

  Widget _forwardButton() => EvButton(
    _i == 0 ? 'ev.onb.start'.tr() : (_i == _safetyStepIndex ? screeningConfirmLabel(_screenYes) : 'ev.common.continue'.tr()),
    onPressed: _canNext ? () => _go(_i + 1) : null,
  );

  Widget _finishButtons() =>
      widget.root
          // İlk açılış: sıradaki adım hesap ekranı.
          ? EvButton('ev.journey.begin'.tr(), onPressed: () => _finish(startNow: false))
          : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EvButton('ev.onb.firstSession'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => _finish(startNow: true)),
              const SizedBox(height: 4),
              EvButton('ev.onb.later'.tr(), kind: EvButtonKind.ghost, onPressed: () => _finish(startNow: false)),
            ],
          );

  Widget _frame({required String title, String? sub, required List<Widget> children}) => ListView(
    padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 22, EvenlySpace.page, 32),
    children: [
      Semantics(header: true, child: WordText(title, style: GlassType.greeting)),
      if (sub != null) ...[const SizedBox(height: 8), Text(sub, style: GlassType.body)],
      const SizedBox(height: 22),
      ...children,
    ],
  );

  /// Tek seçimlik ya da çoklu seçimlik satır: kutu yok, işaret sağda.
  Widget _option({required String title, String? sub, bool many = false, required bool selected, required VoidCallback onTap}) => Semantics(
    selected: selected,
    button: true,
    child: GlassTouch(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GlassType.strong(16.5)),
                  if (sub != null) ...[const SizedBox(height: 2), Text(sub, style: GlassType.soft)],
                ],
              ),
            ),
            const SizedBox(width: 14),
            Icon(
              selected
                  ? (many ? Icons.check_box_rounded : Icons.check_circle_rounded)
                  : (many ? Icons.check_box_outline_blank_rounded : Icons.circle_outlined),
              size: 26,
              color: selected ? GlassColors.mint : GlassColors.textSoft.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _intro() => ListView(
    padding: const EdgeInsets.only(bottom: 24),
    children: [
      EvSceneHeader(
        EvenlyAssets.onboardingHero.path,
        height: EvSceneHeader.fit(context, share: 0.68, max: 640),
        textFrom: 0.63,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset('assets/evenly/brand/mark.png', width: 26, height: 26, excludeFromSemantics: true),
                const SizedBox(width: 8),
                Text('Evenly', style: GlassType.strong(17)),
              ],
            ),
            const SizedBox(height: 12),
            Semantics(header: true, child: Text('ev.onb.hello'.tr(), style: GlassType.hero)),
            const SizedBox(height: 8),
            Text('ev.onb.helloSub'.tr(), style: GlassType.body),
            const SizedBox(height: 20),
            for (final (icon, k) in const [
              (Icons.route_rounded, 'ev.onb.point1'),
              (Icons.center_focus_strong_rounded, 'ev.onb.point2'),
              (Icons.air_rounded, 'ev.onb.point3'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Icon(icon, color: GlassColors.mint, size: 22),
                    const SizedBox(width: 12),
                    Expanded(child: Text(k.tr(), style: GlassType.strong(15.5))),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _goalsStep() => _frame(
    title: 'ev.onb.goalsTitle'.tr(),
    sub: 'ev.onb.goalsSub'.tr(),
    children: [
      for (var r = 0; r < Goal.values.length; r += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _goalTile(Goal.values[r])),
              const SizedBox(width: 14),
              Expanded(child: r + 1 < Goal.values.length ? _goalTile(Goal.values[r + 1]) : const SizedBox()),
            ],
          ),
        ),
    ],
  );

  Widget _goalTile(Goal g) {
    final at = _goals.indexOf(g);
    return _GoalTile(
      goal: g,
      order: at < 0 ? null : at + 1,
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          if (at >= 0) {
            _goals.remove(g);
          } else if (_goals.length < 3) {
            _goals.add(g);
          }
        });
      },
    );
  }

  Widget _experienceStep() => _frame(
    title: 'ev.onb.expTitle'.tr(),
    children: [
      for (final e in Experience.values) _option(title: e.label, sub: e.hint, selected: _exp == e, onTap: () => setState(() => _exp = e)),
      const SizedBox(height: 18),
      Text('ev.onb.activeTitle'.tr(), style: GlassType.section),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final d in const [0, 1, 3]) EvChip('ev.onb.active$d'.tr(), selected: _active == d, onTap: () => setState(() => _active = d)),
        ],
      ),
    ],
  );

  Widget _timeStep() => _frame(
    title: 'ev.onb.timeTitle'.tr(),
    sub: 'ev.onb.timeSub'.tr(),
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final m in const [10, 15, 20, 30, 45]) EvChip(minutesLabel(m), selected: _minutes == m, onTap: () => setState(() => _minutes = m)),
        ],
      ),
      const SizedBox(height: 28),
      Text('ev.onb.daysTitle'.tr(), style: GlassType.section),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var d = 1; d <= 7; d++)
            Expanded(child: Center(child: _DayToggle(label: weekdayShort(context, d), selected: _weekdays.contains(d), onTap: () => _toggleDay(d)))),
        ],
      ),
      const SizedBox(height: 12),
      Text(
        _days < 2
            ? 'ev.onb.daysMin'.tr()
            : _days > 6
            ? 'ev.onb.daysMax'.tr()
            : 'ev.onb.daysPicked'.tr(args: ['$_days']),
        style: GlassType.strong(16).copyWith(color: _days < 2 || _days > 6 ? GlassColors.amber : GlassColors.mintText),
      ),
      const SizedBox(height: 8),
      Text((_goals.contains(Goal.buildMuscle) ? 'ev.onb.daysHintMuscle' : 'ev.onb.daysHint').tr(), style: GlassType.soft),
    ],
  );

  /// Ekipman ve hareket tercihleri tek adımda: ekipman çipleri, tercihler kart.
  Widget _gearStep() => _frame(
    title: 'ev.onb.eqTitle'.tr(),
    sub: 'ev.onb.eqSub'.tr(),
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final e in Equipment.values.where((e) => e != Equipment.wall))
            EvChip(
              e.label,
              icon: e.icon,
              selected: _eq.contains(e),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  if (e == Equipment.none) {
                    _eq
                      ..clear()
                      ..add(Equipment.none);
                  } else {
                    _eq.remove(Equipment.none);
                    _eq.contains(e) ? _eq.remove(e) : _eq.add(e);
                    if (_eq.isEmpty) _eq.add(Equipment.none);
                  }
                });
              },
            ),
        ],
      ),
      const SizedBox(height: 28),
      WordText('ev.onb.prefTitle'.tr(), style: GlassType.section),
      const SizedBox(height: 4),
      Text('ev.onb.prefSub'.tr(), style: GlassType.soft),
      const SizedBox(height: 12),
      for (final p in MovementPreference.values)
        _option(
          title: p.label,
          sub: p.hint,
          many: true,
          selected: _prefs.contains(p),
          onTap: () => setState(() => _prefs.contains(p) ? _prefs.remove(p) : _prefs.add(p)),
        ),
    ],
  );

  /// Kalori tahmini için vücut bilgileri; kaydırıcılarla, klavyesiz.
  Widget _aboutYouStep() => _frame(
    title: 'ev.onb.aboutTitle'.tr(),
    sub: 'ev.onb.aboutSub'.tr(),
    children: [
      Text('ev.onb.sex'.tr(), style: GlassType.strong(16.5)),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final x in Sex.values) EvChip('ev.sex.${x.name}'.tr(), selected: _sex == x, onTap: () => setState(() => _sex = x))],
      ),
      const SizedBox(height: 22),
      _MetricField(label: 'ev.onb.age'.tr(), value: _age, unit: 'ev.onb.ageUnit'.tr(), min: 16, max: 100, onChanged: (v) => _enter('age', () => _age = v)),
      _MetricField(label: 'ev.onb.height'.tr(), value: _height, unit: 'cm', min: 120, max: 230, onChanged: (v) => _enter('height', () => _height = v)),
      _MetricField(label: 'ev.onb.weight'.tr(), value: _weight, unit: 'kg', min: 35, max: 180, onChanged: (v) => _enter('weight', () => _weight = v)),
      if (_losing)
        _MetricField(
          label: 'ev.onb.targetWeight'.tr(),
          value: _targetKg,
          unit: 'kg',
          min: _targetMin,
          max: _weight,
          onChanged: (v) => setState(() => _target = v),
        ),
      if (_losing)
        // Seçimden sonra da yer kaplar: kaybolup sayfayı kaydırmasın.
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AnimatedOpacity(
            opacity: _target == null ? 1 : 0,
            duration: const Duration(milliseconds: 250),
            child: Text('ev.onb.targetHint'.tr(), style: GlassType.soft.copyWith(color: GlassColors.amber)),
          ),
        ),
    ],
  );

  Widget _safetyStep() => SeenToEnd(
    onEnd: () {
      if (mounted && !_screenSeen) setState(() => _screenSeen = true);
    },
    child: _frame(
    title: 'ev.onb.safetyTitle'.tr(),
    children: [
      for (final k in ['ev.onb.safety1', 'ev.onb.safety2', 'ev.onb.safety3'])
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.info_outline_rounded, color: GlassColors.amber, size: 21)),
              const SizedBox(width: 12),
              Expanded(child: Text(k.tr(), style: GlassType.body.copyWith(color: EvenlyColors.text))),
            ],
          ),
        ),
      const SizedBox(height: 14),
      ScreeningQuestions(
        yes: _screenYes,
        cleared: _cleared,
        onToggle: (q) => setState(() => _screenYes.contains(q) ? _screenYes.remove(q) : _screenYes.add(q)),
        onCleared: (v) => setState(() => _cleared = v),
      ),
    ],
  ),
  );

  /// Girilen ya da daha önce kaydedilmiş kilo; yoksa null (varsayım kullanılmaz).
  double? get _knownWeight => _entered.contains('weight') ? _weight.toDouble() : context.read<BodyProfile>().weightKg;

  void _enter(String field, VoidCallback set) => setState(() {
    _entered.add(field);
    set();
  });

  /// Hedef kilo: varsayılan, mevcut kilonun %5'i kadar altı (sağlıklı ilk hedef).
  int get _targetKg => (_target ?? (_weight * 0.95).round()).clamp(_targetMin, _weight);
  int get _targetMin => (_weight * 0.7).round().clamp(35, _weight);

  void _toggleDay(int d) => setState(() {
    _daysTouched = true;
    _weekdays.contains(d) ? _weekdays.remove(d) : _weekdays.add(d);
    _weekdays.sort();
  });

  /// Yeni yolculuklar V2 ile kurulur: özet ekranı V2 planını gösterir.
  JourneyPlan get _plan => journeyEngineV2(context).planView(
    JourneyUser(
      goals: _goals,
      experience: _exp,
      activeDays: _active,
      minutes: _minutes,
      daysPerWeek: _days,
      equipment: Set.of(_eq),
      preferences: Set.of(_prefs),
      weightKg: _knownWeight,
      targetWeightKg: _losing && _target != null && _knownWeight != null ? _targetKg.toDouble() : null,
    ),
    screening: _screening.name,
  );

  /// Antrenman günlerinde hatırlatma: varsayılan açık; izin "Yolculuğa başla"da istenir.
  Widget _reminderRow() {
    final days = _weekdays.map((d) => weekdayShort(context, d)).join(', ');
    final time = MaterialLocalizations.of(context).formatTimeOfDay(_remindAt, alwaysUse24HourFormat: true);
    return GlassTouch(
      borderRadius: BorderRadius.circular(18),
      onTap:
          _remind
              ? () async {
                final t = await showEvTimePicker(context, title: 'ev.reminder.tile'.tr(), initial: _remindAt, action: 'ev.sleep.pick'.tr());
                if (t != null && mounted) setState(() => _remindAt = t);
              }
              : null,
      child: Row(
        children: [
          const Icon(Icons.notifications_none_rounded, color: GlassColors.mint),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WordText('ev.reminder.ask'.tr(), style: GlassType.strong(16)),
                Text(_remind ? 'ev.reminder.askSub'.tr(args: [days, time]) : 'ev.reminder.off'.tr(), style: GlassType.soft),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(value: _remind, activeColor: GlassColors.mint, onChanged: (v) => setState(() => _remind = v)),
        ],
      ),
    );
  }

  Widget _readyStep() {
    final plan = _plan;
    final lang = evLang(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 22, EvenlySpace.page, 32),
      children: [
        EvFadeIn(child: Semantics(header: true, child: Text('ev.journey.readyTitle'.tr(), style: GlassType.greeting))),
        const SizedBox(height: 8),
        EvFadeIn(delay: 80, child: Text('ev.journey.readySub'.tr(), style: GlassType.body)),
        if (_screening.blocksSessions) ...[
          const SizedBox(height: 18),
          GlassPanel(
            tone: GlassTone.amber,
            shadow: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.health_and_safety_outlined, color: GlassColors.amber, size: 24),
                const SizedBox(width: 12),
                Expanded(child: Text('ev.screen.blocked'.tr(), style: GlassType.body.copyWith(color: EvenlyColors.text))),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        EvFadeIn(delay: 160, child: JourneyOverview(plan: plan, weekdays: _weekdays)),
        const SizedBox(height: 16),
        EvFadeIn(
          delay: 240,
          child: Text('${'ev.journey.firstStep'.tr()}: ${'ev.check.firstStep'.tr(args: [plan.dayTitle(0).of(lang)])}', style: GlassType.body),
        ),
        if (_prefs.isNotEmpty || !_eq.contains(Equipment.none) || _eq.length > 1) ...[
          const SizedBox(height: 6),
          Text('ev.onb.adaptsNote'.tr(), style: GlassType.soft),
        ],
        const SizedBox(height: 28),
        EvFadeIn(delay: 280, child: _reminderRow()),
        const SizedBox(height: 28),
        EvFadeIn(delay: 300, child: Text('ev.gain.titleAhead'.tr(), style: GlassType.section)),
        const SizedBox(height: 10),
        EvFadeIn(delay: 320, child: GainsTimelineCard(goals: List.of(_goals), showImprovement: false)),
      ],
    );
  }
}

/// Hedef: fotoğraf, ad ve kısa açıklama; seçilince sıra numarası ve nane çerçeve.
class _GoalTile extends StatelessWidget {
  final Goal goal;
  final int? order;
  final VoidCallback onTap;
  const _GoalTile({required this.goal, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final on = order != null;
    return Semantics(
      button: true,
      selected: on,
      label: goal.label,
      hint: goal.hint,
      child: ExcludeSemantics(
        child: GlassTouch(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.45,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    EvArt(EvenlyAssets.goal(goal.name), fallbackIcon: goal.icon, radius: BorderRadius.circular(20)),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFF0A1410).withValues(alpha: on ? 0.05 : 0.22),
                        border: Border.all(color: on ? GlassColors.mint : Colors.transparent, width: 2.5),
                      ),
                    ),
                    if (on)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(color: GlassColors.mint, shape: BoxShape.circle),
                          child: Text(
                            '$order',
                            textScaler: TextScaler.noScaling,
                            style: GlassType.strong(15).copyWith(color: GlassColors.onMint, height: 1),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              WordText(goal.label, style: GlassType.strong(16)),
              const SizedBox(height: 2),
              WordText(goal.hint, style: GlassType.soft),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hafta günü düğmesi: yuvarlak, seçilince dolar ve hafifçe büyür.
class _DayToggle extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _DayToggle({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedScale(
          scale: selected ? 1.03 : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(maxWidth: 42),
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? GlassColors.mint : const Color(0x12EDF5EF),
              border: Border.all(color: selected ? GlassColors.mint : const Color(0x1FEDF5EF)),
            ),
            child: Text(
              label,
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15), // sabit 42 dp daire
              style: GlassType.strong(13).copyWith(color: selected ? GlassColors.onMint : EvenlyColors.text),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricField extends StatelessWidget {
  final String label;
  final int value;
  final String unit;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  const _MetricField({required this.label, required this.value, required this.unit, required this.min, required this.max, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: WordText(label, style: GlassType.strong(16.5))),
              IconButton(
                onPressed: value > min ? () => onChanged(value - 1) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
                color: GlassColors.mint,
                tooltip: '-1',
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 72),
                child: Text('$value $unit', textAlign: TextAlign.center, style: GlassType.strong(19)),
              ),
              IconButton(
                onPressed: value < max ? () => onChanged(value + 1) : null,
                icon: const Icon(Icons.add_circle_outline_rounded),
                color: GlassColors.mint,
                tooltip: '+1',
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(tickMarkShape: SliderTickMarkShape.noTickMark),
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              activeColor: EvenlyColors.move,
              inactiveColor: EvenlyColors.line,
              label: '$value $unit',
              semanticFormatterCallback: (v) => '${v.round()} $unit',
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ],
      ),
    );
  }
}

/// İlerleme çizgisinin altında, seçimlerle şekillenen planın tek satırlık özeti.
class _PlanPreview extends StatelessWidget {
  final List<Goal> goals;
  final int days;
  final int minutes;
  final Set<Equipment> equipment;
  const _PlanPreview({required this.goals, required this.days, required this.minutes, required this.equipment});

  @override
  Widget build(BuildContext context) {
    final parts = [
      'ev.onb.previewDays'.tr(args: ['$days']),
      minutesLabel(minutes),
      if (!equipment.contains(Equipment.none)) 'ev.onb.previewGear'.tr(args: ['${equipment.length}']),
    ];
    return Semantics(
      label: '${'ev.onb.previewLabel'.tr()}: ${[for (final g in goals) g.label, ...parts].join(', ')}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text('${'ev.onb.previewLabel'.tr()}: ${parts.join(' · ')}', style: GlassType.soft.copyWith(color: GlassColors.mintText)),
      ),
    );
  }
}
