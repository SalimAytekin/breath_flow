import 'dart:math' as math;

import 'cue_manager.dart';
import 'movement_spec.dart';
import 'pose_filter.dart';
import 'pose_frame.dart';
import 'rep_patterns.dart';

/// Kamera koçu seans durumu.
enum CoachState {
  /// Henüz kimse görünmüyor ya da gerekli noktalar yok.
  searching,

  /// Kişi görünüyor ama konum/açı uygun değil.
  positioning,

  /// Kişi başlangıç pozisyonunda hareketsiz bekliyor; ölçüler alınıyor.
  calibrating,

  /// Hareket değerlendiriliyor.
  active,

  /// Aktif seansta algılama kayboldu.
  lost,
  paused,
}

/// Konumlandırma sorunları (öncelik sırasıyla).
enum PositionIssue { notVisible, tooClose, tooFar, wrongView, lowVisibility, notStill, notInStartPosition }

class AnalyzerOutput {
  final CoachState state;
  final int reps;
  final int partials;
  final String phase;
  final double progress;
  final double holdProgress;
  final Map<String, double> metrics;
  final PositionIssue? issue;
  final double calibrationProgress;

  /// Bu karede sesli söylenecek mesaj (varsa).
  final Cue? speak;

  /// Ekranda gösterilecek mesaj (varsa).
  final Cue? show;
  final List<String> activeFaults;
  final BodySide side;
  final PoseFrame? frame;

  /// Dönüşümlü tutma deseninde bu tekrarda tamamlanan taraflar ('left'/'right').
  final Set<String> doneSides;

  const AnalyzerOutput({
    required this.state,
    required this.reps,
    required this.partials,
    required this.phase,
    required this.progress,
    required this.holdProgress,
    required this.metrics,
    required this.side,
    this.issue,
    this.calibrationProgress = 0,
    this.speak,
    this.show,
    this.activeFaults = const [],
    this.frame,
    this.doneSides = const {},
  });
}

/// Seans sonunda yalnızca gerçekten ölçülen bilgiler.
class MovementSummary {
  final String specId;
  final int reps;
  final int partialAttempts;
  final int durationMs;
  final int activeMs;

  /// Aktif sürenin ne kadarında kişi güvenilir şekilde izlenebildi (0..1).
  /// Bu bir "doğruluk" puanı değildir: yalnızca izleme kapsamıdır.
  final double trackingCoverage;
  final List<RepRecord> repRecords;
  final Map<String, int> faultCounts;
  final Set<String> lowConfidenceFaults;
  final String? romMetric;
  final List<double> romValues;

  /// Tutuşlu hareketlerde pozisyonda geçen süre (ms).
  final int heldMs;

  const MovementSummary({
    required this.specId,
    required this.reps,
    required this.partialAttempts,
    required this.durationMs,
    required this.activeMs,
    required this.trackingCoverage,
    required this.repRecords,
    required this.faultCounts,
    required this.lowConfidenceFaults,
    required this.romMetric,
    required this.romValues,
    this.heldMs = 0,
  });

  double? get romMean => romValues.isEmpty ? null : romValues.reduce((a, b) => a + b) / romValues.length;
  double? get romBest => romValues.isEmpty ? null : romValues.reduce(math.max);

  double? get leftPeakMean {
    final l = repRecords.map((r) => r.leftPeak).whereType<double>().toList();
    return l.isEmpty ? null : l.reduce((a, b) => a + b) / l.length;
  }

  double? get rightPeakMean {
    final l = repRecords.map((r) => r.rightPeak).whereType<double>().toList();
    return l.isEmpty ? null : l.reduce((a, b) => a + b) / l.length;
  }

  double? get meanRepMs => repRecords.isEmpty ? null : repRecords.map((r) => r.durationMs).reduce((a, b) => a + b) / repRecords.length;

