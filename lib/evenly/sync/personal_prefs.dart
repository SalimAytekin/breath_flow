import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/device_only_store.dart';
import '../../core/storage/local_owner.dart';
import '../../features/body/application/journey_reminder.dart';
import '../../features/body/application/session_resume.dart';
import '../mind/breath_visual.dart';
import '../mind/sounds/saved_mixes.dart';
import '../today/today_state.dart';

/// Yalnız cihazda duran dosya; depo yazılamıyorsa SharedPreferences'a düşer
/// (hassas alanların bugünkü kuralı), böylece ne kaybolur ne de sonraki kişiye kalır.
abstract final class LocalJsonFile {
  static String fallbackKey(String name) => 'evenly_fallback_$name';

  static Future<Map<String, dynamic>> read(String name) async {
    final v = await DeviceOnlyStore.readJson(name);
    final raw = (await SharedPreferences.getInstance()).getString(fallbackKey(name));
    Object? later;
    try {
      later = raw == null ? null : jsonDecode(raw);
    } catch (_) {}
    return {if (v is Map) ...Map<String, dynamic>.from(v), if (later is Map) ...Map<String, dynamic>.from(later)}..removeWhere((_, e) => e == null);
  }

  /// [value] içindeki null alan silinmiş sayılır.
  static Future<void> write(String name, Map<String, dynamic> value) async {
    final p = await SharedPreferences.getInstance();
    final clean = {...value}..removeWhere((_, e) => e == null);
    if (await DeviceOnlyStore.writeJson(name, clean.isEmpty ? null : clean)) {
      await p.remove(fallbackKey(name));
    } else {
      await p.setString(fallbackKey(name), jsonEncode(value));
    }
  }
}

/// Hesap yedeğine girmeyen, kişiye özel yerel ayar ve kayıtların tek listesi:
/// yarım kalan seans, kayıtlı ses karışımları, hatırlatma, ertelenen test,
/// nefes görseli, koç sesi ve görülen tanıtımlar.
///
/// - Çıkışta ya da hesap değişince cihazdan kalkar; sahibinin cihaz içi
///   kasasına ([vaultFile]) konur ve yalnız o geri girince döner. Kasaya ağrı
///   işaretleri ve sağlık sorusu sonucu da girer. Hiçbiri hesaba gönderilmez.
/// - Yeni bir kişiye özel yerel anahtar eklenirse buraya yazılmalı.
/// - Bu sürümden önce yazılmış kayıtların sahibi bilinmez ([migrate]): hiçbir
///   hesaba bağlanmaz; hesap değişince sahibi belirsizler dosyasına
///   ([unownedFile]) kaldırılır, kimseye gösterilmez.
class PersonalPrefs {
  static const vaultFile = 'personal_vault_v1';
  static const unownedFile = 'unowned_v1';
  static const legacyKey = 'evenly_legacy_values_v1';

  /// En çok bu kadar hesabın ayarları, yarım seansı ve sağlık kısmı telefonda
  /// bekler; en eskisininki düşer. Hesaba gitmemiş kayıtlar (`unsent`) sınıra
  /// sayılmaz ve düşmez; yalnız sahibi dönünce ya da hesabını silince kalkar.
  static const vaultAccounts = 3;

  static const keys = {
    SavedMixStore.key,
    JourneyReminderPrefs.key,
    CheckpointPostpone.key,
    BreathStylePref.key,
    // Eski AI Fitness kayıtları: hiçbir ekran göstermiyor.
    'fitness_progress_v1',
    'fitness_user_goal',
    'fitness_user_level',
    'fitness_user_limitation',
    'fitness_user_duration',
    'fitness_onboarding_done',
  };
  /// Kasaya da konmayan artıklar: haftalık etkinliğin yedek kopyası (asıl liste
  /// bozulursa geri yüklenir; önceki kişinin kaydı sonrakine çıkmasın).
  static const leftovers = ['weekly_activities_backup'];

  static const _intro = 'ev_intro_seen_v';
  static const prefixes = ['ev_voice_', _intro];

  /// Kurulu bildirimleri kapatır / kayıtlı hatırlatmayı yeniden kurar.
  final Future<void> Function()? cancelReminders;
  final Future<void> Function()? scheduleReminders;
  const PersonalPrefs({this.cancelReminders, this.scheduleReminders});

  static ResumeStore get _resume => ResumeStore.instance;

