import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/today/today_state.dart';
import 'package:breathe_flow/features/body/ui/body_labels.dart';
import 'package:breathe_flow/utils/locale_case.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'proto_common.dart';
import 'proto_data.dart';

/// A — Premium Athletic.
///
/// Fikir: antrenman bir performans anı. Kart kutuları yerine kenardan kenara
/// fotoğraf, iri ve sıkı Manrope 800, büyük rakamlar (hafta, ölçüm), keskin
/// köşeli tam genişlik eylem. Siyaha yakın zemin; yeşil yalnız eylemde.
abstract final class _A {
  static const ground = Color(0xFF0B0B0A);
  static const surface = Color(0xFF171715);
  static const line = Color(0xFF2B2B28);
  static const text = Color(0xFFF6F4EF);
  static const muted = Color(0xFFABA69C);
  static const go = Color(0xFFA9D4B7); // markanın açık adaçayı tonu
  static const onGo = Color(0xFF0E1A13);
  static const amber = Color(0xFFD9A66C);
  static const pad = 20.0;
}

TextStyle _display(double s, {Color c = _A.text}) => mr(s, FontWeight.w800, c, height: 1.02, spacing: -s * 0.035);
TextStyle _label(Color c) => mr(12, FontWeight.w800, c, spacing: 1.1);

class _TopBar extends StatelessWidget {
  final String? leading;
  final bool premium;
  final bool profile;
  const _TopBar({this.leading, required this.premium, this.profile = true});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(_A.pad, 8, 12, 0),
        child: Row(children: [
          Expanded(child: Text(leading ?? '', style: mr(14, FontWeight.w600, _A.muted))),
          if (!premium)
            OutlinedButton(
              onPressed: () => ProtoActions.premium(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: _A.text,
                side: const BorderSide(color: _A.line),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.workspace_premium_outlined, size: 16, color: _A.amber),
                const SizedBox(width: 6),
                Text('ev.tag.premium'.tr(), style: mr(14, FontWeight.w800, _A.text)),
              ]),
            ),
          if (profile)
            IconButton(onPressed: () {}, tooltip: 'ev.nav.profile'.tr(), icon: const Icon(Icons.person_outline_rounded, color: _A.text)),
        ]),
      );
}

/// Keskin köşeli tam genişlik eylem.
class _Go extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool outline;
  const _Go(this.label, this.onTap, {this.outline = false});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 58,
        child: outline
            ? OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                    foregroundColor: _A.text, side: const BorderSide(color: _A.text, width: 1.4), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
                child: Text(label.upperIn(context), style: mr(14, FontWeight.w800, _A.text, spacing: 1.2)),
              )
            : FilledButton(
                onPressed: onTap,
                style: FilledButton.styleFrom(backgroundColor: _A.go, foregroundColor: _A.onGo, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Flexible(child: Text(label.upperIn(context), style: mr(14, FontWeight.w800, _A.onGo, spacing: 1.2), overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ]),
              ),
      );
}

class _Section extends StatelessWidget {
  final String title;
  final String? sub;
  final String? action;
  final VoidCallback? onAction;
  const _Section(this.title, {this.sub, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(_A.pad, 40, _A.pad, 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: _display(26)),
              if (sub != null) ...[const SizedBox(height: 6), Text(sub!, style: mr(14, FontWeight.w600, _A.muted))],
            ]),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!.upperIn(context), style: _label(_A.go))),
        ]),
      );
}

class _Nav extends StatelessWidget {
  final int index;
  const _Nav(this.index);

  @override
  Widget build(BuildContext context) => Container(
        color: _A.ground,
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
        child: SizedBox(
          height: 64,
          child: Row(children: [
            for (var i = 0; i < navItems.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  button: true,
                  label: navLabel(i),
                  excludeSemantics: true,
                  child: Column(children: [
                    Container(height: 3, width: 28, color: i == index ? _A.go : Colors.transparent),
                    const Spacer(),
                    Icon(i == index ? navItems[i].$2 : navItems[i].$1, color: i == index ? _A.text : _A.muted, size: 22),
                    const SizedBox(height: 4),
                    Text(navLabel(i), style: mr(11, FontWeight.w800, i == index ? _A.text : _A.muted)),
                    const Spacer(),
                  ]),
                ),
              ),
          ]),
        ),
      );
}

Widget _shell(int tab, Widget body) => Scaffold(backgroundColor: _A.ground, body: body, bottomNavigationBar: _Nav(tab));

// ─────────────────────────── BUGÜN ───────────────────────────

class TodayA extends StatelessWidget {
  const TodayA({super.key});

