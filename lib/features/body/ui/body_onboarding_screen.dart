import 'dart:async' show unawaited;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/access/body_v2_access.dart' show FocusAccess;
import '../../../evenly/account/account_gate_screen.dart';
import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/onboarding/welcome_media.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../providers/user_preferences_provider.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../application/first_session.dart';
import '../domain/session_options.dart';
import '../domain/body_models.dart';
import '../domain/body_regions.dart' show HomeSupport;
import '../domain/journey.dart';
import '../domain/journey_v2/engine.dart' show JourneyUser;
import '../domain/journey_v2/focus.dart';
import 'reminder_widgets.dart' show refreshJourneyReminder;
import '../domain/journey_v2/screening.dart';
import 'body_common.dart';
import 'journey_v2_widgets.dart' show ScreeningQuestions, SeenToEnd, screeningConfirmLabel;
import '../../../core/analytics/analytics_service.dart';
import 'journey_widgets.dart';
import 'body_labels.dart';
import 'dumbbell_sheet.dart';
import 'focus/focus_step.dart';
import 'home_weights_form.dart';
import 'plan_ready_view.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Tanışma: karşılama, hedef, deneyim, süre ve gün, ekipman ve tercihler,
/// sağlık kontrolü, hazır plan. Boy, kilo, yaş ve cinsiyet burada sorulmaz
/// ([BodyInfoScreen], isteğe bağlı); hatırlatma izni ilk antrenmandan sonra istenir.
class BodyOnboardingScreen extends StatefulWidget {
  /// Uygulamanın ilk ekranı olarak açıldıysa (geri dönülecek sayfa yok):
  /// bitince sayfa kapatılmaz, uygulama girişi hesap ekranına geçer.
  final bool root;

  /// Oturum açık (hesap var ama planı yok): "Hesabım var" gösterilmez.
  final bool signedIn;

  /// Bitince yalnız açıldığı ekrana dönülür: orada yarım kalan seçim sürer.
  final bool returnAfter;
  const BodyOnboardingScreen({super.key, this.root = false, this.signedIn = false, this.returnAfter = false});

  @override
  State<BodyOnboardingScreen> createState() => _BodyOnboardingScreenState();
}

class _BodyOnboardingScreenState extends State<BodyOnboardingScreen> {
  /// Adımların Analytics adları; yalnız ekranın adı, cevap değil.
  /// Dambıl ya da halter seçilmediyse "Dambılın nasıl?" adımı yoktur; odak bölgesi yalnız kas
  /// geliştirmek ya da kilo vermek isteyene sorulur (K-63).
  List<String> get _stepIds => ['welcome', 'goal', 'experience', 'schedule', 'equipment', if (_hasWeights) 'home_weights', if (_asksFocus) 'focus', 'safety_check', 'plan'];
  int get _steps => _stepIds.length;
  bool get _hasWeights => _eq.contains(Equipment.dumbbell) || _eq.contains(Equipment.barbell);
  bool get _asksFocus => FocusAccess.on && asksFocus(_goals);
  late final _page = PageController(initialPage: _first);
  late int _i = _first;

  /// Düzenlemede karşılama ekranı atlanır.
  int get _first => _editing ? 1 : 0;

  final List<Goal> _goals = [];
  Experience? _exp;
  Sex? _sex;
  int? _active;
  /// Seçilmediyse hedefe göre önerilen süre.
  int? _picked;
  int get _suggested => suggestedMinutes(_goals.firstOrNull, _active);
  int get _minutes => _picked ?? _suggested;

  /// Seçilen antrenman günleri (1 = Pazartesi), sıralı.
  List<int> _weekdays = List.of(JourneyPlanner.defaultWeekdays(3));
  bool _daysTouched = false;
  int get _days => _weekdays.length;
  final Set<Equipment> _eq = {Equipment.none};
  /// Evdeki dambıl ve boş barın kilosu (0: bilmiyor); söylenmeden de geçilir.
  late HomeDumbbells _home;
  double? _bar;
  final Set<MovementPreference> _prefs = {};
  List<FocusRegion> _focus = const [];

  /// Uygunluk taraması: "evet" denen sorular. Cevaplar saklanmaz; yalnızca sonuç cihazda tutulur.
  final Set<ScreeningQ> _screenYes = {};
  bool _cleared = false;

  /// Sağlık sorularının tamamı ekrana geldi; gelmeden onaylanamaz.
  bool _screenSeen = false;

  ScreeningResult get _screening {
    final r = evaluateScreening(_screenYes);
    return r == ScreeningResult.needsClearance && _cleared ? ScreeningResult.cleared : r;
  }

