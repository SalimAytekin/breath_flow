import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:breathe_flow/utils/locale_case.dart';
import '../../../evenly/mind/breath_setup_screen.dart';
import '../../../evenly/mind/mind_catalog.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../coach/application/coach_support.dart';
import '../../coach/ui/coach_launcher.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'custom_session_widgets.dart';
import 'load_sheet.dart';
import 'journey_v2_widgets.dart' show SessionNote;
import 'player_picture.dart';
import 'session_player_view.dart' show playerStudio;
import 'session_player_screen.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final Exercise exercise;
  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final e = exercise;
    final content = context.read<BodyContent>();
    final easier = e.easier == null ? null : content.exercise(e.easier!);
    final harder = e.harder == null ? null : content.exercise(e.harder!);
    final steps = e.steps.of(lang);
    final mistakes = e.mistakes.of(lang);
    final canCoach = CoachLauncher.isAvailable(e);
    final progress = context.watch<BodyProgress>();
    final fav = progress.isFavorite(e.id);
    return EvPage(
      title: e.category.label,
      actions: [
        IconButton(
          tooltip: 'ev.custom.addToSession'.tr(),
          onPressed: () => addExerciseToSession(context, e.id),
          icon: const Icon(Icons.playlist_add_rounded, color: EvenlyColors.text),
        ),
        IconButton(
          tooltip: fav ? 'ev.fav.remove'.tr() : 'ev.fav.add'.tr(),
          onPressed: () {
            HapticFeedback.selectionClick();
            progress.toggleFavorite(e.id);
          },
          icon: GlassFavoriteIcon(on: fav, color: EvenlyColors.move),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canCoach) ...[
            EvButton('ev.coach.tryShort'.tr(), icon: Icons.videocam_rounded, onPressed: () => CoachLauncher.start(context, e)),
            const SizedBox(height: 2),
            EvTextButton('ev.player.noCamera'.tr(), onPressed: () => _try(context)),
          ] else
            EvButton('ev.ex.try'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => _try(context)),
        ],
      ),
      behindBar: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          final top = MediaQuery.paddingOf(context).top + EvPage.barHeight - 14;
          final picture = PlayerPicture.fullHeight(e.id, width).clamp(PlayerPicture.figureHeight(e.id, width).clamp(0.0, 330.0), 330.0);
          final muscles = muscleLabels(e.primaryMuscles), helpers = muscleLabels(e.secondaryMuscles.where((m) => !e.primaryMuscles.contains(m)));
          final gear = [for (final eq in e.equipment.where((x) => x != Equipment.none)) eq.label];
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              // Hareket, oynatıcıdaki gibi: kişi baştan ayağa görünür, zemin ekrana karışır.
              ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback:
                    (r) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.8, 1],
                      colors: [Color(0xFF000000), Color(0x00000000)],
                    ).createShader(r),
                // Resmin zemini kutusunun dışına da boyanır: maskenin içinde kesilir ki kenar kalmasın.
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 1),
                  child: ClipRect(
                    child: ColoredBox(
                      color: playerStudio,
                      child: Padding(
                        padding: EdgeInsets.only(top: top, bottom: 26),
                        child: SizedBox(height: picture, child: PlayerPicture(exercise: e, tint: playerStudio)),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(e.name.of(lang), style: GlassType.hero.copyWith(fontSize: 28)),
                    const SizedBox(height: 4),
                    Text(dosageLabel(e.dosage), style: GlassType.strong(16).copyWith(color: GlassColors.mintText)),
                    const SizedBox(height: 2),
                    Text(
                      [levelLabel(e.level), e.position.label, ...gear, if (e.highImpact) 'ev.ex.highImpact'.tr()].join(' · '),
                      style: GlassType.soft.copyWith(fontSize: 14),
                    ),
                    if (!e.requires.isEmpty) ...[
                      const SizedBox(height: 6),
                      Text('ev.ex.needs'.tr(args: [e.requires.of(lang)]), style: GlassType.body.copyWith(fontSize: 14)),
                    ],
                    if (e.cue.of(lang).isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.format_quote_rounded, color: GlassColors.amber, size: 26),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ev.ex.cue'.tr(), style: GlassType.soft),
                                Text(e.cue.of(lang), style: GlassType.strong(17).copyWith(height: 1.3)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                    // Kamera satırı yalnız bu cihazda kamera koçu açılabiliyorsa (F6).
                    if (coachSupportOf(e) == CoachSupport.available) ...[const SizedBox(height: 6), _CameraLine(exercise: e)],
                    _head('ev.ex.how'.tr()),
                    for (final (i, step) in steps.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 30,
                              child: Text('${i + 1}', style: GlassType.strong(20).copyWith(color: GlassColors.mintText, height: 1.15)),
                            ),
                            Expanded(child: Text(step, style: GlassType.body.copyWith(fontSize: 16))),
                          ],
                        ),
                      ),
                    if (mistakes.isNotEmpty) ...[
                      _head('ev.ex.watch'.tr()),
                      for (final m in mistakes) SessionNote(m, icon: Icons.close_rounded, color: EvenlyColors.danger),
                    ],
                    if (muscles.isNotEmpty || e.feel.of(lang).isNotEmpty) ...[
                      _head('ev.ex.does'.tr()),
                      if (muscles.isNotEmpty) WordText(_cap(context, muscles), style: GlassType.strong(16)),
                      if (helpers.isNotEmpty) Text('ev.ex.also'.tr(args: [helpers]), style: GlassType.soft.copyWith(fontSize: 14)),
                      if (e.feel.of(lang).isNotEmpty) ...[const SizedBox(height: 6), Text(e.feel.of(lang), style: GlassType.body)],
                    ],
                    if (!e.physioNote.isEmpty) ...[_head('ev.ex.physio'.tr()), Text(e.physioNote.of(lang), style: GlassType.body)],
                    if (easier != null || harder != null) ...[
                      _head('ev.ex.levels'.tr()),
                      if (easier != null) ExerciseTile(exercise: easier, note: 'ev.ex.easier'.tr()),
                      if (harder != null) ExerciseTile(exercise: harder, note: 'ev.ex.harder'.tr()),
                    ],
                    if (kDebugMode && !e.reviewed) ...[
                      const SizedBox(height: 20),
                      Text('ev.ex.draft'.tr(), style: GlassType.soft.copyWith(color: GlassColors.amber)),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _try(BuildContext context) async {
    // Nefes hareketi Mind'ın nefes ekranında açılır.
    final mind = MindCatalog.forBodyExercise(exercise.id);
    if (mind != null) {
      Navigator.of(context).push(EvPageRoute(builder: (_) => BreathSetupScreen(exercise: mind)));
      return;
    }
    final s = context.read<BodyContent>().builder.single(exercise, context.read<BodyProfile>().buildContext());
    final nav = Navigator.of(context);
    if (!await SessionPlayerScreen.beforeStart(context, s) || !context.mounted) return;
    await HomeWeightsCard.beforeStart(context, [exercise]);
    nav.push(EvPageRoute(builder: (_) => SessionPlayerScreen(session: s)));
  }

  static String _cap(BuildContext context, String s) => '${s.characters.first.upperIn(context)}${s.characters.skip(1)}';

  static Widget _head(String text) =>
      Padding(padding: const EdgeInsets.only(top: 24, bottom: 10), child: Semantics(header: true, child: Text(text, style: GlassType.section)));
}

/// Kamera koçunun bu harekette ne ölçtüğü; ayrıntı dokununca açılır.
class _CameraLine extends StatelessWidget {
  final Exercise exercise;
  const _CameraLine({required this.exercise});

  @override
  Widget build(BuildContext context) {
    final tag = coachTagOf(exercise);
    final validated = exercise.camera.status == CameraStatus.validated;
    return EvSheetOption(
      icon: Icons.videocam_outlined,
      title: 'ev.coach.name'.tr(),
      subtitle: tag?.$1,
      trailing: const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
      onTap:
          () => showEvSheet<void>(
            context,
            title: 'ev.coach.name'.tr(),
            subtitle: validated ? 'ev.camera.validatedDesc'.tr() : 'ev.coach.measuresTitle'.tr(),
            builder:
                (_) => SingleChildScrollView(
                  child: Column(children: [for (final m in coachMeasureLabels(exercise)) SessionNote(m, icon: Icons.check_rounded)]),
                ),
          ),
    );
  }
}
