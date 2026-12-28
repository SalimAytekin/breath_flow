import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/assets/evenly_assets.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';
import '../domain/body_regions.dart';
import '../domain/library_search.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'make_session_data.dart' show BodyRegionUi;

/// Tüm hareket kütüphanesi: arama, kategori, hedef ve ekipman filtreleri.
class LibraryScreen extends StatefulWidget {
  final ExerciseCategory? category;

  /// Seçme kipi: verilirse hareketler işaretlenir ve "Ekle" seçilen id'leri
  /// (seçim sırasıyla) döndürür. Zaten seansta olanlar [picked] ile gelir.
  final Set<String>? picked;
  final int maxPick;

  /// Body'deki arama girişinden açılınca klavye hazır gelir.
  final bool autofocusSearch;

  /// Favoriler açık gelir.
  final bool favorites;
  const LibraryScreen({super.key, this.category, this.picked, this.maxPick = 15, this.autofocusSearch = false, this.favorites = false});

  /// Seçme kipinde açar; vazgeçilirse null.
  static Future<List<String>?> pick(BuildContext context, {Set<String> already = const {}, int max = 15}) =>
      Navigator.of(context).push<List<String>>(EvPageRoute(builder: (_) => LibraryScreen(picked: already, maxPick: max)));

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  ExerciseCategory? _cat;
  Goal? _goal;
  bool _noEquipment = false;

  /// Tek ekipman filtresi (dambıl, halter, bant); "Ekipmansız" ile birlikte seçilmez.
  Equipment? _gear;
  bool _cameraOnly = false;
  int? _level;
  String? _area;
  late bool _onlyFavs = widget.favorites;
  String _q = '';
  final List<String> _sel = [];
  bool get _picking => widget.picked != null;

  @override
  void initState() {
    super.initState();
    _cat = widget.category;
  }

  LibraryFilter _filter(Set<String> favs) =>
      LibraryFilter(only: _onlyFavs ? favs : null, category: _cat, goal: _goal, area: _area, noEquipment: _noEquipment, gear: _gear, cameraOnly: _cameraOnly, level: _level);

  /// "Filtreler" penceresinde seçili olanların sayısı.
  int get _extra => [_goal != null, _noEquipment || _gear != null, _cameraOnly, _level != null].where((on) => on).length;

  void _clear() {
    _cat = null;
    _area = null;
    _onlyFavs = false;
    _clearExtra();
  }

  void _clearExtra() {
    _goal = null;
    _noEquipment = false;
    _gear = null;
    _cameraOnly = false;
    _level = null;
  }

