import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_coach.dart';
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
import 'journey_widgets.dart';
import 'body_labels.dart';
import 'coach_message_widgets.dart' show applyJourneyReminder;

/// "Koçunla tanış": sağlık anketi değil, kişiselleştirme. Tıbbi soru yok;
/// kısa bir genel güvenlik bilgisi var. Sonunda ilk seansa yönlendirir.
class BodyOnboardingScreen extends StatefulWidget {
  /// Uygulamanın ilk ekranı olarak açıldıysa (geri dönülecek sayfa yok):
  /// bitince sayfa kapatılmaz, uygulama girişi hesap ekranına geçer.
  final bool root;
  const BodyOnboardingScreen({super.key, this.root = false});

  @override
  State<BodyOnboardingScreen> createState() => _BodyOnboardingScreenState();
}

class _BodyOnboardingScreenState extends State<BodyOnboardingScreen> {
  static const _steps = 8;
  static const _aboutStep = 5;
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
    _aboutStep => _sex != null && (!_losing || _target != null),
    3 => _days >= 2 && _days <= 6,
    _ => true,
  };

  void _go(int i) {
    // Kas hedefinde varsayılan 4 gün (kullanıcı seçmediyse).
    if (!_daysTouched && _goals.contains(Goal.buildMuscle) && _days == 3) _weekdays = List.of(JourneyPlanner.defaultWeekdays(4));
    setState(() => _i = i);
    _page.animateToPage(i, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  Future<void> _finish({required bool startNow}) async {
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
    if (_sex != null) {
      await profile.setMetrics(weightKg: _weight.toDouble(), heightCm: _height, age: _age, sex: _sex!, targetWeightKg: _losing ? _targetKg.toDouble() : null);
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
    return EvPage(
      title: '',
      showBack: !widget.root,
      actions: [Padding(padding: const EdgeInsets.only(right: 12), child: Text('${_i + 1}/$_steps', style: EvenlyText.caption))],
      bottom:
          _i == _steps - 1
              ? null
              : Row(
                children: [
                  if (_i > 0) ...[
                    EvButton('ev.common.back'.tr(), kind: EvButtonKind.ghost, expand: false, onPressed: () => _go(_i - 1)),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: EvButton(
                      _i == 0 ? 'ev.onb.start'.tr() : (_i == _safetyStepIndex ? 'ev.onb.understood'.tr() : 'ev.common.continue'.tr()),
                      onPressed: _canNext ? () => _go(_i + 1) : null,
                    ),
                  ),
                ],
              ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: (_i + 1) / _steps),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => EvProgressBar(v, height: 4),
            ),
          ),
          _PlanPreview(
            visible: _i >= 2 && _i < _steps - 1,
            goals: _goals,
            days: _days,
            minutes: _minutes,
            equipment: _eq,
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
    );
  }

  Widget _frame({required String title, String? sub, required List<Widget> children}) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 24, EvenlySpace.page, 24),
      children: [
        Text(title, style: EvenlyText.title),
        if (sub != null) ...[const SizedBox(height: 10), _CoachSays(sub)],
        const SizedBox(height: 22),
        ...children,
      ],
    );
  }

  Widget _option({required String title, String? sub, IconData? icon, AssetSlot? image, required bool selected, required VoidCallback onTap, String? badge}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        button: true,
        child: _Pop(
          selected: selected,
          child: EvCard(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          radius: EvenlySpace.radiusTile,
          padding: EdgeInsets.symmetric(horizontal: image != null ? 10 : 16, vertical: image != null ? 10 : 14),
          color: selected ? EvenlyColors.move.withValues(alpha: 0.14) : EvenlyColors.surface,
          borderColor: selected ? EvenlyColors.move : EvenlyColors.line,
          child: Row(
            children: [
              if (image != null) ...[
                SizedBox(width: 68, height: 68, child: EvArt(image, fallbackIcon: icon, radius: BorderRadius.circular(14))),
                const SizedBox(width: 14),
              ] else if (icon != null) ...[
                Icon(icon, color: selected ? EvenlyColors.move : EvenlyColors.textMuted),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: EvenlyText.bodyStrong),
                    if (sub != null) ...[const SizedBox(height: 2), Text(sub, style: EvenlyText.small)],
                  ],
                ),
              ),
              if (badge != null)
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: EvenlyColors.move, shape: BoxShape.circle),
                  child: Text(badge, style: EvenlyText.small.copyWith(color: EvenlyColors.onMove, fontWeight: FontWeight.w800)),
                )
              else
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                  child: Icon(
                    selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                    key: ValueKey(selected),
                    color: selected ? EvenlyColors.move : EvenlyColors.textFaint,
                  ),
                ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _intro() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 16, EvenlySpace.page, 24),
      children: [
        SizedBox(
          height: 220,
          child: EvArt(EvCoachAvatar.available(CoachPose.hello) ? EvenlyAssets.coach(CoachPose.hello) : EvenlyAssets.onboardingHero, fallbackIcon: Icons.directions_run_rounded, radius: BorderRadius.circular(EvenlySpace.radiusCard)),
        ),
        const SizedBox(height: 28),
        Text('ev.onb.hello'.tr(), style: EvenlyText.display),
        const SizedBox(height: 12),
        Text('ev.onb.helloSub'.tr(), style: EvenlyText.body),
        const SizedBox(height: 22),
        for (final k in ['ev.onb.point1', 'ev.onb.point2', 'ev.onb.point3'])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_rounded, color: EvenlyColors.move, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(k.tr(), style: EvenlyText.body.copyWith(color: EvenlyColors.text))),
              ],
            ),
          ),
      ],
    );
  }

  Widget _goalsStep() => _frame(
    title: 'ev.onb.goalsTitle'.tr(),
    sub: 'ev.onb.goalsSub'.tr(),
    children: [
      for (final g in Goal.values)
        _option(
          title: g.label,
          sub: g.hint,
          icon: g.icon,
          image: EvenlyAssets.goal(g.name),
          selected: _goals.contains(g),
          badge: _goals.contains(g) ? '${_goals.indexOf(g) + 1}' : null,
          onTap:
              () => setState(() {
                if (_goals.contains(g)) {
                  _goals.remove(g);
                } else if (_goals.length < 3) {
                  _goals.add(g);
                }
              }),
        ),
    ],
  );

  Widget _experienceStep() => _frame(
    title: 'ev.onb.expTitle'.tr(),
    children: [
      for (final e in Experience.values) _option(title: e.label, sub: e.hint, selected: _exp == e, onTap: () => setState(() => _exp = e)),
      const SizedBox(height: 18),
      Text('ev.onb.activeTitle'.tr(), style: EvenlyText.heading),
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
      Text('ev.onb.daysTitle'.tr(), style: EvenlyText.heading),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var d = 1; d <= 7; d++) _DayToggle(label: weekdayShort(context, d), selected: _weekdays.contains(d), onTap: () => _toggleDay(d)),
        ],
      ),
      const SizedBox(height: 12),
      Text(
        _days < 2
            ? 'ev.onb.daysMin'.tr()
            : _days > 6
                ? 'ev.onb.daysMax'.tr()
                : 'ev.onb.daysPicked'.tr(args: ['$_days']),
        style: EvenlyText.bodyStrong.copyWith(color: _days < 2 || _days > 6 ? EvenlyColors.breath : EvenlyColors.move),
      ),
      const SizedBox(height: 8),
      Text((_goals.contains(Goal.buildMuscle) ? 'ev.onb.daysHintMuscle' : 'ev.onb.daysHint').tr(), style: EvenlyText.small),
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
      Text('ev.onb.prefTitle'.tr(), style: EvenlyText.heading),
      const SizedBox(height: 4),
      Text('ev.onb.prefSub'.tr(), style: EvenlyText.small),
      const SizedBox(height: 12),
      for (final p in MovementPreference.values)
        _option(title: p.label, sub: p.hint, selected: _prefs.contains(p), onTap: () => setState(() => _prefs.contains(p) ? _prefs.remove(p) : _prefs.add(p))),
    ],
  );

  /// Kalori tahmini için vücut bilgileri; kaydırıcılarla, klavyesiz.
  Widget _aboutYouStep() => _frame(
    title: 'ev.onb.aboutTitle'.tr(),
    sub: 'ev.onb.aboutSub'.tr(),
    children: [
      Text('ev.onb.sex'.tr(), style: EvenlyText.subheading),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final x in Sex.values) EvChip('ev.sex.${x.name}'.tr(), selected: _sex == x, onTap: () => setState(() => _sex = x))],
      ),
      const SizedBox(height: 22),
      _MetricField(label: 'ev.onb.age'.tr(), value: _age, unit: 'ev.onb.ageUnit'.tr(), min: 16, max: 100, onChanged: (v) => setState(() => _age = v)),
      _MetricField(label: 'ev.onb.height'.tr(), value: _height, unit: 'cm', min: 120, max: 230, onChanged: (v) => setState(() => _height = v)),
      _MetricField(label: 'ev.onb.weight'.tr(), value: _weight, unit: 'kg', min: 35, max: 180, onChanged: (v) => setState(() => _weight = v)),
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
            child: Text('ev.onb.targetHint'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.breath)),
          ),
        ),
    ],
  );

  Widget _safetyStep() => _frame(
    title: 'ev.onb.safetyTitle'.tr(),
    children: [
      EvCard(
        color: EvenlyColors.surfaceBreath,
        borderColor: EvenlyColors.breath.withValues(alpha: 0.35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final k in ['ev.onb.safety1', 'ev.onb.safety2', 'ev.onb.safety3'])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded, color: EvenlyColors.breath, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(k.tr(), style: EvenlyText.body.copyWith(color: EvenlyColors.text))),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Text('ev.screen.title'.tr(), style: EvenlyText.subheading),
      const SizedBox(height: 4),
      Text('ev.screen.sub'.tr(), style: EvenlyText.small),
      const SizedBox(height: 8),
      for (final q in ScreeningQ.values)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: Text('ev.screen.q.${q.name}'.tr(), style: EvenlyText.body.copyWith(color: EvenlyColors.text))),
            const SizedBox(width: 8),
            EvChip('ev.screen.yes'.tr(),
                selected: _screenYes.contains(q),
                onTap: () => setState(() => _screenYes.contains(q) ? _screenYes.remove(q) : _screenYes.add(q))),
          ]),
        ),
      if (evaluateScreening(_screenYes) != ScreeningResult.clear) ...[
        const SizedBox(height: 10),
        EvCard(
          color: EvenlyColors.surfaceBreath,
          borderColor: EvenlyColors.breath.withValues(alpha: 0.35),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                evaluateScreening(_screenYes) == ScreeningResult.needsClearance ? 'ev.screen.needsClearance'.tr() : 'ev.screen.conservative'.tr(),
                style: EvenlyText.body.copyWith(color: EvenlyColors.text)),
            if (evaluateScreening(_screenYes) == ScreeningResult.needsClearance)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _cleared,
                onChanged: (v) => setState(() => _cleared = v ?? false),
                title: Text('ev.screen.cleared'.tr(), style: EvenlyText.small),
              ),
          ]),
        ),
      ],
    ],
  );

  /// Hedef kilo: varsayılan, mevcut kilonun %5'i kadar altı (sağlıklı ilk hedef).
  int get _targetKg => (_target ?? (_weight * 0.95).round()).clamp(_targetMin, _weight);
  int get _targetMin => (_weight * 0.7).round().clamp(35, _weight);

  void _toggleDay(int d) => setState(() {
        _daysTouched = true;
        _weekdays.contains(d) ? _weekdays.remove(d) : _weekdays.add(d);
        _weekdays.sort();
      });

  /// Yeni yolculuklar V2 ile kurulur: özet ekranı V2 planını gösterir.
  JourneyPlan get _plan => journeyEngineV2(context).planView(JourneyUser(
        goals: _goals,
        experience: _exp,
        activeDays: _active,
        minutes: _minutes,
        daysPerWeek: _days,
        equipment: Set.of(_eq),
        preferences: Set.of(_prefs),
        weightKg: _weight.toDouble(),
        targetWeightKg: _losing ? _targetKg.toDouble() : null,
      ), screening: _screening.name);

  /// Antrenman günlerinde hatırlatma: varsayılan açık; izin "Yolculuğa başla"da istenir.
  Widget _reminderCard() {
    final days = _weekdays.map((d) => weekdayShort(context, d)).join(', ');
    final time = MaterialLocalizations.of(context).formatTimeOfDay(_remindAt, alwaysUse24HourFormat: true);
    return EvCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      onTap: _remind
          ? () async {
              final t = await showTimePicker(context: context, initialTime: _remindAt);
              if (t != null && mounted) setState(() => _remindAt = t);
            }
          : null,
      child: Row(
        children: [
          const Icon(Icons.notifications_active_outlined, color: EvenlyColors.move),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.reminder.ask'.tr(), style: EvenlyText.bodyStrong),
                Text(_remind ? 'ev.reminder.askSub'.tr(args: [days, time]) : 'ev.reminder.off'.tr(), style: EvenlyText.small),
              ],
            ),
          ),
          Switch(value: _remind, activeColor: EvenlyColors.move, onChanged: (v) => setState(() => _remind = v)),
        ],
      ),
    );
  }

  Widget _readyStep() {
    final plan = _plan;
    final lang = evLang(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 24, EvenlySpace.page, 24),
      children: [
        EvFadeIn(child: Text('ev.journey.readyTitle'.tr(), style: EvenlyText.title)),
        const SizedBox(height: 8),
        EvFadeIn(delay: 80, child: Text('ev.journey.readySub'.tr(), style: EvenlyText.body)),
        const SizedBox(height: 22),
        EvFadeIn(delay: 160, child: JourneyOverview(plan: plan, weekdays: _weekdays)),
        const SizedBox(height: 14),
        EvFadeIn(
          delay: 240,
          child: EvMeta(
            Icons.flag_rounded,
            '${'ev.journey.firstStep'.tr()}: ${'ev.check.firstStep'.tr(args: [plan.dayTitle(0).of(lang)])}',
            color: EvenlyColors.textBody,
            maxLines: 2,
          ),
        ),
        if (_prefs.isNotEmpty || !_eq.contains(Equipment.none) || _eq.length > 1) ...[
          const SizedBox(height: 10),
          EvMeta(Icons.tune_rounded, 'ev.onb.adaptsNote'.tr(), color: EvenlyColors.textBody),
        ],
        const SizedBox(height: 22),
        EvFadeIn(delay: 280, child: Text('ev.gain.titleAhead'.tr(), style: EvenlyText.heading)),
        const SizedBox(height: 10),
        EvFadeIn(delay: 300, child: GainsTimelineCard(goals: List.of(_goals), showImprovement: false)),
        const SizedBox(height: 14),
        EvFadeIn(delay: 320, child: _reminderCard()),
        const SizedBox(height: 24),
        if (widget.root)
          // İlk açılış: sıradaki adım hesap ekranı.
          EvButton('ev.journey.begin'.tr(), icon: Icons.arrow_forward_rounded, onPressed: () => _finish(startNow: false))
        else ...[
          EvButton('ev.onb.firstSession'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => _finish(startNow: true)),
          const SizedBox(height: 10),
          EvButton('ev.onb.later'.tr(), kind: EvButtonKind.ghost, onPressed: () => _finish(startNow: false)),
        ],
      ],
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
          scale: selected ? 1.08 : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? EvenlyColors.move : EvenlyColors.surface,
              border: Border.all(color: selected ? EvenlyColors.move : EvenlyColors.line),
            ),
            child: Text(
              label,
              style: EvenlyText.caption.copyWith(color: selected ? EvenlyColors.onMove : EvenlyColors.text, fontWeight: FontWeight.w700),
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
      padding: const EdgeInsets.only(bottom: 14),
      child: EvCard(
        radius: EvenlySpace.radiusTile,
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: EvenlyText.bodyStrong)),
                IconButton(
                  onPressed: value > min ? () => onChanged(value - 1) : null,
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  color: EvenlyColors.move,
                  tooltip: '-1',
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 72),
                  child: Text('$value $unit', textAlign: TextAlign.center, style: EvenlyText.heading),
                ),
                IconButton(
                  onPressed: value < max ? () => onChanged(value + 1) : null,
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  color: EvenlyColors.move,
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
      ),
    );
  }
}

