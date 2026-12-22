import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart' show EvPageRoute;
import 'mind_audio.dart';
import 'mixer_sheet.dart';
import 'sound_player_screen.dart';

/// Mind sayfalarının altındaki "şu an çalıyor" çubuğu. Ses yoksa hiç yer kaplamaz.
/// Dokununca tek ses için oynatıcı, karışım için karıştırıcı açılır.
class MindNowPlayingBar extends StatelessWidget {
  /// Altında yüzen menü varken (Mind sekmesi) çubuk onun üstünde durur.
  final double bottomInset;
  const MindNowPlayingBar({super.key, this.bottomInset = 0});

  @override
  Widget build(BuildContext context) {
    final audio = maybeAudio(context, listen: true);
    if (audio == null) return const SizedBox.shrink();
    final np = NowPlaying.of(audio);
    if (!np.isActive) return const SizedBox.shrink();
    final bar = NowPlayingBar(
      state: np,
      onOpen: () {
        final s = np.single;
        if (s != null) {
          Navigator.of(context).push(EvPageRoute(builder: (_) => SoundPlayerScreen(sound: s)));
        } else {
          showMixerSheet(context);
        }
      },
      onToggle: np.single == null ? null : () => np.paused ? audio.resumeExclusive() : audio.pauseExclusive(),
      onStop: () {
        audio.stopTimer();
        audio.stopAllSounds();
      },
    );
    return bottomInset == 0 ? bar : Padding(padding: EdgeInsets.only(bottom: bottomInset), child: bar);
  }
}

/// Çubuğun görünümü (sağlayıcıdan bağımsız; testlerde doğrudan çizilir).
class NowPlayingBar extends StatelessWidget {
  final NowPlaying state;
  final VoidCallback onOpen;
  final VoidCallback? onToggle;
  final VoidCallback onStop;
  const NowPlayingBar({super.key, required this.state, required this.onOpen, this.onToggle, required this.onStop});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final sub =
        s.timerSeconds > 0
            ? timerLeftText(s.timerSeconds)
            : s.isMix
            ? 'ev.sound.mixCount'.tr(args: ['${s.mix.length}'])
            : (s.paused ? 'ev.sound.paused'.tr() : 'ev.sound.nowPlaying'.tr());
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Material(
        color: EvenlyColors.surfaceHigh,
        borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
              border: Border.all(color: EvenlyColors.breath.withValues(alpha: 0.35)),
            ),
            padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(EvenlySpace.radiusSmall),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child:
                        s.imagePath.isEmpty
                            ? const ColoredBox(
                              color: EvenlyColors.surfaceBreath,
                              child: Icon(Icons.graphic_eq_rounded, color: EvenlyColors.breath),
                            )
                            : Image.asset(
                              s.imagePath,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (_, __, ___) => const ColoredBox(
                                    color: EvenlyColors.surfaceBreath,
                                    child: Icon(Icons.graphic_eq_rounded, color: EvenlyColors.breath),
                                  ),
                            ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(s.title, style: EvenlyText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(sub, style: EvenlyText.small.copyWith(color: EvenlyColors.breath), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                if (onToggle != null)
                  IconButton(
                    tooltip: s.paused ? 'ev.sound.play'.tr() : 'ev.sound.pause'.tr(),
                    onPressed: onToggle,
                    icon: Icon(s.paused ? Icons.play_arrow_rounded : Icons.pause_rounded, color: EvenlyColors.text),
                  ),
                IconButton(
                  tooltip: 'ev.sound.stop'.tr(),
                  onPressed: onStop,
                  icon: const Icon(Icons.stop_rounded, color: EvenlyColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
