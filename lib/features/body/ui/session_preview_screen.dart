import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/energy.dart';
import '../domain/body_models.dart';
import '../domain/session_builder.dart';
import 'body_common.dart';
import 'body_labels.dart';
import '../../coach/ui/live_coach_screen.dart' show ensureCameraPermission;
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

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final p = widget.program;
    final progress = context.watch<BodyProgress>();
    final sessions = {
      for (final l in SessionLength.values)
        l: p == null ? buildJourneySession(context, length: l) : buildFor(context, p, widget.sessionIndex, length: l)
    };
    final s = sessions[_length]!;
    final step = progress.intensityFor(p?.id ?? BodyProgress.journeyId);
    final plan = p == null ? journeyPlan(context) : null;
    final pos = plan == null ? null : journeyPosition(context, plan);
    return EvPage(
      title: p?.name.of(lang) ?? 'ev.journey.title'.tr(),
      bottom: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (s.items.isNotEmpty && SessionPlayerScreen.coachAvailable(s)) ...[
          EvButton(
            'ev.player.coachStart'.tr(),
            kind: EvButtonKind.coach,
            icon: Icons.videocam_rounded,
            onPressed: () async {
              final nav = Navigator.of(context);
              if (!await ensureCameraPermission(context)) return;
              nav.pushReplacement(EvPageRoute(builder: (_) => SessionPlayerScreen(session: s, coach: true)));
            },
          ),
          const SizedBox(height: 6),
          Text('ev.player.coachBeta'.tr(), style: EvenlyText.small, textAlign: TextAlign.center),
          const SizedBox(height: 10),
        ],
        EvButton(
          'ev.player.start'.tr(),
          icon: Icons.play_arrow_rounded,
          kind: s.items.isNotEmpty && SessionPlayerScreen.coachAvailable(s) ? EvButtonKind.secondary : EvButtonKind.primary,
          onPressed: s.items.isEmpty
              ? null
              : () => Navigator.of(context).pushReplacement(EvPageRoute(builder: (_) => SessionPlayerScreen(session: s))),
        ),
      ]),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 32),
        children: [
          if (p != null && p.isPlan)
            Text('ev.plan.weekSessionShort'.tr(args: ['${widget.sessionIndex ~/ p.sessionsPerWeek + 1}', '${widget.sessionIndex + 1}']),
                style: EvenlyText.overline),
          if (plan != null && pos != null)
            Text(
                '${'ev.journey.weekN'.tr(args: ['${pos.week + 1}'])} · ${'ev.journey.phase.${plan.phaseAt(pos.week).phase.name}'.tr()}'
                        '${plan.isRecoveryWeek(pos.week) ? ' · ${'ev.journey.recovery'.tr()}' : ''}'
                    .toUpperCase(),
                style: EvenlyText.overline),
          const SizedBox(height: 6),
          Text(s.title.of(lang), style: EvenlyText.title),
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
          EnergyNote(kcal: EnergyEstimate.display(EnergyEstimate.forItems(s.items, basis: context.watch<BodyProfile>().energyBasis))),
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
                  note: it.adaptedFrom != null ? 'ev.plan.adaptedFrom'.tr(args: [it.adaptedFrom!.name.of(lang)]) : null,
                  trailingText: it.sets > 1 ? '${it.sets} × ${dosageLabel(it.dosage)}' : dosageLabel(it.dosage),
                ),
            ],
          const SizedBox(height: 18),
          Text('ev.ex.safety'.tr(), style: EvenlyText.small),
        ],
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
