import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/widgets/ev_coach.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => EvenlyAssets.debugSetAvailable(null));

  Widget host() => const MaterialApp(
        home: EvCoachAvatar(size: 40, fallback: Icon(Icons.chat_bubble_outline_rounded)),
      );

  testWidgets('görsel yoksa bugünkü simge çizilir', (t) async {
    EvenlyAssets.debugSetAvailable({});
    await t.pumpWidget(host());
    expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('görsel varsa yuvarlak avatar çizilir', (t) async {
    EvenlyAssets.debugSetAvailable({EvenlyAssets.coach(CoachPose.avatar).path});
    await t.pumpWidget(host());
    expect(find.byType(ClipOval), findsOneWidget);
    expect(EvCoachAvatar.available(CoachPose.cheer), isFalse);
  });
}
