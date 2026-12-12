import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/access/evenly_access.dart';
import '../../../evenly/access/free_tier.dart';
import '../../../evenly/premium/intro_paywall.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/energy.dart';
import '../domain/body_models.dart';
import '../domain/session_builder.dart';
import 'body_common.dart';
import 'body_labels.dart';
import '../domain/journey_v2/clinical_rules.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/readiness.dart';
import '../domain/journey_v2/screening.dart';
import '../domain/journey_v2/swap.dart';
import 'journey_v2_widgets.dart';
import 'session_player_screen.dart';

/// Seans önizleme: süre seçimi (kısa / standart / uzun), uyarlama bilgisi ve
/// hareket listesi. Süre etikete yazılmaz, kurulan seanstan hesaplanır.
class SessionPreviewScreen extends StatefulWidget {
  final Program? program;
  final int sessionIndex;
  const SessionPreviewScreen({super.key, required Program this.program, required this.sessionIndex});

  /// Hedef Yolculuğu'nun sıradaki seansı.
  const SessionPreviewScreen.journey({super.key})
      : program = null,
        sessionIndex = 0;

  bool get isJourney => program == null;

  @override
  State<SessionPreviewScreen> createState() => _SessionPreviewScreenState();
}

class _SessionPreviewScreenState extends State<SessionPreviewScreen> {
  SessionLength _length = SessionLength.standard;

  // ── V2 yolculuk: günün uyarlaması ve bugünlük değişiklikler ──
  Readiness _today = Readiness.normal;

  /// (yuva ya da hareket id, yeni hareket id; null = bugün atla)
  final List<(String, String?)> _ops = [];