  @override
  Widget build(BuildContext context) {
    final m = todayModel(context);
    final top = MediaQuery.of(context).padding.top;
    return _shell(
      0,
      ListView(padding: EdgeInsets.only(top: top, bottom: 32), children: [
        _TopBar(leading: m.date, premium: m.premium),
        Padding(
          padding: const EdgeInsets.fromLTRB(_A.pad, 10, _A.pad, 0),
          child: Text(m.greeting, style: _display(44)),
        ),
        // Hafta: ilk açılışta gizli (boş halkalar bilgi taşımaz).
        if (m.onboarded) _WeekBar(m),
        const SizedBox(height: 24),
        if (m.main == TodayMain.onboarding) _HeroFirst(m) else if (m.journey != null) _HeroJourney(m),
        if (m.measures.isNotEmpty) _Measures(m),
        _Section('ev.today.quick'.tr(), sub: m.quickReason),
        SizedBox(
          height: 250,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: _A.pad),
            itemCount: m.quick.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => _QuickTile(m.quick[i]),
          ),
        ),
        _Section('ev.today.mindFor'.tr()),
        _MindRow(m.mind),
      ]),
    );
  }
}

class _WeekBar extends StatelessWidget {
  final TodayModel m;
  const _WeekBar(this.m);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(_A.pad, 22, _A.pad, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Row(children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(height: 6, color: m.weekDays[i] ? _A.go : (i == m.todayIndex ? _A.text : _A.line)),
                      const SizedBox(height: 6),
                      Text(m.dayLetters[i], style: mr(11, FontWeight.w700, i == m.todayIndex ? _A.text : _A.muted)),
                    ]),
                  ),
                ),
            ]),
          ),
          const SizedBox(width: 14),
          Semantics(
            label: 'ev.today.weekGoal'.tr(args: ['${m.weekCount}', '${m.weekGoal}']),
            excludeSemantics: true,
            child: Text('${m.weekCount}/${m.weekGoal}', style: _display(30).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          ),
        ]),
      );
}

/// Kenardan kenara fotoğraf; metin fotoğrafın altındaki siyaha akar.
class _Bleed extends StatelessWidget {
  final Widget photo;
  final double height;
  final Widget child;
  const _Bleed({required this.photo, required this.height, required this.child});

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: height,
          child: Stack(fit: StackFit.expand, children: [
            photo,
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x000B0B0A), Color(0x000B0B0A), Color(0xFF0B0B0A)],
                  stops: [0, 0.55, 1],
                ),
              ),
            ),
          ]),
        ),
        // Metin fotoğrafın alt kenarına biner (64 dp), kutu yok.
        Padding(padding: EdgeInsets.fromLTRB(_A.pad, height - 64, _A.pad, 0), child: child),
      ]);
}

class _HeroFirst extends StatelessWidget {
  final TodayModel m;
  const _HeroFirst(this.m);

  @override
  Widget build(BuildContext context) => _Bleed(
        height: 430,
        photo: const Photo(EvenlyAssets.todayHero),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ev.onb.meetTitle'.tr(), style: _display(40)),
          const SizedBox(height: 12),
          Text('ev.today.meetBody'.tr(), style: mr(16, FontWeight.w500, _A.muted, height: 1.45)),
          const SizedBox(height: 22),
          _Go('ev.onb.start'.tr(), () => ProtoActions.onboarding(context)),
          const SizedBox(height: 14),
          Text('ev.brand.tagline'.tr(), style: mr(13, FontWeight.w600, _A.muted)),
        ]),
      );
}

class _HeroJourney extends StatelessWidget {
  final TodayModel m;
  const _HeroJourney(this.m);

  @override
  Widget build(BuildContext context) {
    final j = m.journey!;
    return _Bleed(
      height: 400,
      photo: Photo(j.slot),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Hafta numarası bir veri: üst başlık değil, büyük rakam.
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text(j.week.toString().padLeft(2, '0'), style: _display(64, c: _A.go).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          const SizedBox(width: 8),
          Text('/ ${j.totalWeeks}', style: _display(22, c: _A.muted)),
          const Spacer(),
          Text(j.phase.upperIn(context), style: _label(j.phaseColor)),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(1),
          child: LinearProgressIndicator(value: j.fraction, minHeight: 3, backgroundColor: _A.line, color: _A.go),
        ),
        const SizedBox(height: 18),
        Text(j.title, style: _display(34)),
        const SizedBox(height: 10),
        Text('${'ev.unit.min'.tr(args: ['${j.minutes}'])} · ${j.counts}', style: mr(15, FontWeight.w600, _A.muted)),
        if (j.coachMoves > 0) ...[
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.videocam_outlined, size: 16, color: Color(0xFF9DB8E0)),
            const SizedBox(width: 6),
            Text('ev.today.coachTag'.tr(), style: mr(13, FontWeight.w700, const Color(0xFF9DB8E0))),
          ]),
        ],
        const SizedBox(height: 22),
        Row(children: [
          Expanded(child: _Go('ev.common.previewStart'.tr(), () => ProtoActions.journey(context))),
          const SizedBox(width: 10),
          SizedBox(
            width: 58,
            height: 58,
            child: OutlinedButton(
              onPressed: () => ProtoActions.journeyMap(context),
              style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, side: const BorderSide(color: _A.line), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
              child: Tooltip(message: 'ev.journey.map'.tr(), child: const Icon(Icons.map_outlined, color: _A.text)),
            ),
          ),
        ]),
      ]),
    );
  }
}

