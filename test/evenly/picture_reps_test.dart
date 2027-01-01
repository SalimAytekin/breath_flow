// Görsel tekrar sayacıyla yürür: tekrar başlangıç duruşunda başlar, ortasında
// hareketin ucundadır, sayı artarken yine başa dönmüştür.
import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/player_picture.dart';
import 'package:breathe_flow/features/body/ui/player_picture_reps.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

BuiltItem _it(String id) {
  final e = uxContent.exercise(id)!;
  return BuiltItem(exercise: e, block: BlockKind.main, sets: 2, restSeconds: 40, dosage: e.dosage);
}

SessionPlayerController _c(WidgetTester t) => t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
PlayerPictureState _pic(WidgetTester t) => t.state(find.byType(PlayerPicture));

Future<void> _start(WidgetTester t, String id) async {
  await pumpUx(
    t,
    SessionPlayerScreen(session: BuiltSession(title: const LText({'tr': 'Deneme', 'en': 'Trial'}), items: [_it(id)])),
    access: EvenlyAccess(premium: true),
  );
  for (var i = 0; i < 200 && !_pic(t).ready; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await t.pump();
  }
  expect(_pic(t).ready, isTrue);
  await tapReady(t);
  await t.tap(find.text('ev.player.startNow'.tr()));
  await t.pump();
}

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    await EvenlyAssets.init();
  });
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (c) async => c.method == 'getVoices' ? <Object>[] : 1,
    );
  });

  // Squat ikinci karede (ayakta) başlar; 3 ve 6 saniyelik tekrar, bir turda iki tekrar.
  for (final (id, start, seconds) in [('squat', 0.5, 3), ('tempo_squat', 0.5, 6), ('dumbbell_lateral_raise', 0.0, 3), ('shoulder_tap', 0.0, 6)]) {
    testWidgets('$id: tekrar biterken görsel başa döner, duraklatınca durur ve kaymaz', (t) async {
      await _start(t, id);
      final c = _c(t);
      void inStep(String where) => expect(_pic(t).turn, closeTo(start + c.workElapsed / seconds, 0.05), reason: '$where ${c.workElapsed}');
      for (var i = 0; i < seconds * 3; i++) {
        await t.pump(const Duration(milliseconds: 500));
        await t.pump(const Duration(milliseconds: 500));
        inStep('çalışırken');
        if (c.workElapsed % c.dosage.secondsPerRep == 0) expect(c.reps, c.workElapsed ~/ c.dosage.secondsPerRep);
      }
      c.setPaused(true);
      await t.pump();
      final at = _pic(t).turn;
      await t.pump(const Duration(milliseconds: 2300));
      expect(_pic(t).turn, at, reason: 'duraklatınca görsel de durur');
      c.setPaused(false);
      await t.pump();
      for (var i = 0; i < 6; i++) {
        final before = _pic(t).turn;
        await t.pump(const Duration(seconds: 1));
        expect(_pic(t).turn, greaterThan(before), reason: 'geri sıçramaz');
      }
      expect((_pic(t).turn - start - c.workElapsed / seconds).abs(), lessThan(1.05 / seconds), reason: 'duraklatmadan sonra en çok bir saniye fark');
      await t.pumpWidget(const SizedBox());
    });
  }

  test('listelerdeki hareketler var ve kare sayıları uyuyor', () {
    for (final id in {...pictureStartsSecond, ...pictureTwoReps}) {
      expect(uxContent.exercise(id), isNotNull, reason: id);
      final n = EvenlyAssets.exerciseFrames(id).length;
      expect(EvenlyAssets.wrongFrames.contains(id) || n == 2 || n == 4, isTrue, reason: '$id $n');
    }
  });
}
