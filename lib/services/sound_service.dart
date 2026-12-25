import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Android'de sesler çalarken uygulamayı arka planda ayakta tutan servis
/// (`SoundService.kt`). iOS'ta gerek yok: arka plan sesi izni yeterlidir.
/// Servis açılamazsa ses yine çalar; hata yutulur.
class SoundService {
  static const channel = MethodChannel('com.breathflow.app/sound_service');

  /// Son gönderilen bildirim metinleri; aynı durum yeniden gönderilmez.
  String? _shown;

  /// Bildirimdeki "Durdur" düğmesi.
  void onStop(VoidCallback stop) {
    if (!_supported) return;
    channel.setMethodCallHandler((call) async {
      if (call.method != 'stopped') return;
      _shown = null;
      stop();
    });
  }

  bool get _supported => defaultTargetPlatform == TargetPlatform.android;

  Future<void> show({required String title, required String text, required String stop, required String channelName}) async {
    final key = '$title|$text';
    if (!_supported || _shown == key) return;
    _shown = key;
    try {
      await channel.invokeMethod<bool>('start', {'title': title, 'text': text, 'stop': stop, 'channel': channelName});
    } catch (_) {}
  }

  Future<void> hide() async {
    if (_shown == null) return;
    _shown = null;
    try {
      await channel.invokeMethod<void>('stop');
    } catch (_) {}
  }
}