/// Kontrol testi: Evenly'nin kendi verisi, skor tablosu gibi.
class _Measures extends StatelessWidget {
  final TodayModel m;
  const _Measures(this.m);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(_A.pad, 0, _A.pad, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Divider(color: _A.line, height: 1),
          const SizedBox(height: 18),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final x in m.measures.take(3))
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${x.to}', style: _display(40).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                  Text('+${x.to - x.from}', style: mr(14, FontWeight.w800, _A.go)),
                  const SizedBox(height: 6),
                  Text(x.label, style: mr(12, FontWeight.w600, _A.muted), maxLines: 2),
                ]),
              ),
          ]),
          if (m.coachText != null) ...[
            const SizedBox(height: 14),
            Text(m.coachText!, style: mr(14, FontWeight.w600, _A.text, height: 1.4)),
          ],
        ]),
      );
}

class _QuickTile extends StatelessWidget {
  final QuickItem q;
  const _QuickTile(this.q);

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 168,
        child: InkWell(
          onTap: () => ProtoActions.quick(context, q.program),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(height: 180, width: 168, child: Photo(q.slot, radius: BorderRadius.circular(4))),
            const SizedBox(height: 10),
            Text(q.name, style: mr(16, FontWeight.w800, _A.text, height: 1.15), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text('ev.unit.min'.tr(args: ['${q.minutes}']).upperIn(context), style: _label(_A.muted)),
          ]),
        ),
      );
}

class _MindRow extends StatelessWidget {
  final MindPick p;
  const _MindRow(this.p);

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => ProtoActions.mind(context, p.need),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _A.pad),
          child: Row(children: [
            SizedBox(width: 96, height: 96, child: Photo(EvenlyAssets.mindCard, radius: BorderRadius.circular(4))),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.title, style: mr(20, FontWeight.w800, _A.text)),
                const SizedBox(height: 4),
                Text(p.detail, style: mr(14, FontWeight.w600, _A.muted)),
              ]),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(border: Border.all(color: _A.amber, width: 1.4), borderRadius: BorderRadius.circular(4)),
              child: const Icon(Icons.play_arrow_rounded, color: _A.amber),
            ),
          ]),
        ),
      );
}

// ─────────────────────────── BODY ───────────────────────────

class BodyA extends StatelessWidget {
  const BodyA({super.key});

  @override
  Widget build(BuildContext context) {
    final m = bodyModel(context);
    final top = MediaQuery.of(context).padding.top;
    final shown = m.programs.take(4).toList();
    return _shell(
      1,
      ListView(padding: EdgeInsets.only(top: top, bottom: 32), children: [
        _TopBar(premium: m.premium, profile: false),
        Padding(padding: const EdgeInsets.fromLTRB(_A.pad, 4, _A.pad, 0), child: Text('ev.body.title'.tr(), style: _display(38))),
        Padding(
          padding: const EdgeInsets.fromLTRB(_A.pad, 18, _A.pad, 0),
          child: InkWell(
            onTap: () => ProtoActions.search(context),
            child: Container(
              height: 52,
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _A.text, width: 1.4))),
              child: Row(children: [
                const Icon(Icons.search_rounded, color: _A.text),
                const SizedBox(width: 12),
                Text('ev.lib.search'.tr(), style: mr(17, FontWeight.w600, _A.muted)),
              ]),
            ),
          ),
        ),
        if (!m.onboarded)
          Padding(
            padding: const EdgeInsets.fromLTRB(_A.pad, 24, _A.pad, 0),
            child: _Go('ev.onb.meetTitle'.tr(), () => ProtoActions.onboarding(context), outline: true),
          ),
        // Programlar önce: asıl değer.
        _Section('ev.body.morePrograms'.tr(), sub: m.onJourney ? 'ev.body.moreSub'.tr() : null),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: _A.pad),
            children: [
              _GoalTab('ev.common.all'.tr(), m.goal == null),
              for (final g in m.goalOrder) _GoalTab(g.label, m.goal == g),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final p in shown) _ProgramSlab(p),
        if (m.programs.length > shown.length)
          Padding(
            padding: const EdgeInsets.fromLTRB(_A.pad, 4, _A.pad, 0),
            child: _Go('${'ev.common.all'.tr()} (${m.programs.length})', () {}, outline: true),
          ),
        _Section('ev.custom.section'.tr()),
        SizedBox(
          height: 128,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: _A.pad),
            children: [
              _SessionTile(
                title: 'ev.custom.create'.tr(),
                sub: 'ev.custom.createSub'.tr(),
                leading: const Icon(Icons.add_rounded, color: _A.onGo, size: 28),
                filled: true,
                onTap: () => ProtoActions.createSession(context),
              ),
              for (final s in m.sessions)
                Builder(builder: (c) {
                  final (sum, first) = customSummary(c, s);
                  return _SessionTile(
                    title: s.name,
                    sub: sum,
                    leading: first == null ? null : MovePhoto(first, size: 44, radius: 4),
                    onTap: () => ProtoActions.session(c, s),
                  );
                }),
            ],
          ),
        ),
        if (m.freeNote != null) Padding(padding: const EdgeInsets.fromLTRB(_A.pad, 10, _A.pad, 0), child: Text(m.freeNote!, style: mr(13, FontWeight.w600, _A.muted))),
        if (m.favorites.isNotEmpty) ...[
          _Section('ev.body.favorites'.tr()),
          SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: _A.pad),
              itemCount: m.favorites.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (c, i) => InkWell(
                onTap: () => ProtoActions.exercise(c, m.favorites[i]),
                child: SizedBox(
                  width: 140,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    MovePhoto(m.favorites[i], size: 140, radius: 4),
                    const SizedBox(height: 8),
                    Text(m.favorites[i].name.of(context.locale.languageCode), style: mr(15, FontWeight.w800, _A.text), maxLines: 1),
                  ]),
                ),
              ),
            ),
          ),
        ],
        _Section('ev.body.categories'.tr(),
            sub: 'ev.body.librarySub'.tr(), action: 'ev.body.allExercises'.tr(args: ['${m.exerciseCount}']), onAction: () => ProtoActions.library(context)),
        for (final c in m.categories) _CategoryRow(c),
      ]),
    );
  }
}

