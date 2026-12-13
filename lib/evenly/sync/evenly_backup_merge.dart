/// Evenly ilerleme yedeğinin cihaz ↔ hesap birleştirmesi (saf fonksiyonlar).
///
/// - Seans geçmişi ve Koç kayıtları **birleşir** (aynı an + tür tek kayıt);
///   iki cihazda yapılan seansların hiçbiri kaybolmaz.
/// - Kontrol noktası sonuçları da birleşir (aynı an + hafta tek kayıt).
/// - Plan ilerlemesi (tamamlanan seans) her program için **büyük olan** alınır.
/// - V2 hareket kayıtları birleşir; hareket tercihleri son değişenden alınır.
///   Rahatsızlık işareti ve tarama sonucu yedeğe hiç girmez.
/// - Aktif plan ve yoğunluk ayarı, Body profili: **son değişen** kazanır;
///   zamanı olmayan (eski sürüm) en eski sayılır, eşitlikte cihaz kalır.
library;

import '../access/free_tier.dart';

const progressHistoryCap = 500;
const coachCap = 100;
const checkpointCap = 60;
const exerciseLogCap = 600;

DateTime? _time(dynamic v) => v is String ? DateTime.tryParse(v) : null;
int _ms(dynamic v) => _time(v)?.millisecondsSinceEpoch ?? 0;

/// [a] daha yeni mi (eşitlikte a kalır)?
bool _newerOrSame(dynamic a, dynamic b) => _ms(a) >= _ms(b);

String _sessionKey(Map<String, dynamic> r) => '${_ms(r['at'])}|${r['kind'] ?? 'body'}|${r['title']}';
String _checkpointKey(Map<String, dynamic> r) => '${_ms(r['at'])}|${r['week']}';
String _coachKey(Map<String, dynamic> r) => '${_ms(r['at'])}|${r['ex']}';

List<Map<String, dynamic>> _maps(dynamic l) =>
    (l is List ? l : const []).whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();

/// İki listeyi anahtara göre birleştirir, en yeni önce sıralar, [cap] ile keser.
/// Çakışmada cihazdaki kayıt kalır; yalnız cihazdakinde "Nasıl geçti?" yoksa
/// hesaptaki cevap alınır.
List<Map<String, dynamic>> _union(
  List<Map<String, dynamic>> local,
  List<Map<String, dynamic>> remote,
  String Function(Map<String, dynamic>) key,
  int cap,
) {
  final byKey = <String, Map<String, dynamic>>{};
  for (final r in remote) {
    if (_time(r['at']) != null) byKey[key(r)] = r;
  }
  for (final r in local) {
    if (_time(r['at']) == null) continue;
    final k = key(r);
    final other = byKey[k];
    if (other != null && r['effort'] == null && other['effort'] != null) {
      byKey[k] = {...r, 'effort': other['effort']};
    } else {
      byKey[k] = r;
    }
  }
  final out = byKey.values.toList()..sort((a, b) => _ms(b['at']).compareTo(_ms(a['at'])));
  return out.length > cap ? out.sublist(0, cap) : out;
}

/// Sayı haritası; anahtarlar sıralı (karşılaştırma için kararlı JSON).
Map<String, int> _ints(dynamic m) {
  final out = <String, int>{
    if (m is Map)
      for (final e in m.entries)
        if (e.value is num) '${e.key}': (e.value as num).toInt(),
  };
  return {for (final k in out.keys.toList()..sort()) k: out[k]!};
}

