import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../constants/count_text.dart';
import '../../../features/body/ui/body_common.dart' show isPremium;
import '../../../models/sound_item.dart';
import '../../../providers/audio_provider.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../assets/evenly_assets.dart' show SizedAssetImage;
import '../../glass/evenly_glass.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/ev_sheet.dart';
import '../../widgets/evenly_widgets.dart';
import '../../../data/sounds_loader.dart' show SoundsLoader;
import 'mind_audio.dart';
import 'mix_actions.dart';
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
  final text =
      r.isEmpty
          ? 'ev.sound.mixNothingPlayable'.tr()
          : r.skipped > 0
          ? countText('ev.sound.mixSkipped', r.skipped)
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
  final name = await showDialog<String>(context: context, builder: (_) => const SaveMixDialog());
  if (name == null || name.trim().isEmpty) return;
  final saved = await SavedMixStore.instance.save(name, {for (final s in sounds) s.id: audio.getVolume(s.id)});
  if (saved != null) AnalyticsService.instance.logEvent('mix_saved', {'sounds': sounds.length});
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28), side: const BorderSide(color: Color(0x2EEDF7F0))),
        title: Text('ev.sound.saveMixTitle'.tr(), style: GlassType.cardTitle),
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
            child: Text('ev.common.save'.tr(), style: EvenlyText.bodyStrong.copyWith(color: _valid ? EvenlyColors.breath : EvenlyColors.textFaint)),
          ),
        ],
      ),
    );
  }
}

/// Karıştırıcıyı alttan açılan sayfa olarak gösterir.
Future<void> showMixerSheet(BuildContext context) =>
    showEvSheet<void>(context, padding: const EdgeInsets.fromLTRB(20, 0, 20, 8), builder: (_) => const MixerSheet());

/// Karışımdaki sesler, her biri için ses seviyesi, uyku zamanlayıcısı ve "Hepsini durdur".
/// Mantık eski `lib/widgets/mixer_panel.dart` ile aynı: [AudioProvider.mixerSounds],
/// [AudioProvider.setVolume], [AudioProvider.toggleMixerSound].
class MixerSheet extends StatelessWidget {
  const MixerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = maybeAudio(context, listen: true);
    final sounds = audio?.mixerSounds ?? const <SoundItem>[];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 6, 0, 8),
          child: Semantics(
            header: true,
            child: Text(sounds.isEmpty ? 'ev.sound.mix'.tr() : countText('ev.sound.mixCount', sounds.length), style: GlassType.cardTitle),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (sounds.isEmpty) ...[
                  Padding(padding: const EdgeInsets.only(bottom: 14), child: Text('ev.sound.mixEmpty'.tr(), style: GlassType.body)),
                  const SavedMixesList(),
                ],
                for (final s in sounds) _MixRow(sound: s, audio: audio!),
                if (audio != null && sounds.isNotEmpty) SleepTimerRow(audio: audio),
              ],
            ),
          ),
        ),
        if (audio != null && sounds.isNotEmpty) ...[
          const SizedBox(height: 8),
          EvButton(
            'ev.sound.saveMix'.tr(),
            icon: Icons.bookmark_add_outlined,
            kind: EvButtonKind.breath,
            onPressed: () => saveCurrentMix(context, audio),
          ),
          EvTextButton(
            'ev.sound.stopAll'.tr(),
            onPressed: () {
              audio.stopTimer();
              audio.stopAllSounds();
              Navigator.of(context).maybePop();
            },
          ),
        ],
      ],
    );
  }
}

/// Karışımın bir katmanı: sesin görseli, adı ve seviyesi.
class _MixRow extends StatelessWidget {
  final SoundItem sound;
  final AudioProvider audio;
  const _MixRow({required this.sound, required this.audio});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox.square(
            dimension: 60,
            child: sound.imagePath.isEmpty ? null : SizedAssetImage(sound.imagePath, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sound.name, style: GlassType.strong(16), maxLines: 1, overflow: TextOverflow.ellipsis),
              VolumeSlider(value: audio.getVolume(sound.id), onChanged: (v) => audio.setVolume(sound.id, v), icons: false),
            ],
          ),
        ),
        IconButton(
          tooltip: 'ev.sound.removeFromMix'.tr(),
          onPressed: () => audio.toggleMixerSound(sound),
          icon: const Icon(Icons.close_rounded, color: GlassColors.textSoft),
        ),
      ],
    ),
  );
}

/// Ses seviyesi kaydırıcısı (Mind rengiyle).
class VolumeSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double>? onChanged;
  final bool icons;
  const VolumeSlider({super.key, required this.value, this.onChanged, this.icons = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icons) const Icon(Icons.volume_down_rounded, color: GlassColors.textSoft, size: 22),
        Expanded(
          child: Semantics(
            label: 'ev.sound.volume'.tr(),
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 5,
                padding: icons ? null : const EdgeInsets.only(right: 8, top: 10, bottom: 10),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
              ),
              child: Slider(
                value: value.clamp(0.0, 1.0),
                onChanged: onChanged,
                activeColor: GlassColors.amber,
                inactiveColor: const Color(0x3DEDF5EF),
              ),
            ),
          ),
        ),
        if (icons) const Icon(Icons.volume_up_rounded, color: GlassColors.textSoft, size: 22),
      ],
    );
  }
}

/// Uyku zamanlayıcısı tek satır: durumu yazar, dokununca süreler açılır
/// (Kapalı / 15 / 30 / 45 / 60 dk). Süre dolunca sağlayıcı tüm sesleri durdurur.
class SleepTimerRow extends StatelessWidget {
  final AudioProvider? audio;
  final VoidCallback? onOpen;
  final VoidCallback? onClosed;
  const SleepTimerRow({super.key, required this.audio, this.onOpen, this.onClosed});

  @override
  Widget build(BuildContext context) {
    final a = audio;
    final active = a != null && a.isTimerActive;
    return EvSheetOption(
      icon: Icons.bedtime_outlined,
      title: 'ev.sound.timer'.tr(),
      subtitle: active ? timerLeftText(a.remainingSeconds) : 'ev.sound.timerOff'.tr(),
      trailing: const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
      onTap:
          a == null
              ? null
              : () async {
                onOpen?.call();
                final m = await showEvSheet<int>(
                  context,
                  title: 'ev.sound.timer'.tr(),
                  subtitle: 'ev.sound.timerSub'.tr(),
                  builder:
                      (c) => SingleChildScrollView(
                        child: Column(
                          children: [
                            for (final m in sleepTimerOptions)
                              EvSheetOption(
                                title: m == 0 ? 'ev.sound.timerOff'.tr() : 'ev.mind.minutes'.tr(args: ['$m']),
                                selected: (a.isTimerActive ? a.timerDuration : 0) == m,
                                onTap: () => Navigator.pop(c, m),
                              ),
                          ],
                        ),
                      ),
                );
                if (m != null) setSleepTimer(a, m);
                onClosed?.call();
              },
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
        if (mixes.isEmpty && _store.removed == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showTitle) ...[
              const SizedBox(height: 8),
              Text('ev.sound.savedMixes'.tr(), style: GlassType.strong(16)),
              const SizedBox(height: 4),
            ],
            ...withMixUndo(_store, [
              for (final m in mixes)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.queue_music_rounded, color: EvenlyColors.breath),
                  title: Text(m.name, style: GlassType.strong(16), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(countText('ev.sound.mixSounds', m.volumes.length), style: GlassType.soft),
                  onTap: () => openSavedMixWithFeedback(context, m),
                  trailing: MixMenu(mix: m),
                ),
            ]),
          ],
        );
      },
    );
  }
}