  static List<String> _present(SharedPreferences p) => [
    for (final k in p.getKeys())
      if (keys.contains(k) || prefixes.any(k.startsWith)) k,
  ];

  static Map<String, dynamic> _map(Object? raw) {
    try {
      final v = raw is String ? jsonDecode(raw) : null;
      return v is Map ? Map<String, dynamic>.from(v) : {};
    } catch (_) {
      return {};
    }
  }

  static List<Map<String, dynamic>> _mixes(Object? raw) {
    try {
      final v = raw is String ? jsonDecode(raw) : null;
      return v is List ? [for (final e in v.whereType<Map>()) Map<String, dynamic>.from(e)] : [];
    } catch (_) {
      return [];
    }
  }

  static Future<void> _set(SharedPreferences p, String key, Object? v) async {
    switch (v) {
      case final bool x:
        await p.setBool(key, x);
      case final int x:
        await p.setInt(key, x);
      case final double x:
        await p.setDouble(key, x);
      case final String x:
        await p.setString(key, x);
      case final List x:
        await p.setStringList(key, x.whereType<String>().toList());
    }
  }

  // ── Önceki sürümden geçiş ──

  /// Sahip bilgisi olmayan önceki sürümden bir kez geçiş. Yarım seans ve
  /// ertelenen test silinir (kime ait oldukları bilinmez; seansın yapılan
  /// bölümü zaten geçmiştedir). Diğer ayarlar çalışmaya devam eder ama
  /// değiştirilmedikçe kimsenin kasasına girmez. [ownerless]: telefon çıkış
  /// yapılmış hâlde; ayarlar da sonraki kişiye kalmadan kaldırılır.
  Future<void> migrate({required bool ownerless}) async {
    final p = await SharedPreferences.getInstance();
    if (p.containsKey(legacyKey)) return;
    await _resume.load();
    if (_resume.raw != null && _resume.raw!['owner'] == null) await _resume.replace(null);
    await p.remove(CheckpointPostpone.key);
    await CheckpointPostpone.instance.load();
    await p.setString(legacyKey, jsonEncode({for (final k in _present(p)) k: p.get(k)}));
    if (ownerless) await clear();
  }

  static Future<void> _toUnowned(Map<String, dynamic> values) async {
    if (values.isEmpty) return;
    final v = await LocalJsonFile.read(unownedFile);
    final list = [
      ...(v['records'] as List? ?? const []),
      {'at': DateTime.now().toIso8601String(), 'values': values},
    ];
    await LocalJsonFile.write(unownedFile, {'records': list.length > 5 ? list.sublist(list.length - 5) : list});
  }

  /// Cihazdaki ayarlar: şu anki kişinin yazdıkları ve sahibi belirsizler.
  static Future<({Map<String, dynamic> owned, Map<String, dynamic> unowned})> _split() async {
    final p = await SharedPreferences.getInstance();
    final legacy = _map(p.getString(legacyKey));
    final owned = <String, dynamic>{}, unowned = <String, dynamic>{};
    for (final k in _present(p)) {
      final v = p.get(k);
      if (k == SavedMixStore.key) {
        final old = _mixes(legacy[k]).map(jsonEncode).toSet();
        final now = _mixes(v);
        final mine = [for (final m in now) if (!old.contains(jsonEncode(m))) m];
        final rest = [for (final m in now) if (old.contains(jsonEncode(m))) m];
        if (mine.isNotEmpty) owned[k] = jsonEncode(mine);
        if (rest.isNotEmpty) unowned[k] = jsonEncode(rest);
      } else if (legacy.containsKey(k) && jsonEncode(legacy[k]) == jsonEncode(v)) {
        unowned[k] = v;
      } else {
        owned[k] = v;
      }
    }
    return (owned: owned, unowned: unowned);
  }

  // ── Kasa ──

  /// [uid]'in verisini telefon içi kasasına koyar. [health]: ağrı işaretleri ve
  /// sağlık sorusu sonucu (bkz. BodyProgress.sensitiveForVault). [unsent]:
  /// internetsiz yazılıp hesaba ulaştığı doğrulanmamış kayıtlar (uyku, günlük).
  Future<void> stash(String uid, Map<String, dynamic> health, {Map<String, dynamic> unsent = const {}}) async {
    final v = await LocalJsonFile.read(vaultFile);
    final resume = _resume.raw;
    v[uid] = {
      'at': DateTime.now().toIso8601String(),
      'values': (await _split()).owned,
      if (resume != null && resume['owner'] == uid) 'resume': resume,
      if (health.isNotEmpty) 'health': health,
      if (unsent.isNotEmpty) 'unsent': unsent,
    };
    final old = [
      for (final e in v.entries)
        if ((e.value as Map).keys.any((k) => k != 'at' && k != 'unsent')) e.key,
    ]..sort((a, b) => '${(v[b] as Map)['at']}'.compareTo('${(v[a] as Map)['at']}'));
    for (final k in old.skip(vaultAccounts)) {
      final e = v[k] as Map;
      v[k] = e['unsent'] == null ? null : {'at': e['at'], 'unsent': e['unsent']};
    }
    await LocalJsonFile.write(vaultFile, v);
  }

