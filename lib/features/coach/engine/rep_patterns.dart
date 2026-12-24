import 'dart:math' as math;

import 'movement_spec.dart';

/// Tek bir tekrar hakkında GERÇEKTEN ölçülen bilgiler.
class RepRecord {
  final int index;
  final int startMs;
  final int endMs;

  /// Ana metriğin tekrar içindeki uç değeri (ör. en küçük diz açısı).
  final double extreme;
  final int toTargetMs;
  final int returnMs;

  /// İki taraflı desenlerde taraf başına uç değerler.
  final double? leftPeak;
  final double? rightPeak;

  const RepRecord({
    required this.index,
    required this.startMs,
    required this.endMs,
    required this.extreme,
    required this.toTargetMs,
    required this.returnMs,
    this.leftPeak,
    this.rightPeak,
  });

  int get durationMs => endMs - startMs;
}

enum PatternEventType { repCompleted, repRejected, partialAttempt, targetReached, holdStarted, holdLost, sideDone, wrongDirection, idle }

/// Tamamlanmış görünen bir tekrarı sayılmadan önce denetler; sayılmayacaksa
/// nedenini döndürür (ör. 'trackingLost', 'bodyMoved'). Motor tarafından atanır.
typedef RepVeto = String? Function(RepRecord rep);

/// Tekrar reddinin bilinen nedenleri (hata ayıklama paneli ve kayıt için).
abstract final class RepReject {
  static const tooFast = 'tooFast';
  static const tooSlow = 'tooSlow';
  static const trackingLost = 'trackingLost';
  static const bodyMoved = 'bodyMoved';
}

mixin RepGate {
  RepVeto? veto;

  /// [veto] varsa uygular; tekrar sayılmayacaksa ret olayı döner.
  PatternEvent? vetoed(RepRecord r) {
    final why = veto?.call(r);
    return why == null ? null : PatternEvent(PatternEventType.repRejected, rep: r, reason: why);
  }
}

class PatternEvent {
  final PatternEventType type;
  final RepRecord? rep;
  final String? side;

  /// [PatternEventType.repRejected] için neden ([RepReject]).
  final String? reason;
  const PatternEvent(this.type, {this.rep, this.side, this.reason});
}

abstract class RepDetector {
  String get phase;
  int get reps;

  /// 0..1 arası: o anki tekrarın hedefe ne kadar yaklaştığı (görsel gösterge).
  double get progress;

  List<PatternEvent> update(double value, int tMs);
  void reset();

  /// Yarım kalan tekrarı bırakır, sayılmış tekrarları korur (uzun takip
  /// kaybı, kişi değişimi şüphesi, taraf değişimi).
  void resetPhase();

  RepVeto? get veto;
  set veto(RepVeto? v);

  /// [maxRepMs]: reçete edilen tempoya göre en uzun tekrar (yalnız döngüsel desen).
  static RepDetector forPattern(RepPattern p, {int? maxRepMs}) => switch (p) {
    CyclicPattern c => CyclicRepDetector(c, maxRepMs: maxRepMs),
    AlternatingHoldPattern a => AlternatingHoldDetector(a),
    HoldPattern h => HoldDetector(h),
    AlternatingCyclicPattern a => AlternatingCyclicDetector(a),
    ActivityPattern a => ActivityDetector(a),
    _ => throw UnsupportedError('Bilinmeyen tekrar deseni: ${p.runtimeType}'),
  };
}

/// Histerezisli faz makinesi: rest → toTarget → atTarget → returning → rest.
class CyclicRepDetector with RepGate implements RepDetector {
  final CyclicPattern p;

  /// Reçete edilen tempoya göre izin verilen en uzun tekrar (ms); [CyclicPattern.maxRepMs]'den kısa olamaz.
  final int maxRepMs;
  CyclicRepDetector(this.p, {int? maxRepMs}) : maxRepMs = math.max(p.maxRepMs, maxRepMs ?? 0);

