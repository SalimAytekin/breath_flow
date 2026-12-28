import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/widgets/word_text.dart';
import '../application/session_resume.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/session_maker.dart';
import 'body_labels.dart';
import 'make_session_data.dart';
import 'make_session_screen.dart';
import 'session_player_screen.dart';

/// Body'nin dört girişi: iki sütun; dar ekranda ya da büyük yazıda tek sütun.
class MakeEntries extends StatelessWidget {
  const MakeEntries({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const gap = 14.0;
      final two = glassRoomy(context, c.maxWidth, 310), w = two ? (c.maxWidth - gap) / 2 : c.maxWidth;
      Widget tile(MakerMode m) => GlassPhotoTile(
        width: w,
        photoHeight: two ? w * 0.74 : (w * 0.46).clamp(120.0, 170.0),
        radius: GlassSpace.radiusCard,
        semanticsLabel: '${m.label}. ${m.hint}',
        onTap: () => MakeSessionScreen.open(context, m),
        photo: EvArt(m.photo, fallbackIcon: Icons.fitness_center_rounded),
        caption: [
          WordText(m.label, style: GlassType.strong(17).copyWith(height: 1.25)),
          const SizedBox(height: 2),
          WordText(m.hint, style: GlassType.soft),
        ],
      );
      const all = MakerMode.values;
      return Column(
        children: [
          for (var i = 0; i < all.length; i += two ? 2 : 1) ...[
            if (i > 0) const SizedBox(height: 20),
            if (two)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [tile(all[i]), const SizedBox(width: gap), tile(all[i + 1])])
            else
              tile(all[i]),
          ],
        ],
      );
    },
  );
}

/// Yarım kalan seans: yeniden kurulmadan, aynı hedeflerle kaldığı yerden sürer. Yoksa yer kaplamaz.
class BodyResumeRow extends StatefulWidget {
  const BodyResumeRow({super.key});

  @override
  State<BodyResumeRow> createState() => _BodyResumeRowState();
}

class _BodyResumeRowState extends State<BodyResumeRow> {
  @override
  void initState() {
    super.initState();
    if (!ResumeStore.instance.loaded) ResumeStore.instance.load();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: ResumeStore.instance,
    builder: (context, _) {
      final run = ResumeStore.instance.runFor(context.read<BodyContent>().exercises, DateTime.now());
      if (run == null) return const SizedBox.shrink();
      final p = run.point;
      return Padding(
        padding: const EdgeInsets.fromLTRB(GlassSpace.page, 16, GlassSpace.page, 0),
        child: GlassPanel(
          tone: GlassTone.amber,
          padding: EdgeInsets.zero,
          child: GlassRow(
            leading: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: GlassColors.amber.withValues(alpha: 0.16)),
              child: const Icon(Icons.play_arrow_rounded, color: GlassColors.amber, size: 28),
            ),
            title: p.title.of(evLang(context)),
            subtitle: 'ev.resume.continue'.tr(args: ['${p.itemIndex + 1}', '${p.total}']),
            onTap: () => SessionPlayerScreen.openResume(context, run),
          ),
        ),
      );
    },
  );
}

/// Vücut şekli, seçilen yere yaklaştırılmış.
class BodyFigure extends StatelessWidget {
  final String area;

  /// Yaklaştırma ve bakılan yer (-1 baş, 1 ayak).
  final double zoom, at;
  const BodyFigure(this.area, {super.key, this.zoom = 2, required this.at});

  /// Biceps ile triceps'in ayrı şekli yok: ikisi de kolu gösterir.
  factory BodyFigure.region(BodyRegion r) => switch (r) {
    BodyRegion.chest => const BodyFigure('chest', at: -0.96),
    BodyRegion.shoulders => const BodyFigure('shoulders', at: -1),
    BodyRegion.biceps || BodyRegion.triceps => const BodyFigure('arms', at: -0.6, zoom: 1.8),
    BodyRegion.back => const BodyFigure('back', at: -0.72),
    BodyRegion.abs => const BodyFigure('core', at: -0.32),
    BodyRegion.glutes => const BodyFigure('glutes', at: -0.1),
    BodyRegion.quads => const BodyFigure('quads', at: 0.2),
    BodyRegion.hamstrings => const BodyFigure('hamstrings', at: 0.24),
    BodyRegion.calves => const BodyFigure('calves', at: 1),
  };

