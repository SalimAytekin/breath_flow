import 'dart:math' as math;

import 'cue_manager.dart';
import 'geometry.dart';
import 'movement_spec.dart';
import 'pose_filter.dart';
import 'pose_frame.dart';
import 'pose_guard.dart';
import 'rep_patterns.dart';

/// Ortak Dart analiz motorunun sürümü. Landmark kayıtlarına yazılır; kayıt
/// oynatma testlerinde eski/yeni algoritma karşılaştırması bununla ayrılır.
const coachEngineVersion = '3.0.0';

/// Motorun karar olayları: kayıt dosyasına ve hata ayıklama paneline gider.
class AnalysisEvent {
  final int t;
  final String type;
  final Map<String, Object?> data;
  const AnalysisEvent(this.t, this.type, [this.data = const {}]);

  Map<String, Object?> toJson() => {'t': t, 'type': type, if (data.isNotEmpty) 'data': data};
}

/// Bir form kuralının bu karedeki durumu (hata ayıklama).
class FaultDebug {
  final String id;
  final String metric;
  final double? value;
  final double threshold;
  final bool above;

  /// 'ok' | 'pending' | 'active' | 'noData' | 'phaseOff'
  final String status;
  const FaultDebug(this.id, this.metric, this.value, this.threshold, this.above, this.status);
}

/// Geliştirici paneli için ayrıntılı durum. Yalnız [MovementAnalyzer.debug]
/// açıkken üretilir.
class AnalyzerDebug {
  final PoseFrame? raw;
  final PoseFrame? filtered;
  final Map<String, double> metricVisibility;
  final Map<String, double> baseline;
  final bool sideLocked;
  final List<FaultDebug> faults;
  final String? lastRepDecision;
  final String? lostReason;
  final GuardResult? guard;
  final List<AnalysisEvent> recentEvents;
  const AnalyzerDebug({
    this.raw,
    this.filtered,
    this.metricVisibility = const {},
    this.baseline = const {},
    this.sideLocked = false,
    this.faults = const [],
    this.lastRepDecision,
    this.lostReason,
    this.guard,
    this.recentEvents = const [],
  });
}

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
enum PositionIssue {
  notVisible,
  tooClose,
  tooFar,

  /// Kişi görünüyor ama kollarını kaldırınca elleri kadrajdan çıkacak.
  needRoom,
  wrongView,
  lowVisibility,
  notStill,
  notInStartPosition,
}

class AnalyzerOutput {
  final CoachState state;
  final int reps;
  final int partials;
  final String phase;
  final double progress;
  final double holdProgress;

  /// Tutuşlu harekette toplam tutulan süre (ms); diğerlerinde 0.
  final int heldMs;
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

  /// Yalnız hata ayıklama açıkken.
  final AnalyzerDebug? debug;

  const AnalyzerOutput({
    required this.state,
    required this.reps,
    required this.partials,
    required this.phase,
    required this.progress,
    required this.holdProgress,
    this.heldMs = 0,
    required this.metrics,
    required this.side,
    this.issue,
    this.calibrationProgress = 0,
    this.speak,
    this.show,
    this.activeFaults = const [],
    this.frame,
    this.doneSides = const {},
    this.debug,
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

  /// Sayılmayan tekrarlar, nedene göre ([RepReject]).
  final Map<String, int> rejectedReps;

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
    this.rejectedReps = const {},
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
        if (rejectedReps.isNotEmpty) 'rejected': rejectedReps,
      };
}

/// Ortak hareket değerlendirme motoru. Platformdan bağımsızdır; native
/// katman yalnızca [PoseFrame] üretir. Tüm zaman hesapları karelerin
/// zaman damgasıyla yapılır (duvar saati kullanılmaz), bu yüzden testler
/// deterministiktir.
class MovementAnalyzer {
  final MovementSpec spec;
  final PoseFilter filter;
  final PoseGuard guard;
  final CueManager cues;
  final RepDetector detector;

  /// Hata ayıklama paneli için ayrıntılı çıktı üretilsin mi?
  bool debug;

  /// Takip kaybı bu süreyi aşınca yarım kalan tekrar bırakılır (ms).
  final int phaseResetAfterMs;

  /// Yandan çekimde öbür tarafın bu süre boyunca belirgin daha görünür
  /// olması taraf değişimi sayılır (ms).
  final int sideFlipMs;