  @override
  void resetPhase() {
    phase = 'rest';
    _extreme = double.nan;
    _counted = false;
  }

  @override
  String phase = 'rest';
  @override
  int reps = 0;
  int partials = 0;
  double _extreme = double.nan;
  int _startMs = 0;
  int _extremeMs = 0;
  bool _counted = false;
  int _cycles = 0;
  double _last = double.nan;

  /// Hedefte sayılan harekette (sandalyeden kalkma) dinlenmeden hedefe en kısa
  /// süre: yalnız tek karelik sıçramayı eler. Kalkmak 1 saniyeden kısa sürer.
  static const _minToTargetMs = 150;

  // "dinlenmeden uzak" = hedefe doğru
  bool _beyondRest(double v) => p.targetIsLower ? v < p.rest - p.hysteresis : v > p.rest + p.hysteresis;
  bool _atRest(double v) => p.targetIsLower ? v >= p.rest : v <= p.rest;
  bool _atTarget(double v) => p.targetIsLower ? v <= p.target : v >= p.target;
  bool _leftTarget(double v) => p.targetIsLower ? v > p.target + p.hysteresis : v < p.target - p.hysteresis;
  bool _moreExtreme(double v, double e) => e.isNaN || (p.targetIsLower ? v < e : v > e);

  @override
  double get progress {
    if (_last.isNaN) return 0;
    final span = (p.target - p.rest).abs();
    if (span == 0) return 0;
    return ((_last - p.rest).abs() / span).clamp(0.0, 1.0) * (_beyondRest(_last) || phase != 'rest' ? 1 : 0);
  }

  @override
  void reset() {
    phase = 'rest';
    reps = 0;
    partials = 0;
    _cycles = 0;
    _extreme = double.nan;
    _counted = false;
    _last = double.nan;
  }

  /// Bir gidiş-dönüş tamam: tekrar dolduysa sayılır.
  void _complete(int t, List<PatternEvent> ev) {
    final no = vetoed(_record(t));
    if (no != null) {
      ev.add(no);
      return;
    }
    if (++_cycles < p.cyclesPerRep) return;
    _cycles = 0;
    reps++;
    ev.add(PatternEvent(PatternEventType.repCompleted, rep: _record(t)));
  }

  RepRecord _record(int endMs) =>
      RepRecord(index: reps, startMs: _startMs, endMs: endMs, extreme: _extreme, toTargetMs: _extremeMs - _startMs, returnMs: endMs - _extremeMs);

  @override
  List<PatternEvent> update(double v, int t) {
    if (v.isNaN) return const [];
    _last = v;
    final ev = <PatternEvent>[];
    switch (phase) {
      case 'rest':
        if (_beyondRest(v)) {
          phase = 'toTarget';
          _startMs = t;
          _extreme = v;
          _extremeMs = t;
          _counted = false;
        }
      case 'toTarget':
        if (_moreExtreme(v, _extreme)) {
          _extreme = v;
          _extremeMs = t;
        }
        if (_atTarget(v)) {
          phase = 'atTarget';
          ev.add(const PatternEvent(PatternEventType.targetReached));
          if (p.countOnTarget && t - _startMs >= math.min(p.minRepMs ~/ 2, _minToTargetMs)) {
            _counted = true;
            _complete(t, ev);
          }
        } else if (_atRest(v)) {
          // hedefe ulaşmadan geri döndü
          phase = 'rest';
          if ((v - _extreme).abs() > p.hysteresis * 2) {
            partials++;
            ev.add(const PatternEvent(PatternEventType.partialAttempt));
          }
        }
      case 'atTarget':
        if (_moreExtreme(v, _extreme)) {
          _extreme = v;
          _extremeMs = t;
        }
        if (_leftTarget(v)) phase = 'returning';
      case 'returning':
        if (_atTarget(v)) {
          phase = 'atTarget';
        } else if (_atRest(v)) {
          phase = 'rest';
          final dur = t - _startMs;
          if (!p.countOnTarget && !_counted && dur >= p.minRepMs && dur <= maxRepMs) {
            _complete(t, ev);
          } else if (!p.countOnTarget && dur < p.minRepMs) {
            // çok hızlı: büyük olasılıkla titreşim/ölçüm hatası; sayma
            partials++;
            ev.add(const PatternEvent(PatternEventType.partialAttempt));
            ev.add(PatternEvent(PatternEventType.repRejected, rep: _record(t), reason: RepReject.tooFast));
          } else if (!p.countOnTarget && dur > maxRepMs) {
            // hedefe gidip dönülmüş ama tempoya göre olağan dışı uzun: sessizce atılmaz
            ev.add(PatternEvent(PatternEventType.repRejected, rep: _record(t), reason: RepReject.tooSlow));
          }
        }
    }
    return ev;
  }
}