  factory BodyFigure.stretch(StretchArea a) => switch (a) {
    StretchArea.neckShoulders => const BodyFigure('upper_back', at: -1),
    StretchArea.backTrunk => const BodyFigure('back', at: -0.72),
    StretchArea.hips => const BodyFigure('hips', at: -0.12),
    _ => const BodyFigure('legs', at: 1, zoom: 1.5),
  };

  @override
  Widget build(BuildContext context) => ClipRect(
    child: FractionallySizedBox(widthFactor: zoom, heightFactor: zoom, alignment: Alignment(0, at), child: SizedAssetImage(EvenlyAssets.region(area).path)),
  );
}

/// Seçim kutuları: iki sütun; dar ekranda ya da büyük yazıda tek sütun. Aynı satırdakiler eşit boyda.
class MakeTiles extends StatelessWidget {
  final List<Widget> children;
  const MakeTiles({super.key, required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const gap = 10.0;
      final per = glassRoomy(context, c.maxWidth, 310) ? 2 : 1;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i += per) ...[
            if (i > 0) const SizedBox(height: gap),
            if (per == 1)
              children[i]
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: children[i]),
                    const SizedBox(width: gap),
                    Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
                  ],
                ),
              ),
          ],
        ],
      );
    },
  );
}

/// Tek seçim kutusu: şekil, ad ve varsa kısa bilgi.
class MakeTile extends StatelessWidget {
  final Widget? figure;
  final String title;
  final String? note;