/// Seçilince kartı kısa bir esneme ile öne çıkarır.
class _Pop extends StatefulWidget {
  final bool selected;
  final Widget child;
  const _Pop({required this.selected, required this.child});

  @override
  State<_Pop> createState() => _PopState();
}

class _PopState extends State<_Pop> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  late final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0.97).chain(CurveTween(curve: Curves.easeOut)), weight: 35),
    TweenSequenceItem(tween: Tween<double>(begin: 0.97, end: 1).chain(CurveTween(curve: Curves.easeOutBack)), weight: 65),
  ]).animate(_c);

  @override
  void didUpdateWidget(_Pop old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected && !MediaQuery.of(context).disableAnimations) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: _scale, child: widget.child);
}

/// Adım açıklaması: koç görseli eklendiyse konuşma balonu, yoksa düz metin.
class _CoachSays extends StatelessWidget {
  final String text;
  const _CoachSays(this.text);

  @override
  Widget build(BuildContext context) {
    final plain = Text(text, style: EvenlyText.body);
    if (!EvCoachAvatar.available()) return plain;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EvCoachAvatar(size: 40, ring: EvenlyColors.move.withValues(alpha: 0.5), fallback: const SizedBox.shrink()),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              color: EvenlyColors.surfaceMove,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
                topLeft: Radius.circular(4),
              ),
              border: Border.all(color: EvenlyColors.move.withValues(alpha: 0.25)),
            ),
            child: Text(text, style: EvenlyText.body.copyWith(color: EvenlyColors.text)),
          ),
        ),
      ],
    );
  }
}