  /// Bir tekrar sırasında vücudun yatayda kayabileceği en büyük mesafe
  /// (gövde boyu). Aşılırsa (yürüyüp gitme, telefona uzanma) tekrar sayılmaz.
  final double bodyMoveTorso;

  /// Aktif seansta bu süreden uzun algılama kaybı "lost" sayılır.
  final int lostAfterMs;

  /// Takip sırasında kayıp bu süreden kısaysa konum uyarısı sesli söylenmez.
  final int speakIssueAfterMs;

  /// Güvenle görülen noktanın görüntü kenarından taşabileceği pay (yükseklik oranı).
  final double edgeToleranceRatio;

  /// Konum uygun olduktan sonra kalibrasyona geçmeden önceki bekleme.
  final int settleMs;

  /// Hareketsizlik eşiği: gerekli noktaların ortalama hızı (boy/sn).
  final double stillSpeed;

  /// Hareket sırasında yanlış açı bu süreden uzun sürerse söylenir (ms).
  final int wrongViewAfterMs;

  /// Yandan çekimde kameraya uzak (örtülen) noktalar için aranan güven.
  static const farVisibility = 0.35;

  /// Setler arasında yer değiştiren kişinin ölçüleri bu kadar durunca yenilenir (ms).
  static const rebaseMs = 700;

  /// Tutuşlu hareketlerde seansın süre hedefi (ms); tutma göstergesi buna göre dolar.
  final int? targetHoldMs;

  /// [prescribedRepMs]: reçetedeki bir tekrarın süresi (tempo). Döngüsel
  /// desende izin verilen en uzun tekrar bunun 3 katına kadar uzar.
  MovementAnalyzer(this.spec,
      {PoseFilter? filter,
      PoseGuard? guard,
      CueManager? cues,
      this.lostAfterMs = 700,
      this.speakIssueAfterMs = 2000,
      this.edgeToleranceRatio = 0.04,
      this.settleMs = 600,
      this.stillSpeed = 0.06,
      this.wrongViewAfterMs = 1500,
      this.targetHoldMs,
      int? prescribedRepMs,
      this.debug = false,
      this.phaseResetAfterMs = 700,
      this.sideFlipMs = 1000,
      this.bodyMoveTorso = 1.2})
      : filter = filter ?? PoseFilter(tauMs: spec.filterMs),
        guard = guard ?? PoseGuard(),
        cues = cues ?? CueManager(),
        detector = RepDetector.forPattern(spec.pattern, maxRepMs: prescribedRepMs == null ? null : prescribedRepMs * 3) {
    detector.veto = _vetoRep;
  }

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

  /// [ActivityPattern] için son bir saniyenin kareleri.
  final List<PoseFrame> _track = [];
  final List<RepRecord> _reps = [];
  final Map<String, int> _faultCounts = {};
  final Map<String, int> _faultSince = {};
  final Set<String> _faultCountedThisRep = {};
  /// Son sesli uyarılan form hatası; düzelince bir kez övülür.
  String? _toldFault;
  int? _fixedSince;
  static const correctedAfterMs = 2500;
  bool _pausedFlag = false;
  bool _everActive = false;
  final Map<String, int> _rejected = {};
  final List<AnalysisEvent> _events = [];
  final List<AnalysisEvent> _recentEvents = [];
  String? _lastRepDecision;
  String? _lostReason;
  GuardResult? _lastGuard;
  PoseFrame? _lastRaw;
  int? _flipSince;
  bool _phaseResetDone = false;
  // tekrar boyunca vücut kayması
  double? _repStartX;
  double _repMaxShift = 0;
  int? _viewBadSince;
  bool _rebase = false;
  int? _rebaseSince;
  final Map<String, List<double>> _rebaseSamples = {};
  final Map<BodySide, Map<String, Set<Lm>>> _metricNeeds = {};

  /// Son çağrıdan beri oluşan karar olayları (kayıt için); çağrınca boşalır.
  List<AnalysisEvent> drainEvents() {
    final out = List<AnalysisEvent>.of(_events);
    _events.clear();
    return out;
  }

  void _event(int t, String type, [Map<String, Object?> data = const {}]) {
    final e = AnalysisEvent(t, type, data);
    _events.add(e);
    if (_events.length > 500) _events.removeAt(0);
    _recentEvents.add(e);
    if (_recentEvents.length > 8) _recentEvents.removeAt(0);
  }

