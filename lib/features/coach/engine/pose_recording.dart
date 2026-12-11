import 'dart:convert';
import 'dart:typed_data';

import 'movement_analyzer.dart';
import 'movement_spec.dart';
import 'pose_frame.dart';

/// Landmark kayıt dosyası: sürümlenmiş JSONL (her satır bir JSON nesnesi).
///
/// Yalnız geliştirici test modunda, açıkça başlatılınca cihazda yazılır.
/// Kamera görüntüsü YOKTUR; kullanıcı kimliği, e-posta, hesap bilgisi YOKTUR.
///
/// Satırlar:
/// - `{"k":"header", "format":"evenly-pose-rec", "v":1, "exercise", "spec",
///    "engine", "provider", "model", "platform", "front", "startedAt", ...}`
/// - `{"k":"f", "t":<ms>, "d":[native v1 dizisi: başlık + 33×(x,y,z,v)]}`
///   (kişi yoksa `d` yalnız 6 sayılık başlıktır)
/// - `{"k":"e", "t":<ms>, "type":..., "data":{...}}` motor karar olayları
/// - `{"k":"stats", "t":<ms>, "fps":.., "inferenceMs":..}`
/// - `{"k":"camera", "t":<ms>, "state":..}` kamera kesintisi vb.
/// - `{"k":"footer", "summary":{...}, "truth":{...}}` seans özeti ve test
///   eden kişinin girdiği gerçek tekrar sayısı (varsa)
///
/// `startedAt` saat dilimi içermeyen yerel saattir; kare zamanları kameranın
/// monoton saatidir (yalnız aralıklar anlamlıdır).
abstract final class PoseRecordingFormat {
  static const name = 'evenly-pose-rec';
  static const version = 1;
}

class PoseRecordingHeader {
  final String exerciseId;
  final String specId;
  final String engineVersion;
  final String provider;
  final String model;
  final String platform;
  final bool frontCamera;
  final DateTime startedAt;
  final int? prescribedRepMs;
  final int? targetHoldMs;
  final String? appVersion;
  final String? device;

  const PoseRecordingHeader({
    required this.exerciseId,
    required this.specId,
    this.engineVersion = coachEngineVersion,
    required this.provider,
    required this.model,
    required this.platform,
    required this.frontCamera,
    required this.startedAt,
    this.prescribedRepMs,
    this.targetHoldMs,
    this.appVersion,
    this.device,
  });

  Map<String, Object?> toJson() => {
        'k': 'header',
        'format': PoseRecordingFormat.name,
        'v': PoseRecordingFormat.version,
        'exercise': exerciseId,
        'spec': specId,
        'engine': engineVersion,
        'provider': provider,
        'model': model,
        'platform': platform,
        'front': frontCamera,
        'startedAt': startedAt.toIso8601String(),
        if (prescribedRepMs != null) 'prescribedRepMs': prescribedRepMs,
        if (targetHoldMs != null) 'targetHoldMs': targetHoldMs,
        if (appVersion != null) 'app': appVersion,
        if (device != null) 'device': device,
      };

  static PoseRecordingHeader fromJson(Map<String, dynamic> j) {
    if (j['format'] != PoseRecordingFormat.name) throw const FormatException('not an evenly pose recording');
    final v = (j['v'] as num?)?.toInt() ?? 0;
    if (v > PoseRecordingFormat.version) throw FormatException('unsupported recording version $v');
    return PoseRecordingHeader(
      exerciseId: j['exercise'] as String,
      specId: j['spec'] as String,
      engineVersion: j['engine'] as String? ?? '?',
      provider: j['provider'] as String? ?? 'mlkit',
      model: j['model'] as String? ?? 'base',
      platform: j['platform'] as String? ?? '?',
      frontCamera: j['front'] as bool? ?? true,
      startedAt: DateTime.tryParse(j['startedAt'] as String? ?? '') ?? DateTime(2000),
      prescribedRepMs: (j['prescribedRepMs'] as num?)?.toInt(),
      targetHoldMs: (j['targetHoldMs'] as num?)?.toInt(),
      appVersion: j['app'] as String?,
      device: j['device'] as String?,
    );
  }
}

/// Satır satır kayıt üretir; yazma işini çağırana bırakır (dosya, bellek).
class PoseRecordingWriter {
  final void Function(String line) sink;
  int frames = 0;
  int events = 0;
  PoseRecordingWriter(this.sink, PoseRecordingHeader header) {
    _w(header.toJson());
  }

  void _w(Map<String, Object?> j) => sink(jsonEncode(j));

  static List<double> _round(Float64List d) => [for (final x in d) x.isNaN ? 0 : (x * 1000).roundToDouble() / 1000];

  void frame(int tMs, Float64List native) {
    frames++;
    _w({'k': 'f', 't': tMs, 'd': _round(native)});
  }

  void event(AnalysisEvent e) {
    events++;
    _w({'k': 'e', ...e.toJson()});
  }

  void stats(int tMs, double fps, double inferenceMs) => _w({'k': 'stats', 't': tMs, 'fps': _r(fps), 'inferenceMs': _r(inferenceMs)});

