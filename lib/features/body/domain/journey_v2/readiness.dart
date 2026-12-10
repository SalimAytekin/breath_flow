/// Günün uyarlaması (plan §4.12): enerji, süre ve o gün eksik ekipman.
///
/// Varsayılan [Readiness.normal] seansı değiştirmez.
library;

import '../body_models.dart';

enum Energy { low, normal, high }

class Readiness {
  final Energy energy;

  /// Bu seans için seçilen süre; null ise profildeki dakika.
  final int? minutes;

  /// Bugün elinde olmayan ekipman.
  final Set<Equipment> missing;

  /// Yalnızca bugün: sessiz olmalı / dar alan.
  final bool quiet;
  final bool smallSpace;

  const Readiness({this.energy = Energy.normal, this.minutes, this.missing = const {}, this.quiet = false, this.smallSpace = false});

  static const normal = Readiness();

  bool get isDefault => energy == Energy.normal && minutes == null && missing.isEmpty && !quiet && !smallSpace;

  Readiness copyWith({Energy? energy, int? minutes, bool clearMinutes = false, Set<Equipment>? missing, bool? quiet, bool? smallSpace}) => Readiness(
        energy: energy ?? this.energy,
        minutes: clearMinutes ? null : (minutes ?? this.minutes),
        missing: missing ?? this.missing,
        quiet: quiet ?? this.quiet,
        smallSpace: smallSpace ?? this.smallSpace,
      );
}
