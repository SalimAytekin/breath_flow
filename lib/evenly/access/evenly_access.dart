import 'package:flutter/foundation.dart';

/// Evenly ekranlarının premium yetkisini okuduğu tek yer.
///
/// Yeni ekranlar doğrudan `PremiumProvider`'a bağlanmaz: bu sınıf
/// `PremiumProvider`'dan beslenir (main.dart'taki proxy). Böylece yetki
/// kaynağı sunucu doğrulamalı bir sisteme taşındığında yalnızca besleme
/// noktası değişir; ekranlar ve testler etkilenmez.
class EvenlyAccess extends ChangeNotifier {
  bool _premium;
  EvenlyAccess({bool premium = false}) : _premium = premium;

  bool get isPremium => _premium;

  void update(bool premium) {
    if (premium == _premium) return;
    _premium = premium;
    notifyListeners();
  }
}
