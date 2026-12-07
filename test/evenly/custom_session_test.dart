import 'dart:io';

import 'package:breathe_flow/evenly/sync/evenly_backup_merge.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late BodyContent content;
  setUpAll(() {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    content = BodyContent.fromData(p.$1, p.$2);
  });

  CustomSession sample({String id = 'c1', DateTime? at}) => CustomSession(
        id: id,
        name: 'Benim',
        items: const [
          CustomItem(exerciseId: 'squat', sets: 3, amount: 12),
          CustomItem(exerciseId: 'plank', sets: 2, amount: 30),
          CustomItem(exerciseId: 'yok_boyle_hareket', sets: 1, amount: 5),
        ],
        restSeconds: 45,
        updatedAt: at ?? DateTime(2026, 1, 1),
      );

  test('oynatıcı seansı: set, doz ve dinlenme kullanıcınınki; olmayan hareket atlanır', () {
    final b = sample().build(content.exercise);
    expect(b.items, hasLength(2));
    final sq = b.items.first;
    expect(sq.sets, 3);
    expect(sq.dosage.amount, 12);
    expect(sq.dosage.type, content.exercise('squat')!.dosage.type);
    expect(sq.restSeconds, 45);
    expect(b.items.every((i) => i.block == BlockKind.main), isTrue);
    expect(b.totalSeconds, greaterThan(0));
  });

  test('JSON gidiş-dönüş ve bozuk veri temizliği', () {
    final back = CustomSession.fromJson(sample().toJson())!;
    expect(back.items.map((i) => i.exerciseId), ['squat', 'plank', 'yok_boyle_hareket']);
    expect(back.restSeconds, 45);
    expect(CustomSession.fromJson({'id': 'x', 'items': []}), isNull);
    final odd = CustomSession.fromJson({
      'id': 'x',
      'name': ' ',
      'rest': 7,
      'items': [
        {'id': 'squat', 'sets': 99, 'amount': 0},
        'bozuk',
      ],
    })!;
    expect(odd.items.single.sets, CustomItem.maxSets);
    expect(odd.items.single.amount, 1);
    expect(odd.restSeconds, 30);
    expect(odd.name, isNotEmpty);
  });

  test('kaydet, güncelle, sil; yedekte kalır', () async {
    final p = BodyProgress(persist: false);
    await p.saveCustomSession(sample());
    await p.saveCustomSession(sample(id: 'c2'));
    expect(p.customSessions.map((c) => c.id), ['c2', 'c1']);
    await p.saveCustomSession(sample()); // güncellenen başa
    expect(p.customSessions.map((c) => c.id), ['c1', 'c2']);
    await p.deleteCustomSession('c2');
    final q = BodyProgress(persist: false);
    await q.applyBackup(p.toBackup());
    expect(q.customSessions.single.id, 'c1');
    expect(q.customSessions.single.items, hasLength(3));
  });

  test('hesapta son değiştiren cihazın seansları kazanır', () {
    final a = {'custom': [sample().toJson()], 'customAt': '2026-01-01T00:00:00.000'};
    final b = {'customAt': '2026-02-01T00:00:00.000'}; // hepsini silmiş
    expect(mergeProgress(a, b)['custom'], isNull);
    expect(mergeProgress(b, a)['custom'], isNull);
    expect((mergeProgress(a, null)['custom'] as List), hasLength(1));
  });
}
