import 'package:easy_localization/easy_localization.dart';

/// Sayı içeren metin. Sayı 1 ise tekil biçim `<anahtar>1` anahtarından gelir:
/// İngilizce, Almanca ve İspanyolcada "1 exercises" yazılmaz.
String countText(String key, int n, {List<String>? args}) => (n == 1 ? '${key}1' : key).tr(args: args ?? ['$n']);