  void _setState(CoachState next, int t) {
    if (next == state) return;
    _event(t, 'state', {'from': state.name, 'to': next.name});
    state = next;
  }

  /// Kalibrasyonu yeniden başlatır; sayılmış tekrarlar korunur.
  void recalibrate(int tMs) {
    detector.resetPhase();
    baseline.clear();
    _sideLocked = false;
    _okSince = null;
    _calibStart = null;
    _calibSamples.clear();
    guard.resetCalibration();
    _event(tMs, 'recalibrate');
    _setState(CoachState.searching, tMs);
  }

  /// Yeni set: sayılmış tekrarlar kalır, tutuş göstergesi sıfırdan dolar. Kişi
  /// dinlenirken yer değiştirmiş olabileceği için başlangıç ölçüleri, kişi
  /// başlangıçta kısa bir an durunca sessizce yenilenir; beklenmez.
  void newSet() {
    _heldBase = switch (detector) { HoldDetector h => h.heldMs, _ => 0 };
    detector.resetPhase();
    cues.reset();
    _toldFault = null;
    if (spec.calibrationMetrics.isEmpty || baseline.isEmpty) return;
    _rebase = true;
    _rebaseSince = null;
    _rebaseSamples.clear();
  }

  int _heldBase = 0;

  /// [newSet] sonrası: kişi başlangıçta duruyorsa ölçüleri toplar, dolunca yeniler.
  void _rebaseIfStill(PoseFrame f, int t, Map<String, double> metrics, double speed) {
    if (!_rebase) return;
    // Başlangıç şartı, eski ölçülere bağlı metriklerle değil ham değerlerle denetlenir.
    final raw = _computeRaw(f);
    if (speed > stillSpeed || !(spec.startPosition?.call({...metrics, ...raw}) ?? true)) {
      _rebaseSince = null;
      _rebaseSamples.clear();
      return;
    }
    _rebaseSince ??= t;
    for (final e in raw.entries) {
      if (!e.value.isNaN) (_rebaseSamples[e.key] ??= []).add(e.value);
    }
    if (t - _rebaseSince! < rebaseMs) return;
    _rebase = false;
    for (final e in _rebaseSamples.entries) {
      baseline[e.key] = _median(e.value);
    }
    _rebaseSamples.clear();
    _smooth.clear();
    detector.resetPhase();
    _event(t, 'rebased', {'baseline': Map<String, double>.of(baseline)});
  }

  /// Kalibrasyon metriklerinin tabansız (ham) değerleri.
  Map<String, double> _computeRaw(PoseFrame f) {
    final ctx = MetricContext(side: side);
    return {for (final k in spec.calibrationMetrics) k: _visible(spec.metrics[k]!, f) ? spec.metrics[k]!.fn(f, ctx) : double.nan};
  }

  static double _median(List<double> v) {
    final s = [...v]..sort();
    return s[s.length ~/ 2];
  }

  String? _vetoRep(RepRecord r) {
    if (_repStartX != null && !spec.travels) {
      final torso = guard.torsoLength;
      if (torso != null && _repMaxShift > bodyMoveTorso * torso) return RepReject.bodyMoved;
    }
    return null;
  }

  double? _bodyX(PoseFrame f) {
    var sum = 0.0;
    var n = 0;
    for (final l in const [Lm.leftShoulder, Lm.rightShoulder, Lm.leftHip, Lm.rightHip, Lm.leftAnkle, Lm.rightAnkle]) {
      if (f.vis(l) < 0.5) continue;
      sum += f.p(l).x;
      n++;
    }
    return n < 2 ? null : sum / n;
  }

  Set<Lm> _needsOf(MetricDef m, PoseFrame f) {
    final bySide = _metricNeeds[side] ??= {};
    return bySide[m.id] ??= {...m.needs, ...f.readsOf((fr) => m.fn(fr, MetricContext(side: side, baseline: baseline)))};
  }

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
    guard.reset();
    detector.resetPhase();
  }

  /// Kişi görünmüyorsa (poz yok) çağrılır.
  AnalyzerOutput processMissing(int tMs) => _missing(tMs, PositionIssue.notVisible);