/// Nötr → bir tarafa eğil ve tut → nötr → diğer taraf ve tut → nötr = 1 tekrar.
/// Taraf sırası serbesttir. Pozitif metrik = sol, negatif = sağ.
class AlternatingHoldDetector with RepGate implements RepDetector {
  final AlternatingHoldPattern p;
  AlternatingHoldDetector(this.p);

  @override
  String phase = 'neutral';
  @override
  int reps = 0;
  double _last = double.nan;
  int? _holdStart;
  String? _side; // 'left' | 'right'
  final Set<String> _doneSides = {};
  double _peakLeft = 0;
  double _peakRight = 0;
  int _repStart = 0;
  int _sideReachedMs = 0;
  double holdProgress = 0;

  @override
  double get progress => _last.isNaN ? 0 : (_last.abs() / p.enter).clamp(0.0, 1.0);

  @override
  void resetPhase() {
    phase = 'neutral';
    _holdStart = null;
    _side = null;
    _doneSides.clear();
    _peakLeft = 0;
    _peakRight = 0;
    _repStart = 0;
    holdProgress = 0;
  }

  @override
  void reset() {
    phase = 'neutral';
    reps = 0;
    _last = double.nan;
    _holdStart = null;
    _side = null;
    _doneSides.clear();
    _peakLeft = 0;
    _peakRight = 0;
    holdProgress = 0;
  }

  @override
  List<PatternEvent> update(double v, int t) {
    if (v.isNaN) return const [];
    _last = v;
    final ev = <PatternEvent>[];
    final a = v.abs();
    final side = v >= 0 ? 'left' : 'right';
    if (side == 'left' && a > _peakLeft) _peakLeft = a;
    if (side == 'right' && a > _peakRight) _peakRight = a;

    switch (phase) {
      case 'neutral':
        holdProgress = 0;
        if (a >= p.enter) {
          if (_doneSides.contains(side)) {
            // aynı tarafa tekrar gitti; diğer taraf bekleniyor
            phase = 'tilting';
            _side = side;
            ev.add(PatternEvent(PatternEventType.wrongDirection, side: side));
          } else {
            if (_doneSides.isEmpty) _repStart = t;
            phase = 'holding';
            _side = side;
            _holdStart = t;
            _sideReachedMs = t;
            ev.add(PatternEvent(PatternEventType.holdStarted, side: side));
          }
        } else if (a > p.neutralBand && _doneSides.isEmpty && _repStart == 0) {
          _repStart = t;
        }
      case 'tilting':
        if (a <= p.neutralBand) phase = 'neutral';
      case 'holding':
        if (a < p.exit || side != _side) {
          phase = a <= p.neutralBand ? 'neutral' : 'tilting';
          holdProgress = 0;
          ev.add(PatternEvent(PatternEventType.holdLost, side: _side));
          _holdStart = null;
        } else {
          final held = t - (_holdStart ?? t);
          holdProgress = (held / p.holdMs).clamp(0.0, 1.0);
          if (held >= p.holdMs) {
            _doneSides.add(_side!);
            phase = 'returning';
            ev.add(PatternEvent(PatternEventType.sideDone, side: _side));
          }
        }
      case 'returning':
        holdProgress = 0;
        if (a <= p.neutralBand) {
          phase = 'neutral';
          if (_doneSides.length == 2) {
            final r = RepRecord(
              index: reps + 1,
              startMs: _repStart,
              endMs: t,
              extreme: _peakLeft > _peakRight ? _peakLeft : _peakRight,
              toTargetMs: _sideReachedMs - _repStart,
              returnMs: t - _sideReachedMs,
              leftPeak: _peakLeft,
              rightPeak: _peakRight,
            );
            final no = vetoed(r);
            if (no != null) {
              ev.add(no);
            } else {
              reps++;
              ev.add(PatternEvent(PatternEventType.repCompleted, rep: r));
            }
            _doneSides.clear();
            _peakLeft = 0;
            _peakRight = 0;
            _repStart = 0;
          }
        }
    }
    return ev;
  }

