import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/sound_item.dart';
import '../../../providers/audio_provider.dart';
import '../../glass/evenly_glass.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import '../mind_favorites.dart';
import '../mind_scene.dart' show MindAtmosphere, MindBackdrop;
import 'mind_audio.dart';
import 'mixer_sheet.dart' show SleepTimerRow, VolumeSlider;

/// Sade tam ekran ses oynatıcı: kapak, çal/duraklat, ses seviyesi, uyku zamanlayıcısı.
/// Geri dönünce ses çalmaya devam eder (Mind'daki "şu an çalıyor" çubuğundan yönetilir);
/// "Durdur" sesi ve zamanlayıcıyı kapatır.
///
/// Ses çalarken 3 saniye dokunulmazsa kontroller kaybolur; ekranda yalnız sesin
/// görseli kalır. Dokununca geri gelir. Duraklatılmışken ve ekran okuyucu
/// açıkken kontroller hep görünür.
class SoundPlayerScreen extends StatefulWidget {
  final SoundItem sound;
  const SoundPlayerScreen({super.key, required this.sound});

  @override
  State<SoundPlayerScreen> createState() => _SoundPlayerScreenState();
}

class _SoundPlayerScreenState extends State<SoundPlayerScreen> with SingleTickerProviderStateMixin {
  static const _idle = Duration(seconds: 3);
  bool _controls = true;
  Timer? _hide;
  late final AnimationController _drift = AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat(reverse: true);

  void _poke() {
    _hide?.cancel();
    if (!_controls) {
      setState(() => _controls = true);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    _hide = Timer(_idle, _maybeHide);
  }

  void _maybeHide() {
    if (!mounted) return;
    final a = maybeAudio(context);
    final playing = a?.isPlaying(widget.sound.id) ?? false;
    if (!playing || MediaQuery.of(context).accessibleNavigation) return;
    setState(() => _controls = false);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _hide?.cancel();
    _drift.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _hide = Timer(_idle, _maybeHide);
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
    _poke();
    if (a.isPlaying(id)) {
      a.pauseExclusive();
      _hide?.cancel();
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
        backgroundColor: MindAtmosphere.base,
        body: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child:
                  evReduceMotion(context)
                      ? MindBackdrop(s.imagePath, dim: _controls ? 1 : 0.15)
                      : AnimatedBuilder(
                        animation: _drift,
                        builder: (_, child) => Transform.scale(scale: 1 + 0.08 * Curves.easeInOut.transform(_drift.value), child: child),
                        child: MindBackdrop(s.imagePath, dim: _controls ? 1 : 0.15),
                      ),
            ),
            // Gizliyken ilk dokunuş yalnız kontrolleri geri getirir.
            if (!_controls)
              Positioned.fill(
                child: Semantics(
                  button: true,
                  label: 'ev.sound.showControls'.tr(),
                  child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _poke),
                ),
              ),
            IgnorePointer(
              ignoring: !_controls,
              child: AnimatedOpacity(
                opacity: _controls ? 1 : 0,
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOut,
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: (_) => _poke(),
                  child: SafeArea(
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
                                            (playing ? 'ev.sound.nowPlaying' : 'ev.sound.paused').tr(),
                                            style: GlassType.strong(14).copyWith(color: GlassColors.amber),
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
                                        Text(s.name, style: GlassType.hero),
                                        const SizedBox(height: 8),
                                        Text(s.description, style: GlassType.body.copyWith(fontSize: 16)),
                                        const SizedBox(height: 28),
                                        Center(
                                          child: Semantics(
                                            button: true,
                                            label: playing ? 'ev.sound.pause'.tr() : 'ev.sound.play'.tr(),
                                            child: Material(
                                              color: GlassColors.amber,
                                              shape: const CircleBorder(),
                                              child: InkWell(
                                                customBorder: const CircleBorder(),
                                                onTap: () => _toggle(a),
                                                child: SizedBox(
                                                  width: 84,
                                                  height: 84,
                                                  child: Icon(
                                                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                                    color: GlassColors.onAmber,
                                                    size: 44,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 24),
                                        VolumeSlider(value: a?.getVolume(s.id) ?? 0.5, onChanged: a == null ? null : (v) => a.setVolume(s.id, v)),
                                        const SizedBox(height: 4),
                                        SleepTimerRow(audio: a, onOpen: () => _hide?.cancel(), onClosed: _poke),
                                        const SizedBox(height: 8),
                                        Center(child: EvTextButton('ev.sound.stop'.tr(), onPressed: () => _stop(a))),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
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
