import 'dart:io';

import 'package:breathe_flow/evenly/progress/meadow_guide.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../evenly/ux_harness.dart';
import 'progress_v2.dart';
import 'progress_v2_data.dart';
import 'proto_harness.dart';

/// İlerleme ekranı önerisinin görüntüleri (test motoru; telefon görüntüsü değildir).
///
///     PROTO_WRITE=1 OUT=/tmp/x flutter test test/design_prototypes/render_progress_v2_test.dart
Widget _shell(Widget child, {bool bar = true}) => EvenlyShellScope(
  currentTab: EvenlyTabs.progress,
  goTab: (_) {},
  openProfile: () {},
  child: Scaffold(
    backgroundColor: EvenlyColors.background,
    extendBody: true,
    body: child,
    bottomNavigationBar: bar ? EvenlyNavBar(currentIndex: EvenlyTabs.progress, onTap: (_) {}) : null,
  ),
);

void main() {
  setUpAll(() async {
    outDir = Directory(Platform.environment['OUT'] ?? 'docs/review/progress_v2');
    await protoSetUpAll();
  });

  test('en çok gelişen hareket, rekor ve kilo gidişi gerçek kayıt türünden çıkar', () {
    final ex = uxContent.exercises, u = sampleUser(ex);
    final moves = {for (final m in MoveTrend.of(u.logs, ex)) m.exercise.id: m};
    expect(moves['push_up']!.change, startsWith('+'));
    expect(moves['goblet_squat']!.change, endsWith('kg'));
    expect(moves['push_up']!.isRecord(0), isFalse);
    expect(weightTrend(u.profile.weightLog).last, closeTo(81.5, 0.5));
  });

  for (final name in ['ana', 'ilk_hafta', 'hareket', 'antrenman']) {
    testWidgets(name, (t) async {
      // İşaretlerin açıklaması ilk açılışlardan sonra kapalıdır.
      SharedPreferences.setMockInitialValues({MeadowGuide.exploredKey: true, MeadowGuide.openingsKey: 9});
      Widget build() {
        final ex = uxContent.exercises, u = sampleUser(ex);
        final moves = MoveTrend.of(u.logs, ex), by = {for (final m in moves) m.exercise.id: m};
        return switch (name) {
          'ana' => _shell(ProgressV2(user: u, exercises: ex)),
          'ilk_hafta' => _shell(ProgressV2(user: sampleUser(ex, beginner: true), exercises: ex)),
          'hareket' => _shell(
            MoveScreen(
              move: by['push_up']!,
              trends: by,
              ladder: [for (final id in ['wall_push_up', 'incline_push_up', 'knee_push_up', 'push_up', 'decline_push_up']) ex[id]!],
            ),
            bar: false,
          ),
          _ => _shell(SessionScreen(record: u.progress.history[0], logs: u.logs, moves: moves, exercises: ex), bar: false),
        };
      }

      final u = sampleUser(uxContent.exercises);
      await captureBoth(t, build, ProtoState.journey, name, data: () => (u.profile, u.progress));
      expect(t.takeException(), isNull);
    });
  }
}