  Map<String, dynamic> toJson() => {
        'spec': specId,
        'reps': reps,
        'partials': partialAttempts,
        'durationMs': durationMs,
        'activeMs': activeMs,
        'coverage': trackingCoverage,
        'rom': romValues,
        'romMetric': romMetric,
        'faults': faultCounts,
        'lowConfidence': lowConfidenceFaults.toList(),
        'left': leftPeakMean,
        'right': rightPeakMean,
        'meanRepMs': meanRepMs,
        if (heldMs > 0) 'heldMs': heldMs,
      };
}

/// Ortak hareket değerlendirme motoru. Platformdan bağımsızdır; native
/// katman yalnızca [PoseFrame] üretir. Tüm zaman hesapları karelerin
/// zaman damgasıyla yapılır (duvar saati kullanılmaz), bu yüzden testler
/// deterministiktir.
class MovementAnalyzer {
  final MovementSpec spec;
  final PoseFilter filter;
  final CueManager cues;
  final RepDetector detector;

  /// Aktif seansta bu süreden uzun algılama kaybı "lost" sayılır.
  final int lostAfterMs;

  /// Konum uygun olduktan sonra kalibrasyona geçmeden önceki bekleme.
  final int settleMs;

  /// Hareketsizlik eşiği: gerekli noktaların ortalama hızı (boy/sn).
  final double stillSpeed;

  /// Tutuşlu hareketlerde seansın süre hedefi (ms); tutma göstergesi buna göre dolar.
  final int? targetHoldMs;

  MovementAnalyzer(this.spec,
      {PoseFilter? filter, CueManager? cues, this.lostAfterMs = 700, this.settleMs = 600, this.stillSpeed = 0.06, this.targetHoldMs})
      : filter = filter ?? PoseFilter(),
        cues = cues ?? CueManager(),
        detector = RepDetector.forPattern(spec.pattern);

  CoachState state = CoachState.searching;
  BodySide side = BodySide.left;
  bool _sideLocked = false;
  final Map<String, double> baseline = {};
  final Map<String, ScalarEma> _smooth = {};
  final Map<String, List<double>> _calibSamples = {};
  int? _okSince;
  int? _calibStart;
  int? _badSince;
  int? _firstMs;
  int _lastMs = 0;
  int _activeMs = 0;
  int _trackedMs = 0;
  /// Durgunluk penceresi: son [stillWindowMs] içindeki filtrelenmiş kareler.
  final List<PoseFrame> _recent = [];
  static const stillWindowMs = 500;
  final List<RepRecord> _reps = [];
  final Map<String, int> _faultCounts = {};
  final Map<String, int> _faultSince = {};
  final Set<String> _faultCountedThisRep = {};
  bool _pausedFlag = false;

  // ── genel kontrol ──

  void pause() {
    _pausedFlag = true;
    state = CoachState.paused;
  }

  void resume() {
    _pausedFlag = false;
    state = baseline.isEmpty ? CoachState.searching : CoachState.active;
    _badSince = null;
    filter.reset();
  }

  /// Kişi görünmüyorsa (poz yok) çağrılır.
  AnalyzerOutput processMissing(int tMs) => _missing(tMs, PositionIssue.notVisible);

