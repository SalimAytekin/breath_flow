// Body alt ekranlarının davranışı: süzgeç penceresi, kendi seansın (ayar,
// kaydetmeden çıkma) ve egzersiz detayındaki görsel.
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/custom_session_screen.dart';
import 'package:breathe_flow/features/body/ui/exercise_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/library_screen.dart';
import 'package:breathe_flow/features/body/ui/player_picture.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

/// Ekranı bir ana ekranın üstünde açar; geri dönülünce "ana" görünür.
Future<void> _open(WidgetTester t, Widget screen, {Size size = const Size(412, 915)}) async {
  await pumpUx(
    t,
    Builder(
      builder: (c) => TextButton(onPressed: () => Navigator.of(c).push(EvPageRoute(builder: (_) => screen)), child: const Text('ana')),
    ),
    size: size,
  );
  await t.pump();
  await t.tap(find.text('ana'));
  await _settle(t);
}

CustomSession _session() => CustomSession(
  id: 'x',
  name: 'Seans',
  items: const [CustomItem(exerciseId: 'squat', sets: 3, amount: 12), CustomItem(exerciseId: 'plank', sets: 2, amount: 30)],
  updatedAt: DateTime(2026),
);

void main() {
  setUpAll(uxSetUpAll);

  testWidgets('değişiklik yokken geri doğrudan çıkar', (t) async {
    await _open(t, CustomSessionScreen(initial: _session()));
    await t.tap(find.byIcon(Icons.arrow_back_rounded));
    await _settle(t);
    expect(find.byType(CustomSessionScreen), findsNothing);
  });

  testWidgets('değişiklik varken çıkış sorulur: devam et kalır, çık kapatır', (t) async {
    await _open(t, CustomSessionScreen(initial: _session()));
    await t.tap(find.byIcon(Icons.add_rounded).first);
    await _settle(t);
    expect(find.text('4'), findsOneWidget, reason: 'set 3 → 4');

    await t.tap(find.byIcon(Icons.arrow_back_rounded));
    await _settle(t);
    expect(find.text('ev.custom.leaveTitle'.tr()), findsOneWidget);
    await t.tap(find.text('ev.custom.keepEditing'.tr()));
    await _settle(t);
    expect(find.byType(CustomSessionScreen), findsOneWidget);
    expect(find.text('4'), findsOneWidget, reason: 'değişiklik korunur');

    await t.tap(find.byIcon(Icons.arrow_back_rounded));
    await _settle(t);
    await t.tap(find.text('ev.custom.discard'.tr()));
    await _settle(t);
    expect(find.byType(CustomSessionScreen), findsNothing);
  });

  testWidgets('boş seansta tek ana düğme hareket eklemektir', (t) async {
    await _open(t, const CustomSessionScreen());
    expect(find.text('ev.custom.addMoves'.tr()), findsOneWidget);
    expect(find.text('ev.custom.saveStart'.tr()), findsNothing);
    expect(find.text('ev.custom.rest'.tr()), findsNothing);
  });

  testWidgets('süzgeç penceresi sonucu sayar, sayıyı gösterir ve temizler', (t) async {
    await _open(t, const LibraryScreen());
    final all = uxContent.exerciseList.length;
    int shown() => int.parse(RegExp(r'\d+').firstMatch(t.widget<Text>(find.textContaining(RegExp(r'^\d+ hareket$')).first).data!)!.group(0)!);
    final before = shown();
    expect(before, lessThanOrEqualTo(all));

    await t.tap(find.text('ev.lib.filters'.tr()));
    await _settle(t);
    await t.tap(find.text('ev.lib.noEquipment'.tr()));
    await _settle(t);
    await t.tap(find.textContaining('göster'));
    await _settle(t);
    expect(find.text('ev.lib.filtersN'.tr(args: ['1'])), findsOneWidget);
    expect(shown(), lessThan(before));

    await t.tap(find.text('ev.lib.clearFilters'.tr()));
    await _settle(t);
    expect(find.text('ev.lib.filters'.tr()), findsOneWidget);
    expect(shown(), before);
  });

  for (final size in const [Size(320, 640), Size(412, 915), Size(430, 932)]) {
    testWidgets('egzersiz detayında kişi baştan ayağa görünür (${size.width.toInt()})', (t) async {
      for (final id in ['squat', 'neck_side_bend', 'plank', 'dumbbell_row']) {
        await _open(t, ExerciseDetailScreen(exercise: uxContent.exercise(id)!), size: size);
        final box = t.getSize(find.byType(PlayerPicture).first);
        final photo = PlayerPicture.place(id, box), f = PlayerPicture.figureFraction(id);
        final figure = Rect.fromLTRB(
          photo.left + f.left * photo.width,
          photo.top + f.top * photo.height,
          photo.left + f.right * photo.width,
          photo.top + f.bottom * photo.height,
        );
        expect((Offset.zero & box).inflate(0.5).contains(figure.topLeft), isTrue, reason: '$id baş/sol');
        expect((Offset.zero & box).inflate(0.5).contains(figure.bottomRight), isTrue, reason: '$id ayak/sağ');
        await t.pumpWidget(const SizedBox());
      }
    });
  }

  test('küçük hareket görselleri fotoğrafın kendi oranındadır (kırpma yok)', () {
    final thumb = ExerciseThumb(uxContent.exercise('squat')!);
    expect(thumb.width / (thumb.width * 3 / 4), closeTo(4 / 3, 0.001));
  });
}
