import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../models/sound_item.dart';
import '../../../providers/audio_provider.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import '../mind_favorites.dart';
import 'mind_audio.dart';
import 'mixer_sheet.dart' show SleepTimerPicker, VolumeSlider;

/// Sade tam ekran ses oynatıcı: kapak, çal/duraklat, ses seviyesi, uyku zamanlayıcısı.
/// Geri dönünce ses çalmaya devam eder (Mind'daki "şu an çalıyor" çubuğundan yönetilir);
/// "Durdur" sesi ve zamanlayıcıyı kapatır.
class SoundPlayerScreen extends StatefulWidget {
  final SoundItem sound;
  const SoundPlayerScreen({super.key, required this.sound});

  @override
  State<SoundPlayerScreen> createState() => _SoundPlayerScreenState();
}

class _SoundPlayerScreenState extends State<SoundPlayerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final a = maybeAudio(context);
      // Aynı ses zaten çalıyor ya da duraklatılmışsa (çubuktan açıldı) baştan başlatma.
      if (a != null && a.exclusiveSound?.id != widget.sound.id) {
        a.playExclusive(widget.sound).catchError((_) {});
      }
    });
  }

  void _toggle(AudioProvider? a) {
    if (a == null) return;
    final id = widget.sound.id;
    if (a.isPlaying(id)) {
      a.pauseExclusive();
    } else if (a.isPaused(id)) {
      a.resumeExclusive();
    } else {
      a.playExclusive(widget.sound);
    }
  }

  void _stop(AudioProvider? a) {
    a?.stopTimer();
    a?.stopAllSounds();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final a = maybeAudio(context, listen: true);
    final s = widget.sound;
    final playing = a?.isPlaying(s.id) ?? false;
    return Theme(
      data: EvenlyTheme.dark,
      child: Scaffold(
        backgroundColor: EvenlyColors.background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (s.imagePath.isNotEmpty) Image.asset(s.imagePath, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.45, 1],
                  colors: [Color(0x66171513), Color(0xCC171513), Color(0xFF171513)],
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder:
                    (context, c) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: c.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                              child: Row(
                                children: [
                                  IconButton(
                                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                                    onPressed: () => Navigator.of(context).maybePop(),
                                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: EvenlyColors.text, size: 30),
                                  ),
                                  Expanded(
                                    child: Text(
                                      (playing ? 'ev.sound.nowPlaying' : 'ev.sound.paused').tr().toUpperCase(),
                                      style: EvenlyText.overline.copyWith(color: EvenlyColors.breath),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SizedBox(width: 48, child: FavoriteButton.sound(s)),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 40, EvenlySpace.page, 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.name, style: EvenlyText.display),
                                  const SizedBox(height: 8),
                                  Text(s.description, style: EvenlyText.body, maxLines: 4, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 28),
                                  Center(
                                    child: Semantics(
                                      button: true,
                                      label: playing ? 'ev.sound.pause'.tr() : 'ev.sound.play'.tr(),
                                      child: Material(
                                        color: EvenlyColors.breath,
                                        shape: const CircleBorder(),
                                        child: InkWell(
                                          customBorder: const CircleBorder(),
                                          onTap: () => _toggle(a),
                                          child: SizedBox(
                                            width: 84,
                                            height: 84,
                                            child: Icon(
                                              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                              color: EvenlyColors.background,
                                              size: 44,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Text('ev.sound.volume'.tr(), style: EvenlyText.bodyStrong),
                                  VolumeSlider(value: a?.getVolume(s.id) ?? 0.5, onChanged: a == null ? null : (v) => a.setVolume(s.id, v)),
                                  const SizedBox(height: 16),
                                  SleepTimerPicker(audio: a),
                                  const SizedBox(height: 24),
                                  EvButton(
                                    'ev.sound.stop'.tr(),
                                    icon: Icons.stop_rounded,
                                    kind: EvButtonKind.secondary,
                                    onPressed: () => _stop(a),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
