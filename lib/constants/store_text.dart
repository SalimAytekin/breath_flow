import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';

/// Mağaza adı geçen metinler: iPhone'da `<anahtar>Ios` (App Store), diğer
/// platformlarda anahtarın kendisi (Google Play) okunur.
String storeText(String key, {List<String>? args}) =>
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS ? '${key}Ios' : key).tr(args: args);
