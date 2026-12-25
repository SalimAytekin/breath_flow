// Sesler arka planda: Android servisi ses çalarken açılır, duraklatınca ve
// durunca kapanır; geçiş ve zamanlayıcı sesi yanlış anda başlatmaz ya da bırakmaz.
import 'dart:io';

import 'package:breathe_flow/models/sound_item.dart';
import 'package:breathe_flow/providers/audio_provider.dart';
import 'package:breathe_flow/services/sound_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// just_audio'nun yerine geçen en küçük çalar: çağrıları sayar.
class FakePlayers {
  final calls = <String, List<String>>{};
  FakePlayers() {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('com.ryanheise.just_audio.methods'), (c) async {
      if (c.method == 'disposePlayer') calls[(c.arguments as Map)['id']]!.add('disposed');
      if (c.method == 'init') {
        final id = (c.arguments as Map)['id'] as String;
        calls[id] = [];
        m.setMockMethodCallHandler(MethodChannel('com.ryanheise.just_audio.methods.$id'), (p) async {
          calls[id]!.add(p.method);
          if (p.method == 'load') {
            Future<void>.delayed(Duration.zero, () => _ready(id));
          }
          return p.method == 'load' ? {'duration': const Duration(minutes: 2).inMicroseconds} : <String, dynamic>{};
        });
        for (final e in ['events', 'data']) {
          m.setMockMethodCallHandler(MethodChannel('com.ryanheise.just_audio.$e.$id'), (p) async => null);
        }
      }
      return <String, dynamic>{};
    });
  }
}

void _ready(String id) => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
  'com.ryanheise.just_audio.events.$id',
  const StandardMethodCodec().encodeSuccessEnvelope({
    'processingState': 3,
    'updatePosition': 0,
    'updateTime': DateTime.now().millisecondsSinceEpoch,
    'bufferedPosition': 0,
    'duration': const Duration(minutes: 2).inMicroseconds,
    'currentIndex': 0,
  }),
  (_) {},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = <String>[];
  final tmp = Directory.systemTemp.createTempSync('evenly_sound');
  tearDownAll(() => tmp.deleteSync(recursive: true));
  Map? shown;
  late FakePlayers players;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    service.clear();
    shown = null;
    players = FakePlayers();
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final c in ['com.ryanheise.audio_session', 'com.ryanheise.android_audio_manager', 'com.ryanheise.av_audio_session']) {
      m.setMockMethodCallHandler(MethodChannel(c), (p) async => p.method == 'requestAudioFocus' ? true : null);
    }
    m.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => tmp.path);
    m.setMockMethodCallHandler(SoundService.channel, (c) async {
      service.add(c.method);
      if (c.method == 'start') shown = c.arguments as Map;
      return true;
    });
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Future<void> wait([int ms = 60]) => Future<void>.delayed(Duration(milliseconds: ms));

  /// Bildirimdeki düğme.
  Future<void> pressStop() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
    SoundService.channel.name,
    const StandardMethodCodec().encodeMethodCall(const MethodCall('stopped')),
    (_) {},
  );

  test('çalarken servis açık; duraklatınca kapanır, sürdürünce açılır, durunca kapanır', () async {
    final a = AudioProvider();
    final s = SoundItem.allSounds.first;
    await a.playExclusive(s);
    await wait();
    expect(service, ['start']);
    expect(shown!['title'], s.name);
    a.notifyListeners();
    expect(service, ['start'], reason: 'aynı durum yeniden gönderilmez');
    await a.pauseExclusive();
    expect(service.last, 'stop');
    await a.resumeExclusive().timeout(const Duration(seconds: 1), onTimeout: () => fail('sürdürme sesin bitmesini bekliyor'));
    expect((a.isPlaying(s.id), service.last), (true, 'start'));
    await a.stopAllSounds();
    expect(service.last, 'stop');
    a.dispose();
  });

  test('bildirimdeki Durdur sesi ve zamanlayıcıyı kapatır', () async {
    final a = AudioProvider();
    final (x, y) = (SoundItem.allSounds[0], SoundItem.allSounds[1]);
    await a.toggleMixerSound(x);
    await a.toggleMixerSound(y);
    a
      ..setTimerDuration(15)
      ..startTimer();
    expect(shown!['title'], '${x.name} · ${y.name}');
    await pressStop();
    await wait();
    expect((a.isMixerActive, a.isTimerActive), (false, false));
    a.dispose();
  });

  test('arka arkaya iki sese dokununca yalnız sonuncusu çalar; yüklenirken durdurulan ses başlamaz', () async {
    int sounding() => players.calls.values.where((c) => c.contains('play') && !c.contains('disposed')).length;
    final a = AudioProvider();
    final (x, y) = (SoundItem.allSounds[0], SoundItem.allSounds[1]);
    final first = a.playExclusive(x);
    final second = a.playExclusive(y);
    await Future.wait([first, second]);
    await wait();
    expect(a.exclusiveSound?.id, y.id);
    expect(sounding(), 1);
    await a.stopAllSounds();

    final tap = a.toggleMixerSound(x);
    final again = a.toggleMixerSound(x);
    await a.stopAllSounds();
    await Future.wait([tap, again]);
    await wait();
    expect((a.isMixerActive, sounding()), (false, 0));
    expect(service.last, 'stop');
    a.dispose();
  });
}