  Set<String> get doneSides => Set.unmodifiable(_doneSides);
  String? get currentSide => _side;
}

/// Bantta kalınan süreyi sayar. Kısa çıkışlar ([HoldPattern.graceMs]) affedilir.
class HoldDetector with RepGate implements RepDetector {
  final HoldPattern p;
  HoldDetector(this.p);

  @override
  String phase = 'out';
  @override
  int get reps => 0;

  /// Pozisyonda geçirilen toplam süre (ms).
  int heldMs = 0;
  int _lastT = 0;
  int? _outSince;
  bool _wasHolding = false;
  double _last = double.nan;

  bool _inBand(double v) => v >= p.min && v <= p.max;

  @override
  void resetPhase() {
    phase = 'out';
    _lastT = 0;
    _outSince = null;
    _wasHolding = false;
  }

  @override
  double get progress => _last.isNaN ? 0 : (_inBand(_last) ? 1 : 0);

  @override
  void reset() {
    phase = 'out';
    heldMs = 0;
    _lastT = 0;
    _outSince = null;
    _wasHolding = false;
    _last = double.nan;
  }

  @override
  List<PatternEvent> update(double v, int t) {
    if (v.isNaN) return const [];
    _last = v;
    final dt = _lastT == 0 ? 0 : (t - _lastT).clamp(0, 300);
    _lastT = t;
    final ev = <PatternEvent>[];
    if (_inBand(v)) {
      _outSince = null;
      if (!_wasHolding) ev.add(const PatternEvent(PatternEventType.holdStarted));
      _wasHolding = true;
      phase = 'holding';
      heldMs += dt;
    } else {
      _outSince ??= t;
      if (t - _outSince! < p.graceMs) {
        heldMs += dt; // kısa titreşim: süre işlemeye devam eder
      } else if (_wasHolding) {
        _wasHolding = false;
        phase = 'out';
        ev.add(const PatternEvent(PatternEventType.holdLost));
      } else {
        phase = 'out';
      }
    }
    return ev;
  }
}

/// İki yana sırayla tekrar: her taraf hedefe gidip dinlenmeye dönünce sayılır.
class AlternatingCyclicDetector with RepGate implements RepDetector {
  final AlternatingCyclicPattern p;
  AlternatingCyclicDetector(this.p);

  @override
  String phase = 'rest';
  @override
  int reps = 0;
  int leftReps = 0;
  int rightReps = 0;

  /// Hedefin yarısını geçip hedefe varmadan dönülen denemeler.
  int partials = 0;
  double _try = 0;
  String? _side;
  int _start = 0;
  double _peak = 0;
  double _last = double.nan;

  @override
  double get progress => _last.isNaN ? 0 : ((_last.abs() - p.rest) / (p.target - p.rest)).clamp(0.0, 1.0);

  @override
  void resetPhase() {
    phase = 'rest';
    _side = null;
    _peak = 0;
    _try = 0;
  }

