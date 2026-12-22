import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../assets/evenly_assets.dart';
import '../../glass/evenly_glass.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart' show EvPageRoute;
import 'mind_audio.dart';
import 'mixer_sheet.dart';
import 'sound_player_screen.dart';

/// Mind sayfalarının altındaki "şu an çalıyor" çubuğu. Ses yoksa hiç yer kaplamaz.
/// Dokununca tek ses için oynatıcı, karışım için karıştırıcı açılır.
class MindNowPlayingBar extends StatelessWidget {
  const MindNowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = maybeAudio(context, listen: true);
    if (audio == null) return const SizedBox.shrink();
    final np = NowPlaying.of(audio);
    if (!np.isActive) return const SizedBox.shrink();
    return NowPlayingBar(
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
    const br = BorderRadius.all(Radius.circular(GlassSpace.radiusCard));
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: GlassQualityBuilder(
        builder:
            (context, q) => DecoratedBox(
              // Altından içerik geçer: bulanıklık yerine opak koyu taban.
              decoration: const BoxDecoration(borderRadius: br, color: Color(0xFF202B24)),
              child: CustomPaint(
                painter: GlassPainter(radius: br, quality: q, tone: GlassTone.amber),
                child: GlassTouch(
                  borderRadius: br,
                  onTap: onOpen,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: SizedBox.square(
                            dimension: 44,
                            child: GlassThumb(
                              radius: 14,
                              child: s.imagePath.isEmpty ? _noArt : SizedAssetImage(s.imagePath, errorBuilder: (_, __, ___) => _noArt),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(s.title, style: GlassType.strong(15), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(sub, style: GlassType.soft.copyWith(color: GlassColors.amber), maxLines: 1, overflow: TextOverflow.ellipsis),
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
                          icon: const Icon(Icons.stop_rounded, color: GlassColors.textSoft),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ),
    );
  }

  static const _noArt = ColoredBox(color: EvenlyColors.surfaceBreath, child: Icon(Icons.graphic_eq_rounded, color: EvenlyColors.breath));
}
