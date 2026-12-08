import '../engine/movement_analyzer.dart';
import '../engine/movement_spec.dart';

/// Kullanıcıya "şimdi ne yapmalıyım?" sorusunun cevabı: tek bir yönerge,
/// hedefe ilerleme ve gerekirse geri sayım.
///
/// Cihaz testi (2026-12-06): ekranda yalnız "Takip ediliyor" ve sayaç vardı;
/// kullanıcı hangi yöne, ne kadar ve ne kadar süre hareket edeceğini anlamadı
/// (başını çevirdi, eşiğin hemen üstünde kaldı, tekrar 28 sn sürdü).
class GuideStep {
  /// Çeviri anahtarı: `ev.cue.<key>`.
  final String key;

  /// 0..1 hedefe yaklaşma (açı ya da tutma süresi). Yoksa çubuk gösterilmez.
  final double? progress;

  /// Tutma sırasında kalan saniye.
  final int? countdown;

  /// Ekrandaki yön oku: -1 sol, +1 sağ, null ok yok.
  final int? arrow;

  /// İki taraflı hareketlerde bu tekrarda tamamlanan taraflar; tek yönlülerde null.
  final Set<String>? sides;

  const GuideStep(this.key, {this.progress, this.countdown, this.arrow, this.sides});

  @override
  bool operator ==(Object other) => other is GuideStep && other.key == key && other.countdown == countdown && other.arrow == arrow;

  @override
  int get hashCode => Object.hash(key, countdown, arrow);
}

/// [mirrored]: önizleme ayna gibi mi (ön kamera). Aynada kullanıcının sağı
/// ekranın sağındadır; arka kamerada ters.
GuideStep? guideFor(AnalyzerOutput out, MovementSpec spec, {required bool mirrored}) {
  if (out.state != CoachState.active) return null;
  final p = spec.pattern;
  if (p is AlternatingHoldPattern) return _alternating(out, p, mirrored);
  if (p is CyclicPattern) return _cyclic(out, spec);
  if (p is HoldPattern) {
    return out.phase == 'holding'
        ? GuideStep('guide.holdPos', progress: out.holdProgress)
        : const GuideStep('guide.getInPos', progress: 0);
  }
  if (p is AlternatingCyclicPattern) return GuideStep('guide.alternate', progress: out.progress);
  if (p is ActivityPattern) {
    return out.phase == 'moving' ? GuideStep('guide.keepGoing', progress: out.progress) : const GuideStep('keepMoving', progress: 0);
  }
  return null;
}

GuideStep _alternating(AnalyzerOutput out, AlternatingHoldPattern p, bool mirrored) {
  final done = out.doneSides;
  // İlk taraf sağ (kullanıcıya tek, net bir yön verilir); motor iki yönü de kabul eder.
  final next = done.contains('right') && !done.contains('left') ? 'left' : 'right';
  int arrowFor(String side) => (side == 'right' ? 1 : -1) * (mirrored ? 1 : -1);
  final v = out.metrics[p.metric] ?? 0;
  // metrik işareti: pozitif = sol taraf
  double toward(String side) => ((side == 'left' ? v : -v) / p.enter).clamp(0.0, 1.0);

  switch (out.phase) {
    case 'holding':
      final remaining = ((1 - out.holdProgress) * p.holdMs / 1000).ceil().clamp(1, 99);
      return GuideStep('guide.hold', progress: out.holdProgress, countdown: remaining, sides: done);
    case 'returning':
      return GuideStep(done.length >= 2 ? 'guide.centerDone' : 'guide.center', progress: 1, sides: done);
    case 'tilting':
      // aynı tarafa tekrar gidildi
      return GuideStep('guide.other.$next', arrow: arrowFor(next), progress: 0, sides: done);
    default:
      return GuideStep('guide.tilt.$next', progress: toward(next), arrow: arrowFor(next), sides: done);
  }
}

GuideStep _cyclic(AnalyzerOutput out, MovementSpec spec) => switch (out.phase) {
      'atTarget' || 'returning' => GuideStep(spec.guideBack, progress: 1),
      _ => GuideStep(spec.guideGo, progress: out.progress),
    };
