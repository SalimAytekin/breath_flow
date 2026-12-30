import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../evenly/assets/evenly_assets.dart';
import '../../../../evenly/glass/evenly_glass.dart';
import '../../../../evenly/theme/evenly_theme.dart';
import '../../../../evenly/widgets/evenly_widgets.dart';
import '../../../../evenly/widgets/word_text.dart';
import '../../domain/body_models.dart' show FigureKind;
import '../../domain/journey_v2/engine.dart' show JourneyUser;
import '../../domain/journey_v2/focus.dart';
import '../body_common.dart' show journeyEngineV2;
import 'figure_pack.dart';
import 'focus_figure.dart';
import 'focus_gain.dart';

/// Tanışmada ve plan düzenlemede: "Özellikle odaklanmak istediğin bölgeyi seç" (K-63).
class FocusStep extends StatefulWidget {
  final List<FocusRegion> selected;
  final ValueChanged<List<FocusRegion>> onChanged;

  /// Diğer cevaplarla kurulan kişi; odak verilen bölgelerle.
  final JourneyUser Function(List<FocusRegion>) user;

  /// Dönen figür kadın mı erkek mi; köşedeki düğmeyle değişir.
  final FigureKind figure;
  final ValueChanged<FigureKind> onFigure;
  const FocusStep({super.key, required this.selected, required this.onChanged, required this.user, required this.figure, required this.onFigure});

  @override
  State<FocusStep> createState() => _FocusStepState();
}

String focusLabel(FocusRegion r) => 'ev.focus.region.${r.name}'.tr();

class _FocusStepState extends State<FocusStep> {
  static final _packs = <FigureKind, FigurePack>{};
  FigurePack? get _pack => _packs[widget.figure];
  bool _failed = false, _full = false;

  /// Figürün açısı: kadın ile erkek arasında geçince aynı yöne bakar.
  double? _turn;
  Timer? _fullTimer;