  Future<void> _openFilters(List<Exercise> all, String lang, Set<String> favs) => showEvSheet<void>(
    context,
    title: 'ev.lib.filters'.tr(),
    builder:
        (c) => StatefulBuilder(
          builder: (c, refresh) {
            void set(VoidCallback f) {
              setState(f);
              refresh(() {});
            }

            Widget group(String title, List<Widget> chips) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(title, style: GlassType.strong(15)), const SizedBox(height: 8), Wrap(spacing: 8, runSpacing: 8, children: chips)],
              ),
            );
            final count = searchLibrary(all, _filter(favs), _q, lang, favorites: _picking ? favs : const {}, regions: _regionNames).length;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        group('ev.lib.goal'.tr(), [
                          for (final g in Goal.values) EvChip(g.label, selected: _goal == g, onTap: () => set(() => _goal = _goal == g ? null : g)),
                        ]),
                        group('ev.lib.gear'.tr(), [
                          EvChip(
                            'ev.lib.noEquipment'.tr(),
                            icon: Icons.home_outlined,
                            selected: _noEquipment,
                            onTap:
                                () => set(() {
                                  _noEquipment = !_noEquipment;
                                  if (_noEquipment) _gear = null;
                                }),
                          ),
                          for (final g in const [Equipment.dumbbell, Equipment.barbell, Equipment.band])
                            EvChip(
                              g.label,
                              icon: g.icon,
                              selected: _gear == g,
                              onTap:
                                  () => set(() {
                                    _gear = _gear == g ? null : g;
                                    if (_gear != null) _noEquipment = false;
                                  }),
                            ),
                        ]),
                        group('ev.lib.level'.tr(), [
                          for (final l in const [1, 2, 3])
                            EvChip(levelLabel(l), selected: _level == l, onTap: () => set(() => _level = _level == l ? null : l)),
                        ]),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: EvChip(
                            'ev.lib.cameraOnly'.tr(),
                            icon: Icons.videocam_outlined,
                            selected: _cameraOnly,
                            onTap: () => set(() => _cameraOnly = !_cameraOnly),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                EvButton(countText('ev.lib.show', count), onPressed: () => Navigator.pop(c)),
                if (_extra > 0) EvTextButton('ev.lib.clearFilters'.tr(), onPressed: () => set(_clearExtra)),
              ],
            );
          },
        ),
  );

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final room = widget.maxPick - (widget.picked?.length ?? 0) - _sel.length;
    final favs = context.watch<BodyProgress>().favorites.toSet(), first = _picking ? favs : const <String>{};
    return EvPage(
      title: _picking ? 'ev.custom.pickTitle'.tr() : (_cat?.label ?? 'ev.lib.title'.tr()),
      bottom:
          !_picking
              ? null
              : EvButton(
                _sel.isEmpty ? 'ev.custom.pickNone'.tr() : countText('ev.custom.pickAdd', _sel.length),
                icon: Icons.add_rounded,
                onPressed: _sel.isEmpty ? null : () => Navigator.of(context).pop(List.of(_sel)),
              ),
      child: ContentGate(
        builder: (content) {
          final filter = _filter(favs);
          final list = searchLibrary(content.exerciseList, filter, _q, lang, favorites: first, regions: _regionNames);
          final hidden = hiddenByFilters(content.exerciseList, filter, _q, lang, regions: _regionNames);
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 14),
                  child: TextField(
                    autofocus: widget.autofocusSearch,
                    onChanged: (v) => setState(() => _q = v),
                    style: GlassType.body.copyWith(fontSize: 16, color: EvenlyColors.text),
                    cursorColor: EvenlyColors.move,
                    decoration: evFieldDecoration(hint: 'ev.lib.search'.tr(), icon: Icons.search_rounded),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _areaRow(content.exerciseList)),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              // Sık kullanılan süzgeç: tür. Hedef, ekipman, seviye ve kamera "Filtreler"de.
              SliverToBoxAdapter(
                child: _chipRow([
                  EvChip(
                    _extra == 0 ? 'ev.lib.filters'.tr() : 'ev.lib.filtersN'.tr(args: ['$_extra']),
                    icon: Icons.tune_rounded,
                    selected: _extra > 0,
                    onTap: () => _openFilters(content.exerciseList, lang, favs),
                  ),
                  EvChip(
                    'ev.make.favorites'.tr(),
                    icon: _onlyFavs ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    selected: _onlyFavs,
                    onTap: () => setState(() => _onlyFavs = !_onlyFavs),
                  ),
                  EvChip('ev.common.all'.tr(), selected: _cat == null, onTap: () => setState(() => _cat = null)),
                  for (final c in ExerciseCategory.values.where((c) => c != ExerciseCategory.breathing))
                    EvChip(c.label, icon: c.icon, selected: _cat == c, onTap: () => setState(() => _cat = c)),
                ]),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, 8, 0),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            [
                              countText('ev.lib.count', list.length),
                              if (hidden > 0) countText('ev.lib.hiddenByFilters', hidden),
                            ].join(' · '),
                            style: GlassType.soft,
                          ),
                        ),
                        if (filter.any)
                          TextButton(
                            onPressed: () => setState(_clear),
                            child: Text('ev.lib.clearFilters'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (list.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text(_emptyText(favs), style: EvenlyText.caption, textAlign: TextAlign.center),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                sliver: SliverList.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final e = list[i];
                    if (!_picking) return ExerciseTile(exercise: e);
                    final inSession = widget.picked!.contains(e.id);
                    final on = _sel.contains(e.id);
                    return ExerciseTile(
                      exercise: e,
                      note: inSession ? 'ev.custom.inSession'.tr() : null,
                      onTap:
                          inSession
                              ? null
                              : () {
                                if (!on && room <= 0) {
                                  ScaffoldMessenger.of(
                                    context,
                                  ).showSnackBar(SnackBar(content: Text('ev.custom.maxItems'.tr(args: ['${widget.maxPick}']))));
                                  return;
                                }
                                HapticFeedback.selectionClick();
                                setState(() => on ? _sel.remove(e.id) : _sel.add(e.id));
                              },
                      trailing: Icon(
                        inSession || on
                            ? Icons.check_circle_rounded
                            : (favs.contains(e.id) ? Icons.favorite_rounded : Icons.add_circle_outline_rounded),
                        color: inSession ? EvenlyColors.textFaint : (on ? EvenlyColors.move : EvenlyColors.textMuted),
                      ),
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 24 + MediaQuery.of(context).padding.bottom)),
            ],
          );
        },
      ),
    );
  }

  /// Bölge adıyla arama ("Omuz", "Sırt").
  static Map<BodyRegion, String> get _regionNames => {for (final r in BodyRegion.values) r: r.label};

  String _emptyText(Set<String> favs) =>
      _onlyFavs && favs.isEmpty
          ? 'ev.make.noFavorites'.tr()
          : _q.trim().isNotEmpty && !_filter(favs).any
          ? 'ev.make.noMatch'.tr(args: [_q.trim()])
          : 'ev.lib.empty'.tr();

  /// Vücut bölgesi seçici: silüet görselli kutular, içerikte en çok geçen bölge önce.
  Widget _areaRow(List<Exercise> all) {
    final counts = <String, int>{};
    // Nefes egzersizleri Mind'da: burada karşılığı olmayan bölge kutusu çıkmaz.
    for (final e in all.where((e) => !e.isBreathing)) {
      for (final a in e.areas) {
        counts[a] = (counts[a] ?? 0) + 1;
      }
    }
    final areas = counts.keys.toList()..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    return SizedBox(
      height: 68 + 40 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
        itemCount: areas.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final a = areas[i];
          final on = _area == a;
          return Semantics(
            button: true,
            selected: on,
            label: areaLabel(a),
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() => _area = on ? null : a),
              child: SizedBox(
                width: 72 * scale,
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: on ? EvenlyColors.move : EvenlyColors.line, width: on ? 2 : 1),
                      ),
                      child: EvArt(EvenlyAssets.region(a), fallbackIcon: Icons.accessibility_new_rounded, radius: BorderRadius.circular(15)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      areaLabel(a),
                      style: EvenlyText.small.copyWith(color: on ? EvenlyColors.text : EvenlyColors.textMuted),
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _chipRow(List<Widget> chips) => SizedBox(
    height: 42,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
      itemCount: chips.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) => chips[i],
    ),
  );
}