  AnalyzerOutput process(PoseFrame raw) {
    final t = raw.timestampMs;
    _firstMs ??= t;
    final dt = _lastMs == 0 ? 0 : (t - _lastMs).clamp(0, 300);
    _lastMs = t;
    if (_pausedFlag) return _out(t, metrics: const {});

    final f = filter.apply(raw);
    if (!_sideLocked) side = _pickSide(f);

    final issue = _positionIssue(f);
    final speed = _speed(f);
    _recent.add(f);
    while (_recent.length > 2 && f.timestampMs - _recent.first.timestampMs > stillWindowMs) {
      _recent.removeAt(0);
    }

    if (state == CoachState.active || state == CoachState.lost) _activeMs += dt;

    if (issue != null) {
      return _missing(t, issue, frame: f);
    }
    _badSince = null;

    final metrics = _computeMetrics(f, t);

    switch (state) {
      case CoachState.searching:
      case CoachState.positioning:
        _okSince ??= t;
        final inStart = spec.startPosition?.call(metrics) ?? true;
        if (!inStart) {
          _okSince = t;
          state = CoachState.positioning;
          return _out(t, metrics: metrics, issue: PositionIssue.notInStartPosition, frame: f, cue: Cue(spec.startCue, CueKind.positioning, priority: 5));
        }
        if (t - _okSince! >= settleMs) {
          state = CoachState.calibrating;
          _calibStart = t;
          _calibSamples.clear();
        } else {
          state = CoachState.positioning;
        }
        return _out(t, metrics: metrics, frame: f);
      case CoachState.calibrating:
        final inStart = spec.startPosition?.call(metrics) ?? true;
        if (speed > stillSpeed || !inStart) {
          _calibStart = t;
          _calibSamples.clear();
          return _out(t,
              metrics: metrics,
              issue: inStart ? PositionIssue.notStill : PositionIssue.notInStartPosition,
              frame: f,
              cue: Cue(inStart ? 'holdStill' : spec.startCue, CueKind.positioning, priority: 5));
        }
        for (final k in spec.calibrationMetrics) {
          final v = metrics[k];
          if (v != null && !v.isNaN) (_calibSamples[k] ??= []).add(v);
        }
        final prog = ((t - _calibStart!) / spec.calibrationMs).clamp(0.0, 1.0);
        if (prog >= 1) {
          for (final e in _calibSamples.entries) {
            final s = [...e.value]..sort();
            baseline[e.key] = s[s.length ~/ 2]; // medyan: ani sıçramalara dayanıklı
          }
          _sideLocked = true;
          state = CoachState.active;
          detector.reset();
          _smooth.clear();
          return _out(t, metrics: _computeMetrics(f, t), frame: f, cue: const Cue('begin', CueKind.info, priority: 3));
        }
        return _out(t, metrics: metrics, frame: f, calibration: prog);
      case CoachState.lost:
        state = CoachState.active;
        return _active(f, t, metrics, dt, extraCue: const Cue('backInView', CueKind.info, priority: 2, speak: false));
      case CoachState.active:
        return _active(f, t, metrics, dt);
      case CoachState.paused:
        return _out(t, metrics: metrics, frame: f);
    }
  }

  AnalyzerOutput _active(PoseFrame f, int t, Map<String, double> metrics, int dt, {Cue? extraCue}) {
    _trackedMs += dt;
    final candidates = <Cue>[];
    if (extraCue != null) candidates.add(extraCue);
    final value = metrics[spec.pattern.metric] ?? double.nan;
    for (final e in detector.update(value, t)) {
      switch (e.type) {
        case PatternEventType.repCompleted:
          _reps.add(e.rep!);
          _faultCountedThisRep.clear();
          candidates.add(Cue('rep', CueKind.rep, priority: 1, args: ['${detector.reps}']));
        case PatternEventType.partialAttempt:
          candidates.add(const Cue('partial', CueKind.form, priority: 2));
        case PatternEventType.holdStarted:
          candidates.add(const Cue('hold', CueKind.progress, priority: 2));
        case PatternEventType.holdLost:
          candidates.add(const Cue('holdLost', CueKind.form, priority: 2));
        case PatternEventType.sideDone:
          final ad = detector is AlternatingHoldDetector ? detector as AlternatingHoldDetector : null;
          final other = (ad?.doneSides.length ?? 0) < 2;
          candidates.add(Cue(other ? 'otherSide' : 'backToCenter', CueKind.progress, priority: 2));
        case PatternEventType.wrongDirection:
          candidates.add(const Cue('otherSide', CueKind.form, priority: 2));
        case PatternEventType.idle:
          candidates.add(const Cue('keepMoving', CueKind.form, priority: 2));
        case PatternEventType.targetReached:
          break;
      }
    }
    final active = <String>[];
    for (var i = 0; i < spec.faults.length; i++) {
      final r = spec.faults[i];
      final key = '$i';
      if (r.phases.isNotEmpty && !r.phases.contains(detector.phase)) {
        _faultSince.remove(key);
        continue;
      }
      var m = metrics[r.metric];
      if (m == null || m.isNaN) {
        _faultSince.remove(key);
        continue;
      }
      if (r.relative) m = m - (baseline[r.metric] ?? 0);
      final bad = r.above ? m > r.threshold : m < r.threshold;
      if (!bad) {
        _faultSince.remove(key);
        continue;
      }
      final since = _faultSince[key] ??= t;
      if (t - since >= r.minDurationMs) {
        if (!active.contains(r.id)) active.add(r.id);
        if (_faultCountedThisRep.add(r.id)) _faultCounts[r.id] = (_faultCounts[r.id] ?? 0) + 1;
        candidates.add(Cue(r.id, CueKind.form, priority: r.severity + 1, speak: !r.lowConfidence));
      }
    }
    return _out(t, metrics: metrics, frame: f, cues: candidates, faults: active);
  }

