import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Yalnız cihazda kalan hassas veriler için dosya deposu.
///
/// Klasör: `<Application Support>/evenly_device_only/`
/// - Android: `files/evenly_device_only/` → `res/xml/backup_rules.xml` ve
///   `data_extraction_rules.xml` ile otomatik yedekten ve cihaz aktarımından
///   hariç.
/// - iOS: klasöre `isExcludedFromBackup` işaretlenir (iCloud ve bilgisayar
///   yedekleri). Native: AppDelegate `evenly/device` kanalı.
///
/// Burada tutulanlar: ağrı/rahatsızlık bildirimleri, uygunluk taraması
/// sonucu, vücut ölçüleri (kilo, boy, doğum yılı, cinsiyet), hesap kasaları, ayrıntılı kamera koçu geçmişi, geliştirici landmark kayıtları, gelişim
/// fotoğrafları (`progress_photos/`).
/// SharedPreferences (NSUserDefaults / FlutterSharedPreferences.xml) her iki
/// platformda yedeğe girdiği için bunlar orada TUTULMAZ.
///
/// Depo kullanılamazsa (ör. birim testlerinde platform eklentisi yoksa)
/// çağıran taraf veriyi kaybetmemek için eski yerinde bırakır.
class DeviceOnlyStore {
  DeviceOnlyStore._();

  static const folder = 'evenly_device_only';
  static const _channel = MethodChannel('evenly/device');

  /// Testlerde bellek içi depo kullanmak için.
  @visibleForTesting
  static Map<String, String>? memory;

  static Directory? _dir;
  static bool _unavailable = false;

  /// Depo klasörü; kullanılamıyorsa null.
  static Future<Directory?> dir() async {
    if (_dir != null) return _dir;
    if (_unavailable) return null;
    try {
      final base = await getApplicationSupportDirectory();
      final d = Directory('${base.path}/$folder');
      if (!d.existsSync()) d.createSync(recursive: true);
      if (!kIsWeb && Platform.isIOS) {
        try {
          await _channel.invokeMethod('excludeFromBackup', d.path);
        } catch (e) {
          if (kDebugMode) debugPrint('DeviceOnlyStore excludeFromBackup: $e');
        }
      }
      return _dir = d;
    } catch (e) {
      _unavailable = true;
      if (kDebugMode) debugPrint('DeviceOnlyStore unavailable: $e');
      return null;
    }
  }

  /// [name].json içeriği; dosya yoksa ya da depo yoksa null.
  static Future<Object?> readJson(String name) async {
    try {
      if (memory != null) {
        final s = memory!['$name.json'];
        return s == null ? null : jsonDecode(s);
      }
      final d = await dir();
      if (d == null) return null;
      final f = File('${d.path}/$name.json');
      if (!f.existsSync()) return null;
      return jsonDecode(await f.readAsString());
    } catch (e) {
      if (kDebugMode) debugPrint('DeviceOnlyStore read $name: $e');
      return null;
    }
  }

  /// Dosya var mı; [readJson] null döndüğünde "hiç yok" ile "okunamadı" ayrılır.
  static Future<bool> hasJson(String name) async {
    if (memory != null) return memory!.containsKey('$name.json');
    final d = await dir();
    return d != null && File('${d.path}/$name.json').existsSync();
  }

  /// [value] null ise dosya silinir. Başarılıysa true.
  /// Yazım önce geçici dosyaya, sonra yeniden adlandırma (yarım dosya kalmaz).
  /// Aynı dosyaya art arda gelen yazmalar sıraya girer: geçici dosya karışmaz,
  /// son yazılan son kalır.
  static Future<bool> writeJson(String name, Object? value) {
    final text = value == null ? null : jsonEncode(value);
    final before = _writes[name];
    final next = before == null ? _write(name, text) : before.then((_) => _write(name, text));
    _writes[name] = next;
    // Biten yazma sırada kalmaz: sonraki yazma onu beklemez.
    next.whenComplete(() {
      if (identical(_writes[name], next)) _writes.remove(name);
    });
    return next;
  }

  static final _writes = <String, Future<bool>>{};

  static Future<bool> _write(String name, String? text) async {
    try {
      if (memory != null) {
        text == null ? memory!.remove('$name.json') : memory!['$name.json'] = text;
        return true;
      }
      final d = await dir();
      if (d == null) return false;
      final f = File('${d.path}/$name.json');
      if (text == null) {
        if (f.existsSync()) await f.delete();
        return true;
      }
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(text, flush: true);
      await tmp.rename(f.path);
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('DeviceOnlyStore write $name: $e');
      return false;
    }
  }

  @visibleForTesting
  static void resetForTest({Map<String, String>? memoryStore}) {
    memory = memoryStore;
    _dir = null;
    _unavailable = false;
    _writes.clear();
  }
}
