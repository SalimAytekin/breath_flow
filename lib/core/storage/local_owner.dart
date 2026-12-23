import 'package:flutter/foundation.dart';

/// Cihazdaki kişiye özel kayıtların şu anki sahibi: bağlı hesap ya da misafir.
/// Sahibi `AccountSync` belirler; kayıtlar yalnız sahibine gösterilir.
abstract final class LocalOwner {
  static const guest = 'guest';

  /// Bağlı hesabın kimliği ya da [guest]. Yalnız cihazda kullanılır.
  static String id = guest;

  /// Cihazdaki kişisel veri her silindiğinde (çıkış, başka hesap, hesap silme)
  /// artar. Açık bir antrenman başladığı andaki değeri saklar; değiştiyse o
  /// antrenman artık kimsenin kaydına yazılmaz. Misafirin kaydını kendi
  /// hesabına bağlaması bu değeri değiştirmez.
  static final ValueNotifier<int> epoch = ValueNotifier(0);

  static final Set<Future<void> Function()> _open = {};

  /// Açık antrenman: hesap değişmeden hemen önce kalınan yeri yazar.
  static void addOpen(Future<void> Function() save) => _open.add(save);
  static void removeOpen(Future<void> Function() save) => _open.remove(save);
  static Future<void> saveOpen() async {
    for (final f in _open.toList()) {
      try {
        await f();
      } catch (e) {
        if (kDebugMode) debugPrint('LocalOwner: $e');
      }
    }
  }
}