  /// Mevcut planı düzenleme: üçüncü hedef ve günlerin tek tek seçimi burada.
  late final bool _editing;
  int get _maxGoals => _editing ? 3 : 2;

  PlanReadyData? _ready;
  BodyContent? _content;

  @override
  void initState() {
    super.initState();
    final p = context.read<BodyProfile>();
    _editing = p.onboardingDone;
    _sex = p.sex;
    _home = HomeDumbbells(owned: p.dumbbells ?? usedDumbbells(context), range: p.dumbbellRange, count: p.dumbbellCount);
    _bar = p.barKg;
    _log(_first);
    if (p.onboardingDone) {
      _goals.addAll(p.goals);
      _exp = p.experience;
      _active = p.activeDays;
      _picked = p.minutes;
      _weekdays = List.of(p.weekdays);
      _daysTouched = true;
      _eq
        ..clear()
        ..addAll(p.equipment);
      _prefs.addAll(p.preferences);
      _focus = List.of(p.focus);
    }
  }

  @override
  void dispose() {
    _content?.removeListener(_contentChanged);
    _safetyScroll.dispose();
    _page.dispose();
    super.dispose();
  }

  bool get _canNext => switch (_stepIds[_i]) {
    'goal' => _goals.isNotEmpty,
    'experience' => _exp != null && _active != null,
    'schedule' => _days >= 2 && _days <= 6,
    'home_weights' => !_eq.contains(Equipment.dumbbell) || _home.adjustable == null || _home.valid,
    'safety_check' => _screenSeen,
    _ => true,
  };

  int get _daysBefore => context.read<BodyProfile>().daysPerWeek.clamp(2, 6);

  /// Düzenlemede ana hedef aynıysa yolculuk kaldığı haftadan sürer; süre, gün,
  /// ekipman ya da tercih değiştirmek ilerlemeyi sıfırlamaz.
  bool get _keepsJourney {
    final progress = context.read<BodyProgress>();
    return _editing && progress.onJourney && progress.journeyIsV2 && !_mainGoalChanged;
  }

  bool get _mainGoalChanged {
    final before = context.read<BodyProfile>().goals;
    return before.isNotEmpty && _goals.isNotEmpty && before.first != _goals.first;
  }

  /// Plan, hareket içeriği yüklenmeden kurulmaz: yoksa 0 hareketlik bir seans
  /// gösterilir. İçerik gelince kurulur; o zamana kadar başlatma düğmesi kapalıdır.
  void _buildReady() {
    final content = _content ??= context.read<BodyContent>();
    content.removeListener(_contentChanged);
    if (!content.isLoaded) {
      _ready = null;
      content.addListener(_contentChanged);
      return;
    }
    final progress = context.read<BodyProgress>();
    _ready = PlanReadyData.of(
      context,
      user: _user,
      screening: _screening,
      weekdays: List.of(_weekdays),
      index: _keepsJourney ? BodyProgress.indexAfterEdit(progress.journeyIndex, oldDays: _daysBefore, newDays: _days) : 0,
      restarts: _editing && _mainGoalChanged && progress.journeyIndex > 0,
    );
  }

  void _contentChanged() {
    if (!mounted || !context.read<BodyContent>().isLoaded) return;
    setState(_buildReady);
  }

