import '../engine/cue_manager.dart';

/// Kamera koçunun sesli çıktısını sıraya koyar.
///
/// Sorun (denetim raporu): her ipucu konuşmayı keserek başlıyordu; tekrar
/// sayısı söylenirken form uyarısı yarıda kalıyordu. Kural:
/// - Tekrar sayısı, konuşulmakta olan bir form/güvenlik/konum uyarısını
///   KESMEZ; uyarı bitince söylenir (en fazla [repStaleMs] gecikmeyle,
///   daha eskiyse atlanır, yalnız en son sayı söylenir).
/// - Uyarılar tekrar sayısını keser (sayı kısadır, uyarı önemlidir).
/// - Bir uyarı, söylenmekte olan daha önemli bir uyarıyı kesmez.
///
/// TTS motorunun "bitti" bildirimi platformlar arasında güvenilir olmadığı
/// için konuşma süresi metin uzunluğundan tahmin edilir.
class CoachSpeech {
  final void Function(String text, {required bool interrupt}) say;
  final int repStaleMs;
  final int msPerChar;
  final int baseMs;

  CoachSpeech(this.say, {this.repStaleMs = 2500, this.msPerChar = 75, this.baseMs = 400});

  int _busyUntil = 0;
  Cue? _current;
  String? _pendingRep;
  int _pendingAt = 0;

  int estimateMs(String text) => baseMs + text.length * msPerChar;

  bool _speakingWarning(int now) => now < _busyUntil && _current != null && _current!.kind != CueKind.rep;

  bool busy(int now) => now < _busyUntil;

  /// Oynatıcının duyurusu ("Dinlen", "Taraf değiştir"): bekleyen sayıyı düşürür. Süresi
  /// boyunca [priority]'den önemsiz koç sözleri araya girmez.
  void announce(String text, int now, {bool interrupt = true, int priority = 3}) {
    if (text.isEmpty) return;
    _pendingRep = null;
    _current = Cue('announce', CueKind.info, priority: priority);
    _busyUntil = (interrupt || _busyUntil < now ? now : _busyUntil) + estimateMs(text);
    say(text, interrupt: interrupt);
  }

  void speak(Cue cue, String text, int now) {
    if (text.isEmpty) return;
    if (cue.kind == CueKind.rep) {
      if (_speakingWarning(now)) {
        _pendingRep = text;
        _pendingAt = now;
        return;
      }
      _say(cue, text, now, interrupt: true);
      return;
    }
    if (_speakingWarning(now) && _current!.priority > cue.priority) return;
    _pendingRep = null; // uyarıdan sonra eski sayı söylenmez; sıradaki sayı gelir
    _say(cue, text, now, interrupt: true);
  }

  /// Düzenli çağrılır (ör. her kare ya da 200 ms'de bir): bekleyen sayıyı söyler.
  void pump(int now) {
    final p = _pendingRep;
    if (p == null || _speakingWarning(now)) return;
    _pendingRep = null;
    if (now - _pendingAt > repStaleMs) return;
    _say(const Cue('rep', CueKind.rep), p, now, interrupt: false);
  }

  void _say(Cue cue, String text, int now, {required bool interrupt}) {
    _current = cue;
    _busyUntil = now + estimateMs(text);
    say(text, interrupt: interrupt);
  }

  void reset() {
    _busyUntil = 0;
    _current = null;
    _pendingRep = null;
  }
}
