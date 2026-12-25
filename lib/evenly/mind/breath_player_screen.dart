import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/application/evenly_voice.dart';
import '../../models/breathing_exercise.dart';
import '../../models/sound_item.dart';
import '../../providers/audio_provider.dart';
import '../../providers/breathing_provider.dart';
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/ev_sheet.dart';
import '../widgets/evenly_widgets.dart';
import 'breath_visual.dart';
import 'mind_catalog.dart';
import 'mind_scene.dart' show MindAtmosphere, MindBackdrop, MindScenes;
import 'mind_summary_screen.dart';

/// Evenly tarzında nefes oynatıcısı. Zamanlama eski [BreathingProvider]'dan gelir
/// (değiştirilmedi); bu ekran yalnız görünüm, sesli rehber ve arka plan sesidir.
class BreathPlayerScreen extends StatefulWidget {
  final BreathingExercise exercise;
  final int minutes;
  final SoundItem? sound;
  const BreathPlayerScreen({super.key, required this.exercise, required this.minutes, this.sound});

  @override
  State<BreathPlayerScreen> createState() => _BreathPlayerScreenState();
}

class _BreathPlayerScreenState extends State<BreathPlayerScreen> {
  late final BreathingProvider _p;
  AudioProvider? _audio;
  final _voice = EvenlyVoice();
  late final int _cycles = MindCatalog.cyclesFor(widget.exercise, widget.minutes);
  Object? _lastStepKey;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _p = context.read<BreathingProvider>();
    try {
      _audio = context.read<AudioProvider>();
    } on ProviderNotFoundException {
      _audio = null;
    }
    _voice.enabled = context.read<BodyProfile>().breathVoice;
    WakelockPlus.enable().catchError((_) {});
    _p.addListener(_onTick);
    _p.setOnSessionCompleted(_onCompleted);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _voice.init(context.locale.languageCode);
      _p.setExercise(widget.exercise, customCycles: _cycles);
      final s = widget.sound;
      if (s != null) _audio?.playExclusive(s).catchError((_) {});
    });
  }

  void _onTick() {
    final step = _p.currentStep;
    if (step == null || _p.isCountingDown) return;
    final key = (_p.completedCycles, step);
    if (key != _lastStepKey) {
      _lastStepKey = key;
      _voice.say(MindCatalog.phaseLabel(step.type));
    }
  }

  void _onCompleted() {
    if (_finished || !mounted) return;
    _finished = true;
    final seconds = _p.actualSessionDurationSeconds;
    _p.stop(); // eski oynatıcının "seans bitti" durumunu temizler
    _voice.say('ev.voice.done'.tr());
    Navigator.of(
      context,
    ).pushReplacement(EvPageRoute(builder: (_) => MindSummaryScreen(exercise: widget.exercise, seconds: seconds, cycles: _cycles)));
  }

  /// X ve sistem geri tuşu: ilerlemiş seansta "devam et / bitir" sorulur;
  /// kısa yanlış başlangıçta sormadan çıkılır (UX V2 §6).
  Future<void> _requestQuit() async {
    if (_finished) return;
    if (!MindSummaryScreen.counts(_p.actualSessionDurationSeconds)) {
      _quit();
      return;
    }
    final wasPaused = _p.isPaused;
    if (!wasPaused) _p.pause();
    final finish = await showEvConfirm(
      context,
      title: 'ev.mind.quitTitle'.tr(),
      body: 'ev.mind.quitBody'.tr(),
      action: 'ev.mind.finish'.tr(),
      cancel: 'ev.mind.keepGoing'.tr(),
    );
    if (!mounted) return;
    if (finish == true) {
      _quit();
    } else if (finish == false && !wasPaused && _p.isPaused) {
      // Yalnız açık "Devam et" sürdürür; dışarı dokunma/geri tuşu duraklatılmış bırakır.
      _p.resume();
    }
  }

  void _quit() {
    if (_finished) return;
    _finished = true;
    final seconds = _p.actualSessionDurationSeconds;
    final done = _p.completedCycles;
    _p.stop();
    Navigator.of(context).pushReplacement(EvPageRoute(builder: (_) => MindSummaryScreen(exercise: widget.exercise, seconds: seconds, cycles: done)));
  }

  @override
  void dispose() {
    _p.removeListener(_onTick);
    _p.setOnSessionCompleted(() {});
    if (_p.isRunning) _p.stop();
    if (widget.sound != null) _audio?.stopAllSounds().catchError((_) {});
    _voice.stop();
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestQuit();
      },
      child: Theme(
        data: EvenlyTheme.dark,
        child: Scaffold(
          backgroundColor: MindAtmosphere.base,
          body: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(child: MindBackdrop(widget.sound?.imagePath ?? MindScenes.breath(widget.exercise.type))),
              SafeArea(child: ListenableBuilder(listenable: _p, builder: (context, _) => _body(context))),
            ],
          ),
        ),
      ),
    );
  }

  /// Seansın sonuna kalan süre: bu aşamanın kalanı, turun kalan aşamaları ve sonraki turlar.
  int _secondsLeft(BreathingStep? step, int remaining) {
    final e = widget.exercise;
    final left = (_cycles - _p.completedCycles).clamp(0, _cycles);
    if (step == null) return left * e.totalDuration;
    final i = e.steps.indexOf(step);
    final rest = i < 0 ? 0 : e.steps.skip(i + 1).fold<int>(0, (t, s) => t + s.duration);
    return remaining + rest + (left - 1).clamp(0, _cycles) * e.totalDuration;
  }

  Widget _body(BuildContext context) {
    final p = _p;
    final step = p.currentStep;
    final counting = p.isCountingDown || step == null;
    final remaining = step == null ? 0 : (step.duration - (p.countdown - 1)).clamp(1, step.duration);
    final cycle = (p.completedCycles + (counting ? 0 : 1)).clamp(0, _cycles);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
          child: Row(
            children: [
              IconButton(tooltip: 'ev.mind.finish'.tr(), onPressed: _requestQuit, icon: const Icon(Icons.close_rounded, color: EvenlyColors.text)),
              Expanded(
                child: Text(
                  widget.exercise.name,
                  style: GlassType.strong(17),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              BreathStyleButton(tooltip: 'ev.mind.style'.tr()),
              IconButton(
                tooltip: 'ev.player.voice'.tr(),
                onPressed: () {
                  setState(() => _voice.enabled = !_voice.enabled);
                  context.read<BodyProfile>().setBreathVoice(_voice.enabled);
                  if (!_voice.enabled) _voice.stop();
                },
                icon: Icon(_voice.enabled ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: EvenlyColors.textBody),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: LayoutBuilder(
              builder: (context, box) {
                final size = (box.biggest.shortestSide * 0.92).clamp(180.0, 380.0);
                return BreathOrb(
                  size: size,
                  phase: counting ? null : step.type,
                  phaseSeconds: counting ? 0 : step.duration,
                  phaseKey: counting ? null : (p.completedCycles, step),
                  running: !p.isPaused,
                  label: counting ? 'ev.mind.getReady'.tr() : MindCatalog.phaseLabel(step.type),
                  value: counting ? '${p.preCountdown.clamp(1, 3)}' : '$remaining',
                );
              },
            ),
          ),
        ),
        // Aşama süresi kürenin içinde; seansın toplamı ayrı ve sakin durur.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
          child: Column(
            children: [
              Text(
                'ev.mind.timeLeft'.tr(args: [_mmss(_secondsLeft(counting ? null : step, remaining))]),
                style: GlassType.strong(18).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
              const SizedBox(height: 2),
              Text('ev.mind.cycleOf'.tr(args: ['$cycle', '$_cycles']), style: GlassType.soft),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 18, EvenlySpace.page, 20),
          child: EvButton(
            p.isPaused ? 'ev.mind.resume'.tr() : 'ev.mind.pause'.tr(),
            icon: p.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            kind: p.isPaused ? EvButtonKind.breath : EvButtonKind.secondary,
            onPressed:
                counting && !p.isPaused
                    ? null
                    : () {
                      if (p.isPaused) {
                        p.resume();
                      } else {
                        p.pause();
                        _voice.stop();
                      }
                    },
          ),
        ),
      ],
    );
  }

  static String _mmss(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}
