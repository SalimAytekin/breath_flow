import 'package:breathe_flow/evenly/sync/evenly_backup_merge.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('favori hareket eklenir, çıkarılır ve yedeğe girer', () async {
    final p = BodyProgress(persist: false);
    await p.toggleFavorite('squat');
    await p.toggleFavorite('bird_dog');
    expect(p.favorites, ['squat', 'bird_dog']);
    await p.toggleFavorite('squat');
    expect(p.isFavorite('squat'), isFalse);

    final b = p.toBackup();
    expect(b['favorites'], ['bird_dog']);
    final q = BodyProgress(persist: false);
    await q.applyBackup(b);
    expect(q.favorites, ['bird_dog']);
    expect(q.favoritesAt, isNotNull);
  });

  test('hesapta son değiştiren cihazın favorileri kazanır; boşaltma da korunur', () {
    final old = {'favorites': ['squat'], 'favoritesAt': '2026-01-01T10:00:00.000'};
    final newer = {'favoritesAt': '2026-02-01T10:00:00.000'}; // hepsini kaldırmış
    expect(mergeProgress(old, newer)['favorites'], isNull);
    expect(mergeProgress(newer, old)['favorites'], isNull);
    final m = mergeProgress({'favorites': ['plank'], 'favoritesAt': '2026-03-01T10:00:00.000'}, old);
    expect(m['favorites'], ['plank']);
  });
}
