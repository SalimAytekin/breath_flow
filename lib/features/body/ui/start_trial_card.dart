import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';
import '../domain/session_builder.dart';
import '../domain/start_trial.dart';
import 'load_sheet.dart';

/// Antrenmandan önce "Başlangıç ağırlıklarını bul": önizlemede ve kendi seansında aynı kart
/// ve aynı kayıt. Her hareket için bir kez önerilir; kişi kendi ağırlığını seçerek de başlar.
class StartTrialPlan {
  /// Bu seansta denenecek hareketler (kişi ekledi).
  final Set<String> chosen = {};

  /// Bu seansta kendiliğinden önerilen hareketler.
  List<Exercise> offers = const [];

  /// "Kendim seçerim": bu seansta başka hareket için de sorulmaz.
  bool _declined = false;

  /// Denenebilir ve kişinin seviyesine uygun mu.
  bool Function(BuiltItem it) _fits = TrialRules.canTry;

  /// [suggested]: kişisel planın, kişinin kendi geçmişinden önerdiği ağırlık. [planned]:
  /// seansı kişisel plan verdi.
  void refresh(BuildContext context, BuiltSession s, {double? Function(Exercise e)? suggested, bool planned = false, bool enabled = true}) {
    final profile = context.watch<BodyProfile>(), progress = context.watch<BodyProgress>();
    final trained = profile.experience == Experience.regular;
    _fits = (it) => TrialRules.canTry(it) && TrialRules.suits(it.exercise, trained: trained, planned: planned);
    final can = {for (final it in s.items) if (_fits(it)) it.exercise.id};
    chosen.retainWhere(can.contains);
    offers =
        !enabled || _declined
            ? const []
            : TrialRules.offer(
              s.items.where(_fits),
              asked: profile.startTrials,
              known: (e) => profile.plannedLoads.containsKey(e.id) || progress.hasLoadHistory(e.id) || suggested?.call(e) != null,
            );
  }

  bool get visible => offers.isNotEmpty || chosen.isNotEmpty;

  /// Ağırlık penceresinden eklenebilir mi.
  bool canAdd(BuiltItem it) => _fits(it) && chosen.length < TrialRules.maxMoves && !chosen.contains(it.exercise.id);

  /// Evdeki dambıllar hiç sorulmadıysa denemeden önce bir kez sorulur.
  Future<void> add(BuildContext context, Iterable<Exercise> moves) async {
    await DumbbellAskCard.beforeStart(context, moves);
    chosen.addAll(moves.map((e) => e.id).take(TrialRules.maxMoves - chosen.length));
  }

  void decline(BuildContext context) {
    _declined = true;
    context.read<BodyProfile>().askedTrials([for (final e in offers) e.id]);
  }

  /// Antrenman başlıyor: önerilenler yapılsa da atlansa da bir daha kendiliğinden önerilmez.
  Set<String> begin(BuildContext context) {
    context.read<BodyProfile>().askedTrials({...offers.map((e) => e.id), ...chosen});
    return {...chosen};
  }
}

class StartTrialCard extends StatelessWidget {
  final StartTrialPlan plan;
  final BuiltSession session;

  /// Seçim değişti: ekran yeniden çizilir.
  final VoidCallback onChanged;
  const StartTrialCard({super.key, required this.plan, required this.session, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    if (!plan.visible) return const SizedBox.shrink();
    final lang = evLang(context), added = plan.chosen.isNotEmpty;
    final warm = session.items.firstOrNull?.block == BlockKind.warmup;
    final names = [
      for (final e in added ? session.items.map((i) => i.exercise).where((e) => plan.chosen.contains(e.id)).toSet() : plan.offers) e.name.of(lang),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: GlassPanel(
        tone: added ? GlassTone.mint : GlassTone.clear,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(added ? Icons.check_circle_rounded : Icons.fitness_center_rounded, color: GlassColors.mintText, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(header: true, child: Text((added ? 'ev.trial.added' : 'ev.trial.title').tr(), style: GlassType.strong(18).copyWith(height: 1.25))),
                      const SizedBox(height: 3),
                      Text(names, style: GlassType.strong(15).copyWith(color: GlassColors.mintText, height: 1.3)),
                      const SizedBox(height: 5),
                      Text(
                        (added ? (warm ? 'ev.trial.addedSub' : 'ev.trial.addedSubCold') : (warm ? 'ev.trial.sub' : 'ev.trial.subCold')).tr(),
                        style: GlassType.body.copyWith(height: 1.38),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (added)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: EvTextButton(
                  'ev.trial.remove'.tr(),
                  onPressed: () {
                    plan.chosen.clear();
                    onChanged();
                  },
                ),
              )
            else ...[
              EvButton(
                'ev.trial.add'.tr(),
                kind: EvButtonKind.secondary,
                onPressed: () async {
                  await plan.add(context, List.of(plan.offers));
                  if (context.mounted) onChanged();
                },
              ),
              Center(
                child: EvTextButton('ev.trial.own'.tr(), onPressed: () => plan.decline(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
