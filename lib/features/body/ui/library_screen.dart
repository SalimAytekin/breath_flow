import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../domain/body_models.dart';
import 'body_common.dart';
import 'body_labels.dart';

/// Tüm hareket kütüphanesi: arama, kategori, hedef ve ekipman filtreleri.
class LibraryScreen extends StatefulWidget {
  final ExerciseCategory? category;
  const LibraryScreen({super.key, this.category});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  ExerciseCategory? _cat;
  Goal? _goal;
  bool _noEquipment = false;
  bool _cameraOnly = false;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _cat = widget.category;
  }

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    return EvPage(
      title: _cat?.label ?? 'ev.lib.title'.tr(),
      child: ContentGate(builder: (content) {
        final q = _q.trim().toLowerCase();
        final list = content.exerciseList.where((e) {
          if (_cat != null && e.category != _cat) return false;
          if (_goal != null && !e.goals.contains(_goal)) return false;
          if (_noEquipment && e.equipment.any((x) => x != Equipment.none && x != Equipment.wall)) return false;
          if (_cameraOnly && e.camera.status == CameraStatus.none) return false;
          if (q.isNotEmpty && !e.name.of(lang).toLowerCase().contains(q) && !e.name.of('en').toLowerCase().contains(q)) {
            return false;
          }
          return true;
        }).toList()
          ..sort((a, b) {
            final c = a.category.index.compareTo(b.category.index);
            if (c != 0) return c;
            final l = a.level.compareTo(b.level);
            return l != 0 ? l : a.name.of(lang).compareTo(b.name.of(lang));
          });
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 12),
                child: TextField(
                  onChanged: (v) => setState(() => _q = v),
                  style: EvenlyText.body.copyWith(color: EvenlyColors.text),
                  cursorColor: EvenlyColors.move,
                  decoration: InputDecoration(
                    hintText: 'ev.lib.search'.tr(),
                    hintStyle: EvenlyText.body.copyWith(color: EvenlyColors.textFaint),
                    prefixIcon: const Icon(Icons.search_rounded, color: EvenlyColors.textMuted),
                    filled: true,
                    fillColor: EvenlyColors.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: EvenlyColors.line)),
                    enabledBorder:
                        OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: EvenlyColors.line)),
                    focusedBorder:
                        OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: EvenlyColors.move)),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _chipRow([
                EvChip('ev.common.allCategories'.tr(), selected: _cat == null, onTap: () => setState(() => _cat = null)),
                for (final c in ExerciseCategory.values)
                  EvChip(c.label, icon: c.icon, accent: c.color, selected: _cat == c, onTap: () => setState(() => _cat = c)),
              ]),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            SliverToBoxAdapter(
              child: _chipRow([
                EvChip('ev.common.allGoals'.tr(), selected: _goal == null, onTap: () => setState(() => _goal = null)),
                for (final g in Goal.values) EvChip(g.label, selected: _goal == g, onTap: () => setState(() => _goal = g)),
              ]),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            SliverToBoxAdapter(
              child: _chipRow([
                EvChip('ev.lib.noEquipment'.tr(),
                    icon: Icons.home_outlined, selected: _noEquipment, onTap: () => setState(() => _noEquipment = !_noEquipment)),
                EvChip('ev.lib.cameraOnly'.tr(),
                    icon: Icons.center_focus_weak_rounded,
                    accent: EvenlyColors.coach,
                    selected: _cameraOnly,
                    onTap: () => setState(() => _cameraOnly = !_cameraOnly)),
              ]),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 16, EvenlySpace.page, 4),
                child: Text('ev.lib.count'.tr(args: ['${list.length}']), style: EvenlyText.small),
              ),
            ),
            if (list.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Text('ev.lib.empty'.tr(), style: EvenlyText.caption, textAlign: TextAlign.center),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
              sliver: SliverList.builder(
                itemCount: list.length,
                itemBuilder: (_, i) => ExerciseTile(exercise: list[i]),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 24 + MediaQuery.of(context).padding.bottom)),
          ],
        );
      }),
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
