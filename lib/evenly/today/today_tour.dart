import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/analytics/analytics_service.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/domain/journey_v2/screening.dart';
import '../glass/evenly_glass.dart';
import '../widgets/ev_sheet.dart' show evPanelDecoration;
import '../widgets/evenly_widgets.dart';

/// Turun gösterdiği üç yer.
enum TourSpot { week, card, menu }

/// Tanışmadan sonra Bugün ekranının kısa turu: haftan, antrenmanın, alt menü. Bir kez
/// gösterilir, her an geçilebilir; uygulama o sırada kapanırsa sonraki açılışta çıkar (K-69).
abstract final class TodayTour {
  static const key = 'ev_today_tour_v1';
  static final _spots = <TourSpot, BuildContext>{};
  static bool _showing = false;

  static Future<void> arm() async => (await SharedPreferences.getInstance()).setBool(key, true);

  static Future<void> maybeShow(BuildContext context) async {
    if (_showing) return;
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(key) ?? false) || _showing || !context.mounted) return;
    _showing = true;
    try {
      // İçerik daha yükleniyor olabilir: ekran kurulana kadar kısa süre beklenir.
      // Sağlık onayı bekleyende kartta başlatılacak antrenman yoktur.
      final blocked = parseScreening(context.read<BodyProgress>().screening)?.blocksSessions ?? false;
      final wanted = [for (final s in TourSpot.values) if (!(s == TourSpot.card && blocked)) s];
      for (var i = 0; i < 20 && wanted.any((s) => _spots[s] == null); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
      if (!context.mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
      final steps = [for (final s in wanted) if (_spots[s] != null) s];
      if (steps.isEmpty) return;
      await prefs.remove(key);
      if (!context.mounted) return;
      final still = evReduceMotion(context);
      final last = await Navigator.of(context).push<bool>(
        PageRouteBuilder(
          opaque: false,
          transitionDuration: still ? Duration.zero : const Duration(milliseconds: 260),
          reverseTransitionDuration: still ? Duration.zero : const Duration(milliseconds: 180),
          pageBuilder: (_, __, ___) => _TourView(steps),
          transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
        ),
      );
      // Kişi Bugün'ü en baştan görsün: kart için kayan ekran geri döner.
      final list = [for (final c in _spots.values) if (c.mounted) Scrollable.maybeOf(c)].nonNulls.firstOrNull;
      if (list != null && list.position.pixels > 0) {
        still ? list.position.jumpTo(0) : unawaited(list.position.animateTo(0, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic));
      }
      AnalyticsService.instance.logEvent('today_tour', {'finished': last == true ? 1 : 0});
    } finally {
      _showing = false;
    }
  }
}

/// Turun göstereceği bölümü işaretler; görünüşü değiştirmez.
class TourTarget extends StatefulWidget {
  final TourSpot spot;
  final Widget child;
  const TourTarget(this.spot, {super.key, required this.child});

  @override
  State<TourTarget> createState() => _TourTargetState();
}

class _TourTargetState extends State<TourTarget> {
  @override
  void initState() {
    super.initState();
    TodayTour._spots[widget.spot] = context;
  }

  @override
  void dispose() {
    if (TodayTour._spots[widget.spot] == context) TodayTour._spots.remove(widget.spot);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _TourView extends StatefulWidget {
  final List<TourSpot> steps;
  const _TourView(this.steps);

  @override
  State<_TourView> createState() => _TourViewState();
}

class _TourViewState extends State<_TourView> {
  int _i = 0;
  Rect? _hole;
  bool _moving = false;

  TourSpot get _spot => widget.steps[_i];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _aim());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ekran döndü ya da boyu değişti: gösterilen yer yeniden ölçülür.
    MediaQuery.sizeOf(context);
    if (_hole != null) WidgetsBinding.instance.addPostFrameCallback((_) => _aim());
  }

  @override
  void dispose() {
    // Ekran turun ortasında kapanırsa (hesap değişti) tur kilitli kalmaz.
    TodayTour._showing = false;
    super.dispose();
  }