class _GoalTab extends StatelessWidget {
  final String label;
  final bool selected;
  const _GoalTab(this.label, this.selected);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: mr(16, FontWeight.w800, selected ? _A.text : _A.muted)),
          const SizedBox(height: 6),
          Container(height: 3, width: 24, color: selected ? _A.go : Colors.transparent),
        ]),
      );
}

class _ProgramSlab extends StatelessWidget {
  final ProgramItem p;
  const _ProgramSlab(this.p);

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => ProtoActions.program(context, p.program),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_A.pad, 0, _A.pad, 14),
          child: SizedBox(
            height: 210,
            child: Stack(fit: StackFit.expand, children: [
              Photo(p.slot, radius: BorderRadius.circular(4)),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: const LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x000B0B0A), Color(0xE60B0B0A)], stops: [0.35, 1]),
                ),
              ),
              if (p.tag != null)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    color: p.locked ? _A.ground : _A.go,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (p.locked) ...[const Icon(Icons.lock_rounded, size: 12, color: _A.amber), const SizedBox(width: 4)],
                      Text(p.tag!, style: mr(12, FontWeight.w800, p.locked ? _A.text : _A.onGo)),
                    ]),
                  ),
                ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: _display(26), maxLines: 2),
                  const SizedBox(height: 6),
                  Text(p.meta.upperIn(context), style: _label(_A.muted)),
                  if (p.progress > 0) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: p.progress, minHeight: 3, backgroundColor: _A.line, color: _A.go),
                  ],
                ]),
              ),
            ]),
          ),
        ),
      );
}

class _SessionTile extends StatelessWidget {
  final String title;
  final String sub;
  final Widget? leading;
  final bool filled;
  final VoidCallback onTap;
  const _SessionTile({required this.title, required this.sub, this.leading, this.filled = false, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: 196,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: filled ? _A.go : _A.surface, borderRadius: BorderRadius.circular(4)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (leading != null) leading!,
              const Spacer(),
              Text(title, style: mr(15, FontWeight.w800, filled ? _A.onGo : _A.text, height: 1.2), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(sub, style: mr(12, FontWeight.w600, filled ? _A.onGo : _A.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ),
      );
}

/// Kategori: renkli vektör kart yerine stüdyo fotoğrafı + iri ad (tek görsel dil).
class _CategoryRow extends StatelessWidget {
  final CategoryItem c;
  const _CategoryRow(this.c);

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => ProtoActions.library(context, c.category),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: _A.pad),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _A.line))),
          child: Row(children: [
            if (c.sample != null) MovePhoto(c.sample!, size: 64, radius: 4) else const SizedBox(width: 64, height: 64),
            const SizedBox(width: 16),
            Expanded(child: Text(c.label, style: _display(24))),
            Text('${c.count}', style: mr(22, FontWeight.w800, _A.muted, tabular: true)),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_rounded, color: _A.text),
          ]),
        ),
      );
}

