import '../../coach/application/coach_support.dart';
import 'body_models.dart';
import 'body_regions.dart';
import 'exercise_aliases.dart';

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

  /// Verilirse yalnız bu hareketler (favoriler).
  final Set<String>? only;
  const LibraryFilter({this.only, this.category, this.goal, this.area, this.noEquipment = false, this.gear, this.cameraOnly = false, this.level});

  bool get any => only != null || category != null || goal != null || area != null || noEquipment || gear != null || cameraOnly || level != null;

  bool accepts(Exercise e) {
    if (e.isBreathing) return false; // Nefes egzersizleri Mind'da.
    if (only != null && !only!.contains(e.id)) return false;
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

String _norm(String s) =>
    s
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

int? _rank(String name, String q) {
  final n = _norm(name);
  if (n == q) return 0;
  if (n.startsWith(q)) return 1;
  if (n.split(' ').any((w) => w.startsWith(q))) return 2;
  return n.contains(q) ? 3 : null;
}

/// Aramada isim eşleşme sırası: 0 tam ad, 1 adla başlar, 2 bir kelime ile
/// başlar, 3 içerir; eşleşme yoksa null. Yerel ad önce, İngilizce ad yedek.
/// Ek adlar ([exerciseAliases]) aynı sırayı 4'ten başlatır: görünen ad hep öndedir.
int? nameMatchRank(Exercise e, String lang, String query) {
  final q = _norm(query);
  if (q.isEmpty) return 3;
  int? best(Iterable<String> names) => names.map((n) => _rank(n, q)).nonNulls.fold<int?>(null, (a, b) => a == null || b < a ? b : a);
  final byName = best({e.name.of(lang), e.name.of('en')});
  if (byName != null) return byName;
  final byAlias = best(exerciseAliases[e.id] ?? const []);
  return byAlias == null ? null : byAlias + 4;
}

/// Filtrelenmiş ve sıralanmış liste.
///
/// Arama varken: 1) tam yerel ad, 2) temel seviye ve ekipmansız olan,
/// 3) varyasyonlar (daha uzun adlar). "Squat" aramasında temel Squat önce gelir.
/// Arama yokken: [favorites] önce, sonra kategori, seviye ve ad.
///
/// [regions]: bölge adları. "Omuz" ya da "Sırt" yazılınca o bölgenin hareketleri de gelir
/// ([searchRegionsOf]); adı eşleşenler önde kalır.
List<Exercise> searchLibrary(
  Iterable<Exercise> all,
  LibraryFilter f,
  String query,
  String lang, {
  Set<String> favorites = const {},
  Map<BodyRegion, String> regions = const {},
}) {
  final asked = _norm(query).length < 3 ? const <BodyRegion>{} : {for (final r in regions.entries) if ((_rank(r.value, _norm(query)) ?? 3) < 3) r.key};
  final q = query.trim();
  final ranks = <String, int>{};
  final out = <Exercise>[];
  for (final e in all) {
    if (!f.accepts(e)) continue;
    if (q.isNotEmpty) {
      final r = nameMatchRank(e, lang, q) ?? (searchRegionsOf(e).any(asked.contains) ? 8 : null);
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
int hiddenByFilters(Iterable<Exercise> all, LibraryFilter f, String query, String lang, {Map<BodyRegion, String> regions = const {}}) {
  if (query.trim().isEmpty || !f.any) return 0;
  final everything = searchLibrary(all, const LibraryFilter(), query, lang, regions: regions).length;
  return everything - searchLibrary(all, f, query, lang, regions: regions).length;
}