  @override
  void reset() {
    phase = 'rest';
    partials = 0;
    _try = 0;
    reps = leftReps = rightReps = 0;
    _side = null;
    _peak = 0;
    _last = double.nan;
  }

  @override
  List<PatternEvent> update(double v, int t) {
    if (v.isNaN) return const [];
    _last = v;
    final a = v.abs();
    final side = v >= 0 ? 'left' : 'right';
    final ev = <PatternEvent>[];
    switch (phase) {
      case 'rest':
        if (a >= p.target) {
          phase = 'atTarget';
          _side = side;
          _start = t;
          _peak = a;
          _try = 0;
          ev.add(PatternEvent(PatternEventType.targetReached, side: side));
        } else if (a > _try) {
          _try = a;
        } else if (a <= p.rest) {
          if (_try >= p.rest + (p.target - p.rest) * 0.5) {
            partials++;
            ev.add(PatternEvent(PatternEventType.partialAttempt, side: side));
          }
          _try = 0;
        }
      case 'atTarget':
        if (a > _peak && side == _side) _peak = a;
        if (a <= p.rest || side != _side) {
          phase = 'rest';
          final r = RepRecord(index: reps + 1, startMs: _start, endMs: t, extreme: _peak, toTargetMs: 0, returnMs: t - _start);
          final no = t - _start < p.minRepMs ? PatternEvent(PatternEventType.repRejected, rep: r, reason: RepReject.tooFast, side: _side) : vetoed(r);
          if (no != null) ev.add(no);
          if (no == null) {
            reps++;
            if (_side == 'left') {
              leftReps++;
            } else {
              rightReps++;
            }
            ev.add(
              PatternEvent(
                PatternEventType.repCompleted,
                side: _side,
                rep: RepRecord(
                  index: reps,
                  startMs: _start,
                  endMs: t,
                  extreme: _peak,
                  toTargetMs: 0,
                  returnMs: t - _start,
                  leftPeak: _side == 'left' ? _peak : null,
                  rightPeak: _side == 'right' ? _peak : null,
                ),
              ),
            );
          }
        }
    }
    return ev;
  }
}

/// Hareketin sürüp sürmediğini izler. Gelen değer noktaların son bir saniyede
/// gezdiği genişliktir (gövde boyu, motor hesaplar). Kısa duraklar (nefes, yön
/// değiştirme) hareketi bitirmez: 'moving' ancak [ActivityPattern.idleMs]
/// sessizlikten sonra düşer.
class ActivityDetector with RepGate implements RepDetector {
  final ActivityPattern p;
  ActivityDetector(this.p);

  @override
  String phase = 'still';
  @override
  int get reps => 0;
  int _prevT = 0;
  double _range = 0;
  int? _stillSince;
  bool _warned = false;

  /// Aktif hareket süresi (ms).
  int movingMs = 0;

  @override
  double get progress => (_range / (p.minRange * 2)).clamp(0.0, 1.0);

  @override
  void resetPhase() {
    _prevT = 0;
    _range = 0;
    _stillSince = null;
    phase = 'still';
  }

  @override
  void reset() {
    resetPhase();
    _warned = false;
    movingMs = 0;
  }

  @override
  List<PatternEvent> update(double v, int t) {
    if (v.isNaN) return const [];
    final ev = <PatternEvent>[];
    _range = v;
    if (v >= p.minRange) {
      phase = 'moving';
      _stillSince = null;
      _warned = false;
    } else {
      _stillSince ??= t;
      if (t - _stillSince! >= p.idleMs) {
        phase = 'still';
        if (!_warned) {
          _warned = true;
          ev.add(const PatternEvent(PatternEventType.idle));
        }
      }
    }
    if (phase == 'moving' && _prevT != 0) movingMs += (t - _prevT).clamp(0, 300);
    _prevT = t;
    return ev;
  }
}
