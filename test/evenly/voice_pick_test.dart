import 'package:flutter_test/flutter_test.dart';
import 'package:breathe_flow/features/body/application/evenly_voice.dart';

// Cihaz testi (2026-12-06): Google TTS tr-TR için döndürdüğü liste (özet).
Map<String, String> v(String name, {String net = '0', String features = 'networkTimeoutMs\tnetworkRetriesCount'}) =>
    {'name': name, 'locale': 'tr-TR', 'network_required': net, 'quality': 'high', 'latency': 'low', 'features': features};

void main() {
  final raw = [
    v('tr-tr-x-tmc-network', net: '1'),
    v('tr-TR-language', features: 'networkTimeoutMs\tlegacySetLanguageVoice\tnetworkRetriesCount'),
    v('tr-tr-x-cfs-local'),
    v('tr-tr-x-mfm-local'),
    v('tr-tr-x-efu-network', net: '1'),
    v('tr-tr-x-efu-local'),
    v('tr-tr-x-ama-local'),
    v('tr-tr-x-tmc-local'),
    v('tr-tr-x-cfs-network', net: '1'),
    v('tr-tr-x-mfm-network', net: '1'),
    {'name': 'en-us-x-sfg-local', 'locale': 'en-US', 'network_required': '0', 'features': ''},
    v('tr-tr-x-abc-local', features: 'notInstalled'),
  ];

  test('her ses bir kez, yerel eşi tercih edilir', () {
    final out = pickVoices(raw, 'tr-TR');
    // Cihazdaki sıra: ekranda Ses 1..5.
    expect(out.map((o) => o.name), [
      'tr-tr-x-ama-local',
      'tr-tr-x-cfs-local',
      'tr-tr-x-efu-local',
      'tr-tr-x-mfm-local',
      'tr-tr-x-tmc-local',
    ]);
    expect(out.any((o) => o.online), isFalse);
  });

  test('yalnız internetle çalışan ses sona konur', () {
    final out = pickVoices([v('tr-tr-x-zzz-network', net: '1'), v('tr-tr-x-cfs-local')], 'tr-TR');
    expect(out.map((o) => o.name), ['tr-tr-x-cfs-local', 'tr-tr-x-zzz-network']);
    expect(out.last.online, isTrue);
  });

  test('takma ad, yüklenmemiş ses ve başka dil elenir', () {
    final names = pickVoices(raw, 'tr-TR').map((o) => o.name);
    expect(names, isNot(contains('tr-TR-language')));
    expect(names, isNot(contains('tr-tr-x-abc-local')));
    expect(names, isNot(contains('en-us-x-sfg-local')));
  });

  test('bozuk kayıtlar sorun çıkarmaz', () {
    expect(pickVoices(['x', null, {'name': ''}], 'tr-TR'), isEmpty);
  });

  group('resolveVoice', () {
    final opts = pickVoices(raw, 'tr-TR');

    test('seçim yoksa Türkçede önerilen ses (efu, cihazda Ses 3)', () {
      expect(resolveVoice(opts, null, 'tr')?.name, 'tr-tr-x-efu-local');
      expect(opts.indexWhere((o) => o.name == 'tr-tr-x-efu-local'), 2);
    });

    test('kullanıcının seçimi önerilenin önüne geçer', () {
      expect(resolveVoice(opts, 'tr-tr-x-cfs-local', 'tr')?.name, 'tr-tr-x-cfs-local');
    });

    test('"telefonun varsayılanı" seçildiyse ses dayatılmaz', () {
      expect(resolveVoice(opts, EvenlyVoice.defaultChoice, 'tr'), isNull);
    });

    test('önerilen ses telefonda yoksa ya da dil için öneri yoksa motorun varsayılanı', () {
      expect(resolveVoice(opts.where((o) => !o.name.contains('efu')).toList(), null, 'tr'), isNull);
      expect(resolveVoice(opts, null, 'en'), isNull);
    });

    test('kayıtlı ses artık yoksa önerilene düşer', () {
      expect(resolveVoice(opts, 'tr-tr-x-zzz-local', 'tr')?.name, 'tr-tr-x-efu-local');
    });
  });
}