  void _go(int i) {
    // Kas hedefinde varsayılan 4 gün (kullanıcı seçmediyse).
    if (!_daysTouched && _goals.contains(Goal.buildMuscle) && _days == 3) _weekdays = List.of(JourneyPlanner.defaultWeekdays(4));
    final back = i < _i;
    if (i == _steps - 1) _buildReady();
    setState(() => _i = i);
    _log(i, back: back);
    if (i == _steps - 1) _event('onboarding_plan_ready');
    if (evReduceMotion(context)) {
      _page.jumpToPage(i);
    } else {
      _page.animateToPage(i, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  /// Tanışma hunisi: yalnız adım ve yön. Cevaplar, sağlık sonucu ve planın
  /// içeriği hiçbir olayda gönderilmez.
  void _log(int i, {bool back = false}) =>
      _event('onboarding_step', {'step': i + 1, 'of': _steps, 'step_id': _stepIds[i], 'dir': back ? 'back' : 'forward'});

  void _event(String name, [Map<String, Object>? params]) {
    if (widget.root) AnalyticsService.instance.logEvent(name, params ?? const {});
  }

  Future<void> _finish({required bool startNow}) async {
    _event('onboarding_complete', {'start_now': startNow ? 1 : 0});
    final profile = context.read<BodyProfile>();
    final progress = context.read<BodyProgress>();
    final keeps = _keepsJourney, daysBefore = _daysBefore;
    profile
      ..goals = List.of(_goals)
      ..experience = _exp!
      ..activeDays = _active!
      ..minutes = _minutes
      ..daysPerWeek = _days
      ..trainingDays = List.of(_weekdays)
      ..equipment = Set.of(_eq)
      ..preferences = Set.of(_prefs)
      ..focus = _asksFocus ? List.of(_focus) : profile.focus
      ..barKg = _bar;
    if (_eq.contains(Equipment.dumbbell) && _home.adjustable != null) {
      profile
        ..dumbbells = _home.loads
        ..dumbbellRange = _home.range;
    }
    if (_asksFocus && _sex != null && _sex != profile.sex) await profile.setMetrics(sex: _sex);
    // Herkes kişisel yolculuğuyla başlar; hazır programlar kütüphanede kalır.
    await (keeps ? progress.continueJourney(oldDays: daysBefore, newDays: _days) : progress.startJourney());
    await progress.setScreening(_screening.name);
    if (!mounted) return;
    // Ana ekran "tanışma bitti" kaydıyla hemen kurulur ve ilk antrenman
    // isteğini o an okur: istek ve yolculuk ondan önce hazır olmalı.
    if (widget.root) {
      // Kayıttan sonra bu ekran kapanmış olabilir: sağlayıcı önceden alınır.
      final prefs = context.read<UserPreferencesProvider>();
      FirstSession.openOnHome = startNow;
      profile.onboardingDone = true;
      await profile.save();
      await prefs.setIsFirstLaunch(false);
      return;
    }
    profile.onboardingDone = true;
    await profile.save();
    if (!mounted) return;
    unawaited(refreshJourneyReminder(context));
    final nav = Navigator.of(context);
    nav.pop();
    if (startNow) openJourneySession(nav.context);
  }

  @override
  Widget build(BuildContext context) {
    final last = _i == _steps - 1;
    // Geri: önce bir önceki adım (cevaplar durur), ilk adımda sayfa.
    return PopScope(
      canPop: _i == _first,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _go(_i - 1);
      },
      child: EvPage(
        title: '',
        behindBar: true,
        showBack: !widget.root || _i > 0,
        actions: [
          if (_i > 0 && !last)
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
                  _i == 0 || last
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                        padding: EdgeInsets.fromLTRB(EvenlySpace.page, MediaQuery.paddingOf(context).top + EvPage.barHeight, EvenlySpace.page, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            GlassTrack(value: _i / (_steps - 1)),
                            if (_i >= 3 && _stepIds[_i] != 'focus') _PlanPreview(goals: _goals, days: _days, minutes: _minutes, equipment: _eq),
                          ],
                        ),
                      ),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _intro(),
                  _goalsStep(),
                  _experienceStep(),
                  _timeStep(),
                  _gearStep(),
                  if (_hasWeights) _weightsStep(),
                  if (_asksFocus)
                    FocusStep(
                      selected: _focus,
                      onChanged: (v) => setState(() => _focus = v),
                      user: (f) => _userWith(f),
                      figure: FigureKind.of(_sex),
                    ),
                  _safetyStep(),
                  _ready == null
                      ? (last ? const Center(child: CircularProgressIndicator(color: EvenlyColors.move)) : const SizedBox.shrink())
                      : PlanReadyView(data: _ready!),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nextButton() =>
      widget.root && _i == 0 && !widget.signedIn
          ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_forwardButton(), const SizedBox(height: 4), EvTextButton('ev.onb.haveAccount'.tr(), onPressed: _login)],
          )
          : _forwardButton();

  /// Mevcut hesap: tanışma soruları doldurulmadan giriş. Plan hesaptan gelir.
  void _login() {
    _event('onboarding_existing_account');
    Navigator.of(context).push(EvPageRoute(builder: (_) => const AccountGateScreen(login: true)));
  }

  Widget _forwardButton() => EvButton(
    switch (_stepIds[_i]) {
      'welcome' => 'ev.onb.makePlan'.tr(),
      'safety_check' => screeningConfirmLabel(_screenYes),
      'focus' when _focus.isEmpty => 'ev.focus.balanced'.tr(),
      _ => 'ev.common.continue'.tr(),
    },
    onPressed: _canNext ? () => _go(_i + 1) : null,
  );

  Widget _finishButtons() {
    final blocked = _ready?.blocked ?? _screening.blocksSessions;
    // Plan kurulmadan (içerik yükleniyor) hiçbir düğme çalışmaz.
    final ready = _ready != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Güvenlik kontrolü engelliyorsa antrenman düğmesi hiç çıkmaz.
        if (widget.returnAfter)
          EvButton('ev.common.continue'.tr(), onPressed: ready ? () => _finish(startNow: false) : null)
        else if (blocked)
          EvButton('ev.plan.open'.tr(), onPressed: ready ? () => _finish(startNow: false) : null)
        else if (_editing)
          EvButton('ev.onb.saveEdit'.tr(), onPressed: ready ? () => _finish(startNow: false) : null)
        else
          EvButton('ev.plan.start'.tr(), icon: Icons.play_arrow_rounded, onPressed: ready ? () => _finish(startNow: true) : null),
        const SizedBox(height: 4),
        EvTextButton('ev.plan.full'.tr(), onPressed: ready ? _openFullPlan : null),
        if (!widget.root && !widget.returnAfter && !blocked && !_editing) EvTextButton('ev.onb.later'.tr(), onPressed: () => _finish(startNow: false)),
      ],
    );
  }

