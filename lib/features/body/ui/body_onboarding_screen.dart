import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/assets/evenly_assets.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../providers/user_preferences_provider.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import 'body_common.dart';
import 'body_labels.dart';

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
  static const _steps = 9;
  static const _aboutStep = 6;
  static const _safetyStepIndex = 7;
  final _page = PageController();
  int _i = 0;

  final List<Goal> _goals = [];
  Experience _exp = Experience.newcomer;
  int _active = 0;
  int _minutes = 10;
  int _days = 3;
  final Set<Equipment> _eq = {Equipment.none};
  final Set<MovementPreference> _prefs = {};
  Sex? _sex;
  int _age = 30;
  int _height = 168;
  int _weight = 70;

  @override
  void initState() {
    super.initState();
    final p = context.read<BodyProfile>();
    if (p.onboardingDone) {
      _goals.addAll(p.goals);
      _exp = p.experience;
      _active = p.activeDays;
      _minutes = p.minutes;
      _days = p.daysPerWeek;
      _eq
        ..clear()
        ..addAll(p.equipment);
      _prefs.addAll(p.preferences);
    }
    _sex = p.sex;
    if (p.age != null) _age = p.age!.clamp(16, 100);
    if (p.heightCm != null) _height = p.heightCm!;
    if (p.weightKg != null) _weight = p.weightKg!.round();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  bool get _canNext => switch (_i) { 1 => _goals.isNotEmpty, _aboutStep => _sex != null, _ => true };

  void _go(int i) {
    setState(() => _i = i);
    _page.animateToPage(i, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  Future<void> _finish({required bool startNow}) async {
    final profile = context.read<BodyProfile>();
    final progress = context.read<BodyProgress>();
    final content = context.read<BodyContent>();
    profile
      ..goals = List.of(_goals)
      ..experience = _exp
      ..activeDays = _active
      ..minutes = _minutes
      ..daysPerWeek = _days
      ..equipment = Set.of(_eq)
      ..preferences = Set.of(_prefs)
      ..onboardingDone = true;
    await profile.save();
    if (_sex != null) {
      await profile.setMetrics(weightKg: _weight.toDouble(), heightCm: _height, age: _age, sex: _sex!);
    }
    final rec = content.recommend(goals: _goals, experience: _exp, minutes: _minutes);
    if (rec != null && rec.isPlan) await progress.startProgram(rec.id);
    if (!mounted) return;
    if (widget.root) {
      await context.read<UserPreferencesProvider>().setIsFirstLaunch(false);
      return;
    }
    final nav = Navigator.of(context);
    nav.pop();
    if (startNow && rec != null) openSession(nav.context, rec, progress.completedFor(rec.id).clamp(0, rec.totalSessions - 1));
  }

  @override
  Widget build(BuildContext context) {
    return EvPage(
      title: '',
      showBack: !widget.root,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Text('${_i + 1}/$_steps', style: EvenlyText.caption),
        ),
      ],
      bottom: _i == _steps - 1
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
            child: EvProgressBar((_i + 1) / _steps, height: 4),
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
                _equipmentStep(),
                _prefsStep(),
                _aboutYouStep(),
                _safetyStep(),
                _readyStep(),
              ],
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
        if (sub != null) ...[const SizedBox(height: 8), Text(sub, style: EvenlyText.body)],
        const SizedBox(height: 22),
        ...children,
      ],
    );
  }

  Widget _option(
      {required String title, String? sub, IconData? icon, AssetSlot? image, required bool selected, required VoidCallback onTap, String? badge}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        button: true,
        child: EvCard(
          onTap: onTap,
          radius: EvenlySpace.radiusTile,
          padding: EdgeInsets.symmetric(horizontal: image != null ? 10 : 16, vertical: image != null ? 10 : 14),
          color: selected ? EvenlyColors.move.withValues(alpha: 0.14) : EvenlyColors.surface,
          borderColor: selected ? EvenlyColors.move : EvenlyColors.line,
          child: Row(
            children: [
              if (image != null) ...[
                SizedBox(
                  width: 68,
                  height: 68,
                  child: EvArt(image, fallbackIcon: icon, radius: BorderRadius.circular(14)),
                ),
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
                Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                    color: selected ? EvenlyColors.move : EvenlyColors.textFaint),
            ],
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
          child: EvArt(EvenlyAssets.onboardingHero,
              fallbackIcon: Icons.directions_run_rounded, radius: BorderRadius.circular(EvenlySpace.radiusCard)),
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
        const SizedBox(height: 8),
        Text('ev.onb.time'.tr(), style: EvenlyText.small),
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
              onTap: () => setState(() {
                if (_goals.contains(g)) {
                  _goals.remove(g);
                } else if (_goals.length < 3) {
                  _goals.add(g);
                }
              }),
            ),
          if (_goals.contains(Goal.loseWeight)) Text('ev.body.weightNote'.tr(), style: EvenlyText.small),
        ],
      );

  Widget _experienceStep() => _frame(
        title: 'ev.onb.expTitle'.tr(),
        children: [
          for (final e in Experience.values)
            _option(title: e.label, sub: e.hint, selected: _exp == e, onTap: () => setState(() => _exp = e)),
          const SizedBox(height: 18),
          Text('ev.onb.activeTitle'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in const [0, 1, 3])
                EvChip('ev.onb.active$d'.tr(), selected: _active == d, onTap: () => setState(() => _active = d)),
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
              for (final m in const [5, 10, 15, 20, 30])
                EvChip(minutesLabel(m), selected: _minutes == m, onTap: () => setState(() => _minutes = m)),
            ],
          ),
          const SizedBox(height: 28),
          Text('ev.onb.daysTitle'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in const [2, 3, 4, 5, 6])
                EvChip('ev.onb.daysN'.tr(args: ['$d']), selected: _days == d, onTap: () => setState(() => _days = d)),
            ],
          ),
          const SizedBox(height: 14),
          Text('ev.onb.daysHint'.tr(), style: EvenlyText.small),
        ],
      );

  Widget _equipmentStep() => _frame(
        title: 'ev.onb.eqTitle'.tr(),
        sub: 'ev.onb.eqSub'.tr(),
        children: [
          for (final e in Equipment.values.where((e) => e != Equipment.wall))
            _option(
              title: e.label,
              icon: e.icon,
              selected: _eq.contains(e),
              onTap: () => setState(() {
                if (e == Equipment.none) {
                  _eq
                    ..clear()
                    ..add(Equipment.none);
                } else {
                  _eq.remove(Equipment.none);
                  _eq.contains(e) ? _eq.remove(e) : _eq.add(e);
                  if (_eq.isEmpty) _eq.add(Equipment.none);
                }
              }),
            ),
        ],
      );

  Widget _prefsStep() => _frame(
        title: 'ev.onb.prefTitle'.tr(),
        sub: 'ev.onb.prefSub'.tr(),
        children: [
          for (final p in MovementPreference.values)
            _option(
              title: p.label,
              sub: p.hint,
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
          Text('ev.onb.sex'.tr(), style: EvenlyText.subheading),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in Sex.values)
                EvChip('ev.sex.${x.name}'.tr(), selected: _sex == x, onTap: () => setState(() => _sex = x)),
            ],
          ),
          const SizedBox(height: 22),
          _MetricField(label: 'ev.onb.age'.tr(), value: _age, unit: 'ev.onb.ageUnit'.tr(), min: 16, max: 100, onChanged: (v) => setState(() => _age = v)),
          _MetricField(label: 'ev.onb.height'.tr(), value: _height, unit: 'cm', min: 120, max: 230, onChanged: (v) => setState(() => _height = v)),
          _MetricField(label: 'ev.onb.weight'.tr(), value: _weight, unit: 'kg', min: 35, max: 180, onChanged: (v) => setState(() => _weight = v)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lock_outline_rounded, color: EvenlyColors.textMuted, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text('ev.onb.aboutPrivacy'.tr(), style: EvenlyText.small)),
            ],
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
        ],
      );

  Widget _readyStep() {
    final content = context.watch<BodyContent>();
    final rec = content.isLoaded ? content.recommend(goals: _goals, experience: _exp, minutes: _minutes) : null;
    final lang = evLang(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 24, EvenlySpace.page, 24),
      children: [
        Text('ev.onb.readyTitle'.tr(), style: EvenlyText.title),
        const SizedBox(height: 8),
        Text('ev.onb.readySub'.tr(), style: EvenlyText.body),
        const SizedBox(height: 22),
        if (rec != null)
          EvCard(
            color: EvenlyColors.surfaceMove,
            borderColor: EvenlyColors.move.withValues(alpha: 0.35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.onb.recommended'.tr().toUpperCase(), style: EvenlyText.overline),
                const SizedBox(height: 8),
                Text(rec.name.of(lang), style: EvenlyText.heading),
                const SizedBox(height: 4),
                Text(rec.tagline.of(lang), style: EvenlyText.caption),
                const SizedBox(height: 12),
                Wrap(spacing: 12, runSpacing: 4, children: [
                  if (rec.isPlan) EvMeta(Icons.calendar_today_rounded, 'ev.unit.weeks'.tr(args: ['${rec.weeks}'])),
                  if (rec.isPlan) EvMeta(Icons.repeat_rounded, 'ev.plan.perWeekN'.tr(args: ['${rec.sessionsPerWeek}'])),
                  EvMeta(Icons.signal_cellular_alt_rounded, levelLabel(rec.level)),
                ]),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [for (final g in rec.goals) EvTag(g.label)]),
              ],
            ),
          ),
        if (_prefs.isNotEmpty || !_eq.contains(Equipment.none) || _eq.length > 1) ...[
          const SizedBox(height: 14),
          EvMeta(Icons.tune_rounded, 'ev.onb.adaptsNote'.tr(), color: EvenlyColors.textBody),
        ],
        const SizedBox(height: 28),
        if (widget.root)
          // İlk açılış: sıradaki adım hesap ekranı.
          EvButton('ev.common.continue'.tr(), icon: Icons.arrow_forward_rounded, onPressed: () => _finish(startNow: false))
        else ...[
          EvButton('ev.onb.firstSession'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => _finish(startNow: true)),
          const SizedBox(height: 10),
          EvButton('ev.onb.later'.tr(), kind: EvButtonKind.ghost, onPressed: () => _finish(startNow: false)),
        ],
      ],
    );
  }
}

/// Etiket, büyük değer, -/+ düğmeleri ve kaydırıcı.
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
            Slider(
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
          ],
        ),
      ),
    );
  }
}