  Map<FocusRegion, double> _before = const {}, _after = const {};
  List<FocusRegion> _afterFor = const [];
  int _ask = 0;

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) => _count());
  }

  void _load() {
    final kind = widget.figure;
    if (_packs.containsKey(kind)) return;
    FigurePack.load(switch (kind) { FigureKind.woman => EvenlyAssets.focusWoman, FigureKind.man => EvenlyAssets.focusMan }).then((p) {
      _packs[kind] = p;
      if (mounted) setState(() {});
    }, onError: (Object _) => mounted ? setState(() => _failed = true) : null);
  }

  @override
  void didUpdateWidget(FocusStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.figure != widget.figure) _load();
    if (!listEquals(oldWidget.selected, widget.selected)) _count();
  }

  @override
  void dispose() {
    _fullTimer?.cancel();
    _ask++;
    super.dispose();
  }

  /// Seçimin plandaki karşılığı: aynı kişi odaksız ve odaklı kurulur.
  Future<void> _count() async {
    if (!mounted) return;
    final ask = ++_ask, focus = List.of(widget.selected);
    if (focus.isEmpty) return;
    final engine = journeyEngineV2(context), now = DateTime.now();
    bool stop() => ask != _ask;
    final before = await focusSets(engine, widget.user(const []), now: now, stop: stop);
    if (stop()) return;
    final after = await focusSets(engine, widget.user(focus), now: now, stop: stop);
    if (stop() || !mounted) return;
    setState(() {
      _before = before;
      _after = after;
      _afterFor = focus;
    });
  }

  void _toggle(FocusRegion r) {
    final now = List.of(widget.selected);
    if (now.contains(r)) {
      now.remove(r);
    } else if (now.length < maxFocusRegions) {
      now.add(r);
    } else {
      HapticFeedback.heavyImpact();
      _fullTimer?.cancel();
      _fullTimer = Timer(const Duration(seconds: 3), () => mounted ? setState(() => _full = false) : null);
      setState(() => _full = true);
      return;
    }
    if (_full) setState(() => _full = false);
    widget.onChanged(now);
  }

  String get _sub => switch (widget.selected.length) {
    _ when _full => 'ev.focus.full'.tr(),
    0 => 'ev.focus.sub'.tr(),
    final n => 'ev.focus.picked'.tr(args: ['$n']),
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final big = MediaQuery.textScalerOf(context).scale(16) / 16;
      // Dar ekranda, büyük yazıda ve ekran okuyucuda figür yerine düz liste.
      final plain = _failed || box.maxHeight < 400 || box.maxWidth < 340 || big > 1.2 || MediaQuery.accessibleNavigationOf(context);
      return plain ? _list() : _figure(box);
    },
  );

  Widget _title() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(header: true, child: WordText('ev.focus.title'.tr(), style: GlassType.greeting)),
      const SizedBox(height: 6),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        layoutBuilder: (c, old) => Stack(alignment: Alignment.topLeft, children: [...old, if (c != null) c]),
        child: Text(_sub, key: ValueKey(_sub), style: GlassType.body.copyWith(color: _full ? GlassColors.amber : null)),
      ),
    ],
  );

  static double _heightOf(BuildContext context, String s, TextStyle style, double width) =>
      (TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout(maxWidth: width))
          .height;

  Widget _figure(BoxConstraints box) {
    final w = box.maxWidth - 2 * EvenlySpace.page;
    final top = 18 + _heightOf(context, 'ev.focus.title'.tr(), GlassType.greeting, w) + 6 + _heightOf(context, _sub, GlassType.body, w) + 4;
    final card = widget.selected.isNotEmpty;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(0, -0.05), radius: 0.95, colors: const [Color(0x553F7D66), Color(0x00000000)])),
          ),
        ),
        // İki figür arasında geçiş: açı kalır, biri solarken öbürü belirir.
        Positioned.fill(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: card ? FocusCard.heightOf(context) + 26 : 0),
            duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            builder:
                (context, bottom, _) => AnimatedSwitcher(
                  duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 320),
                  layoutBuilder: (now, old) => Stack(fit: StackFit.expand, children: [...old, if (now != null) now]),
                  child: switch (_pack) {
                    null => const SizedBox.shrink(),
                    final pack => FocusFigure(
                      key: ValueKey(widget.figure),
                      pack: pack,
                      selected: widget.selected,
                      onTap: _toggle,
                      label: focusLabel,
                      turnHint: 'ev.focus.turn'.tr(),
                      top: top,
                      bottom: bottom,
                      corner: _FigureSwitch.height + 10,
                      startAt: _turn,
                      onTurned: (v) => _turn = v,
                    ),
                  },
                ),
          ),
        ),
        Positioned(left: EvenlySpace.page, right: EvenlySpace.page, top: 18, child: IgnorePointer(child: _title())),
        Positioned(right: 14, top: top + 6, child: _FigureSwitch(value: widget.figure, onChanged: widget.onFigure)),
        Positioned(
          left: EvenlySpace.page,
          right: EvenlySpace.page,
          bottom: 18,
          child: AnimatedSwitcher(
            duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 260),
            child: card ? _card() : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _list() => ListView(
    padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 22, EvenlySpace.page, 32),
    children: [
      _title(),
      const SizedBox(height: 22),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final r in FocusRegion.values) EvChip(focusLabel(r), selected: widget.selected.contains(r), onTap: () => _toggle(r))],
      ),
      if (widget.selected.isNotEmpty) ...[const SizedBox(height: 22), _card(fixed: false)],
    ],
  );

  Widget _card({bool fixed = true}) => FocusCard(
    key: const ValueKey('focus-card'),
    fixed: fixed,
    rows: [
      for (final r in widget.selected)
        (r, _afterFor.contains(r) ? _before[r]?.round() : null, _afterFor.length == widget.selected.length && _afterFor.contains(r) ? _after[r]?.round() : null),
    ],
  );
}

