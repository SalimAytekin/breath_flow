import 'body_models.dart';

/// Hedef programlarının vitrini (K-53): üç kart. Bir kart aynı amaca yönelik programların
/// seviyelerini taşır; diğer programlar silinmedi, yalnız bu listede gösterilmez.
abstract final class GoalPrograms {
  static const conditioning = ['active_start', 'tempo_up'];
  static const cards = [
    conditioning,
    ['upright_easy'],
    ['flexible_mobile'],
  ];

  static bool shown(String id) => cards.any((c) => c.contains(id));

  /// Kişinin vitrinde olmayan kendi programları: etkin olan önce, sonra yarım kalanlar.
  static List<Program> own(Iterable<Program> plans, {String? active, required int Function(String id) done}) => [
    ...plans.where((p) => p.id == active && !shown(p.id)),
    ...plans.where((p) => p.id != active && !shown(p.id) && p.isPlan && done(p.id) > 0 && done(p.id) < p.totalSessions),
  ];

  /// Karttan ilk açılacak program: etkin ya da başlanmış olan, yoksa deneyime uygun seviye.
  static Program pick(List<Program> card, {String? active, required int Function(String id) done, required Experience experience}) =>
      card.where((p) => p.id == active).firstOrNull ??
      card.where((p) => done(p.id) > 0 && done(p.id) < p.totalSessions).firstOrNull ??
      card.lastWhere((p) => p.level <= (experience == Experience.regular ? 2 : 1), orElse: () => card.first);
}
