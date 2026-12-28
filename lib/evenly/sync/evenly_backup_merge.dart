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

import '../../features/body/domain/merged_exercises.dart';
import '../../features/body/domain/strength.dart' show trimLogs;
import '../access/free_tier.dart';

const progressHistoryCap = 1200;
const coachCap = 100;
const checkpointCap = 60;
const exerciseLogCap = 2000;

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
///
/// [accountWins]: cihazdaki kayıtlar bu hesaba ilk kez ekleniyor (misafir
/// kullanım). Hesabın kendi planı varsa plan, yoğunluk ve tercihler hesaptan
/// alınır; misafir seansları geçmişe eklenir ama hesaptaki planı ilerletmez.
Map<String, dynamic> mergeProgress(Map<String, dynamic> local, Map<String, dynamic>? remote, {bool accountWins = false}) {
  // Bir tarafta birleşmiş hareketin eski kimliği durabilir; aynı kayıt iki kez sayılmasın.
  local = withCurrentIds(local);
  if (remote == null) return local;
  remote = withCurrentIds(remote);
  if (accountWins && _hasPlan(remote)) {
    final weeks = {for (final c in _maps(remote['checkpoints'])) c['week']};
    final custom = _maps(remote['custom']);
    final ids = {for (final c in custom) c['id']};
    return mergeProgress({
      'history': [
        for (final r in _maps(local['history']))
          if (r['programId'] == 'journey') {...r, 'sessionIndex': null} else r,
      ],
      'completed': _ints(local['completed'])..remove('journey'),
      'checkpoints': [
        for (final c in _maps(local['checkpoints']))
          if (!weeks.contains(c['week'])) c,
      ],
      'favorites': {...(remote['favorites'] as List? ?? const []), ...(local['favorites'] as List? ?? const [])}.toList(),
      // Birleşik listenin kazanması için hesaptakiyle aynı an.
      if (remote['favoritesAt'] != null || local['favoritesAt'] != null) 'favoritesAt': remote['favoritesAt'] ?? local['favoritesAt'],
      'custom': [
        ...custom,
        for (final c in _maps(local['custom']))
          if (!ids.contains(c['id'])) c,
      ],
      if (remote['customAt'] != null || local['customAt'] != null) 'customAt': remote['customAt'] ?? local['customAt'],
      if (remote['xprefs'] is! Map) 'xprefs': local['xprefs'],
      if (remote['freeCustom'] is! Map) 'freeCustom': local['freeCustom'],
      for (final k in const ['xlog', 'coachCredits', 'coachTries', 'tierSince']) k: local[k],
    }, remote);
  }
  final completed = _ints(remote['completed']);
  _ints(local['completed']).forEach((k, v) {
    if (v > (completed[k] ?? 0)) completed[k] = v;
  });
  // Eşit (ya da zamansız) ayarda cihaz kalır; ama boş cihaz hesaptaki planı silemez.
  final settings = _newerOrSame(local['settingsAt'], remote['settingsAt']) && (_hasPlan(local) || local['settingsAt'] != null || !_hasPlan(remote))
      ? local
      : remote;
  final keys = completed.keys.toList()..sort();
  final checkpoints = _union(_maps(local['checkpoints']), _maps(remote['checkpoints']), _checkpointKey, checkpointCap);
  final fav = _newerOrSame(local['favoritesAt'], remote['favoritesAt']) ? local : remote;
  final custom = _newerOrSame(local['customAt'], remote['customAt']) ? local : remote;
  // V2 hareket kayıtları birleşir (aynı an + hareket tek kayıt); tercihler: son değişen kazanır.
  final xlog = trimLogs(
    _union(_maps(local['xlog']), _maps(remote['xlog']), _coachKey, 1 << 30).reversed.toList(),
    exerciseLogCap,
    exercise: (l) => '${l['ex']}',
    hasSets: (l) => l['r'] is List && (l['r'] as List).isNotEmpty,
  ).reversed.toList();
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
  local = [for (final e in local) withCurrentIds(e)];
  final r = [for (final e in remote ?? const <Map<String, dynamic>>[]) withCurrentIds(e)];
  final localKeys = {for (final e in local) _coachKey(e)};
  final remoteKeys = {for (final e in r) _coachKey(e)};
  final device = _union(local, [for (final e in r) if (!localKeys.contains(_coachKey(e))) sanitizeCoachRecord(e)], _coachKey, coachCap);
  final account = _union([for (final e in local) if (!remoteKeys.contains(_coachKey(e))) sanitizeCoachRecord(e)], r, _coachKey, coachCap);
  return (device: device, account: account);
}

