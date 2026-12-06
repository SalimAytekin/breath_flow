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
    v('tr-tr-x-tmc-local'),
    v('tr-tr-x-cfs-network', net: '1'),
    v('tr-tr-x-mfm-network', net: '1'),
    {'name': 'en-us-x-sfg-local', 'locale': 'en-US', 'network_required': '0', 'features': ''},
    v('tr-tr-x-abc-local', features: 'notInstalled'),
  ];

  test('her ses bir kez, yerel eşi tercih edilir, internetliler sonda', () {
    final out = pickVoices(raw, 'tr-TR');
    expect(out.map((o) => o.name), [
      'tr-tr-x-cfs-local',
      'tr-tr-x-mfm-local',
      'tr-tr-x-tmc-local',
      'tr-tr-x-efu-network',
    ]);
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
}
