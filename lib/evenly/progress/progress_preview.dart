import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/domain/body_models.dart' show Equipment, Exercise, Goal;
import '../../features/body/ui/body_common.dart' show ExerciseThumb, showWeightSheet;
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';
import '../widgets/word_text.dart';
import 'photos/photos_screen.dart';
import 'photos/progress_photos.dart' show PhotoPose;
import 'progress_tab.dart' show ProgressTab;
import 'weight_card.dart';

/// İlk antrenmandan önce İlerleme: kişi birkaç hafta sonra ne göreceğini örnekle
/// görür. Örnekler "Örnek" diye işaretlidir ve ekran okuyucuya okunmaz. Kilo ve
/// ilk fotoğraf antrenman beklemez; kişi onları bugün başlatabilir, başlattığında
/// örneğin yerine kendi kaydı gelir.
class ProgressPreview extends StatelessWidget {
  const ProgressPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<BodyProfile>();
    final library = context.watch<BodyContent>().exercises;
    final loaded = profile.equipment.contains(Equipment.dumbbell);
    final move = library[loaded ? 'goblet_squat' : 'push_up'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Peek(
          title: 'ev.progress.peekStrength'.tr(),
          // Örneğin hangi hareket olduğu burada yazar; ayrıca etiket gerekmez.
          note: 'ev.progress.peekStrengthNote'.tr(args: [move?.name.of(evLang(context)) ?? '']),
          tagged: false,
          example: _Strength(move: move, loaded: loaded),
        ),
        const SizedBox(height: 12),
        if (profile.weightLog.isNotEmpty)
          const WeightCard()
        else if (ProgressTab.weightRelevant(profile))
          _Peek(
            title: 'ev.progress.peekWeight'.tr(),
            note: 'ev.progress.peekWeightNote'.tr(),
            example: SizedBox(height: 104, child: WeightSketch(up: profile.goals.contains(Goal.buildMuscle) && !profile.goals.contains(Goal.loseWeight))),
            action: 'ev.progress.addWeight'.tr(),
            icon: Icons.add_rounded,
            onAction: () => showWeightSheet(context),
          ),
        if (profile.weightLog.isNotEmpty || ProgressTab.weightRelevant(profile)) const SizedBox(height: 12),
        PhotosOrInvite(
          empty: _Peek(
            tagged: false,
            title: 'ev.progress.peekPhoto'.tr(),
            note: 'ev.progress.peekPhotoNote'.tr(),
            example: Row(
              children: [
                for (final p in PhotoPose.values) ...[if (p != PhotoPose.front) const SizedBox(width: 8), Expanded(child: PosePicture(p, radius: 14))],
              ],
            ),
            action: 'ev.photo.takeFirst'.tr(),
            icon: Icons.photo_camera_rounded,
            onAction: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const PhotosScreen())),
          ),
        ),
      ],
    );
  }
}

/// Bir soru, neyle cevaplanacağı ve örneği.
class _Peek extends StatelessWidget {
  final String title, note;
  final Widget example;
  final String? action;
  final IconData? icon;
  final VoidCallback? onAction;

  /// Örnek sayı ya da çizgi içeriyor mu ("Örnek" yazar).
  final bool tagged;
  const _Peek({required this.title, required this.note, required this.example, this.action, this.icon, this.onAction, this.tagged = true});

  @override
  Widget build(BuildContext context) => GlassPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: WordText(title, style: GlassType.cardTitle)),
            if (tagged) const Padding(padding: EdgeInsets.only(left: 10, top: 2), child: _ExampleTag()),
          ],
        ),
        const SizedBox(height: 4),
        Text(note, style: GlassType.soft),
        const SizedBox(height: 16),
        // Örnek sayı, kişinin kendi kaydı sanılmasın diye geri çekilir.
        ExcludeSemantics(child: tagged ? Opacity(opacity: 0.72, child: example) : example),
        if (action != null) ...[const SizedBox(height: 16), GlassButton(action!, icon: icon, kind: GlassButtonKind.quiet, onPressed: onAction)],
      ],
    ),
  );
}

class _ExampleTag extends StatelessWidget {
  const _ExampleTag();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: GlassColors.amber.withValues(alpha: 0.55))),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text('ev.progress.peekTag'.tr(), style: GlassType.strong(12).copyWith(color: GlassColors.amber)),
    ),
  );
}

/// "İlk gün 8 kg → 8. hafta 14 kg": dambılı olana ağırlıkla, olmayana tekrarla.
class _Strength extends StatelessWidget {
  final Exercise? move;
  final bool loaded;
  const _Strength({required this.move, required this.loaded});

  @override
  Widget build(BuildContext context) {
    final big = EvenlyText.display.copyWith(fontSize: 40, height: 1, letterSpacing: -1.5, color: GlassColors.mintText);
    final (from, to, unit) = loaded ? ('8', '14', 'kg') : ('5', '12', 'ev.unit.reps'.tr(args: ['']).trim());
    Widget point(String when, String value, TextStyle style) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [Text(value, style: style), const SizedBox(width: 6), Text(unit, style: GlassType.strong(14))],
        ),
        const SizedBox(height: 4),
        Text(when, style: GlassType.soft),
      ],
    );
    return Row(
      children: [
        if (move case final m?) ...[ExerciseThumb(m), const SizedBox(width: 14)],
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                point('ev.progress.peekFrom'.tr(), from, big.copyWith(fontSize: 28, color: const Color(0xFFB3C5B9))),
                const Padding(padding: EdgeInsets.fromLTRB(12, 0, 12, 30), child: Icon(Icons.arrow_forward_rounded, size: 20, color: GlassColors.textSoft)),
                point('ev.progress.peekTo'.tr(), to, big),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
