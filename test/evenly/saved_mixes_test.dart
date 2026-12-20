import 'package:breathe_flow/evenly/mind/sounds/saved_mixes.dart';
import 'package:breathe_flow/models/sound_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

SoundItem _s(String id, {bool premium = false}) => SoundItem(
      id: id,
      name: id,
      description: '',
      assetPath: '',
      imagePath: '',
      icon: Icons.music_note,
      color: Colors.teal,
      isPremium: premium,
    );

/// UX V2 §6: adlandırılmış karışım kaydet ve yeniden aç.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final library = {'rain': _s('rain'), 'forest': _s('forest'), 'piano': _s('piano', premium: true)};
  SoundItem? find(String id) => library[id];

  test('kaydet → uygulama yeniden başlar → aynı ad, ses ve seviyelerle açılır', () async {
    final a = SavedMixStore();
    final m = await a.save('Akşam', {'rain': 0.7, 'forest': 0.3});
    expect(m, isNotNull);
    final b = SavedMixStore(); // yeniden başlatma
    await b.load();
    expect(b.mixes.single.name, 'Akşam');
    expect(b.mixes.single.volumes, {'rain': 0.7, 'forest': 0.3});
    final r = resolveMix(b.mixes.single, find, premium: false);
    expect(r.playable.map((e) => e.$1.id), ['rain', 'forest']);
    expect(r.playable.first.$2, 0.7);
  });

  test('boş karışım ve boş ad kaydedilmez', () async {
    final st = SavedMixStore();
    expect(await st.save('Boş', {}), isNull);
    expect(await st.save('   ', {'rain': 0.5}), isNull);
    expect(st.mixes, isEmpty);
  });

  test('artık bulunmayan ses atlanır ve sayılır', () {
    final m = SavedMix(id: 'x', name: 'n', volumes: const {'rain': 0.5, 'deleted_sound': 0.4}, savedAt: DateTime(2026));
    final r = resolveMix(m, find, premium: true);
    expect(r.playable.length, 1);
    expect(r.missing, 1);
    expect(r.skipped, 1);
  });

  test('üyelik bitince Premium ses atlanır, ücretsizler çalar; üyelikte hepsi', () {
    final m = SavedMix(id: 'x', name: 'n', volumes: const {'rain': 0.5, 'piano': 0.6}, savedAt: DateTime(2026));
    final expired = resolveMix(m, find, premium: false);
    expect(expired.playable.map((e) => e.$1.id), ['rain']);
    expect(expired.locked, 1);
    final active = resolveMix(m, find, premium: true);
    expect(active.playable.length, 2);
    expect(active.skipped, 0);
  });

  test('yalnız erişilemeyen seslerden oluşan karışım boş çözülür', () {
    final m = SavedMix(id: 'x', name: 'n', volumes: const {'piano': 0.6}, savedAt: DateTime(2026));
    expect(resolveMix(m, find, premium: false).isEmpty, isTrue);
  });

  test('aynı adla kayıt üzerine yazar; bozuk kayıt yok sayılır', () async {
    SharedPreferences.setMockInitialValues({SavedMixStore.key: 'bozuk{'});
    final st = SavedMixStore();
    await st.load();
    expect(st.mixes, isEmpty);
    await st.save('Gece', {'rain': 0.2});
    await st.save('gece', {'forest': 0.9});
    expect(st.mixes.length, 1);
    expect(st.mixes.single.volumes, {'forest': 0.9});
  });
}