/// Kadın ya da erkek figürü. Yalnız görünüşü değiştirir.
class _FigureSwitch extends StatelessWidget {
  static const height = 50.0;
  final FigureKind value;
  final ValueChanged<FigureKind> onChanged;
  const _FigureSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(height / 2), color: const Color(0xB8182C25), border: Border.all(color: const Color(0x38FFFFFF))),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final k in FigureKind.values)
          Semantics(
            button: true,
            selected: k == value,
            label: 'ev.focus.figure.${k.name}'.tr(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap:
                  k == value
                      ? null
                      : () {
                        HapticFeedback.selectionClick();
                        onChanged(k);
                      },
              child: AnimatedContainer(
                key: ValueKey(k),
                duration: const Duration(milliseconds: 180),
                width: 44,
                height: 44,
                decoration: BoxDecoration(shape: BoxShape.circle, color: k == value ? GlassColors.mint : const Color(0x00000000)),
                child: Icon(k == FigureKind.woman ? Icons.woman_rounded : Icons.man_rounded, size: 30, color: k == value ? GlassColors.onMint : EvenlyColors.textBody),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Seçimin plandaki karşılığı: haftalık set, önce ve sonra. Boyu sabittir, figür yerinden oynamaz.
class FocusCard extends StatelessWidget {
  static double heightOf(BuildContext context) => MediaQuery.textScalerOf(context).scale(16) / 16 * 90 + 36;

  /// Bölge, odaksız ve odaklı haftalık set; hesap sürerken null.
  final List<(FocusRegion, int?, int?)> rows;
  final bool fixed;
  const FocusCard({super.key, required this.rows, this.fixed = true});

  @override
  Widget build(BuildContext context) {
    final one = rows.length == 1;
    final none = one && rows.first.$2 != null && rows.first.$3 != null && rows.first.$3! <= rows.first.$2!;
    final body = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (r, from, to) in rows) _row(r, from, to, one: one),
        if (one && !none) ...[
          const SizedBox(height: 10),
          SizedBox(height: 9, child: CustomPaint(painter: _SetsPainter(rows.first.$2 ?? 0, rows.first.$3 ?? 0))),
        ],
        SizedBox(height: one ? 10 : 6),
        Text((none ? 'ev.focus.noGain' : 'ev.focus.note').tr(), maxLines: fixed && !one ? 1 : 2, overflow: TextOverflow.ellipsis, style: GlassType.soft),
      ],
    );
    return GlassPanel(padding: EdgeInsets.symmetric(horizontal: 18, vertical: fixed ? 0 : 16), child: fixed ? SizedBox(height: heightOf(context), child: body) : body);
  }

  Widget _row(FocusRegion r, int? from, int? to, {required bool one}) {
    final more = from != null && to != null && to > from;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: one ? 0 : 2),
      child: Row(
        children: [
          Expanded(child: Text((one ? 'ev.focus.to.${r.name}' : 'ev.focus.region.${r.name}').tr(), style: GlassType.strong(one ? 17 : 15.5))),
          if (from != null && to != null) ...[
            if (more) ...[
              Text('$from', style: GlassType.strong(one ? 17 : 15.5).copyWith(color: GlassColors.textSoft)),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Icon(Icons.arrow_forward_rounded, size: 17, color: GlassColors.textSoft)),
            ],
            Text(
              'ev.focus.sets'.tr(args: ['${more ? to : from}']),
              style: GlassType.strong(one ? 21 : 16.5).copyWith(color: more ? GlassColors.mintText : GlassColors.textSoft),
            ),
          ],
        ],
      ),
    );
  }
}

class _SetsPainter extends CustomPainter {
  final int from, to;
  const _SetsPainter(this.from, this.to);
  @override
  void paint(Canvas c, Size s) {
    if (to <= 0) return;
    const gap = 4.0;
    final w = (s.width - gap * (to - 1)) / to;
    for (var i = 0; i < to; i++) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(i * (w + gap), 0, w, s.height), const Radius.circular(3)),
        Paint()..color = i < from ? const Color(0x66A9C7B8) : GlassColors.mint,
      );
    }
  }

  @override
  bool shouldRepaint(_SetsPainter o) => o.from != from || o.to != to;
}
