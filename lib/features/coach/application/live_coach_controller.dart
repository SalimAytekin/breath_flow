import 'dart:async';

import 'package:flutter/foundation.dart';

import '../engine/cue_manager.dart';
import '../engine/movement_analyzer.dart';
import '../engine/movement_spec.dart';
import '../engine/pose_recording.dart';
import '../platform/pose_stream.dart';
import 'coach_guide.dart';

enum LiveCoachPhase { idle, starting, running, error, finished }

/// Landmark kaydının alıcısı (geliştirici modu). Uygulama dosyaya yazar,
/// testler belleğe.
abstract class CoachRecordingSink {
  void frame(int tMs, Float64List native);
  void event(AnalysisEvent e);
  void stats(int tMs, double fps, double inferenceMs);
  void camera(int tMs, String state);
}

/// [PoseRecordingWriter]'ı [CoachRecordingSink]'e bağlar.
class WriterRecordingSink implements CoachRecordingSink {
  final PoseRecordingWriter w;
  WriterRecordingSink(this.w);
  @override
  void frame(int tMs, Float64List native) => w.frame(tMs, native);
  @override
  void event(AnalysisEvent e) => w.event(e);
  @override
  void stats(int tMs, double fps, double inferenceMs) => w.stats(tMs, fps, inferenceMs);
  @override
  void camera(int tMs, String state) => w.camera(tMs, state);
}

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

  /// Algılama bu süre boyunca yetersiz kalırsa kullanıcıya seçenek sunulur
  /// (kamerayı yeniden konumla, yeniden kalibre et, kamerasız devam et).
  final int troubleAfterMs;

  /// Poz modeli (geliştirici modunda seçilebilir; varsayılan ML Kit Base).
  PoseModel model;

  /// Native tarafın bildirdiği gerçek model (eski native sürümde null).
  PoseModel? activeModel;

  /// Hata ayıklama paneli açık mı? Açıkken motor ayrıntılı çıktı üretir.
  bool debug;

  /// Landmark kaydı (yalnız geliştirici modunda, açıkça başlatılınca).
  CoachRecordingSink? recorder;

  final int? prescribedRepMs;
  int? _targetHoldMs;

  LiveCoachController({
    required this.spec,
    required this.source,
    this.onSpeak,
    this.stallAfter = const Duration(seconds: 2),
    int? targetHoldMs,
    this.prescribedRepMs,
    this.model = PoseModel.mlkitBase,
    this.debug = false,
    this.recorder,
    this.troubleAfterMs = 15000,
  })  : _targetHoldMs = targetHoldMs,
        analyzer = MovementAnalyzer(spec, targetHoldMs: targetHoldMs, prescribedRepMs: prescribedRepMs, debug: debug);

  MovementAnalyzer analyzer;

  /// Seans içinde hareket değişince: kamera açık kalır, yeni hareketin
  /// analizörü sıfırdan (kalibrasyonla) başlar.
  void switchSpec(MovementSpec next, {int? targetHoldMs}) {
    spec = next;
    _targetHoldMs = targetHoldMs;
    analyzer = MovementAnalyzer(next, targetHoldMs: targetHoldMs, prescribedRepMs: prescribedRepMs, debug: debug);
    if (paused) analyzer.pause();
    output = null;
    guide = null;
    _lastGuideKey = null;
    framesReceived = 0;
    framesWithPose = 0;
    _troubleSince = null;
    needsHelp = false;
    notifyListeners();
  }

  int? get targetHoldMs => _targetHoldMs;

  void setDebug(bool on) {
    debug = on;
    analyzer.debug = on;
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

  /// Kamera sistem tarafından kesildi (iOS: arama, çoklu görev, arka plan).
  bool cameraInterrupted = false;
  String? interruptionReason;

  /// Uygulama arka plandayken kamera kapatıldı; dönünce yeniden açılır.
  bool suspended = false;

  /// Algılama uzun süredir yetersiz: kullanıcıya seçenek gösterilmeli.
  bool needsHelp = false;
  int? _troubleSince;
  int _lastT = 0;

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
      final s = await source.start(front: front, model: model);
      textureId = s.textureId;
      frontCamera = s.front;
      activeModel = s.model ?? model;
      phase = LiveCoachPhase.running;
      // Yeni açılan oturum kesintili değildir (iOS'ta arka plandan dönüşte
      // "kesinti bitti" bildirimi gelmeyebilir).
      if (cameraInterrupted) {
        cameraInterrupted = false;
        interruptionReason = null;
        if (!paused && !suspended) analyzer.resume();
      }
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

  void _trackTrouble(AnalyzerOutput out, int t) {
    final ok = out.state == CoachState.active || out.state == CoachState.paused || paused;
    if (ok) {
      _troubleSince = null;
      if (needsHelp) needsHelp = false;
      return;
    }
    _troubleSince ??= t;
    if (!needsHelp && t - _troubleSince! >= troubleAfterMs) {
      needsHelp = true;
      recorder?.event(AnalysisEvent(t, 'needsHelp', {'state': out.state.name, 'issue': out.issue?.name}));
    }
  }

  /// Kullanıcı yardım seçeneklerini kapattı (kamerayı yeniden konumlayacak):
  /// süre baştan sayılır.
  void dismissHelp() {
    needsHelp = false;
    _troubleSince = _lastT;
    notifyListeners();
  }

  /// Yeniden kalibrasyon: sayılmış tekrarlar korunur.
  void recalibrate() {
    analyzer.recalibrate(_lastT);
    for (final e in analyzer.drainEvents()) {
      recorder?.event(e);
    }
    needsHelp = false;
    _troubleSince = _lastT;
    notifyListeners();
  }

  /// Tek bir native olayını işler (testlerde doğrudan çağrılır).
  @visibleForTesting
  void handle(PoseStreamEvent e) {
    _lastEvent = DateTime.now();
    stalled = false;
    switch (e) {
      case PoseFrameEvent(:final frame, :final timestampMs, :final raw):
        if (phase == LiveCoachPhase.finished) return;
        framesReceived++;
        _lastT = timestampMs;
        final rec = recorder;
        if (rec != null) {
          final r = raw ?? frame?.encode();
          if (r != null) rec.frame(timestampMs, r);
        }
        if (paused || cameraInterrupted) return;
        final out = frame == null ? analyzer.processMissing(timestampMs) : analyzer.process(frame);
        if (frame != null) framesWithPose++;
        output = out;
        for (final ev in analyzer.drainEvents()) {
          rec?.event(ev);
        }
        final cue = out.speak;
        if (cue != null && cue.speak) onSpeak?.call(cue);
        _updateGuide(out);
        _trackTrouble(out, timestampMs);
      case PreviewInfoEvent(:final width, :final height, :final rotation):
        previewWidth = width;
        previewHeight = height;
        this.rotation = rotation;
      case TransformEvent(:final rotation):
        this.rotation = rotation;
      case StatsEvent(:final fps, :final inferenceMs):
        this.fps = fps;
        this.inferenceMs = inferenceMs;
        recorder?.stats(_lastT, fps, inferenceMs);
      case CameraStateEvent(:final state, :final reason):
        recorder?.camera(_lastT, state);
        switch (state) {
          case 'interrupted':
          case 'error':
            if (!cameraInterrupted) {
              cameraInterrupted = true;
              interruptionReason = reason;
              // Kesinti sırasında yarım kalan tekrar sayılmaz.
              if (!paused) analyzer.pause();
            }
          case 'resumed':
          case 'restarted':
            if (cameraInterrupted) {
              cameraInterrupted = false;
              interruptionReason = null;
              if (!paused) analyzer.resume();
            }
        }
    }
    notifyListeners();
  }

  void togglePause() {
    paused = !paused;
    paused ? analyzer.pause() : analyzer.resume();
    notifyListeners();
  }

  /// Uygulama arka plana geçti: kamera kapatılır, yarım tekrar bırakılır.
  Future<void> suspend() async {
    if (!running || suspended) return;
    suspended = true;
    if (!paused) analyzer.pause();
    recorder?.camera(_lastT, 'background');
    await source.stop();
    notifyListeners();
  }

  /// Uygulama öne geldi: kamera aynı ayarlarla yeniden açılır.
  Future<void> resumeFromBackground({required bool front}) async {
    if (!suspended || phase == LiveCoachPhase.finished) return;
    suspended = false;
    phase = LiveCoachPhase.idle;
    recorder?.camera(_lastT, 'foreground');
    await start(front: front);
    if (!paused) analyzer.resume();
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
