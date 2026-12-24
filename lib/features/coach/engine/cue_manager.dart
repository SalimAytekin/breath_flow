/// Koçun söylediği/gösterdiği bir mesaj. Metin çeviri anahtarıdır
/// (`ev.cue.<key>`), böylece motor dilden bağımsızdır.
enum CueKind { positioning, safety, form, rep, progress, info }

class Cue {
  final String key;
  final CueKind kind;

  /// Büyük olan önce. positioning 5, safety 4, form 2-3, rep 1, info 0.
  final int priority;
  final List<String> args;

  /// Sesli söylenebilir mi? Düşük güvenli kurallar yalnızca görseldir.
  final bool speak;

  const Cue(this.key, this.kind, {this.priority = 1, this.args = const [], this.speak = true});

  @override
  String toString() => 'Cue($key)';
}

/// Aynı uyarının sürekli tekrarlanmasını engeller, önem sırasını uygular.
///
/// - İki sesli mesaj arasında en az [minGapMs].
/// - Aynı anahtar [sameKeyCooldownMs] içinde tekrar edilmez.
/// - Tekrar sayısı gibi düşük öncelikli mesajlar, bekleyen bir form
///   uyarısının önüne geçmez.
class CueManager {
  final int minGapMs;
  final int sameKeyCooldownMs;
  final Map<String, int> _lastByKey = {};
  int _lastSpokenMs = -1 << 30;
  int _lastRepMs = -1 << 30;
  int _lastPriority = 0;

  /// Daha önemli bir uyarı, kendinden önemsiz sözün ardından bu kadar bekler (ms).
  static const urgentGapMs = 700;
  Cue? _visible;
  int _visibleUntil = 0;

  /// Konum uyarıları (kadraja gir, geri git...) tek grup sayılır ve daha
  /// seyrek söylenir: cihaz testinde "seni göremiyorum" çok sık tekrarlanıyordu.
  final int positioningCooldownMs;

  CueManager({this.minGapMs = 1800, this.sameKeyCooldownMs = 6000, this.positioningCooldownMs = 10000});

  static String _group(Cue c) => c.key.startsWith('issue.') ? 'issue' : c.key;

  int _cooldown(Cue c) => switch (c.kind) {
        CueKind.rep => 0,
        CueKind.positioning => positioningCooldownMs,
        // hedefe ulaşma övgüsü her tekrarda söylenebilir (genel aralık yine geçerli)
        _ when c.key == 'reached' => 0,
        _ => sameKeyCooldownMs,
      };

  /// Ekranda gösterilecek mesaj (sesli söylenmese bile).
  Cue? visibleAt(int t) => t <= _visibleUntil ? _visible : null;

  /// Aday mesajlardan en önemlisini seçer. Söylenecekse döndürür.
  Cue? offer(List<Cue> candidates, int t) {
    if (candidates.isEmpty) return null;
    final sorted = [...candidates]..sort((a, b) => b.priority.compareTo(a.priority));
    for (final c in sorted) {
      final last = _lastByKey[_group(c)];
      final cooledDown = last == null || t - last >= _cooldown(c);
      // görsel olarak en önemliyi hemen göster
      if (_visible == null || t > _visibleUntil || c.priority >= _visible!.priority) {
        _visible = c;
        _visibleUntil = t + 2500;
      }
      if (!cooledDown) continue;
      // Tekrar sayısı her zaman söylenir (kendi kısa aralığıyla) ve uyarıyı bekletmez:
      // hızlı harekette sayılar arasında uyarıya hiç sıra gelmiyordu.
      final gap = c.kind == CueKind.rep ? 400 : (c.priority > _lastPriority ? urgentGapMs : minGapMs);
      final gapOk = t - _lastRepMs >= 400 && t - _lastSpokenMs >= gap;
      if (!gapOk) {
        if (c.priority >= 4) continue; // güvenlik/konumlandırma: sonraki karede tekrar denenir
        continue;
      }
      if (!c.speak) return null;
      _lastByKey[_group(c)] = t;
      if (c.kind == CueKind.rep) {
        _lastRepMs = t;
      } else {
        _lastSpokenMs = t;
        _lastPriority = c.priority;
      }
      return c;
    }
    return null;
  }

  void reset() {
    _lastByKey.clear();
    _lastSpokenMs = -1 << 30;
    _lastRepMs = -1 << 30;
    _visible = null;
    _visibleUntil = 0;
  }
}
