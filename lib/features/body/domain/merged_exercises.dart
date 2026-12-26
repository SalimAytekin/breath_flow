/// Kütüphanede birleşen hareketler: eski kimlik → yaşayan kimlik.
///
/// Eski kimlik; geçmiş kayıtlarda, ağırlıklarda, favorilerde, kişisel
/// seanslarda, yarım kalan seansta ve hesap yedeğinde durabilir. Okunurken
/// yenisine çevrilir ([withCurrentIds]); hiçbir kayıt silinmez.
///
/// Kaldırılan ama yerine başkası geçmeyen hareketler burada DEĞİLDİR: onlar
/// kütüphanede `retired` olarak durur (bkz. Exercise.retired).
const mergedExercises = {
  // 26 Aralık 2026: aynı destekli tek kol dambıl çekişi iki kartta duruyordu.
  'supported_dumbbell_row': 'dumbbell_row',
};

final _old = RegExp('(?<![a-z_])(?:${mergedExercises.keys.join('|')})(?![a-z_])');

/// Kayıttaki (JSON) eski kimlikleri yaşayan kimliğe çevirir: tek başına duran
/// kimlikleri ve kimlik içeren anahtarları (ör. `kimlik@zaman`). Değişen metin
/// listesinde aynı kimlik iki kez kalmaz. Eski kimlik yoksa [json] aynen döner.
T withCurrentIds<T>(T json) => _walk(json) as T;

Object? _walk(Object? v) {
  switch (v) {
    case String():
      return v.contains(_old) ? v.replaceAllMapped(_old, (m) => mergedExercises[m[0]]!) : v;
    case List():
      final out = [for (final e in v) _walk(e)];
      if (!_changed(v, out)) return v;
      return out.every((e) => e is String) ? out.toSet().toList() : out;
    case Map():
      final out = {for (final e in v.entries) e.key: _walk(e.value)};
      if (!_changed(v.values.toList(), out.values.toList())) return v;
      return v is Map<String, dynamic> ? Map<String, dynamic>.from(out) : out;
    default:
      return v;
  }
}

bool _changed(List a, List b) {
  for (var i = 0; i < a.length; i++) {
    if (!identical(a[i], b[i])) return true;
  }
  return false;
}
