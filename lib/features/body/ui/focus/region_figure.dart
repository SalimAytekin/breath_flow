import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../evenly/access/body_v2_access.dart';
import '../../application/body_state.dart';
import '../../domain/body_models.dart' show FigureKind, Sex;
import '../../domain/body_regions.dart';
import '../make_session_data.dart' show BodyRegionUi;
import 'figure_pack.dart';
import 'figure_zone.dart';
import 'focus_figure.dart';

/// On bölgeli dönen figür: "Bölge Bölge Çalış" ve İlerleme aynı vücudu kullanır. Kişinin
/// cinsiyetine göre kadın ya da erkektir (K-64). Sığmadığı yerde [plain] görünür.
class RegionFigure extends StatefulWidget {
  final List<BodyRegion> selected;

  /// Bölgenin ışığı (0–1); verilmezse yalnız seçilenler aydınlanır.
  final Map<BodyRegion, double>? light;
  final Set<BodyRegion> warn;
  final ValueChanged<BodyRegion> onTap;
  final WidgetBuilder plain;

  /// Figürün altında durur; [plain] görünürken yoktur.
  final Widget? under;

  /// Adı yazılan ve dokunulan bölgeler; verilmezse onu da.
  final List<BodyRegion>? regions;

  /// Bkz. [FocusFigure.back] ve [FocusFigure.flare].
  final bool? back;
  final bool flare;

  /// Ekran yüksekliğinin ne kadarı.
  final double tall;
  const RegionFigure({
    super.key,
    required this.selected,
    this.light,
    this.warn = const {},
    required this.onTap,
    required this.plain,
    this.under,
    this.regions,
    this.back,
    this.flare = false,
    this.tall = 0.62,
  });

  /// Dar ve kısa ekranda, büyük yazıda ve ekran okuyucuda figür yerine liste gösterilir.
  static bool fits(BuildContext context) {
    final s = MediaQuery.sizeOf(context);
    return FocusAccess.on && s.width >= 340 && s.height >= 600 && MediaQuery.textScalerOf(context).scale(16) <= 16 * 1.2 && !MediaQuery.accessibleNavigationOf(context);
  }

  @override
  State<RegionFigure> createState() => _RegionFigureState();
}

class _RegionFigureState extends State<RegionFigure> {
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    if (_failed || !RegionFigure.fits(context)) return widget.plain(context);
    final kind = FigureKind.of(context.select<BodyProfile, Sex?>((p) => p.sex)), pack = FigurePack.ready(kind);
    if (pack == null) {
      FigurePack.of(kind).then((_) => mounted ? setState(() {}) : null, onError: (Object _) => mounted ? setState(() => _failed = true) : null);
    }
    final figure = SizedBox(
      height: (MediaQuery.sizeOf(context).height * widget.tall).clamp(380.0, 620.0),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -0.05), radius: 0.8, colors: [Color(0x4D3F7D66), Color(0x00000000)])),
        child:
            pack == null
                ? const SizedBox.expand()
                : FocusFigure(
                  key: ValueKey(kind),
                  pack: pack,
                  shown: FocusFigure.whole,
                  zones: [for (final r in widget.regions ?? BodyRegion.values) FigureZone.of(r)],
                  back: widget.back,
                  flare: widget.flare,
                  selected: [for (final r in widget.selected) FigureZone.of(r)],
                  light: widget.light == null ? null : {for (final e in widget.light!.entries) FigureZone.of(e.key): e.value},
                  warn: {for (final r in widget.warn) FigureZone.of(r)},
                  onTap: (z) => widget.onTap(BodyRegion.values.byName(z.name)),
                  label: (z) => BodyRegion.values.byName(z.name).label,
                  turnHint: widget.back == null ? 'ev.focus.turn'.tr() : null,
                  flip: ('ev.figure.front'.tr(), 'ev.figure.back'.tr()),
                ),
      ),
    );
    return under(figure);
  }

  Widget under(Widget figure) =>
      widget.under == null ? figure : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [figure, const SizedBox(height: 10), widget.under!]);
}