  void camera(int tMs, String state) => _w({'k': 'camera', 't': tMs, 'state': state});

  /// [truthReps]: test eden kişinin saydığı gerçek tekrar (doğruluk ölçümü için).
  void footer(MovementSummary s, {int? truthReps, String? note}) => _w({
        'k': 'footer',
        'summary': s.toJson(),
        if (truthReps != null || note != null) 'truth': {if (truthReps != null) 'reps': truthReps, if (note != null) 'note': note},
      });

  static double _r(double v) => (v * 10).roundToDouble() / 10;
}

/// Okunmuş kayıt.
class PoseRecording {
  final PoseRecordingHeader header;

  /// (zaman, native dizi) çiftleri, kayıttaki sırayla.
  final List<(int, Float64List)> frames;
  final List<AnalysisEvent> events;
  final Map<String, dynamic>? summary;
  final int? truthReps;

  const PoseRecording(this.header, this.frames, this.events, this.summary, this.truthReps);

  static PoseRecording parse(String text) {
    PoseRecordingHeader? header;
    final frames = <(int, Float64List)>[];
    final events = <AnalysisEvent>[];
    Map<String, dynamic>? summary;
    int? truth;
    for (final line in const LineSplitter().convert(text)) {
      if (line.trim().isEmpty) continue;
      final j = jsonDecode(line) as Map<String, dynamic>;
      switch (j['k']) {
        case 'header':
          header = PoseRecordingHeader.fromJson(j);
        case 'f':
          frames.add(((j['t'] as num).toInt(), Float64List.fromList([for (final x in j['d'] as List) (x as num).toDouble()])));
        case 'e':
          events.add(AnalysisEvent((j['t'] as num).toInt(), j['type'] as String, Map<String, Object?>.from(j['data'] as Map? ?? const {})));
        case 'footer':
          summary = (j['summary'] as Map?)?.cast<String, dynamic>();
          truth = ((j['truth'] as Map?)?['reps'] as num?)?.toInt();
      }
    }
    if (header == null) throw const FormatException('recording has no header');
    return PoseRecording(header, frames, events, summary, truth);
  }

  /// Kaydedilen motor kararlarına göre sayılan tekrar (kayıt anındaki algoritma).
  int get recordedReps => events.where((e) => e.type == 'repAccepted').length;
}

/// Bir kaydı kamera olmadan motordan yeniden geçirir.
class ReplayResult {
  final MovementSummary summary;
  final List<AnalysisEvent> events;
  const ReplayResult(this.summary, this.events);

  int get reps => summary.reps;
}

ReplayResult replayRecording(PoseRecording rec, MovementSpec spec, {MovementAnalyzer Function(MovementSpec spec)? analyzer}) {
  final a = analyzer?.call(spec) ??
      MovementAnalyzer(spec, prescribedRepMs: rec.header.prescribedRepMs, targetHoldMs: rec.header.targetHoldMs);
  final events = <AnalysisEvent>[];
  for (final (t, d) in rec.frames) {
    PoseFrame? f;
    try {
      f = PoseFrame.decode(d);
    } on FormatException {
      continue;
    }
    f == null ? a.processMissing(t) : a.process(f);
    events.addAll(a.drainEvents());
  }
  return ReplayResult(a.summary(), events);
}

/// İki çalıştırmanın (ör. kayıttaki eski algoritma ve şimdiki) karşılaştırması.
class ReplayComparison {
  final int? truthReps;
  final int recordedReps;
  final int replayedReps;
  final Map<String, int> recordedRejects;
  final Map<String, int> replayedRejects;
  const ReplayComparison({this.truthReps, required this.recordedReps, required this.replayedReps, required this.recordedRejects, required this.replayedRejects});

  /// Gerçek sayım varsa: fazla sayılan (yanlış pozitif) ve eksik sayılan (yanlış negatif).
  int? get replayFalsePositives => truthReps == null ? null : (replayedReps - truthReps!).clamp(0, 1 << 30);
  int? get replayFalseNegatives => truthReps == null ? null : (truthReps! - replayedReps).clamp(0, 1 << 30);

  static Map<String, int> _rejects(Iterable<AnalysisEvent> ev) {
    final out = <String, int>{};
    for (final e in ev.where((e) => e.type == 'repRejected')) {
      final r = '${e.data['reason']}';
      out[r] = (out[r] ?? 0) + 1;
    }
    return out;
  }

  factory ReplayComparison.of(PoseRecording rec, ReplayResult now) => ReplayComparison(
        truthReps: rec.truthReps,
        recordedReps: rec.recordedReps,
        replayedReps: now.reps,
        recordedRejects: _rejects(rec.events),
        replayedRejects: _rejects(now.events),
      );

  String describe() => [
        if (truthReps != null) 'gerçek: $truthReps',
        'kayıttaki motor: $recordedReps',
        'şimdiki motor: $replayedReps',
        if (recordedRejects.isNotEmpty) 'kayıtta reddedilen: $recordedRejects',
        if (replayedRejects.isNotEmpty) 'şimdi reddedilen: $replayedRejects',
      ].join(' · ');
}
