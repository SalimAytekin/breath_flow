/// Dönen figürün haritasındaki parçalar. Sıra dosyadaki numaradır (1'den başlar), değişmez;
/// haritayı `docs/design/odak/figur/ince_paket.py` üretir.
enum FigurePart { chest, shoulders, biceps, triceps, abs, back, quads, hamstrings, calves, glutes, forearm, shin }

/// Figürde seçilen bölge. Odak ekranı kolu ve bacağı bütün, "Bölge Bölge Çalış" ve İlerleme
/// parça parça gösterir; adlar [FocusRegion] ve [BodyRegion] adlarıyla aynıdır.
enum FigureZone {
  chest({FigurePart.chest}),
  shoulders({FigurePart.shoulders}, left: true),
  arms({FigurePart.biceps, FigurePart.triceps, FigurePart.forearm}),
  abs({FigurePart.abs}, left: true),
  back({FigurePart.back}, behind: true),
  legs({FigurePart.quads, FigurePart.hamstrings, FigurePart.calves, FigurePart.shin}),
  glutes({FigurePart.glutes}, left: true, behind: true),

  // Ön kol ve kaval yalnız dokunmada komşusuna sayılır, onunla birlikte aydınlanmaz.
  biceps({FigurePart.biceps}, near: {FigurePart.forearm}),
  triceps({FigurePart.triceps}, behind: true),
  quads({FigurePart.quads}),
  hamstrings({FigurePart.hamstrings}, behind: true),
  calves({FigurePart.calves}, near: {FigurePart.shin}, left: true, behind: true);

  /// Aydınlanan parçalar ve dokununca bu bölgeyi seçen komşular.
  final Set<FigurePart> parts, near;

  /// Etiketin ortadaki bölgede durduğu yan ve bölgenin en iyi arkadan görünüp görünmediği.
  final bool left, behind;
  const FigureZone(this.parts, {this.near = const {}, this.left = false, this.behind = false});

  bool holds(FigurePart p) => parts.contains(p) || near.contains(p);

  static FigureZone of(Enum region) => values.byName(region.name);
}
