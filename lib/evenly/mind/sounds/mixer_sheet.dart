import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../models/sound_item.dart';
import '../../../providers/audio_provider.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import 'mind_audio.dart';

/// Karıştırıcıyı alttan açılan sayfa olarak gösterir.
Future<void> showMixerSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: EvenlyColors.surface,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(EvenlySpace.radiusCard))),
  builder: (_) => const MixerSheet(),
);

/// Karışımdaki sesler, her biri için ses seviyesi, uyku zamanlayıcısı ve "Hepsini durdur".
/// Mantık eski `lib/widgets/mixer_panel.dart` ile aynı: [AudioProvider.mixerSounds],
/// [AudioProvider.setVolume], [AudioProvider.toggleMixerSound].
class MixerSheet extends StatelessWidget {
  const MixerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = maybeAudio(context, listen: true);
    final sounds = audio?.mixerSounds ?? const <SoundItem>[];
    final maxH = MediaQuery.of(context).size.height * 0.85;
    return Theme(
      data: EvenlyTheme.dark,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH),
        child: SafeArea(
          top: false,
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 12, EvenlySpace.page, 16),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: EvenlyColors.line, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 14),
              Text(sounds.isEmpty ? 'ev.sound.mix'.tr() : 'ev.sound.mixCount'.tr(args: ['${sounds.length}']), style: EvenlyText.heading),
              const SizedBox(height: 8),
              if (sounds.isEmpty)
                Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text('ev.sound.mixEmpty'.tr(), style: EvenlyText.body)),
              for (final s in sounds) _MixRow(sound: s, audio: audio!),
              if (audio != null && sounds.isNotEmpty) ...[
                const SizedBox(height: 16),
                SleepTimerPicker(audio: audio),
                const SizedBox(height: 20),
                EvButton(
                  'ev.sound.stopAll'.tr(),
                  icon: Icons.stop_rounded,
                  kind: EvButtonKind.secondary,
                  onPressed: () {
                    audio.stopTimer();
                    audio.stopAllSounds();
                    Navigator.of(context).maybePop();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MixRow extends StatelessWidget {
  final SoundItem sound;
  final AudioProvider audio;
  const _MixRow({required this.sound, required this.audio});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(sound.name, style: EvenlyText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis)),
              IconButton(
                tooltip: 'ev.sound.removeFromMix'.tr(),
                onPressed: () => audio.toggleMixerSound(sound),
                icon: const Icon(Icons.remove_circle_outline_rounded, color: EvenlyColors.textMuted),
              ),
            ],
          ),
          VolumeSlider(value: audio.getVolume(sound.id), onChanged: (v) => audio.setVolume(sound.id, v)),
        ],
      ),
    );
  }
}

/// Ses seviyesi kaydırıcısı (Mind rengiyle).
class VolumeSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double>? onChanged;
  const VolumeSlider({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.volume_down_rounded, color: EvenlyColors.textMuted, size: 20),
        Expanded(
          child: Semantics(
            label: 'ev.sound.volume'.tr(),
            child: Slider(
              value: value.clamp(0.0, 1.0),
              onChanged: onChanged,
              activeColor: EvenlyColors.breath,
              inactiveColor: EvenlyColors.line,
            ),
          ),
        ),
        const Icon(Icons.volume_up_rounded, color: EvenlyColors.textMuted, size: 20),
      ],
    );
  }
}

/// Uyku zamanlayıcısı: Kapalı / 15 / 30 / 45 / 60 dk. Süre dolunca sağlayıcı tüm sesleri durdurur.
class SleepTimerPicker extends StatelessWidget {
  final AudioProvider? audio;
  const SleepTimerPicker({super.key, required this.audio});

  @override
  Widget build(BuildContext context) {
    final a = audio;
    final active = a != null && a.isTimerActive;
    final selected = active ? a.timerDuration : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.bedtime_outlined, color: EvenlyColors.breath, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text('ev.sound.timer'.tr(), style: EvenlyText.bodyStrong)),
          ],
        ),
        if (active) ...[
          const SizedBox(height: 4),
          Text(timerLeftText(a.remainingSeconds), style: EvenlyText.small.copyWith(color: EvenlyColors.breath)),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in sleepTimerOptions)
              EvChip(
                m == 0 ? 'ev.sound.timerOff'.tr() : 'ev.mind.minutes'.tr(args: ['$m']),
                selected: selected == m,
                accent: EvenlyColors.breath,
                onTap: a == null ? null : () => setSleepTimer(a, m),
              ),
          ],
        ),
      ],
    );
  }
}