  AnalyzerOutput _missing(int t, PositionIssue issue, {PoseFrame? frame}) {
    _okSince = null;
    if (state == CoachState.active || state == CoachState.lost) {
      _badSince ??= t;
      if (t - _badSince! >= lostAfterMs) state = CoachState.lost;
      return _out(t, metrics: const {}, issue: issue, frame: frame, cue: Cue('issue.${issue.name}', CueKind.positioning, priority: 5));
    }
    if (state == CoachState.calibrating) _calibSamples.clear();
    state = frame == null ? CoachState.searching : CoachState.positioning;
    return _out(t, metrics: const {}, issue: issue, frame: frame, cue: Cue('issue.${issue.name}', CueKind.positioning, priority: 5));
  }

  AnalyzerOutput _out(int t,
      {required Map<String, double> metrics,
      PositionIssue? issue,
      PoseFrame? frame,
      Cue? cue,
      List<Cue>? cues,
      List<String> faults = const [],
      double calibration = 0}) {
    final list = [if (cue != null) cue, ...?cues];
    final spoken = cues == null && cue == null ? null : this.cues.offer(list, t);
    final d = detector;
    final hp = switch (d) {
      AlternatingHoldDetector a => a.holdProgress,
      HoldDetector h => targetHoldMs == null || targetHoldMs! <= 0 ? 0.0 : (h.heldMs / targetHoldMs!).clamp(0.0, 1.0),
      _ => 0.0,
    };
    return AnalyzerOutput(
      state: state,
      reps: detector.reps,
      partials: detector is CyclicRepDetector ? (detector as CyclicRepDetector).partials : 0,
      phase: detector.phase,
      progress: state == CoachState.active ? detector.progress : 0,
      holdProgress: hp,
      metrics: metrics,
      side: side,
      issue: issue,
      calibrationProgress: state == CoachState.active ? 1 : calibration,
      speak: spoken,
      show: this.cues.visibleAt(t),
      activeFaults: faults,
      frame: frame,
      doneSides: detector is AlternatingHoldDetector ? (detector as AlternatingHoldDetector).doneSides : const {},
    );
  }

  Map<String, double> _computeMetrics(PoseFrame f, int t) {
    final ctx = MetricContext(side: side, baseline: baseline);
    final out = <String, double>{};
    for (final m in spec.metrics.values) {
      final visOk = m.needs.every((l) => f.vis(l) >= m.minVisibility);
      if (!visOk) {
        out[m.id] = double.nan;
        continue;
      }
      final raw = m.fn(f, ctx);
      out[m.id] = m.smoothMs <= 0 ? raw : (_smooth[m.id] ??= ScalarEma(m.smoothMs)).update(raw, t);
    }
    return out;
  }

