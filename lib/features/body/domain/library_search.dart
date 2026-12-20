import '../../coach/application/coach_support.dart';
import 'body_models.dart';

/// Kütüphane filtreleri. Filtreler aramada da her zaman uygulanır; arama
/// hiçbir filtreyi sessizce aşmaz (UX V2 §5).
class LibraryFilter {
  final ExerciseCategory? category;
  final Goal? goal;
  final String? area;
  final bool noEquipment;
  final Equipment? gear;
  final bool cameraOnly;
  final int? level;
  const LibraryFilter({this.category, this.goal, this.area, this.noEquipment = false, this.gear, this.cameraOnly = false, this.level});

  bool get any => category != null || goal != null || area != null || noEquipment || gear != null || cameraOnly || level != null;

  bool accepts(Exercise e) {
    if (e.isBreathing) return false; // Nefes egzersizleri Mind'da.
    if (category != null && e.category != category) return false;
    if (goal != null && !e.goals.contains(goal)) return false;
    if (area != null && !e.areas.contains(area)) return false;
    if (noEquipment && !isBodyweight(e)) return false;
    if (gear != null && !e.equipment.contains(gear)) return false;
    if (cameraOnly && coachSupportOf(e) != CoachSupport.available) return false;
    if (level != null && e.level != level) return false;
    return true;
  }
}

/// Ekipmansız (duvar sayılmaz).
bool isBodyweight(Exercise e) => e.equipment.every((x) => x == Equipment.none || x == Equipment.wall);

String _norm(String s) => s
    .toLowerCase()
    .replaceAll('ı', 'i')
    .replaceAll('İ', 'i')
    .replaceAll('ş', 's')
    .replaceAll('ğ', 'g')
    .replaceAll('ü', 'u')
    .replaceAll('ö', 'o')
    .replaceAll('ç', 'c')
    .replaceAll(RegExp(r'[^a-z0-9ñáéíóúäß ]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Aramada isim eşleşme sırası: 0 tam ad, 1 adla başlar, 2 bir kelime ile
/// başlar, 3 içerir; eşleşme yoksa null. Yerel ad önce, İngilizce ad yedek.
int? nameMatchRank(Exercise e, String lang, String query) {
  final q = _norm(query);
  if (q.isEmpty) return 3;
  int? best;
  for (final name in {e.name.of(lang), e.name.of('en')}) {
    final n = _norm(name);
    final r = n == q
        ? 0
        : n.startsWith(q)
            ? 1
            : n.split(' ').any((w) => w.startsWith(q))
                ? 2
                : n.contains(q)
                    ? 3
                    : null;
    if (r != null && (best == null || r < best)) best = r;
  }
  return best;
}

/// Filtrelenmiş ve sıralanmış liste.
///
/// Arama varken: 1) tam yerel ad, 2) temel seviye ve ekipmansız olan,
/// 3) varyasyonlar (daha uzun adlar). "Squat" aramasında temel Squat önce gelir.
/// Arama yokken: [favorites] önce, sonra kategori, seviye ve ad.
List<Exercise> searchLibrary(Iterable<Exercise> all, LibraryFilter f, String query, String lang, {Set<String> favorites = const {}}) {
  final q = query.trim();
  final ranks = <String, int>{};
  final out = <Exercise>[];
  for (final e in all) {
    if (!f.accepts(e)) continue;
    if (q.isNotEmpty) {
      final r = nameMatchRank(e, lang, q);
      if (r == null) continue;
      ranks[e.id] = r;
    }
    out.add(e);
  }
  out.sort((a, b) {
    final fav = (favorites.contains(b.id) ? 1 : 0) - (favorites.contains(a.id) ? 1 : 0);
    if (q.isNotEmpty) {
      final r = ranks[a.id]!.compareTo(ranks[b.id]!);
      if (r != 0) return r;
      if (fav != 0) return fav;
      final bw = (isBodyweight(a) ? 0 : 1).compareTo(isBodyweight(b) ? 0 : 1);
      if (bw != 0) return bw;
      final l = a.level.compareTo(b.level);
      if (l != 0) return l;
      final len = a.name.of(lang).length.compareTo(b.name.of(lang).length);
      if (len != 0) return len;
      return a.name.of(lang).compareTo(b.name.of(lang));
    }
    if (fav != 0) return fav;
    final c = a.category.index.compareTo(b.category.index);
    if (c != 0) return c;
    final l = a.level.compareTo(b.level);
    return l != 0 ? l : a.name.of(lang).compareTo(b.name.of(lang));
  });
  return out;
}

/// Filtreler yüzünden gizlenen arama sonucu sayısı (kullanıcıya söylenir).
int hiddenByFilters(Iterable<Exercise> all, LibraryFilter f, String query, String lang) {
  if (query.trim().isEmpty || !f.any) return 0;
  final everything = searchLibrary(all, const LibraryFilter(), query, lang).length;
  return everything - searchLibrary(all, f, query, lang).length;
}
