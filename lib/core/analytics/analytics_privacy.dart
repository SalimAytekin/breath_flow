/// Analytics'e gidecek parametreleri tek noktada temizler.
///
/// Kural: sağlık/ruh hali/uyku/nefes ölçümleri, kamera ve hareket verisi,
/// serbest metin ve kişisel tanımlayıcılar Analytics'e GÖNDERİLMEZ.
/// Olay adı (ör. `journal_entry_added`) kalabilir; içeriği taşınmaz.
///
/// Kamera koçu istisnası (ürün sahibinin kararı, 16 Aralık 2026): koçun
/// gösterdiği form düzeltmesinin sabit kimliği (`issue`: ör. `noLean`),
/// sayılmayan tekrar nedeni, tekrar sayısı, süre ve izleme oranı gibi kaba
/// seans özeti ve hareket açıklığı (ROM ortalaması/en iyisi, sağ/sol tepe;
/// aşağıdaki izinli anahtarlar) gönderilebilir (bkz. `coach_telemetry.dart`).
/// Landmark ve görüntü hiçbir koşulda gönderilmez. Ağrı/rahatsızlık
/// seçimleri de gönderilmez.
abstract final class AnalyticsPrivacy {
  /// Anahtar `_`/camelCase ile parçalanır; parçalardan biri bu kümedeyse
  /// parametre atılır (ör. `sleep_duration_hours`, `userEmail`).
  static const _blockedTokens = {
    'mood', 'moods', 'emotion', 'feeling', 'note', 'notes', 'dream', 'journal', 'text', 'message', 'comment',
    'sleep', 'bedtime', 'bed', 'wake', 'hrv', 'heart', 'pulse', 'stress', 'pain', 'health', 'symptom', 'symptoms',
    'weight', 'height', 'age', 'birth', 'birthday', 'gender', 'pregnancy', 'pregnant', 'injury', 'condition',
    'email', 'phone', 'name', 'address', 'location', 'lat', 'lng', 'ip',
    'landmark', 'landmarks', 'pose', 'frame', 'frames', 'image', 'photo', 'video', 'camera', 'rom', 'angle', 'fault', 'faults',
    'token', 'password', 'secret', 'uid',
    // Exercise Journey V2: tarama, rahatsızlık, yük ve kişisel hareket tercihleri
    'screening', 'discomfort', 'clearance', 'cleared', 'kg', 'load', 'effort', 'excluded', 'prefs',
  };

  /// Açıkça zararsız olduğu bilinen anahtarlar.
  static const _allowedKeys = {
    'screen_name',
    // Kamera koçu seans özeti (ürün sahibinin kararı, 16 Aralık 2026).
    'rom_metric', 'rom_mean', 'rom_best',
  };

  static List<String> _tokens(String key) => key
      .replaceAllMapped(RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]}_${m[2]}')
      .toLowerCase()
      .split(RegExp(r'[^a-z0-9]+'))
      .where((t) => t.isNotEmpty)
      .toList();

  static bool isBlockedKey(String key) {
    if (_allowedKeys.contains(key)) return false;
    final t = _tokens(key);
    if (t.any(_blockedTokens.contains)) return true;
    // user_id / userId
    for (var i = 0; i + 1 < t.length; i++) {
      if (t[i] == 'user' && t[i + 1] == 'id') return true;
    }
    return false;
  }

  /// Değer bunlardan birine benziyorsa atılır (e-posta, uzun serbest metin).
  static final _email = RegExp(r'[^@\s]+@[^@\s]+\.[^@\s]+');

  static const maxValueLength = 40;

  /// Sayılar sayı olarak kalır: Analytics yalnız onların ortalamasını ve
  /// toplamını alabilir (süre, tamamlanan hareket). Gerisi kısa metindir.
  static Map<String, Object> sanitize(Map<String, dynamic> params) {
    final out = <String, Object>{};
    params.forEach((key, value) {
      if (value == null || isBlockedKey(key)) return;
      if (value is num) {
        if (value.isFinite) out[key] = value;
        return;
      }
      final v = value.toString();
      if (_email.hasMatch(v)) return;
      if (v.length > maxValueLength) return; // serbest metin olabilir
      out[key] = v;
    });
    return out;
  }
}