  void _openFullPlan() {
    final d = _ready;
    if (d == null) return;
    _event('onboarding_plan_full');
    Navigator.of(context).push(EvPageRoute(builder: (_) => FullPlanScreen(data: d)));
  }

  Widget _frame({required String title, String? sub, required List<Widget> children, ScrollController? controller}) => ListView(
    controller: controller,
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

  Widget _intro() {
    // Altta az yer kalan ekranda metin fotoğrafın koyu alanına sığsın diye küçülür.
    final short = MediaQuery.sizeOf(context).height - WelcomeMedia.textFrom(context) < 490;
    final tiny = MediaQuery.sizeOf(context).height < 700;
    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned(top: 0, left: 0, right: 0, child: WelcomeMedia()),
        // Metin düğmelerin hemen üstünde durur; sığmazsa kaydırılır.
        LayoutBuilder(
          builder:
              (context, c) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(EvenlySpace.page, WelcomeMedia.textFrom(context), EvenlySpace.page, tiny ? 10 : 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset('assets/evenly/brand/mark.png', width: 26, height: 26, excludeFromSemantics: true),
                            const SizedBox(width: 8),
                            Text('Evenly', style: GlassType.strong(17)),
                          ],
                        ),
                        SizedBox(height: short ? 6 : 12),
                        Semantics(header: true, child: WordText('ev.onb.hello'.tr(), style: GlassType.hero.copyWith(fontSize: short ? 27 : 36, height: 1.1))),
                        SizedBox(height: short ? 6 : 12),
                        Text('ev.onb.helloSub'.tr(), style: GlassType.body.copyWith(fontSize: tiny ? 14 : (short ? 15 : 17), color: EvenlyColors.text)),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ],
    );
  }

  Widget _goalsStep() => _frame(
    title: 'ev.onb.goalsTitle'.tr(),
    sub: (_editing ? 'ev.onb.goalsSubEdit' : 'ev.onb.goalsSub').tr(),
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
          } else if (_goals.length < _maxGoals) {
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
      // Odak ekranındaki figür buna göre kadın ya da erkektir; söylenmeden de geçilir (K-64).
      if (_asksFocus) ...[
        const SizedBox(height: 28),
        Text('ev.onb.sex'.tr(), style: GlassType.section),
        const SizedBox(height: 4),
        Text('ev.onb.sexWhy'.tr(), style: GlassType.soft),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final x in Sex.values) EvChip('ev.sex.${x.name}'.tr(), selected: _sex == x, onTap: () => setState(() => _sex = x))],
        ),
      ],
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
          for (final m in const [10, 15, 20, 30, 45]) EvChip(minutesLabel(m), selected: _minutes == m, onTap: () => setState(() => _picked = m)),
        ],
      ),
      const SizedBox(height: 12),
      Text('ev.onb.timeTip'.tr(args: [minutesLabel(_suggested)]), style: GlassType.soft),
      const SizedBox(height: 28),
      Text((_editing ? 'ev.onb.daysTitle' : 'ev.onb.daysCount').tr(), style: GlassType.section),
      const SizedBox(height: 12),
      if (_editing) ...[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var d = 1; d <= 7; d++)
              Expanded(
                child: Center(child: _DayToggle(label: weekdayShort(context, d), selected: _weekdays.contains(d), onTap: () => _toggleDay(d))),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          _days < 2
              ? 'ev.onb.daysMin'.tr()
              : _days > 6
              ? 'ev.onb.daysMax'.tr()
              : countText('ev.onb.daysPicked', _days),
          style: GlassType.strong(16).copyWith(color: _days < 2 || _days > 6 ? GlassColors.amber : GlassColors.mintText),
        ),
      ] else ...[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var n = 2; n <= 6; n++)
              EvChip(
                countText('ev.onb.daysN', n),
                selected: _days == n,
                onTap:
                    () => setState(() {
                      _daysTouched = true;
                      _weekdays = List.of(JourneyPlanner.defaultWeekdays(n));
                    }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text('ev.onb.daysSuggest'.tr(args: [_weekdays.map((d) => weekdayShort(context, d)).join(', ')]), style: GlassType.body),
      ],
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

  /// Evdeki ağırlıklar kendi adımında: iki kutu ve büyük bir sayı. Halter varsa boş barı.
  Widget _weightsStep() {
    final lang = evLang(context), dumbbell = _eq.contains(Equipment.dumbbell), bar = _eq.contains(Equipment.barbell);
    final bars = BarChips(value: _bar, lang: lang, onChanged: (kg) => setState(() => _bar = kg));
    return _frame(
      title: (dumbbell ? 'ev.home.title' : 'ev.home.bar').tr(),
      sub: (dumbbell ? 'ev.home.sub' : 'ev.home.barSub').tr(),
      children: [
        if (dumbbell) HomeDumbbellForm(value: _home, lang: lang, onChanged: () => setState(() {})),
        if (dumbbell && bar) ...[
          const SizedBox(height: 34),
          WordText('ev.home.bar'.tr(), style: GlassType.section),
          const SizedBox(height: 4),
          Text('ev.home.barSub'.tr(), style: GlassType.soft),
          const SizedBox(height: 12),
        ],
        if (bar) bars,
      ],
    );
  }

  /// Sağlık soruları uzun: sona inilmediyse altta "aşağıda başka sorular var"
  /// ipucu durur; dokununca liste aşağı kayar.
  final _safetyScroll = ScrollController();

  void _scrollSafety() {
    if (!_safetyScroll.hasClients) return;
    final p = _safetyScroll.position;
    final to = (p.pixels + p.viewportDimension * 0.8).clamp(0.0, p.maxScrollExtent);
    evReduceMotion(context) ? _safetyScroll.jumpTo(to) : _safetyScroll.animateTo(to, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  Widget _safetyStep() => Stack(
    children: [
      Positioned.fill(child: SeenToEnd(
    onEnd: () {
      if (mounted && !_screenSeen) setState(() => _screenSeen = true);
    },
    child: _frame(
      controller: _safetyScroll,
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
      )),
      if (!_screenSeen)
        Positioned(
          left: 20,
          right: 20,
          bottom: 10,
          child: Center(
            child: Semantics(
              button: true,
              child: GlassTouch(
                borderRadius: BorderRadius.circular(22),
                onTap: _scrollSafety,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(color: EvenlyColors.surface.withValues(alpha: 0.94), borderRadius: BorderRadius.circular(22), border: Border.all(color: GlassColors.mint.withValues(alpha: 0.5))),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Text('ev.onb.moreBelow'.tr(), style: GlassType.strong(15).copyWith(color: EvenlyColors.text), textAlign: TextAlign.center)),
                      const SizedBox(width: 6),
                      const Icon(Icons.keyboard_arrow_down_rounded, color: GlassColors.mint, size: 22),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );

  void _toggleDay(int d) => setState(() {
    _daysTouched = true;
    _weekdays.contains(d) ? _weekdays.remove(d) : _weekdays.add(d);
    _weekdays.sort();
  });

  /// Motorun göreceği kullanıcı. Kilo ve hedef kilo yalnız daha önce kaydedildiyse vardır.
  JourneyUser get _user => _userWith(_asksFocus ? _focus : const []);

  JourneyUser _userWith(List<FocusRegion> focus) {
    final p = context.read<BodyProfile>();
    return JourneyUser(
      goals: List.of(_goals),
      experience: _exp!,
      activeDays: _active!,
      minutes: _minutes,
      daysPerWeek: _days,
      equipment: Set.of(_eq),
      preferences: Set.of(_prefs),
      weightKg: p.weightKg,
      targetWeightKg: p.targetWeightKg,
      noTowel: p.noSupports.contains(HomeSupport.towel),
      focus: focus,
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
      countText('ev.onb.previewDays', days),
      minutesLabel(minutes),
      if (!equipment.contains(Equipment.none)) countText('ev.onb.previewGear', equipment.length),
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
