import 'pose_frame.dart';

/// Hareket değerlendirme motorunun bildirimsel (veri odaklı) tanım katmanı.
///
/// Bir hareket eklemek için çoğu zaman yalnızca bir [MovementSpec] yazmak
/// yeterlidir: gerekli kamera açısı, gerekli noktalar, ölçümler (metrik
/// fonksiyonları), tekrar deseni, form kuralları ve kalibrasyon. Basit
/// metrikler [Metrics] içindeki hazır yapı taşlarıyla kurulur; daha karmaşık
/// hareketler kendi [RepPattern] alt sınıfını ya da özel metrik fonksiyonunu
/// sağlayabilir.

enum CameraView { front, side }

/// Metriklerin çalışma bağlamı: hangi taraf izleniyor, kalibrasyon değerleri.
class MetricContext {
  final BodySide side;
  final Map<String, double> baseline;
  const MetricContext({required this.side, this.baseline = const {}});

  double base(String key, [double fallback = 0]) => baseline[key] ?? fallback;
}

typedef MetricFn = double Function(PoseFrame f, MetricContext c);

class MetricDef {
  final String id;
  final MetricFn fn;

  /// Ölçüm biriminin anahtarı (ör. 'deg', 'ratio'); arayüz ve rapor için.
  final String unit;

  /// Sonucu düzeltme zaman sabiti (ms). 0 = düzeltme yok.
  final double smoothMs;

  /// Bu metrik için ek görünürlük gereksinimi (ör. topuk noktaları).
  final List<Lm> needs;
  final double minVisibility;

  const MetricDef(this.id, this.fn, {this.unit = 'deg', this.smoothMs = 60, this.needs = const [], this.minVisibility = 0.5});
}

/// Tekrar deseninin temel sınıfı. Somut desenler `rep_patterns.dart` içinde.
abstract class RepPattern {
  const RepPattern();

  /// Desenin izlediği ana metrik.
  String get metric;
}

/// Döngüsel hareket: dinlenme durumundan hedefe gidip geri dönme.
/// Örn. squat (diz açısı küçülür), sandalyeden kalkma (diz açısı büyür).
class CyclicPattern extends RepPattern {
  @override
  final String metric;

  /// Hedef metriğin küçük olduğu taraf mı (squat: evet)?
  final bool targetIsLower;

  /// Dinlenme bölgesi sınırı: bu değerin dinlenme tarafında "başlangıçta".
  final double rest;

  /// Bu değere ulaşınca tekrar "yeterli açıklıkta" sayılır.
  final double target;

  /// Bilgi amaçlı "iyi açıklık" eşiği (null ise kullanılmaz).
  final double? good;

  /// Gürültüyü engellemek için histerezis.
  final double hysteresis;

  /// Tekrar hedefe ulaşıldığı anda mı sayılır (sandalyeden kalkma),
  /// yoksa dinlenmeye dönünce mi (squat)?
  final bool countOnTarget;

  final int minRepMs;
  final int maxRepMs;

  const CyclicPattern({
    required this.metric,
    required this.targetIsLower,
    required this.rest,
    required this.target,
    this.good,
    this.hysteresis = 4,
    this.countOnTarget = false,
    this.minRepMs = 700,
    this.maxRepMs = 15000,
  });
}

/// İki tarafa sırayla gidip pozisyonu tutma. Örn. boyun yana eğme.
/// Metrik işaretlidir: pozitif = sol taraf, negatif = sağ taraf (anatomik).
class AlternatingHoldPattern extends RepPattern {
  @override
  final String metric;
  final double neutralBand;
  final double enter;
  final double exit;
  final int holdMs;

  const AlternatingHoldPattern({required this.metric, this.neutralBand = 7, this.enter = 15, this.exit = 11, this.holdMs = 2000});
}

/// Pozisyonu süreyle tutma (plank, duvarda oturma, esnemeler, denge).
/// Metrik [min]..[max] bandındayken süre işler; banttan [graceMs]'den uzun
/// çıkılırsa "pozisyonu koru" uyarısı verilir. Süre hedefi seanstan gelir.
class HoldPattern extends RepPattern {
  @override
  final String metric;
  final double min;
  final double max;
  final int graceMs;
  const HoldPattern({required this.metric, this.min = double.negativeInfinity, this.max = double.infinity, this.graceMs = 700});
}

/// İki yana sırayla tekrar (yerinde yürüyüş, kuş-köpek, omuz dokunuşu).
/// Metrik işaretlidir: pozitif = sol taraf aktif, negatif = sağ. Her taraf
/// hedefe gidip dinlenmeye dönünce bir tekrar sayılır.
class AlternatingCyclicPattern extends RepPattern {
  @override
  final String metric;
  final double rest;
  final double target;
  final int minRepMs;
  const AlternatingCyclicPattern({required this.metric, required this.rest, required this.target, this.minRepMs = 250});
}

