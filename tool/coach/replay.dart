// Landmark kayıtlarını kamera olmadan motordan yeniden geçirir ve kayıttaki
// (kayıt anındaki) motor kararlarıyla karşılaştırır.
//
// Kullanım (proje kökünden):
//   dart run tool/coach/replay.dart <kayıt.jsonl> [<kayıt2.jsonl> ...]
//   dart run tool/coach/replay.dart test/fixtures/pose_recordings
//
// Çıktı: dosya başına gerçek (test edenin girdiği), kayıttaki motor ve
// şimdiki motor tekrar sayıları, ret nedenleri; sonunda toplam yanlış
// pozitif / negatif. Kayıtta gerçek sayı yoksa yalnız iki motor karşılaştırılır.
import 'dart:io';

import 'package:breathe_flow/features/coach/engine/pose_recording.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('kullanım: dart run tool/coach/replay.dart <kayıt.jsonl | klasör> ...');
    exit(64);
  }
  final files = <File>[
    for (final a in args)
      if (FileSystemEntity.isDirectorySync(a))
        ...Directory(a).listSync().whereType<File>().where((f) => f.path.endsWith('.jsonl'))
      else
        File(a),
  ];
  var fp = 0, fn = 0, withTruth = 0, changed = 0;
  for (final f in files) {
    final rec = PoseRecording.parse(f.readAsStringSync());
    final spec = CoachSpecs.all[rec.header.specId] ?? CoachSpecs.byAnalyzerKey(rec.header.exerciseId);
    if (spec == null) {
      stdout.writeln('${f.path}: bilinmeyen hareket ${rec.header.specId}');
      continue;
    }
    final now = replayRecording(rec, spec);
    final cmp = ReplayComparison.of(rec, now);
    if (cmp.recordedReps != cmp.replayedReps) changed++;
    if (cmp.truthReps != null) {
      withTruth++;
      fp += cmp.replayFalsePositives!;
      fn += cmp.replayFalseNegatives!;
    }
    final h = rec.header;
    stdout.writeln('${f.uri.pathSegments.last}  [${h.platform} ${h.provider}-${h.model} motor ${h.engineVersion}]');
    stdout.writeln('  ${cmp.describe()}');
  }
  stdout.writeln('---');
  stdout.writeln('${files.length} kayıt · motor kararı değişen: $changed · gerçek sayılı: $withTruth · şimdiki motor: +$fp fazla, -$fn eksik');
}