/// Cihaz tarafı birleşimi (bkz. [mergeCoachSplit]).
List<Map<String, dynamic>> mergeCoach(List<Map<String, dynamic>> local, List<Map<String, dynamic>>? remote) =>
    mergeCoachSplit(local, remote).device;

bool _hasPlan(Map<String, dynamic> p) => p['active'] != null || p['journey'] != null;

/// Profil: plan ayarlarında son değişen kazanır. Hiç düzenlenmemiş (zamansız,
/// onboarding'i bitmemiş) cihaz profili hesaptakini ezmez. [accountWins]:
/// hesabın bitmiş profili varsa her durumda o kalır (yeni telefonda giriş).
///
/// Vücut bilgisi rızası ayrı birleşir: yalnız kullanıcının açıkça verdiği ya da
/// geri aldığı ([metricsConsentAt] daha yeni) karar geçerlidir. Rızanın
/// cihazda hiç sorulmamış olması geri alma sayılmaz; hesaptaki ölçüler ve kilo
/// geçmişi korunur. Kilo kayıtları gün gün birleşir.
Map<String, dynamic> mergeProfile(Map<String, dynamic> local, Map<String, dynamic>? remote, {bool accountWins = false}) {
  if (remote == null) return local;
  final remoteDone = remote['done'] == true;
  final untouched = local['updatedAt'] == null && local['done'] != true;
  final localWins = !(accountWins && remoteDone) && !(untouched && remoteDone) && _newerOrSame(local['updatedAt'], remote['updatedAt']);
  final winner = localWins ? local : remote, other = localWins ? remote : local;

  final lt = _ms(local['metricsConsentAt']), rt = _ms(remote['metricsConsentAt']);
  final consent = lt == rt ? local['metricsConsent'] == true || remote['metricsConsent'] == true : (lt > rt ? local : remote)['metricsConsent'] == true;
  final consentAt = lt >= rt ? local['metricsConsentAt'] : remote['metricsConsentAt'];
  final metrics = consent ? mergeMetrics(winner['metrics'], other['metrics']) : null;
  return {
    for (final e in winner.entries)
      if (!const {'metricsConsent', 'metricsConsentAt', 'updatedAt', 'metrics'}.contains(e.key)) e.key: e.value,
    if (consent) 'metricsConsent': true,
    if (consentAt != null) 'metricsConsentAt': consentAt,
    if (winner['updatedAt'] != null) 'updatedAt': winner['updatedAt'],
    if (metrics != null) 'metrics': metrics,
  };
}

/// Vücut bilgileri: [base] öncelikli, eksik alanlar [other]'dan. Kilo geçmişi
/// gün başına tek kayıt (sonra girilen); silinen geçmiş geri gelmez.
Map<String, dynamic>? mergeMetrics(dynamic base, dynamic other) {
  if (base is! Map) return other is Map ? Map<String, dynamic>.from(other) : null;
  if (other is! Map) return Map<String, dynamic>.from(base);
  final cleared = _ms(base['logClearedAt']) >= _ms(other['logClearedAt']) ? base['logClearedAt'] : other['logClearedAt'];
  final byDay = <String, Map<String, dynamic>>{};
  for (final e in [..._maps(other['log']), ..._maps(base['log'])]) {
    final at = _time(e['at']);
    if (at == null || (cleared != null && _ms(e['at']) <= _ms(cleared))) continue;
    final day = '${at.year}-${at.month}-${at.day}';
    if (byDay[day] == null || _ms(e['at']) >= _ms(byDay[day]!['at'])) byDay[day] = e;
  }
  final log = byDay.values.toList()..sort((a, b) => _ms(a['at']).compareTo(_ms(b['at'])));
  // Tabanın kilosu yoksa hedef kilo da karşı taraftan gelir (hedef, kiloya bağlı).
  final target = base['kg'] == null ? base['target'] ?? other['target'] : base['target'];
  return {
    for (final k in const ['kg', 'height', 'birthYear', 'sex'])
      if ((base[k] ?? other[k]) != null) k: base[k] ?? other[k],
    if (target != null) 'target': target,
    'log': log,
    if (cleared != null) 'logClearedAt': cleared,
  };
}

List<Map<String, dynamic>> coachListOf(dynamic l) => _maps(l);