/// Yalnız hareketin sürdüğünü izleme (daireler, gölge boks, hızlı ayak).
/// Metrik bir konum sinyalidir; değişim hızı eşiğin altında kalırsa
/// "devam et" uyarısı verilir. Tekrar sayılmaz.
class ActivityPattern extends RepPattern {
  @override
  final String metric;
  final double minSpeed;
  final int idleMs;
  const ActivityPattern({required this.metric, this.minSpeed = 0.15, this.idleMs = 2500});
}

/// Ölçülebilir bir form hatası/kompansasyon kuralı.
class FaultRule {
  /// Çeviri anahtarı: `ev.cue.<id>`.
  final String id;
  final String metric;
  final double threshold;

  /// Hata, metrik eşiğin ÜSTÜNDE mi oluşur?
  final bool above;

  /// Metrik kalibrasyon değerine göre mi (metrik - baseline[metric])?
  final bool relative;

  /// Kuralın denetlendiği fazlar (boşsa: tüm aktif fazlar).
  final Set<String> phases;

  /// Hatanın sayılması için kesintisiz süre.
  final int minDurationMs;

  /// Büyük olan önce söylenir. Güvenlik ile ilgili olanlar 3, teknik 2, bilgi 1.
  final int severity;

  /// Kuralın güvenilirliği: düşükse (ör. topuk noktası) yalnızca görsel ipucu
  /// verilir, sesli söylenmez ve raporda "düşük güven" diye işaretlenir.
  final bool lowConfidence;

  const FaultRule({
    required this.id,
    required this.metric,
    required this.threshold,
    this.above = true,
    this.relative = false,
    this.phases = const {},
    this.minDurationMs = 300,
    this.severity = 2,
    this.lowConfidence = false,
  });
}

class MovementSpec {
  final String id;
  final CameraView view;

  /// Önden çekimde iki taraf birden; yandan çekimde kameraya yakın taraf
  /// seçilir. Burada sol taraf isimleri verilir, sağ taraf otomatik eşlenir.
  final List<Lm> required;
  final bool bilateralRequired;
  final double minVisibility;

  /// Kişinin kadrajdaki boyunun (gerekli noktaların yüksekliği/görüntü)
  /// kabul aralığı. Küçükse "yaklaş", büyükse "uzaklaş".
  final double minBodyHeight;
  final double maxBodyHeight;

  /// Kamera açısı denetimi: true dönerse açı uygun. null = denetleme.
  final bool Function(PoseFrame f, BodySide side)? viewCheck;

  final int calibrationMs;

  /// Kalibrasyonda ortalaması alınacak metrikler (baseline).
  final List<String> calibrationMetrics;

  /// Kalibrasyonun başlaması için gereken başlangıç pozisyonu (ör. ayakta, otur).
  final bool Function(Map<String, double> metrics)? startPosition;
  final String startCue;

  final Map<String, MetricDef> metrics;
  final RepPattern pattern;
  final List<FaultRule> faults;

  /// Tekrar başına raporlanacak açıklık metriği ve dönüşümü
  /// (ör. diz iç açısı → diz fleksiyonu = 180 - açı).
  final String? romMetric;
  final double Function(double extreme)? romTransform;
  final String romLabelKey;

  /// Yerde yatarak/emekleyerek yapılan hareket: kadraj kontrolünde kişinin
  /// boyu yatay uzunluğa göre ölçülür.
  final bool lying;

  /// Tekrar yönergesi: hedefe giderken ve dönerken (`ev.cue.<key>`).
  final String guideGo;
  final String guideBack;

  /// Ek ipucu anahtarı (`ev.cue.<hintKey>`); yoksa hareketin kendi ipucu gösterilir.
  final String? hintKey;

  const MovementSpec({
    required this.id,
    required this.view,
    required this.required,
    this.bilateralRequired = false,
    this.minVisibility = 0.6,
    this.minBodyHeight = 0.45,
    this.maxBodyHeight = 0.96,
    this.viewCheck,
    this.calibrationMs = 1500,
    this.calibrationMetrics = const [],
    this.startPosition,
    this.startCue = 'startPosition',
    required this.metrics,
    required this.pattern,
    this.faults = const [],
    this.romMetric,
    this.romTransform,
    this.romLabelKey = 'rom',
    this.lying = false,
    this.guideGo = 'guide.down',
    this.guideBack = 'guide.up',
    this.hintKey,
  });

  /// Belirli bir taraf için gerekli nokta listesi.
  List<Lm> requiredFor(BodySide side) {
    final out = <Lm>{};
    for (final l in required) {
      final name = l.name;
      final isLeft = name.startsWith('left');
      if (!isLeft) {
        out.add(l);
        continue;
      }
      if (bilateralRequired || view == CameraView.front) {
        out
          ..add(l)
          ..add(sideLm(BodySide.right, l));
      } else {
        out.add(sideLm(side, l));
      }
    }
    return out.toList();
  }
}