/// İlerleme çubuğunun altında, seçimlerle canlı şekillenen plan özeti.
class _PlanPreview extends StatelessWidget {
  final bool visible;
  final List<Goal> goals;
  final int days;
  final int minutes;
  final Set<Equipment> equipment;
  const _PlanPreview({required this.visible, required this.goals, required this.days, required this.minutes, required this.equipment});

  @override
  Widget build(BuildContext context) {
    final parts = <(IconData, String)>[
      for (final g in goals) (g.icon, ''), // hedefler yalnız simge: satır sığsın
      (Icons.calendar_today_rounded, 'ev.onb.previewDays'.tr(args: ['$days'])),
      (Icons.timer_outlined, minutesLabel(minutes)),
      if (!equipment.contains(Equipment.none)) (Icons.fitness_center_rounded, 'ev.onb.previewGear'.tr(args: ['${equipment.length}'])),
    ];
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: !visible
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 10, EvenlySpace.page, 0),
              child: Semantics(
                label: '${'ev.onb.previewLabel'.tr()}: ${[for (final g in goals) g.label, 'ev.onb.previewDays'.tr(args: ['$days']), minutesLabel(minutes)].join(', ')}',
                excludeSemantics: true,
                child: SizedBox(
                  height: 28,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: parts.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        return Center(child: Text('ev.onb.previewLabel'.tr().toUpperCase(), style: EvenlyText.overline.copyWith(color: EvenlyColors.move)));
                      }
                      final (icon, label) = parts[i - 1];
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (c, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: a, child: c)),
                        child: Container(
                          key: ValueKey('$i$label'),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(color: EvenlyColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: EvenlyColors.line)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 14, color: EvenlyColors.move),
                              if (label.isNotEmpty) ...[
                                const SizedBox(width: 5),
                                Text(label, style: EvenlyText.small.copyWith(color: EvenlyColors.text)),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}