  /// Gösterilen yeri görünür hâle getirir ve ölçer.
  Future<void> _aim() async {
    final at = TodayTour._spots[_spot];
    if (!mounted || at == null || !at.mounted) return;
    _moving = true;
    if (Scrollable.maybeOf(at) != null) {
      await Scrollable.ensureVisible(at, alignment: 0.08, duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
    }
    _moving = false;
    if (!mounted || !at.mounted) return;
    final box = at.findRenderObject(), me = context.findRenderObject();
    if (box is! RenderBox || me is! RenderBox || !box.hasSize) return;
    setState(() => _hole = me.globalToLocal(box.localToGlobal(Offset.zero)) & box.size);
  }

  void _next() {
    if (_moving) return;
    if (_i == widget.steps.length - 1) return Navigator.pop(context, true);
    setState(() => _i++);
    _aim();
  }

  @override
  Widget build(BuildContext context) {
    final still = evReduceMotion(context), last = _i == widget.steps.length - 1;
    final pad = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);
    final to = (_hole ?? Rect.fromCenter(center: size.center(Offset.zero), width: 0, height: 0)).inflate(_spot == TourSpot.menu ? 2 : 6);
    final key = 'ev.tour.${_spot.name}';
    return Material(
      type: MaterialType.transparency,
      child: TweenAnimationBuilder<Rect?>(
        tween: RectTween(end: to),
        duration: still ? Duration.zero : const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        builder:
            (context, hole, child) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              // Gösterilen yere dokunan kişi de ilerler: dokunuş boşa gitmez.
              onTap: _next,
              child: CustomPaint(painter: _HolePainter(hole ?? to, 30), child: CustomSingleChildLayout(delegate: _NoteLayout(to, pad), child: child)),
            ),
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: '$key.t'.tr(),
          child: DecoratedBox(
            decoration: evPanelDecoration,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(header: true, liveRegion: true, child: Text('$key.t'.tr(), style: GlassType.cardTitle)),
                        const SizedBox(height: 4),
                        Text('$key.b'.tr(), style: GlassType.body.copyWith(fontSize: 16)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Büyük yazıda düğmeler sığmazsa noktalar üst satırda kalır.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 8,
                    children: [
                      ExcludeSemantics(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < widget.steps.length; i++)
                              AnimatedContainer(
                                duration: still ? Duration.zero : const Duration(milliseconds: 200),
                                width: i == _i ? 18 : 7,
                                height: 7,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(color: i == _i ? GlassColors.mint : const Color(0x40EDF5EF), borderRadius: BorderRadius.circular(4)),
                              ),
                          ],
                        ),
                      ),
                      Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        children: [
                          if (!last) EvTextButton('ev.tour.skip'.tr(), onPressed: () => Navigator.pop(context, false)),
                          GlassButton((last ? 'ev.tour.done' : 'ev.tour.next').tr(), expand: false, onPressed: _next),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Karartma; gösterilen yer açık kalır.
class _HolePainter extends CustomPainter {
  final Rect hole;
  final double radius;
  const _HolePainter(this.hole, this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(hole, Radius.circular(math.min(radius, hole.shortestSide / 2)));
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), Path()..addRRect(r)),
      Paint()..color = const Color(0xCC060A08),
    );
    if (hole.shortestSide > 4) {
      canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = GlassColors.mint,
      );
    }
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.hole != hole || old.radius != radius;
}

/// Açıklama, gösterilen yerin altında; sığmazsa üstünde, o da olmazsa ekranın altında durur.
class _NoteLayout extends SingleChildLayoutDelegate {
  final Rect hole;
  final EdgeInsets pad;
  const _NoteLayout(this.hole, this.pad);

  static const _gap = 14.0, _side = 16.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) =>
      BoxConstraints(minWidth: 0, maxWidth: math.min(c.maxWidth - _side * 2, 460), maxHeight: c.maxHeight - pad.vertical - 24);

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = (size.width - child.width) / 2, low = size.height - pad.bottom - 12 - child.height;
    final below = hole.bottom + _gap, above = hole.top - _gap - child.height;
    return Offset(x, below <= low ? below : (above >= pad.top + 8 ? above : low));
  }

  @override
  bool shouldRelayout(_NoteLayout old) => old.hole != hole || old.pad != pad;
}