  BodySide _pickSide(PoseFrame f) {
    if (spec.view == CameraView.front) return BodySide.left;
    double score(BodySide s) => [Lm.leftShoulder, Lm.leftHip, Lm.leftKnee, Lm.leftAnkle].map((l) => f.vis(sideLm(s, l))).reduce((a, b) => a + b);
    return score(BodySide.left) >= score(BodySide.right) ? BodySide.left : BodySide.right;
  }

  PositionIssue? _positionIssue(PoseFrame f) {
    final req = spec.requiredFor(side);
    var minVis = 1.0;
    var outOfFrame = false;
    var minY = 1.0, maxY = 0.0;
    for (final l in req) {
      final v = f.vis(l);
      if (v < minVis) minVis = v;
      if (!f.inFrame(l)) outOfFrame = true;
      final y = f.p(l).y;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }
    if (minVis < spec.minVisibility * 0.6) return PositionIssue.notVisible;
    var h = maxY - minY;
    if (spec.lying) {
      // yatan kişide boy yatay uzanır
      var minX = double.infinity, maxX = double.negativeInfinity;
      for (final l in req) {
        final x = f.p(l).x;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
      }
      h = math.max(h, maxX - minX);
    }
    if (outOfFrame) return h > spec.maxBodyHeight * 0.9 ? PositionIssue.tooClose : PositionIssue.notVisible;
    if (h > spec.maxBodyHeight) return PositionIssue.tooClose;
    if (h < spec.minBodyHeight) return PositionIssue.tooFar;
    if (minVis < spec.minVisibility) return PositionIssue.lowVisibility;
    if (spec.viewCheck != null && !spec.viewCheck!(f, side)) return PositionIssue.wrongView;
    return null;
  }

  /// Gerekli noktaların ortalama hızı (yükseklik birimi / saniye).
  /// Pencere başı ile şimdiki kare arasındaki net yer değiştirme / süre.
  /// Kare kare toplamak landmark titremesini hız sanıyordu (cihaz testi
  /// 2026-12-06: kullanıcı hareketsizken kalibrasyon hiç bitmedi); net yer
  /// değiştirmede sıfır ortalamalı titreme birbirini götürür.
  double _speed(PoseFrame f) {
    if (_recent.length < 2) return 0;
    final first = _recent.first;
    final dt = (f.timestampMs - first.timestampMs) / 1000.0;
    if (dt < 0.15) return 0;
    final req = spec.requiredFor(side);
    var sum = 0.0;
    for (final l in req) {
      sum += (f.p(l) - first.p(l)).length;
    }
    return sum / req.length / dt;
  }

  MovementSummary summary() {
    final rom = <double>[];
    for (final r in _reps) {
      final v = spec.romTransform == null ? r.extreme : spec.romTransform!(r.extreme);
      if (!v.isNaN) rom.add(v);
    }
    return MovementSummary(
      specId: spec.id,
      reps: detector.reps,
      partialAttempts: detector is CyclicRepDetector ? (detector as CyclicRepDetector).partials : 0,
      durationMs: _firstMs == null ? 0 : _lastMs - _firstMs!,
      activeMs: _activeMs,
      trackingCoverage: _activeMs == 0 ? 0 : (_trackedMs / _activeMs).clamp(0.0, 1.0),
      repRecords: List.unmodifiable(_reps),
      faultCounts: Map.unmodifiable(_faultCounts),
      lowConfidenceFaults: {for (final r in spec.faults) if (r.lowConfidence && _faultCounts.containsKey(r.id)) r.id},
      romMetric: spec.romMetric,
      romValues: rom,
      heldMs: switch (detector) {
        HoldDetector h => h.heldMs,
        ActivityDetector a => a.movingMs,
        _ => 0,
      },
    );
  }
}