  Future<void> forget(String uid) async {
    final v = await LocalJsonFile.read(vaultFile);
    if (v.containsKey(uid)) await LocalJsonFile.write(vaultFile, {...v, uid: null});
  }

  /// Kasadaki veriyi [uid]'e geri verir; kasadaki ayar geçerlidir, karışımlar
  /// birleşir. Dönen değer: kasadaki sağlık kısmı ve hesaba gitmemiş kayıtlar.
  Future<({Map<String, dynamic> health, Map<String, dynamic> unsent})?> restore(String uid) async {
    final e = (await LocalJsonFile.read(vaultFile))[uid];
    if (e is! Map) return null;
    final p = await SharedPreferences.getInstance();
    for (final x in (e['values'] is Map ? Map<String, dynamic>.from(e['values'] as Map) : const <String, dynamic>{}).entries) {
      var v = x.value;
      if (x.key == SavedMixStore.key) {
        final here = _mixes(p.get(x.key));
        final ids = {for (final m in here) m['id']}, names = {for (final m in here) '${m['name']}'.toLowerCase()};
        v = jsonEncode([
          ...here,
          for (final m in _mixes(v))
            if (!ids.contains(m['id']) && !names.contains('${m['name']}'.toLowerCase())) m,
        ].take(SavedMixStore.maxMixes).toList());
      }
      await _set(p, x.key, v);
    }
    if (e['resume'] is Map) await _resume.replace(Map<String, dynamic>.from(e['resume'] as Map));
    await _reload();
    Map<String, dynamic> part(String k) => e[k] is Map ? Map<String, dynamic>.from(e[k] as Map) : {};
    return (health: part('health'), unsent: part('unsent'));
  }

  // ── Cihazdaki kopya ──

  /// Misafirken kaydedilmiş, sorulmadan silinmemesi gereken bir şey var mı.
  Future<bool> hasData() async => _mixes((await SharedPreferences.getInstance()).get(SavedMixStore.key)).isNotEmpty;

  /// Cihazdan kaldırır. [deleted]: hesap silindi; sahibi belirsizler de silinir
  /// (silinen kişiye ait olabilir ve kimse onları göremez).
  Future<void> clear({bool deleted = false}) async {
    final p = await SharedPreferences.getInstance();
    deleted ? await LocalJsonFile.write(unownedFile, {}) : await _toUnowned((await _split()).unowned);
    for (final k in [..._present(p), ...leftovers]) {
      await p.remove(k);
    }
    await p.setString(legacyKey, '{}');
    await _resume.replace(null);
    await _reload();
    await _run(cancelReminders);
  }

  /// Misafirin yarım seansı, kaydını bağladığı yeni hesaba geçer.
  Future<void> adopt(String uid) async {
    final r = _resume.raw;
    if (r != null && r['owner'] == LocalOwner.guest) await _resume.replace({...r, 'owner': uid});
  }

  /// Misafirin kendi planına bağlı kayıtları: kullanılmış bir hesaba geçmez.
  Future<void> dropGuestPlan() async {
    await _resume.replace(null);
    await (await SharedPreferences.getInstance()).remove(CheckpointPostpone.key);
    await CheckpointPostpone.instance.load();
  }

  /// Kayıtlı hatırlatma varsa bildirimleri kurar.
  Future<void> reschedule() async {
    if ((await JourneyReminderPrefs.load()).on) await _run(scheduleReminders);
  }

  static Future<void> _reload() async {
    await CheckpointPostpone.instance.load();
    await SavedMixStore.instance.load();
    await BreathStylePref.load(force: true);
  }

  static Future<void> _run(Future<void> Function()? f) async {
    try {
      await f?.call();
    } catch (e) {
      if (kDebugMode) debugPrint('PersonalPrefs: $e');
    }
  }
}
