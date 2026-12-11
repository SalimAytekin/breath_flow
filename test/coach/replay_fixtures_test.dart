import 'dart:io';

import 'package:breathe_flow/features/coach/engine/pose_recording.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:flutter_test/flutter_test.dart';

/// test/fixtures/pose_recordings altındaki her landmark kaydı kamerasız
/// oynatılır. Kayıtta test edenin girdiği gerçek tekrar ("truth") varsa
/// şimdiki motor onu tutturmalı; yoksa kayıt anındaki motorla aynı sayıyı
/// vermeli (beklenmeyen davranış değişikliği = regresyon).
///
/// Gerçek cihaz kaydı eklemek: geliştirici modunda kaydı al, paylaş, bu
/// klasöre koy. Algoritma bilerek değiştiyse farkı inceleyip kaydın truth
/// alanını doğrula.
void main() {
  final dir = Directory('test/fixtures/pose_recordings');
  final files = dir.existsSync() ? (dir.listSync().whereType<File>().where((f) => f.path.endsWith('.jsonl')).toList()..sort((a, b) => a.path.compareTo(b.path))) : <File>[];

  test('kayıt klasöründe en az bir kayıt var (boyun yana eğme regresyon referansı dahil)', () {
    expect(files.map((f) => f.uri.pathSegments.last), contains('synthetic_neck_side_bend.jsonl'));
  });

  for (final f in files) {
    test('oynatma: ${f.uri.pathSegments.last}', () {
      final rec = PoseRecording.parse(f.readAsStringSync());
      final spec = CoachSpecs.all[rec.header.specId] ?? CoachSpecs.byAnalyzerKey(rec.header.exerciseId);
      expect(spec, isNotNull, reason: 'bilinmeyen hareket ${rec.header.specId}');
      final now = replayRecording(rec, spec!);
      final cmp = ReplayComparison.of(rec, now);
      expect(now.reps, rec.truthReps ?? rec.recordedReps, reason: cmp.describe());
    });
  }
}
