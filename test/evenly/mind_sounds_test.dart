import 'package:breathe_flow/data/sounds_loader.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/mind/mind_favorites.dart';
import 'package:breathe_flow/evenly/mind/sounds/mind_audio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Sesler', () {
    test('4 kategori, 19 ses (9 premium); kapak resmi her seste var', () {
      final cats = SoundsLoader.getAllCategories();
      expect(cats, hasLength(4));
      final all = cats.expand((c) => c.sounds).toList();
      expect(all, hasLength(19));
      expect(all.where((s) => s.isPremium), hasLength(9));
      expect(all.every((s) => s.imagePath.isNotEmpty), isTrue);
    });

    test('zamanlayıcı biçimi', () {
      expect(formatClock(0), '0:00');
      expect(formatClock(65), '1:05');
      expect(formatClock(1805), '30:05');
      expect(formatClock(3725), '1:02:05');
      expect(formatClock(-4), '0:00');
      expect(sleepTimerOptions.first, 0);
    });

    test('şu an çalıyor: tek ses, karışım, boş', () {
      final sounds = MindCatalog.sounds();
      expect(NowPlaying.idle.isActive, isFalse);
      final single = NowPlaying(single: sounds[0], paused: true);
      expect(single.isActive, isTrue);
      expect(single.isMix, isFalse);
      expect(single.title, sounds[0].name);
      expect(single.imagePath, sounds[0].imagePath);
      final mix = NowPlaying(mix: sounds.take(2).toList());
      expect(mix.isMix, isTrue);
      expect(mix.title, '${sounds[0].name} · ${sounds[1].name}');
      expect(mix.imagePath, sounds[0].imagePath);
    });
  });

  group('Favoriler', () {
    test('kayıtlı kimliklerle eşleşir, katalog sırasında, bilinmeyenler atlanır', () {
      final ex = MindCatalog.exercises();
      final snd = MindCatalog.sounds();
      final favEx = favoriteExercises([ex[3].type.name, 'yok', ex[0].type.name]);
      expect(favEx.first.type, ex[0].type);
      expect(favEx.map((e) => e.type).toSet(), {ex[0].type, ex[3].type});
      final favS = favoriteSounds([snd[5].id, 'yok', snd[1].id]);
      expect(favS.map((s) => s.id), [snd[1].id, snd[5].id]);
      expect(favoriteExercises(const []), isEmpty);
    });
  });
}