  /// [note] bir engeli söylüyor.
  final bool warn;
  final bool selected;
  final VoidCallback onTap;
  const MakeTile({super.key, this.figure, required this.title, this.note, this.warn = false, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: [title, if (note != null) note!].join('. '),
    excludeSemantics: true,
    onTap: onTap,
    child: GlassPanel(
      tone: selected ? GlassTone.mint : GlassTone.clear,
      radius: GlassSpace.radiusTile,
      shadow: false,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        constraints: const BoxConstraints(minHeight: 68),
        foregroundDecoration:
            selected ? BoxDecoration(borderRadius: BorderRadius.circular(GlassSpace.radiusTile), border: Border.all(color: GlassColors.mint, width: 1.6)) : null,
        child: Row(
          children: [
            if (figure != null) ...[SizedBox.square(dimension: 50, child: GlassThumb(radius: 14, child: figure!)), const SizedBox(width: 10)] else const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WordText(title, style: GlassType.strong(15).copyWith(height: 1.25)),
                  if (note != null) WordText(note!, style: GlassType.soft.copyWith(fontSize: 12, height: 1.3, color: warn ? GlassColors.amber : null)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Bu seansta kullanılacaklar. Dönen istek yalnız alet, dambıl sayısı ve destekte değişir;
/// vazgeçilirse null.
Future<MakeRequest?> showMakeGearSheet(BuildContext context, MakeRequest q) => showEvSheet<MakeRequest>(
  context,
  title: 'ev.make.gearTitle'.tr(),
  subtitle: 'ev.make.gearSub'.tr(),
  builder: (_) => _GearForm(q),
);

class _GearForm extends StatefulWidget {
  final MakeRequest request;
  const _GearForm(this.request);

  @override
  State<_GearForm> createState() => _GearFormState();
}

class _GearFormState extends State<_GearForm> {
  late final Set<Equipment> _gear = {...widget.request.equipment};
  late final Set<HomeSupport> _have = {...widget.request.supports};
  late int _dumbbells = widget.request.dumbbells;
  late GearUse _use = widget.request.strength ? widget.request.use : GearUse.auto;
  late bool _plain = _use != GearUse.custom || widget.request.plain, _towel = _use == GearUse.custom && widget.request.towel;

  /// Bu tercihte seçilebilecek aletler; sandalye destektir ve hep sorulur.
  List<Equipment> get _tools => _use == GearUse.auto || _use == GearUse.custom ? const [Equipment.chair, Equipment.dumbbell, Equipment.band, Equipment.barbell] : const [Equipment.chair];
  bool get _withDumbbells => _use == GearUse.dumbbell || (_use.tool == null && _use != GearUse.bodyweight && _gear.contains(Equipment.dumbbell));

  /// Özel seçimde en az bir şey işaretli olmalı.
  bool get _empty => _use == GearUse.custom && !_plain && !_towel && !_gear.any((g) => g != Equipment.none && g != Equipment.chair && g != Equipment.wall && g != Equipment.mat);

  MakeRequest get _result {
    final gear = {..._gear, if (_use.tool case final t?) t};
    return widget.request.copyWith(
      equipment: gear.isEmpty ? {Equipment.none} : gear,
      supports: _have,
      dumbbells: _dumbbells,
      use: _use,
      plain: _use == GearUse.custom && _plain,
      towel: _use == GearUse.custom && _towel,
    );
  }

  static void _flip<T>(Set<T> s, T v) => s.contains(v) ? s.remove(v) : s.add(v);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.request.strength) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final u in GearUse.values) EvChip(u.label, selected: _use == u, onTap: () => setState(() => _use = u)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(_use.hint, style: GlassType.soft),
                const SizedBox(height: 18),
                Text((_use.tool == null && _use != GearUse.bodyweight ? 'ev.make.usable' : 'ev.make.seat').tr(), style: GlassType.strong(15)),
                const SizedBox(height: 8),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final g in _tools) EvChip(g.label, icon: g.icon, selected: _gear.contains(g), onTap: () => setState(() => _flip(_gear, g))),
                  if (_use == GearUse.custom) ...[
                    // Havluyla çalışmak havlunun varlığını da söyler.
                    EvChip('ev.make.towelWork'.tr(), selected: _towel, onTap: () => setState(() => (_towel = !_towel) ? _have.add(HomeSupport.towel) : null)),
                    EvChip(GearUse.bodyweight.label, selected: _plain, onTap: () => setState(() => _plain = !_plain)),
                  ],
                ],
              ),
              if (_withDumbbells) ...[
                const SizedBox(height: 18),
                Text('ev.make.howMany'.tr(), style: GlassType.strong(15)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (n, key) in const [(1, 'ev.load.kindOne'), (2, 'ev.load.kindPair')])
                      EvChip(key.tr(), selected: _dumbbells == n, onTap: () => setState(() => _dumbbells = n)),
                  ],
                ),
              ],
              if (HomeSupport.values.any((s) => s.usefulIn(_use, _gear))) ...[
                const SizedBox(height: 22),
                Text('ev.make.have'.tr(), style: GlassType.strong(15)),
                Text('ev.make.haveSub'.tr(), style: GlassType.soft),
              ],
              for (final s in HomeSupport.values)
                if (s.usefulIn(_use, _gear))
                  EvSheetOption(
                    title: s.label,
                    selected: _have.contains(s),
                    trailing: _have.contains(s) ? null : const Icon(Icons.radio_button_off_rounded, color: GlassColors.textSoft, size: 24),
                    onTap:
                        () => setState(() {
                          _flip(_have, s);
                          if (!_have.contains(HomeSupport.towel)) _towel = false;
                        }),
                  ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      EvButton(
        'ev.make.apply'.tr(),
        onPressed: _empty ? null : () => Navigator.pop(context, _result),
      ),
    ],
  );
}

/// Bir sorun ya da öneri: metin ve altında gerçekten işe yarayan seçenekler.
class MakeNotice extends StatelessWidget {
  final String text;
  final String? more;
  final bool warn;
  final List<(String, VoidCallback)> actions;
  const MakeNotice(this.text, {super.key, this.more, this.warn = true, this.actions = const []});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(warn ? Icons.error_outline_rounded : Icons.lightbulb_outline_rounded, size: 20, color: warn ? GlassColors.amber : GlassColors.mintText),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: GlassType.body.copyWith(color: warn ? EvenlyColors.text : null)),
                if (more != null) Text(more!, style: GlassType.soft),
              ],
            ),
          ),
        ],
      ),
      if (actions.isNotEmpty) ...[
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final (label, onTap) in actions) EvChip(label, onTap: onTap)]),
      ],
    ],
  );
}