  /// "Başla"ya basıldı: geri dönüş değil, tanıtım premium ekranı gösterilmez.
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    if (widget.isJourney) IntroPaywall.markPlanSeen();
  }

  /// Kişisel programını görüp seansa başlamadan dönen kullanıcıya tanıtım
  /// premium ekranı bir kez (seansın ortasında ya da sonunda değil).
  void _onPop(bool didPop) {
    if (!didPop || _starting || !widget.isJourney) return;
    final nav = Navigator.of(context);
    Future.microtask(() => IntroPaywall.maybeShow(nav.context));
  }

  Readiness _todayFor(SessionLength l) => _today.copyWith(minutes: lengthMinutes(context.read<BodyProfile>().minutes, l));

  List<SwapOption> _alternatives(JourneySession s, String from, Readiness today, {bool afterDiscomfort = false}) {
    final progress = context.read<BodyProgress>();
    return journeyEngineV2(context).alternatives(journeyUserOf(context.read<BodyProfile>()), progress.journeyHistory(), s, progress.journeyIndex, from,
        today: today, afterDiscomfort: afterDiscomfort);
  }

  String? _idAt(JourneySession s, String key) {
    for (final i in s.info) {
      if (i.slot == key) return i.exerciseId;
    }
    return s.built.items.any((i) => i.exercise.id == key) ? key : null;
  }

  JourneySession _v2For(SessionLength l) {
    final today = _todayFor(l);
    var s = buildJourneyV2(context, today: today);
    for (final (key, to) in _ops) {
      final from = _idAt(s, key);
      if (from == null) continue;
      if (to == null) {
        s = removeFromSession(s, from);
        continue;
      }
      final o = _alternatives(s, from, today).where((x) => x.exercise.id == to).firstOrNull;
      if (o != null) s = applySwap(s, from, o, limitSeconds: (today.minutes ?? 0) * 60 + ClinicalRules.durationGraceSeconds);
    }
    return s;
  }

  Future<void> _swap(JourneySession s, BuiltItem it) async {
    final progress = context.read<BodyProgress>();
    final options = _alternatives(s, it.exercise.id, _todayFor(_length));
    final c = await showSwapSheet(context, from: it.exercise, options: options);
    if (c == null || !mounted) return;
    final key = s.infoFor(it.exercise.id)?.slot ?? it.exercise.id;
    if (c.reset) {
      await progress.setExercisePrefs(resetPrefs(DateTime.now()));
      setState(_ops.clear);
      return;
    }
    if (c.skip) {
      setState(() => _ops.add((key, null)));
      return;
    }
    final o = c.option!;
    if (c.scope != SwapScope.today) {
      await progress.setExercisePrefs(prefsAfterSwap(progress.exercisePrefs, it.exercise, o.exercise, c.scope, DateTime.now()));
    }
    setState(() => _ops.add((key, o.exercise.id)));
  }

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final p = widget.program;
    final progress = context.watch<BodyProgress>();
    final v2 = p == null && progress.journeyIsV2;
    final v2Sessions = v2 ? {for (final l in SessionLength.values) l: _v2For(l)} : null;
    final sessions = {
      for (final l in SessionLength.values)
        l: v2Sessions != null
            ? v2Sessions[l]!.built
            : (p == null ? buildJourneySession(context, length: l) : buildFor(context, p, widget.sessionIndex, length: l))
    };
    final s = sessions[_length]!;
    final js = v2Sessions?[_length];
    final blocked = js?.blockedReason == 'screening' || js?.blockedReason == 'screeningMissing';
    final step = progress.intensityFor(p?.id ?? BodyProgress.journeyId);
    final plan = p == null ? journeyPlan(context) : null;
    final pos = plan == null ? null : journeyPosition(context, plan);
    final premium = context.watch<EvenlyAccess>().isPremium;
    // Ön izleme ücretsiz; kilit yalnız "Başla"da.
    final locked = p == null ? !journeySessionOpen(context) : !programSessionOpen(context, p);
    final source = p == null ? 'journey' : 'program';
    final coachText = !premium && SessionPlayerScreen.coachAvailable(s) ? coachAllowanceText(context, context.watch<CoachAccess>(), false) : null;
    final levelChanges = js == null ? const <ItemInfo>[] : js.info.where((i) => i.levelChange != 0).toList();
    return PopScope(
      onPopInvokedWithResult: (didPop, _) => _onPop(didPop),
      child: EvPage(
      title: p?.name.of(lang) ?? 'ev.journey.title'.tr(),
      bottom: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (locked)
          EvButton('ev.pay.unlockStart'.tr(), icon: Icons.lock_open_rounded, onPressed: s.items.isEmpty ? null : () => showEvenlyPremium(context, source: source))
        else
        EvButton(
          'ev.player.start'.tr(),
          icon: SessionPlayerScreen.coachAvailable(s) ? Icons.videocam_rounded : Icons.play_arrow_rounded,
          kind: SessionPlayerScreen.coachAvailable(s) ? EvButtonKind.coach : EvButtonKind.primary,
          onPressed: s.items.isEmpty
              ? null
              : () async {
                  final nav = Navigator.of(context);
                  _starting = true;
                  final coach = await SessionPlayerScreen.wantsCoach(context, s);
                  nav.pushReplacement(EvPageRoute(
                      builder: (_) => SessionPlayerScreen(session: s, coach: coach, journey: js, lowEnergy: js != null && _today.energy == Energy.low)));
                },
        ),
        if (!locked && s.items.isNotEmpty && SessionPlayerScreen.coachAvailable(s)) ...[
          const SizedBox(height: 6),
          Text(coachText ?? 'ev.player.coachBeta'.tr(), style: EvenlyText.small, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          EvButton(
            'ev.player.noCamera'.tr(),
            kind: EvButtonKind.ghost,
            icon: Icons.play_arrow_rounded,
            onPressed: () {
              _starting = true;
              Navigator.of(context).pushReplacement(EvPageRoute(
                  builder: (_) => SessionPlayerScreen(session: s, journey: js, lowEnergy: js != null && _today.energy == Energy.low)));
            },
          ),
        ],
      ]),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 32),
        children: [
          if (p != null && p.isPlan)
            Text('ev.plan.weekSessionShort'.tr(args: ['${widget.sessionIndex ~/ p.sessionsPerWeek + 1}', '${widget.sessionIndex + 1}']),
                style: EvenlyText.overline),
          if (js != null)
            Text(
                '${'ev.journey.weekN'.tr(args: ['${js.week + 1}'])} · ${'ev.journey.phase.${plan!.phaseAt(js.week).phase.name}'.tr()}'
                        '${js.deload ? ' · ${'ev.journey.recovery'.tr()}' : ''}'
                    .toUpperCase(),
                style: EvenlyText.overline)
          else if (plan != null && pos != null)
            Text(
                '${'ev.journey.weekN'.tr(args: ['${pos.week + 1}'])} · ${'ev.journey.phase.${plan.phaseAt(pos.week).phase.name}'.tr()}'
                        '${plan.isRecoveryWeek(pos.week) ? ' · ${'ev.journey.recovery'.tr()}' : ''}'
                    .toUpperCase(),
                style: EvenlyText.overline),
          const SizedBox(height: 6),
          Text(s.title.of(lang), style: EvenlyText.title),
          if (locked) ...[
            const SizedBox(height: 14),
            EvCard(
              color: EvenlyColors.surfaceMove,
              padding: const EdgeInsets.all(14),
              radius: EvenlySpace.radiusTile,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.lock_outline_rounded, color: EvenlyColors.move, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(p == null ? 'ev.journey.freeUsed'.tr(args: ['${FreeTier.journeySessions}']) : 'ev.plan.lockedPreview'.tr(),
                      style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
                ),
              ]),
            ),
          ],
          if (!blocked) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              for (final l in SessionLength.values) ...[
                Expanded(
                  child: _LengthOption(
                    label: 'ev.length.${l.name}'.tr(),
                    minutes: sessions[l]!.totalMinutes,
                    selected: _length == l,
                    onTap: () => setState(() => _length = l),
                  ),
                ),
                if (l != SessionLength.long) const SizedBox(width: 10),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              EvMeta(Icons.format_list_numbered_rounded, 'ev.unit.moves'.tr(args: ['${s.items.length}'])),
              if (step != 0)
                EvMeta(step > 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                    'ev.player.intensity'.tr(args: ['${step > 0 ? '+' : ''}${step * 10}']),
                    color: EvenlyColors.move),
            ],
          ),
          const SizedBox(height: 6),
          if (premium || progress.kcalFreeForNext)
            EnergyNote(kcal: EnergyEstimate.display(EnergyEstimate.forItems(s.items, basis: context.watch<BodyProfile>().energyBasis)))
          else
            const KcalLockedNote(),
          ],
          if (js?.blockedReason == 'screeningMissing') ...[
            const SizedBox(height: 14),
            EvCard(
              color: EvenlyColors.surfaceMove,
              padding: const EdgeInsets.all(14),
              radius: EvenlySpace.radiusTile,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('ev.screen.missing'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
                const SizedBox(height: 10),
                EvButton('ev.screen.start'.tr(), kind: EvButtonKind.secondary, onPressed: () async {
                  final progress = context.read<BodyProgress>();
                  final r = await showScreeningSheet(context);
                  if (r != null) await progress.setScreening(r.name);
                }),
              ]),
            ),
          ] else if (blocked) ...[
            const SizedBox(height: 14),
            EvCard(
              color: EvenlyColors.surfaceMove,
              padding: const EdgeInsets.all(14),
              radius: EvenlySpace.radiusTile,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('ev.screen.blocked'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
                const SizedBox(height: 10),
                EvButton('ev.screen.cleared'.tr(),
                    kind: EvButtonKind.secondary, onPressed: () => context.read<BodyProgress>().setScreening(ScreeningResult.cleared.name)),
              ]),
            ),
          ] else if (js != null) ...[
            const SizedBox(height: 14),
            ReadinessRow(
              today: _today,
              gear: context.watch<BodyProfile>().equipment,
              onChanged: (r) => setState(() => _today = r),
            ),
            if (js.notes.isNotEmpty) ...[
              const SizedBox(height: 14),
              JourneyNotesCard(notes: js.notes),
            ],
            // Motor önceki seanslara göre gerçekten basamak değiştirdiyse (yalnız o zaman).
            if (levelChanges.isNotEmpty) ...[
              const SizedBox(height: 14),
              EvCard(
                color: EvenlyColors.surfaceMove,
                padding: const EdgeInsets.all(14),
                radius: EvenlySpace.radiusTile,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.auto_graph_rounded, color: EvenlyColors.move, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('ev.v2.adaptedSummary'.tr(args: ['${levelChanges.length}']),
                        style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
                  ),
                ]),
              ),
            ],
          ],
          if (s.adaptedCount > 0 || s.removedCount > 0) ...[
            const SizedBox(height: 14),
            EvCard(
              color: EvenlyColors.surfaceMove,
              padding: const EdgeInsets.all(14),
              radius: EvenlySpace.radiusTile,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.tune_rounded, color: EvenlyColors.move, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      [
                        if (s.adaptedCount > 0) 'ev.plan.adaptedCount'.tr(args: ['${s.adaptedCount}']),
                        if (s.removedCount > 0) 'ev.plan.removedCount'.tr(args: ['${s.removedCount}']),
                      ].join(' '),
                      style: EvenlyText.small.copyWith(color: EvenlyColors.textBody),
                    ),
                  ),
                ],
              ),
            ),
          ],
          for (final k in BlockKind.values)
            if (s.block(k).isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 2),
                child: Text('ev.block.${k.name}'.tr().toUpperCase(), style: EvenlyText.overline.copyWith(color: EvenlyColors.textFaint)),
              ),
              for (final it in s.block(k))
                ExerciseTile(
                  exercise: it.exercise,
                  note: it.adaptedFrom != null
                      ? 'ev.plan.adaptedFrom'.tr(args: [it.adaptedFrom!.name.of(lang)])
                      : switch (js?.infoFor(it.exercise.id)?.levelChange ?? 0) {
                          > 0 => 'ev.v2.levelUp'.tr(),
                          < 0 => 'ev.v2.levelDown'.tr(),
                          _ => null,
                        },
                  trailingText: it.sets > 1 ? '${it.sets} × ${dosageLabel(it.dosage)}' : dosageLabel(it.dosage),
                  trailing: js == null || k != BlockKind.main
                      ? null
                      : Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(it.sets > 1 ? '${it.sets} × ${dosageLabel(it.dosage)}' : dosageLabel(it.dosage), style: EvenlyText.caption),
                          IconButton(
                            tooltip: 'ev.swap.title'.tr(),
                            icon: const Icon(Icons.swap_horiz_rounded, color: EvenlyColors.textMuted),
                            onPressed: () => _swap(js, it),
                          ),
                        ]),
                ),
            ],
          const SizedBox(height: 18),
          Text('ev.ex.safety'.tr(), style: EvenlyText.small),
        ],
      ),
    ),
    );
  }
}

class _LengthOption extends StatelessWidget {
  final String label;
  final int minutes;
  final bool selected;
  final VoidCallback onTap;
  const _LengthOption({required this.label, required this.minutes, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: EvCard(
        onTap: onTap,
        radius: EvenlySpace.radiusTile,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        color: selected ? EvenlyColors.move.withValues(alpha: 0.16) : EvenlyColors.surface,
        borderColor: selected ? EvenlyColors.move : EvenlyColors.line,
        child: Column(
          children: [
            FittedBox(fit: BoxFit.scaleDown, child: Text(minutesLabel(minutes), style: EvenlyText.subheading)),
            const SizedBox(height: 2),
            Text(label, style: EvenlyText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
