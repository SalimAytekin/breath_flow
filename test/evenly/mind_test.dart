import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/models/breathing_exercise.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MindCatalog', () {
    test('12 egzersiz, ücretsizler önce', () {
      final all = MindCatalog.exercises();
      expect(all, hasLength(12));
      final firstPremium = all.indexWhere((e) => e.isPremium);
      expect(all.skip(firstPremium).every((e) => e.isPremium), isTrue);
    });

    test('her ruh hali ücretsiz bir egzersiz ve var olan bir ses açar', () {
      for (final m in MindCatalog.moods) {
        expect(m.exercise, isNotNull, reason: m.labelKey);
        expect(m.exercise!.isPremium, isFalse, reason: 'ruh hali akışı ücretsiz kalmalı: ${m.labelKey}');
        expect(m.sound, isNotNull, reason: m.labelKey);
      }
    });

    test('tur sayısı süreye göre: kutu nefesi 16 sn, 3 dk ≈ 11 tur', () {
      final box = MindCatalog.exerciseOf(BreathingType.boxBreathing)!;
      expect(MindCatalog.cycleSeconds(box), 16);
      expect(MindCatalog.cyclesFor(box, 3), 11);
      expect(MindCatalog.cyclesFor(box, 1), 4);
      expect(MindCatalog.rhythm(box), '4-4-4-4');
      expect(MindCatalog.shortName(box), isNot(contains('(')));
    });
  });

  group('Mind seans kaydı', () {
    final now = DateTime(2026, 12, 6, 10);
    SessionRecord rec(String kind) => SessionRecord(at: now, title: 't', seconds: 180, exercises: 1, kind: kind);

    test('geçmişte ve toplamlarda görünür, haftalık hedefe sayılmaz', () async {
      final p = BodyProgress(persist: false);
      await p.recordSession(rec(SessionRecord.kindMind));
      await p.recordSession(rec(SessionRecord.kindBody));
      expect(p.totalSessions, 2);
      expect(p.inWeek(now), hasLength(1));
      expect(p.inWeek(now).single.isMind, isFalse);
    });

    test('JSON: tür korunur, eski kayıtlar body sayılır', () {
      final m = SessionRecord.fromJson(rec(SessionRecord.kindMind).toJson());
      expect(m.isMind, isTrue);
      final old = rec(SessionRecord.kindBody).toJson()..remove('kind');
      expect(SessionRecord.fromJson(old).kind, SessionRecord.kindBody);
      expect(rec(SessionRecord.kindBody).toJson().containsKey('kind'), isFalse);
    });

    test('efor güncellemesi türü kaybetmez', () async {
      final p = BodyProgress(persist: false);
      await p.recordSession(rec(SessionRecord.kindMind));
      await p.updateLastEffort(Effort.easy);
      expect(p.history.first.isMind, isTrue);
    });
  });
}
