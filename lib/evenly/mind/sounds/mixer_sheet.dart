import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../features/body/ui/body_common.dart' show isPremium;
import '../../../models/sound_item.dart';
import '../../../providers/audio_provider.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import '../../../data/sounds_loader.dart' show SoundsLoader;
import 'mind_audio.dart';
import 'saved_mixes.dart';

/// Kayıtlı karışımı açar: önce çalanlar durur, sonra erişilebilen sesler
/// kayıtlı seviyeleriyle karışıma eklenir. Atlanan ses sayısı döner.
Future<MixResolution> openSavedMix(AudioProvider audio, SavedMix mix, {required bool premium}) async {
  final r = resolveMix(mix, SoundsLoader.findById, premium: premium);
  if (r.isEmpty) return r;
  await audio.stopAllSounds();
  for (final (sound, volume) in r.playable) {
    await audio.setVolume(sound.id, volume);
    await audio.toggleMixerSound(sound);
  }
  return r;
}

/// Kayıtlı karışımı açar ve sonucu kullanıcıya söyler.
Future<void> openSavedMixWithFeedback(BuildContext context, SavedMix mix) async {
  final audio = maybeAudio(context);
  if (audio == null) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final r = await openSavedMix(audio, mix, premium: isPremium(context));
  final text = r.isEmpty
      ? 'ev.sound.mixNothingPlayable'.tr()
      : r.skipped > 0
          ? 'ev.sound.mixSkipped'.tr(args: ['${r.skipped}'])
          : 'ev.sound.mixOpened'.tr(args: [mix.name]);
  messenger?.showSnackBar(SnackBar(content: Text(text)));
}

/// Karışıma ad sorar ve kaydeder. Boş karışım kaydedilmez.
Future<void> saveCurrentMix(BuildContext context, AudioProvider audio) async {
  final sounds = audio.mixerSounds;
  if (sounds.isEmpty) return;
  // Denetleyici diyaloğun kendi State'inde yaşar: kapanış animasyonu bitip
  // TextField ağaçtan çıktıktan sonra dispose edilir. (Önceden diyalog kapanır
  // kapanmaz dispose ediliyordu; animasyon sırasında TextField dispose edilmiş
  // denetleyiciyi kullanınca '_dependents.isEmpty' kırmızı ekranı çıkıyordu.)
  final name = await showDialog<String>(
    context: context,
    builder: (_) => const SaveMixDialog(),
  );
  if (name == null || name.trim().isEmpty) return;
  final saved = await SavedMixStore.instance.save(name, {for (final s in sounds) s.id: audio.getVolume(s.id)});
  if (saved != null && context.mounted) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('ev.sound.mixSaved'.tr(args: [saved.name]))));
  }
}

/// Karışıma ad soran diyalog. Koyu Evenly temasıyla çizilir; boş ad kaydedilmez.
class SaveMixDialog extends StatefulWidget {
  const SaveMixDialog({super.key});

  @override
  State<SaveMixDialog> createState() => _SaveMixDialogState();
}

class _SaveMixDialogState extends State<SaveMixDialog> {
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _ctrl.removeListener(_changed);
    _ctrl.dispose();
    super.dispose();
  }

  bool get _valid => _ctrl.text.trim().isNotEmpty;

  void _save() {
    if (_valid) Navigator.of(context).pop(_ctrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EvenlyTheme.dark,
      child: AlertDialog(
        backgroundColor: EvenlyColors.surface,
        surfaceTintColor: Colors.transparent,
        title: Text('ev.sound.saveMixTitle'.tr(), style: EvenlyText.heading),
        content: TextField(
          controller: _ctrl,
          autofocus: true,
          maxLength: SavedMixStore.maxNameLength,
          textInputAction: TextInputAction.done,
          cursorColor: EvenlyColors.breath,
          style: EvenlyText.body.copyWith(color: EvenlyColors.text),
          decoration: InputDecoration(
            hintText: 'ev.sound.saveMixHint'.tr(),
            hintStyle: EvenlyText.body.copyWith(color: EvenlyColors.textFaint),
            counterStyle: EvenlyText.small,
            filled: true,
            fillColor: EvenlyColors.background,
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: EvenlyColors.line)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: EvenlyColors.breath)),
          ),
          onSubmitted: (_) => _save(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('ev.common.cancel'.tr(), style: EvenlyText.bodyStrong.copyWith(color: EvenlyColors.textBody)),
          ),
          TextButton(
            onPressed: _valid ? _save : null,
            child: Text('ev.common.save'.tr(),
                style: EvenlyText.bodyStrong.copyWith(color: _valid ? EvenlyColors.breath : EvenlyColors.textFaint)),
          ),
        ],
      ),
    );
  }
}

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
              if (sounds.isEmpty) const SavedMixesList(),
              for (final s in sounds) _MixRow(sound: s, audio: audio!),
              if (audio != null && sounds.isNotEmpty) ...[
                const SizedBox(height: 12),
                EvButton(
                  'ev.sound.saveMix'.tr(),
                  icon: Icons.bookmark_add_outlined,
                  kind: EvButtonKind.ghost,
                  onPressed: () => saveCurrentMix(context, audio),
                ),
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

/// Kayıtlı karışımlar: dokun → aç, çöp kutusu → sil. Kayıt yoksa hiçbir şey çizilmez.
class SavedMixesList extends StatefulWidget {
  final bool showTitle;
  const SavedMixesList({super.key, this.showTitle = true});

  @override
  State<SavedMixesList> createState() => _SavedMixesListState();
}

class _SavedMixesListState extends State<SavedMixesList> {
  final _store = SavedMixStore.instance;

  @override
  void initState() {
    super.initState();
    if (!_store.loaded) _store.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final mixes = _store.mixes;
        if (mixes.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showTitle) ...[
              const SizedBox(height: 8),
              Text('ev.sound.savedMixes'.tr(), style: EvenlyText.bodyStrong),
              const SizedBox(height: 4),
            ],
            for (final m in mixes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.queue_music_rounded, color: EvenlyColors.breath),
                title: Text(m.name, style: EvenlyText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('ev.sound.mixSounds'.tr(args: ['${m.volumes.length}']), style: EvenlyText.small),
                onTap: () => openSavedMixWithFeedback(context, m),
                trailing: IconButton(
                  tooltip: 'ev.sound.deleteMix'.tr(),
                  onPressed: () => _store.remove(m.id),
                  icon: const Icon(Icons.delete_outline_rounded, color: EvenlyColors.textMuted),
                ),
              ),
          ],
        );
      },
    );
  }
}
