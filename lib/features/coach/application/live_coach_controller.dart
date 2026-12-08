import 'dart:async';

import 'package:flutter/foundation.dart';

import '../engine/cue_manager.dart';
import '../engine/movement_analyzer.dart';
import '../engine/movement_spec.dart';
import '../platform/pose_stream.dart';
import 'coach_guide.dart';

enum LiveCoachPhase { idle, starting, running, error, finished }

/// Canlı kamera seansını yönetir: native kaynaktan gelen kareleri motora
/// verir, çıktıyı UI'a yayınlar, ses ipuçlarını iletir.
///
/// UI'dan bağımsızdır; sahte bir [PoseSource] ile test edilir.
class LiveCoachController extends ChangeNotifier {
  MovementSpec spec;
  final PoseSource source;
  final void Function(Cue cue)? onSpeak;

  /// Bu süre boyunca hiç kare gelmezse kamera durmuş sayılır.
  final Duration stallAfter;

  LiveCoachController({required this.spec, required this.source, this.onSpeak, this.stallAfter = const Duration(seconds: 2), int? targetHoldMs})
      : analyzer = MovementAnalyzer(spec, targetHoldMs: targetHoldMs);

  MovementAnalyzer analyzer;

  /// Seans içinde hareket değişince: kamera açık kalır, yeni hareketin
  /// analizörü sıfırdan (kalibrasyonla) başlar.
  void switchSpec(MovementSpec next, {int? targetHoldMs}) {
    spec = next;
    analyzer = MovementAnalyzer(next, targetHoldMs: targetHoldMs);
    if (paused) analyzer.pause();
    output = null;
    guide = null;
    _lastGuideKey = null;
    framesReceived = 0;
    framesWithPose = 0;
    notifyListeners();
  }

  LiveCoachPhase phase = LiveCoachPhase.idle;
  AnalyzerOutput? output;
  int? textureId;
  bool frontCamera = true;
  int previewWidth = 480;
  int previewHeight = 640;
  int rotation = 0;
  double? fps;
  double? inferenceMs;
  String? error;
  bool stalled = false;
  bool paused = false;
  int framesReceived = 0;
  int framesWithPose = 0;
  MovementSummary? result;

  StreamSubscription<PoseStreamEvent>? _sub;
  Timer? _watchdog;
  DateTime _lastEvent = DateTime.now();

  bool get running => phase == LiveCoachPhase.running;

  Future<void> start({bool front = true}) async {
    if (phase == LiveCoachPhase.starting || phase == LiveCoachPhase.running) return;
    phase = LiveCoachPhase.starting;
    error = null;
    notifyListeners();
    try {
      _sub ??= source.events.listen(handle, onError: (Object e) {
        error = '$e';
        notifyListeners();
      });
      final s = await source.start(front: front);
      textureId = s.textureId;
      frontCamera = s.front;
      phase = LiveCoachPhase.running;
      _lastEvent = DateTime.now();
      _watchdog?.cancel();
      _watchdog = Timer.periodic(const Duration(milliseconds: 500), (_) => _checkStall());
    } catch (e) {
      phase = LiveCoachPhase.error;
      error = '$e';
    }
    notifyListeners();
  }

  void _checkStall() {
    final s = DateTime.now().difference(_lastEvent) > stallAfter;
    if (s != stalled) {
      stalled = s;
      notifyListeners();
    }
  }

  /// Tek bir native olayını işler (testlerde doğrudan çağrılır).
  /// Şu anki adım adım yönerge (yalnız aktif takipte).
  GuideStep? guide;
  String? _lastGuideKey;

  void _updateGuide(AnalyzerOutput out) {
    final g = guideFor(out, spec, mirrored: frontCamera);
    guide = g;
    final key = g?.key;
    if (key == _lastGuideKey) return;
    _lastGuideKey = key;
    // Yön yönergeleri sesli de söylenir; tut/ortaya dön/diğer taraf zaten motorun
    // kendi sesli ipuçlarıdır (çift konuşmayı önlemek için burada söylenmez).
    if (key != null && (key == 'guide.tilt.right' || key.startsWith('guide.other.'))) {
      onSpeak?.call(Cue(key, CueKind.progress));
    }
  }

  @visibleForTesting
  void handle(PoseStreamEvent e) {
    _lastEvent = DateTime.now();
    stalled = false;
    switch (e) {
      case PoseFrameEvent(:final frame, :final timestampMs):
        if (phase == LiveCoachPhase.finished) return;
        framesReceived++;
        if (paused) return;
        final out = frame == null ? analyzer.processMissing(timestampMs) : analyzer.process(frame);
        if (frame != null) framesWithPose++;
        output = out;
        final cue = out.speak;
        if (cue != null && cue.speak) onSpeak?.call(cue);
        _updateGuide(out);
      case PreviewInfoEvent(:final width, :final height, :final rotation):
        previewWidth = width;
        previewHeight = height;
        this.rotation = rotation;
      case TransformEvent(:final rotation):
        this.rotation = rotation;
      case StatsEvent(:final fps, :final inferenceMs):
        this.fps = fps;
        this.inferenceMs = inferenceMs;
    }
    notifyListeners();
  }

  void togglePause() {
    paused = !paused;
    paused ? analyzer.pause() : analyzer.resume();
    notifyListeners();
  }

  Future<MovementSummary> finish() async {
    if (result != null) return result!;
    result = analyzer.summary();
    phase = LiveCoachPhase.finished;
    await _teardown();
    notifyListeners();
    return result!;
  }

  Future<void> _teardown() async {
    _watchdog?.cancel();
    _watchdog = null;
    await _sub?.cancel();
    _sub = null;
    await source.stop();
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    _sub?.cancel();
    if (phase != LiveCoachPhase.finished) source.stop();
    super.dispose();
  }
}
