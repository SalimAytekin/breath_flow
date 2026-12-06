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
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';
import 'mind_catalog.dart';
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
    _voice.enabled = context.read<BodyProfile>().voiceGuide;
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
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => MindSummaryScreen(exercise: widget.exercise, seconds: seconds, cycles: _cycles),
    ));
  }

  void _quit() {
    if (_finished) return;
    _finished = true;
    final seconds = _p.actualSessionDurationSeconds;
    final done = _p.completedCycles;
    _p.stop();
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => MindSummaryScreen(exercise: widget.exercise, seconds: seconds, cycles: done),
    ));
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
    return Theme(
      data: EvenlyTheme.dark,
      child: Scaffold(
        backgroundColor: EvenlyColors.background,
        body: EvBackground(
          glow: EvenlyColors.breath,
          child: SafeArea(
            child: ListenableBuilder(
              listenable: _p,
              builder: (context, _) => _body(context),
            ),
          ),
        ),
      ),
    );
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
              IconButton(
                tooltip: 'ev.mind.finish'.tr(),
                onPressed: _quit,
                icon: const Icon(Icons.close_rounded, color: EvenlyColors.text),
              ),
              Expanded(
                child: Text(widget.exercise.name,
                    style: EvenlyText.subheading, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                tooltip: 'ev.player.voice'.tr(),
                onPressed: () {
                  setState(() => _voice.enabled = !_voice.enabled);
                  context.read<BodyProfile>().setVoice(_voice.enabled);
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
                final size = (box.biggest.shortestSide * 0.82).clamp(160.0, 340.0);
                return _BreathCircle(
                  size: size,
                  scale: _scaleFor(step, counting),
                  seconds: counting ? 0 : (step.duration),
                  label: counting ? 'ev.mind.getReady'.tr() : MindCatalog.phaseLabel(step.type),
                  value: counting ? '${p.preCountdown.clamp(1, 3)}' : '$remaining',
                );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 0, EvenlySpace.page, 8),
          child: Column(
            children: [
              EvProgressBar(_cycles == 0 ? 0 : p.completedCycles / _cycles, color: EvenlyColors.breath),
              const SizedBox(height: 8),
              Text('ev.mind.cycleOf'.tr(args: ['$cycle', '$_cycles']), style: EvenlyText.caption),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 20),
          child: EvButton(
            p.isPaused ? 'ev.mind.resume'.tr() : 'ev.mind.pause'.tr(),
            icon: p.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            kind: EvButtonKind.secondary,
            onPressed: counting && !p.isPaused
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

  /// Nefes alırken daire büyür, verirken küçülür, tutarken olduğu yerde kalır.
  static double _scaleFor(BreathingStep? step, bool counting) {
    if (counting || step == null) return _small;
    return switch (step.type) {
      BreathingStepType.inhale || BreathingStepType.hold => 1.0,
      BreathingStepType.exhale || BreathingStepType.holdAfterExhale => _small,
    };
  }

  static const _small = 0.58;
}

class _BreathCircle extends StatelessWidget {
  final double size;
  final double scale;
  final int seconds;
  final String label;
  final String value;
  const _BreathCircle({required this.size, required this.scale, required this.seconds, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: EvenlyColors.breath.withValues(alpha: 0.18), width: 2)),
          ),
          AnimatedScale(
            scale: scale,
            duration: Duration(milliseconds: seconds <= 0 ? 600 : seconds * 1000),
            curve: Curves.easeInOutSine,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  EvenlyColors.breathSoft.withValues(alpha: 0.55),
                  EvenlyColors.breath.withValues(alpha: 0.18),
                ]),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: EvenlyText.heading, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(value, style: EvenlyText.counter.copyWith(fontSize: 64)),
            ],
          ),
        ],
      ),
    );
  }
}
