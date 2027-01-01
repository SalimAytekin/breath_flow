import 'dart:io';

import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/session_coach_view.dart';
import 'package:breathe_flow/features/coach/application/coach_guide.dart';
import 'package:breathe_flow/features/coach/application/live_coach_controller.dart';
import 'package:breathe_flow/features/coach/engine/cue_manager.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/pose_frame.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/coach/platform/pose_stream.dart';
import 'package:breathe_flow/features/coach/ui/live_coach_screen.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

/// Kameralı oynatıcının yerleşimi: hiçbir komut kesilmez, taşmaz; görüntünün üstüne şerit
/// binmez. Sayım, duraklatma ve takip davranışı `session_pause_behaviour_test.dart`'ta.
class _NoCamera implements PoseSource {
  @override
  Stream<PoseStreamEvent> get events => const Stream.empty();
  @override
  Future<PoseStreamStart> start({bool front = true, PoseModel model = PoseModel.mlkitBase}) async => PoseStreamStart(1, front);
  @override
  Future<void> stop() async {}
}

AnalyzerOutput _out(CoachState state, {Cue? show}) => AnalyzerOutput(
  state: state,
  reps: 0,
  partials: 0,
  phase: 'toTarget',
  progress: 0.6,
  holdProgress: 0,
  metrics: const {},
  side: BodySide.left,
  show: show,
  calibrationProgress: 0.4,
);

/// Ekranda çıkabilecek en uzun komutlar ve uyarılar: sabitler ile bütün hareketlerin
/// bu dildeki en uzun altı ipucu.
List<String> _cues() {
  final all = {
    for (final s in CoachSpecs.all.values) ...[s.startCue, s.partialCue, s.guideGo, s.guideBack, for (final f in s.faults) f.id],
    'issue.needRoom',
    'issue.wrongViewFront',
    'issue.wrongViewSide',
  }.toList()..sort((a, b) => 'ev.cue.$b'.tr().length.compareTo('ev.cue.$a'.tr().length));
  return ['personChanged', 'repTooSlow', 'repBodyMoved', ...all.take(6)];
}

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    const files = {500: 'Medium', 600: 'SemiBold', 700: 'Bold', 800: 'ExtraBold'};
    for (final e in files.entries) {
      final bytes = File('google_fonts/Manrope-${e.value}.ttf').readAsBytesSync();
      await (FontLoader('Manrope_${e.key}')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  for (final locale in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
    testWidgets('$locale: komut, uyarı ve durumlar her boyutta sığar', (t) async {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform_views, (c) async => c.method == 'create' ? 1 : null);
      for (final size in const [Size(320, 640), Size(360, 640), Size(360, 800), Size(412, 915)]) {
        for (final text in const [1.0, 1.3, 1.5]) {
          t.platformDispatcher.textScaleFactorTestValue = text;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          t.view
            ..physicalSize = size
            ..devicePixelRatio = 1
            ..padding = const FakeViewPadding(top: 24, bottom: 16)
            ..viewPadding = const FakeViewPadding(top: 24, bottom: 16);
          addTearDown(t.view.reset);
          final e = uxContent.exercise('neck_side_bend')!;
          final item = BuiltItem(
            exercise: e,
            block: BlockKind.main,
            sets: 3,
            restSeconds: 40,
            dosage: const Dosage(type: DosageType.reps, amount: 12, perSide: true, secondsPerRep: 4),
          );
          final player = SessionPlayerController(items: [item])..cameraReps = true;
          final coach = LiveCoachController(spec: CoachSpecs.squat, source: _NoCamera())..textureId = 1;
          await pumpUx(
            t,
            Scaffold(
              body: ListenableBuilder(
                listenable: Listenable.merge([player, coach]),
                builder:
                    (context, _) => SessionCoachView(
                      player: player,
                      coach: coach,
                      tracked: true,
                      lang: locale.languageCode,
                      voiceOn: true,
                      onCameraCreated: () {},
                      onSwitchCamera: () {},
                      onPause: () {},
                      onVoice: () {},
                      onHowTo: () {},
                      onCoachOff: () {},
                    ),
              ),
            ),
            size: size,
            locale: locale,
          );

          Future<void> check(String where, void Function() set) async {
            set();
            player.setCameraMode(true); // yeniden çiz
            await t.pump();
            await t.pump(const Duration(milliseconds: 500));
            final at = '$locale $size x$text $where';
            expect(t.takeException(), isNull, reason: at);
            final camera = t.getRect(find.byType(CoachCameraLayer));
            expect(camera.height * 0.75 * 1.121, greaterThanOrEqualTo(camera.width), reason: '$at: görüntü alttan/üstten kırpılır');
            final command = t.getRect(find.byKey(const ValueKey('coach-command')));
            expect(command.bottom, lessThanOrEqualTo(camera.top), reason: at);
            expect(t.getRect(find.byKey(const ValueKey('player-pause'))).top, greaterThanOrEqualTo(camera.bottom), reason: at);
            for (final x in find.descendant(of: find.byType(SessionCoachView), matching: find.bySubtype<RichText>()).evaluate()) {
              final p = x.renderObject! as RenderParagraph;
              final s = p.text.toPlainText();
              if (s.runes.every((r) => r >= 0xE000 && r <= 0xF8FF || r >= 0xF0000)) continue; // simge
              expect(p.didExceedMaxLines, isFalse, reason: '$at: "$s" kesildi');
              final r = MatrixUtils.transformRect(p.getTransformTo(null), Offset.zero & p.size);
              expect(r.left >= -0.5 && r.right <= size.width + 0.5, isTrue, reason: '$at: "$s" ekran dışında $r');
            }
            final said = find.descendant(of: find.byKey(const ValueKey('coach-command')), matching: find.byType(Text)).first;
            final style = t.widget<Text>(said).style!;
            // Yaklaşık 2 metreden okunacak komut: kısaysa büyük, en uzunda bile okunur.
            final n = t.widget<Text>(said).data!.length;
            expect(style.fontSize, greaterThanOrEqualTo(n <= 20 ? 20 : (n <= 60 ? 14 : 12)), reason: '$at: "${t.widget<Text>(said).data}"');
          }

          player.waitingForCoach = true;
          await check('bekliyor', () => coach.output = null);
          await check('ölçüyor', () => coach.output = _out(CoachState.calibrating));
          for (final issue in PositionIssue.values) {
            await check(
              'konum ${issue.name}',
              () => coach.output = _out(CoachState.positioning, show: Cue('issue.${issue.name}', CueKind.positioning)),
            );
          }
          player.skip();
          await check('kayıp', () => coach.output = _out(CoachState.lost));
          coach.guide = const GuideStep('guide.tilt.right', progress: 0.6, arrow: 1, sides: {'right'});
          await check('yönerge', () => coach.output = _out(CoachState.active));
          for (final cue in _cues()) {
            await check('uyarı $cue', () => coach.output = _out(CoachState.active, show: Cue(cue, CueKind.form)));
          }
          await t.pumpWidget(const SizedBox());
          coach.dispose();
          player.dispose();
        }
      }
    });
  }
}
