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

enum PatternEventType { repCompleted, partialAttempt, targetReached, holdStarted, holdLost, sideDone, wrongDirection }

class PatternEvent {
  final PatternEventType type;
  final RepRecord? rep;
  final String? side;
  const PatternEvent(this.type, {this.rep, this.side});
}

abstract class RepDetector {
  String get phase;
  int get reps;

  /// 0..1 arası: o anki tekrarın hedefe ne kadar yaklaştığı (görsel gösterge).
  double get progress;

  List<PatternEvent> update(double value, int tMs);
  void reset();

  static RepDetector forPattern(RepPattern p) => switch (p) {
        CyclicPattern c => CyclicRepDetector(c),
        AlternatingHoldPattern a => AlternatingHoldDetector(a),
        _ => throw UnsupportedError('Bilinmeyen tekrar deseni: ${p.runtimeType}'),
      };
}

/// Histerezisli faz makinesi: rest → toTarget → atTarget → returning → rest.
class CyclicRepDetector implements RepDetector {
  final CyclicPattern p;
  CyclicRepDetector(this.p);

  @override
  String phase = 'rest';
  @override
  int reps = 0;
  int partials = 0;
  double _extreme = double.nan;
  int _startMs = 0;
  int _extremeMs = 0;
  bool _counted = false;
  double _last = double.nan;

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
    _extreme = double.nan;
    _counted = false;
    _last = double.nan;
  }

  RepRecord _record(int endMs) => RepRecord(
        index: reps,
        startMs: _startMs,
        endMs: endMs,
        extreme: _extreme,
        toTargetMs: _extremeMs - _startMs,
        returnMs: endMs - _extremeMs,
      );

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
          if (p.countOnTarget && t - _startMs >= p.minRepMs ~/ 2) {
            reps++;
            _counted = true;
            ev.add(PatternEvent(PatternEventType.repCompleted, rep: _record(t)));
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
          if (!p.countOnTarget && !_counted && dur >= p.minRepMs && dur <= p.maxRepMs) {
            reps++;
            ev.add(PatternEvent(PatternEventType.repCompleted, rep: _record(t)));
          } else if (!p.countOnTarget && (dur < p.minRepMs)) {
            // çok hızlı: büyük olasılıkla titreşim/ölçüm hatası; sayma
            partials++;
            ev.add(const PatternEvent(PatternEventType.partialAttempt));
          }
        }
    }
    return ev;
  }
}

/// Nötr → bir tarafa eğil ve tut → nötr → diğer taraf ve tut → nötr = 1 tekrar.
/// Taraf sırası serbesttir. Pozitif metrik = sol, negatif = sağ.
class AlternatingHoldDetector implements RepDetector {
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
            reps++;
            ev.add(PatternEvent(
              PatternEventType.repCompleted,
              rep: RepRecord(
                index: reps,
                startMs: _repStart,
                endMs: t,
                extreme: _peakLeft > _peakRight ? _peakLeft : _peakRight,
                toTargetMs: _sideReachedMs - _repStart,
                returnMs: t - _sideReachedMs,
                leftPeak: _peakLeft,
                rightPeak: _peakRight,
              ),
            ));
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