  AnalyzerOutput process(PoseFrame raw) {
    final t = raw.timestampMs;
    _firstMs ??= t;
    final dt = _lastMs == 0 ? 0 : (t - _lastMs).clamp(0, 300);
    _lastMs = t;
    if (_pausedFlag) return _out(t, metrics: const {});

    final g = guard.apply(raw, frontView: spec.view == CameraView.front);
    _lastGuard = g;
    _lastRaw = raw;
    if (g.swapped) _event(t, 'lrSwapFixed');
    if (g.heldPoints > 0) _event(t, 'jumpHeld', {'points': g.heldPoints});
    if (g.inconsistent.isNotEmpty) _event(t, 'inconsistent', {'points': [for (final l in g.inconsistent) l.name]});
    if (g.personSuspect && (state == CoachState.active || state == CoachState.lost || state == CoachState.calibrating)) {
      // Takip başka birine geçmiş olabilir: değerlendirme durur, yeniden kalibrasyon.
      _event(t, 'personSuspect');
      filter.reset();
      recalibrate(t);
      _lostReason = 'personSuspect';
      return _out(t, metrics: const {}, frame: g.frame, issue: PositionIssue.notInStartPosition, cue: const Cue('personChanged', CueKind.positioning, priority: 5));
    }

    final f = filter.apply(g.frame);
    if (!_sideLocked) {
      side = _pickSide(f);
    } else if (spec.view == CameraView.side && _sideFlipped(f, t)) {
      side = side == BodySide.left ? BodySide.right : BodySide.left;
      _metricNeeds.clear();
      detector.resetPhase();
      _event(t, 'sideFlip', {'side': side.name});
      _smooth.clear();
    }

    final issue = _positionIssue(f);
    final speed = _speed(f);
    _recent.add(f);
    while (_recent.length > 2 && f.timestampMs - _recent.first.timestampMs > stillWindowMs) {
      _recent.removeAt(0);
    }

    if (state == CoachState.active || state == CoachState.lost) _activeMs += dt;

    if (issue == PositionIssue.notInStartPosition) {
      // Gövde dik: yerde yapılan harekette ne başlangıç ne tekrar.
      return _missing(t, issue!, frame: f, key: spec.startCue);
    }
    if (issue != null) {
      return _missing(t, issue, frame: f);
    }
    _badSince = null;
    _phaseResetDone = false;
    _lostReason = null;

    final metrics = _computeMetrics(f, t);

    switch (state) {
      case CoachState.searching:
      case CoachState.positioning:
        _okSince ??= t;
        final inStart = spec.startPosition?.call(metrics) ?? true;
        if (!inStart) {
          _okSince = t;
          _setState(CoachState.positioning, t);
          return _out(t, metrics: metrics, issue: PositionIssue.notInStartPosition, frame: f, cue: Cue(spec.startCue, CueKind.positioning, priority: 5));
        }
        if (t - _okSince! >= settleMs) {
          _setState(CoachState.calibrating, t);
          _calibStart = t;
          _calibSamples.clear();
          guard.resetCalibration();
          // Kalibrasyon başlarken ne yapacağını sesli söyle: "Birkaç saniye hareketsiz kal".
          return _out(t, metrics: metrics, frame: f, cue: const Cue('holdStill', CueKind.positioning, priority: 5));
        } else {
          _setState(CoachState.positioning, t);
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
        guard.observeCalibration(f, frontView: spec.view == CameraView.front);
        final prog = ((t - _calibStart!) / spec.calibrationMs).clamp(0.0, 1.0);
        if (prog >= 1) {
          for (final e in _calibSamples.entries) {
            baseline[e.key] = _median(e.value); // ani sıçramalara dayanıklı
          }
          _sideLocked = true;
          guard.lockCalibration();
          _setState(CoachState.active, t);
          _event(t, 'calibrated', {'baseline': Map<String, double>.of(baseline), 'side': side.name, 'bones': guard.boneRef.length});
          // İlk kalibrasyonda sıfırdan; yeniden kalibrasyonda sayılmış tekrarlar korunur.
          _everActive ? detector.resetPhase() : detector.reset();
          _everActive = true;
          _smooth.clear();
          return _out(t, metrics: _computeMetrics(f, t), frame: f, cue: const Cue('begin', CueKind.info, priority: 3));
        }
        return _out(t, metrics: metrics, frame: f, calibration: prog);
      case CoachState.lost:
        _setState(CoachState.active, t);
        return _active(f, t, metrics, dt, extraCue: const Cue('backInView', CueKind.info, priority: 2, speak: false));
      case CoachState.active:
        _rebaseIfStill(f, t, metrics, speed);
        return _active(f, t, metrics, dt);
      case CoachState.paused:
        return _out(t, metrics: metrics, frame: f);
    }
  }

  AnalyzerOutput _active(PoseFrame f, int t, Map<String, double> metrics, int dt, {Cue? extraCue}) {
    _trackedMs += dt;
    final candidates = <Cue>[];
    if (extraCue != null) candidates.add(extraCue);
    final measured = metrics[spec.pattern.metric] ?? double.nan;
    final value = switch (spec.pattern) { ActivityPattern p => measured.isNaN ? measured : _pointRange(f, p), _ => measured };
    final restPhase = _isRestPhase(detector.phase);
    final x = _bodyX(f);
    if (_repStartX != null && x != null) _repMaxShift = math.max(_repMaxShift, (x - _repStartX!).abs());
    final events = detector.update(value, t);
    if (restPhase && !_isRestPhase(detector.phase)) {
      _repStartX = x;
      _repMaxShift = 0;
    }
    for (final e in events) {
      switch (e.type) {
        case PatternEventType.repCompleted:
          _reps.add(e.rep!);
          // Uyarılan hata bu tekrarda yok: düzeldiği söylenir.
          if (_toldFault != null && !_faultCountedThisRep.contains(_toldFault)) {
            _toldFault = null;
            candidates.add(const Cue('corrected', CueKind.progress, priority: 2));
          }
          _faultCountedThisRep.clear();
          _lastRepDecision = 'accepted #${detector.reps} · ${e.rep!.durationMs} ms';
          _event(t, 'repAccepted', {'n': detector.reps, 'ms': e.rep!.durationMs, 'extreme': _r(e.rep!.extreme), if (e.side != null) 'side': e.side});
          candidates.add(Cue('rep', CueKind.rep, priority: 1, args: ['${detector.reps}']));
        case PatternEventType.repRejected:
          final why = e.reason ?? 'unknown';
          _rejected[why] = (_rejected[why] ?? 0) + 1;
          _lastRepDecision = 'rejected: $why · ${e.rep?.durationMs ?? 0} ms';
          _event(t, 'repRejected', {'reason': why, 'ms': e.rep?.durationMs});
          if (why == RepReject.tooSlow) candidates.add(const Cue('repTooSlow', CueKind.form, priority: 2));
          if (why == RepReject.bodyMoved) candidates.add(const Cue('repBodyMoved', CueKind.form, priority: 2));
        case PatternEventType.partialAttempt:
          _event(t, 'partial');
          candidates.add(Cue(spec.partialCue, CueKind.form, priority: 2));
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
          // Tek yönlü tekrarda hedefe ulaşınca sesli övgü ve sonraki adım:
          // "Harika! Yavaşça indir" (dönüşümlüde her adımı söylemek çok sık olur).
          if (spec.pattern is CyclicPattern) {
            candidates.add(Cue('reached', CueKind.progress, priority: 1, args: [spec.guideBack]));
          }
      }
    }
    final active = <String>[];
    final dbg = debug ? <FaultDebug>[] : null;
    for (var i = 0; i < spec.faults.length; i++) {
      final r = spec.faults[i];
      final key = '$i';
      if (r.phases.isNotEmpty && !r.phases.contains(detector.phase)) {
        _faultSince.remove(key);
        dbg?.add(FaultDebug(r.id, r.metric, null, r.threshold, r.above, 'phaseOff'));
        continue;
      }
      var m = metrics[r.metric];
      if (m == null || m.isNaN) {
        // Kuralın kendi noktaları görünmüyor: bu karede değerlendirilmez.
        _faultSince.remove(key);
        dbg?.add(FaultDebug(r.id, r.metric, null, r.threshold, r.above, 'noData'));
        continue;
      }
      if (r.relative) m = m - (baseline[r.metric] ?? 0);
      final bad = r.above ? m > r.threshold : m < r.threshold;
      if (!bad) {
        _faultSince.remove(key);
        dbg?.add(FaultDebug(r.id, r.metric, m, r.threshold, r.above, 'ok'));
        continue;
      }
      final since = _faultSince[key] ??= t;
      if (t - since >= r.minDurationMs) {
        if (!active.contains(r.id)) active.add(r.id);
        if (_faultCountedThisRep.add(r.id)) {
          _faultCounts[r.id] = (_faultCounts[r.id] ?? 0) + 1;
          _event(t, 'fault', {'id': r.id, 'value': _r(m)});
        }
        candidates.add(Cue(r.id, CueKind.form, priority: r.severity + 1, speak: !r.lowConfidence));
        dbg?.add(FaultDebug(r.id, r.metric, m, r.threshold, r.above, 'active'));
      } else {
        dbg?.add(FaultDebug(r.id, r.metric, m, r.threshold, r.above, 'pending'));
      }
    }
    // Tekrarı olmayan harekette (tutuş): hata bir süredir yoksa düzelmiştir.
    if (_toldFault != null && (spec.pattern is HoldPattern || spec.pattern is ActivityPattern)) {
      if (active.contains(_toldFault)) {
        _fixedSince = null;
      } else if (t - (_fixedSince ??= t) >= correctedAfterMs) {
        _toldFault = null;
        _fixedSince = null;
        _faultCountedThisRep.clear();
        candidates.add(const Cue('corrected', CueKind.progress, priority: 2));
      }
    }
    return _out(t, metrics: metrics, frame: f, cues: candidates, faults: active, faultDebug: dbg);
  }

  AnalyzerOutput _missing(int t, PositionIssue issue, {PoseFrame? frame, String? key}) {
    final cueKey = key ?? switch (issue) { PositionIssue.wrongView => 'issue.wrongView${spec.view == CameraView.side ? 'Side' : 'Front'}', _ => 'issue.${issue.name}' };
    _okSince = null;
    _lostReason = issue.name;
    if (state == CoachState.active || state == CoachState.lost) {
      _badSince ??= t;
      if (t - _badSince! >= lostAfterMs) _setState(CoachState.lost, t);
      // Uzun ya da güvenilmez kayıpta yarım tekrar bırakılır: kayıp sırasında
      // geçen hareket yarım bilgiyle tekrar sayılmasın.
      if (!_phaseResetDone && t - _badSince! >= phaseResetAfterMs) {
        _phaseResetDone = true;
        if (!_isRestPhase(detector.phase)) _event(t, 'repDiscarded', {'reason': RepReject.trackingLost, 'phase': detector.phase});
        detector.resetPhase();
        _repStartX = null;
        filter.reset();
      }
      // Kısa kayıplar (bir iki saniyelik kadraj kenarı, örtüşme) sesli
      // söylenmez; yalnız ekranda görünür.
      final speakIt = t - _badSince! >= speakIssueAfterMs;
      return _out(t, metrics: const {}, issue: issue, frame: frame, cue: Cue(cueKey, CueKind.positioning, priority: 5, speak: speakIt));
    }
    if (state == CoachState.calibrating) _calibSamples.clear();
    _setState(frame == null ? CoachState.searching : CoachState.positioning, t);
    return _out(t, metrics: const {}, issue: issue, frame: frame, cue: Cue(cueKey, CueKind.positioning, priority: 5));
  }

  AnalyzerOutput _out(int t,
      {required Map<String, double> metrics,
      PositionIssue? issue,
      PoseFrame? frame,
      Cue? cue,
      List<Cue>? cues,
      List<String> faults = const [],
      List<FaultDebug>? faultDebug,
      double calibration = 0}) {
    final list = [if (cue != null) cue, ...?cues];
    final spoken = cues == null && cue == null ? null : this.cues.offer(list, t);
    if (spoken != null && spec.faults.any((r) => r.id == spoken.key)) {
      _toldFault = spoken.key;
      _fixedSince = null;
    }
    final d = detector;
    final hp = switch (d) {
      AlternatingHoldDetector a => a.holdProgress,
      HoldDetector h => targetHoldMs == null || targetHoldMs! <= 0 ? 0.0 : ((h.heldMs - _heldBase) / targetHoldMs!).clamp(0.0, 1.0),
      _ => 0.0,
    };
    return AnalyzerOutput(
      state: state,
      reps: detector.reps,
      partials: _partials,
      phase: detector.phase,
      progress: state == CoachState.active ? detector.progress : 0,
      holdProgress: hp,
      heldMs: d is HoldDetector ? d.heldMs : 0,
      metrics: metrics,
      side: side,
      issue: issue,
      calibrationProgress: state == CoachState.active ? 1 : calibration,
      speak: spoken,
      show: this.cues.visibleAt(t),
      activeFaults: faults,
      frame: frame,
      doneSides: detector is AlternatingHoldDetector ? (detector as AlternatingHoldDetector).doneSides : const {},
      debug: debug ? _debug(frame, metrics, faultDebug) : null,
    );
  }

  AnalyzerDebug _debug(PoseFrame? f, Map<String, double> metrics, List<FaultDebug>? faults) {
    final vis = <String, double>{};
    if (f != null) {
      for (final m in spec.metrics.values) {
        final needs = _metricNeeds[side]?[m.id];
        if (needs == null || needs.isEmpty) continue;
        vis[m.id] = needs.map(f.vis).reduce(math.min);
      }
    }
    return AnalyzerDebug(
      raw: _lastRaw,
      filtered: f,
      metricVisibility: vis,
      baseline: Map.of(baseline),
      sideLocked: _sideLocked,
      faults: faults ?? const [],
      lastRepDecision: _lastRepDecision,
      lostReason: _lostReason,
      guard: _lastGuard,
      recentEvents: List.of(_recentEvents),
    );
  }

  int get _partials => switch (detector) { CyclicRepDetector d => d.partials, AlternatingCyclicDetector d => d.partials, _ => 0 };

  static bool _isRestPhase(String p) => p == 'rest' || p == 'neutral' || p == 'out' || p == 'still';
  static double? _r(double v) => v.isNaN ? null : (v * 100).roundToDouble() / 100;

  /// Yandan çekimde öbür taraf kalıcı olarak belirgin daha görünürse true.
  bool _sideFlipped(PoseFrame f, int t) {
    double score(BodySide s) => [Lm.leftShoulder, Lm.leftHip, Lm.leftKnee, Lm.leftAnkle].map((l) => f.vis(sideLm(s, l))).reduce((a, b) => a + b);
    final other = side == BodySide.left ? BodySide.right : BodySide.left;
    if (score(other) > score(side) + 0.8) {
      _flipSince ??= t;
      if (t - _flipSince! >= sideFlipMs) {
        _flipSince = null;
        return true;
      }
    } else {
      _flipSince = null;
    }
    return false;
  }

  Map<String, double> _computeMetrics(PoseFrame f, int t) {
    final ctx = MetricContext(side: side, baseline: baseline);
    final out = <String, double>{};
    for (final m in spec.metrics.values) {
      // Her metrik kendi okuduğu noktaların görünürlüğüyle ayrı denetlenir.
      if (!_visible(m, f)) {
        out[m.id] = double.nan;
        continue;
      }
      final raw = m.fn(f, ctx);
      out[m.id] = m.smoothMs <= 0 ? raw : (_smooth[m.id] ??= ScalarEma(m.smoothMs)).update(raw, t);
    }
    return out;
  }

  bool _visible(MetricDef m, PoseFrame f) =>
      m.checksItself || _needsOf(m, f).every((l) => f.vis(l) >= (_isFar(l) ? math.min(m.minVisibility, farVisibility) : m.minVisibility));

  /// Yandan çekimde kameraya uzak taraftaki nokta (gövde kısmen örter).
  bool _isFar(Lm l) => spec.view == CameraView.side && l.name.startsWith(side == BodySide.left ? 'right' : 'left');

  /// [ActivityPattern] noktalarının son pencerede gezdiği genişlik (gövde boyu).
  double _pointRange(PoseFrame f, ActivityPattern p) {
    if (_track.isNotEmpty && f.timestampMs - _track.last.timestampMs > 400) _track.clear();
    _track.add(f);
    while (f.timestampMs - _track.first.timestampMs > p.windowMs) {
      _track.removeAt(0);
    }
    final torso = guard.torsoLength;
    if (torso == null || _track.length < 3) return 0;
    var sum = 0.0;
    for (final l in p.points) {
      var minX = double.infinity, maxX = double.negativeInfinity, minY = double.infinity, maxY = double.negativeInfinity;
      for (final q in _track) {
        final v = q.p(l);
        minX = math.min(minX, v.x);
        maxX = math.max(maxX, v.x);
        minY = math.min(minY, v.y);
        maxY = math.max(maxY, v.y);
      }
      sum += math.sqrt((maxX - minX) * (maxX - minX) + (maxY - minY) * (maxY - minY));
    }
    return sum / p.points.length / torso;
  }

  BodySide _pickSide(PoseFrame f) {
    if (spec.view == CameraView.front) return BodySide.left;
    double score(BodySide s) => [Lm.leftShoulder, Lm.leftHip, Lm.leftKnee, Lm.leftAnkle].map((l) => f.vis(sideLm(s, l))).reduce((a, b) => a + b);
    return score(BodySide.left) >= score(BodySide.right) ? BodySide.left : BodySide.right;
  }

  PositionIssue? _positionIssue(PoseFrame f) {
    final req = spec.requiredFor(side);
    final running = state == CoachState.active || state == CoachState.lost;
    var minVis = 1.0;
    var outOfFrame = false;
    var minY = 1.0, maxY = 0.0;
    for (final l in req) {
      final v = _isFar(l) && f.vis(l) >= farVisibility ? math.max(f.vis(l), spec.minVisibility) : f.vis(l);
      if (v < minVis) minVis = v;
      // Görüntü kenarındaki nokta (ör. kadrajın dibindeki ayak bileği) ML Kit
      // güvenle görüyorsa kabul edilir; kenardan belirgin taşan ya da düşük
      // güvenli nokta kadraj dışı sayılır (cihaz testi 2026-12-12: kenardaki
      // ayak bileği sık sık "seni göremiyorum" uyarısı veriyordu).
      if (!f.inFrame(l, margin: v >= spec.minVisibility ? -edgeToleranceRatio : 0.02)) outOfFrame = true;
      final y = f.p(l).y;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }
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
    if (outOfFrame) {
      // Gövde görünüyor, uçlardan biri taşıyor: kişi yakın. Gövde de yoksa kişi yok.
      final core = [sideLm(side, Lm.leftShoulder), if (req.contains(sideLm(side, Lm.leftHip))) sideLm(side, Lm.leftHip)]
          .every((l) => f.vis(l) >= spec.minVisibility && f.inFrame(l, margin: 0));
      return core && h > spec.maxBodyHeight * 0.4 ? PositionIssue.tooClose : PositionIssue.notVisible;
    }
    if (minVis < spec.minVisibility * 0.6) return PositionIssue.notVisible;
    // Ölçek hareketin ortasında değişmez: çömelen ya da yere inen kişi "uzakta" değildir.
    if (!running) {
      if (h > spec.maxBodyHeight) return PositionIssue.tooClose;
      if (h < spec.minBodyHeight) return PositionIssue.tooFar;
    }
    if (minVis < spec.minVisibility) return PositionIssue.lowVisibility;
    if (spec.viewCheck != null && (!running || spec.viewWhileActive) && !spec.viewCheck!(f, side)) {
      _viewBadSince ??= f.timestampMs;
      if (!running || f.timestampMs - _viewBadSince! >= wrongViewAfterMs) return PositionIssue.wrongView;
    } else {
      _viewBadSince = null;
    }
    if (spec.posture == Posture.flat && !trunkIsFlat(f, side)) return PositionIssue.notInStartPosition;
    if (!running && !_hasRoom(f)) return PositionIssue.needRoom;
    return null;
  }

  /// Gövde yatay ya da eğik mi (sandalyeye eğik şınavda dikeyden ≈ 50°).
  static bool trunkIsFlat(PoseFrame f, BodySide side) =>
      Geo.angleFromVertical(f.p(sideLm(side, Lm.leftHip)), f.p(sideLm(side, Lm.leftShoulder))) >= 35;

  /// Kollar kalkınca eller kadrajda kalır mı? Kol (omuz–bilek) ≈ 1,1 gövde boyu.
  bool _hasRoom(PoseFrame f) {
    if (!spec.reachUp && !spec.reachSide) return true;
    final torso = PoseGuard.torsoOf(f);
    if (torso == null) return true;
    final l = f.p(Lm.leftShoulder), r = f.p(Lm.rightShoulder);
    if (spec.reachUp && math.min(l.y, r.y) - 1.15 * torso < -edgeToleranceRatio / 2) return false;
    if (spec.reachSide) {
      final arm = 1.05 * torso;
      if (math.min(l.x, r.x) - arm < -edgeToleranceRatio || math.max(l.x, r.x) + arm > f.aspect + edgeToleranceRatio) return false;
    }
    return true;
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
      partialAttempts: _partials,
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
      rejectedReps: Map.unmodifiable(_rejected),
    );
  }
}