/// BodyProgress.toBackup() biçimindeki iki tarafı birleştirir. [remote] null ise
/// cihazdaki olduğu gibi döner.
Map<String, dynamic> mergeProgress(Map<String, dynamic> local, Map<String, dynamic>? remote) {
  if (remote == null) return local;
  final completed = _ints(remote['completed']);
  _ints(local['completed']).forEach((k, v) {
    if (v > (completed[k] ?? 0)) completed[k] = v;
  });
  final settings = _newerOrSame(local['settingsAt'], remote['settingsAt']) ? local : remote;
  final keys = completed.keys.toList()..sort();
  final checkpoints = _union(_maps(local['checkpoints']), _maps(remote['checkpoints']), _checkpointKey, checkpointCap);
  final fav = _newerOrSame(local['favoritesAt'], remote['favoritesAt']) ? local : remote;
  final custom = _newerOrSame(local['customAt'], remote['customAt']) ? local : remote;
  // V2 hareket kayıtları birleşir (aynı an + hareket tek kayıt); tercihler: son değişen kazanır.
  final xlog = _union(_maps(local['xlog']), _maps(remote['xlog']), _coachKey, exerciseLogCap);
  final lp = local['xprefs'], rp = remote['xprefs'];
  final xprefs = lp is Map && (rp is! Map || _newerOrSame(lp['at'], rp['at'])) ? lp : rp;
  // Kamera koçu hakları: oturum kimliğine göre birleşim (iki cihazda aynı anda
  // harcanan haklar da sayılır; en büyük sayaç yetmez).
  List<CoachCredit> credits(Map<String, dynamic> m, [String key = 'coachCredits']) =>
      [for (final c in (m[key] as List? ?? const [])) CoachCredit.fromJson(c)].whereType<CoachCredit>().toList();
  final coachCredits = mergeCoachCredits(credits(local), credits(remote));
  final coachTries = mergeCoachCredits(credits(local, 'coachTries'), credits(remote, 'coachTries'));
  final lf = local['freeCustom'], rf = remote['freeCustom'];
  final freeCustom = lf is Map && (rf is! Map || _newerOrSame(lf['at'], rf['at'])) ? lf : rf;
  final tiers = [local['tierSince'], remote['tierSince']].whereType<String>().toList()..sort((a, b) => _ms(a).compareTo(_ms(b)));
  return {
    'history': _union(_maps(local['history']), _maps(remote['history']), _sessionKey, progressHistoryCap),
    'completed': {for (final k in keys) k: completed[k]!},
    'intensity': _ints(settings['intensity']),
    'active': settings['active'],
    if (settings['journey'] != null) 'journey': settings['journey'],
    if (checkpoints.isNotEmpty) 'checkpoints': checkpoints,
    if (settings['settingsAt'] != null) 'settingsAt': settings['settingsAt'],
    if (fav['favorites'] is List && (fav['favorites'] as List).isNotEmpty) 'favorites': fav['favorites'],
    if (fav['favoritesAt'] != null) 'favoritesAt': fav['favoritesAt'],
    if (custom['custom'] is List && (custom['custom'] as List).isNotEmpty) 'custom': custom['custom'],
    if (custom['customAt'] != null) 'customAt': custom['customAt'],
    if (xlog.isNotEmpty) 'xlog': xlog,
    if (xprefs is Map) 'xprefs': xprefs,
    if (coachCredits.isNotEmpty) 'coachCredits': [for (final c in coachCredits) c.toJson()],
    if (freeCustom is Map) 'freeCustom': freeCustom,
    if (coachTries.isNotEmpty) 'coachTries': [for (final c in coachTries) c.toJson()],
    if (tiers.isNotEmpty) 'tierSince': tiers.first,
  };
}

/// Koç kaydının hesaba giden özetinde yalnız bunlar bulunur. ROM, form hata
/// sayıları, sağ/sol zirve açıları, kısmi tekrarlar ve izleme kapsamı gibi
/// ayrıntılı kamera ölçümleri yalnız cihazda kalır.
const coachBackupSummaryKeys = ['reps', 'planned', 'durationMs', 'heldMs'];

/// Bir Koç kaydının hesaba yazılabilir (ayrıntısız) hâli.
Map<String, dynamic> sanitizeCoachRecord(Map<String, dynamic> r) {
  final s = r['s'] is Map ? r['s'] as Map : const {};
  return {
    for (final k in const ['ex', 'at', 'src', 'beta'])
      if (r[k] != null) k: r[k],
    's': {
      for (final k in coachBackupSummaryKeys)
        if (s[k] is num) k: s[k],
    },
  };
}

/// Koç kayıtlarının birleştirmesi; cihaz ve hesap için ayrı listeler döner.
///
/// - **device:** cihazdaki kayıtlar olduğu gibi (ayrıntılı ölçümler cihazda
///   kalabilir); yalnız hesaptan gelenler ayrıntısız alınır, böylece eski
///   yedeklerdeki ayrıntılı kamera verisi cihaza geri yüklenmez.
/// - **account:** hesapta zaten olan kayıtlara dokunulmaz (izinsiz silme
///   yok); hesaba yeni giden kayıtlar ayrıntısızdır.
({List<Map<String, dynamic>> device, List<Map<String, dynamic>> account}) mergeCoachSplit(
    List<Map<String, dynamic>> local, List<Map<String, dynamic>>? remote) {
  final r = remote ?? const <Map<String, dynamic>>[];
  final localKeys = {for (final e in local) _coachKey(e)};
  final remoteKeys = {for (final e in r) _coachKey(e)};
  final device = _union(local, [for (final e in r) if (!localKeys.contains(_coachKey(e))) sanitizeCoachRecord(e)], _coachKey, coachCap);
  final account = _union([for (final e in local) if (!remoteKeys.contains(_coachKey(e))) sanitizeCoachRecord(e)], r, _coachKey, coachCap);
  return (device: device, account: account);
}

/// Cihaz tarafı birleşimi (bkz. [mergeCoachSplit]).
List<Map<String, dynamic>> mergeCoach(List<Map<String, dynamic>> local, List<Map<String, dynamic>>? remote) =>
    mergeCoachSplit(local, remote).device;

/// Profil: son değişen kazanır. Hiç düzenlenmemiş (zamansız, onboarding'i
/// bitmemiş) cihaz profili hesaptakini ezmez.
Map<String, dynamic> mergeProfile(Map<String, dynamic> local, Map<String, dynamic>? remote) {
  if (remote == null) return local;
  return _newerOrSame(local['updatedAt'], remote['updatedAt']) && !(local['updatedAt'] == null && remote['updatedAt'] == null && local['done'] != true && remote['done'] == true)
      ? local
      : remote;
}

List<Map<String, dynamic>> coachListOf(dynamic l) => _maps(l);
