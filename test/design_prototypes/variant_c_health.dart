import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/today/today_state.dart';
import 'package:breathe_flow/features/body/domain/journey.dart';
import 'package:breathe_flow/features/body/ui/body_labels.dart';
import 'package:breathe_flow/features/body/ui/journey_widgets.dart' show phaseColor;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'proto_common.dart';
import 'proto_data.dart';

/// C — Modern Health ("ölçülü hareket").
///
/// Fikir: Evenly'nin başka kimsede olmayan verisi (yolculuk fazları, kontrol
/// testi ölçümleri, haftalık seans) ekranın iskeleti olur. Tek yüzey üstünde
/// ince çizgiyle ayrılmış modüller (kart yığını yok), sekmeli rakamlar,
/// küçük kare görseller, Material 3 menü. Renk = anlam: yeşil eylem/ilerleme,
/// mavi kamera, amber yalnız Mind; Premium renk değil, ikon.
abstract final class _C {
  static const ground = Color(0xFF121415);
  static const surface = Color(0xFF1A1D1F);
  static const line = Color(0xFF2A2F32);
  static const text = Color(0xFFECEFF0);
  static const muted = Color(0xFFA2ABB0);
  static const move = Color(0xFF8FC1A1);
  static const onMove = Color(0xFF102018);
  static const coach = Color(0xFF9DB8E0);
  static const breath = Color(0xFFD9A66C);
  static const pad = 20.0;
}

TextStyle _num(double s, {Color c = _C.text}) => mr(s, FontWeight.w700, c, height: 1.05, tabular: true);
TextStyle _t(double s, {FontWeight w = FontWeight.w700, Color c = _C.text}) => mr(s, w, c, height: 1.3);
TextStyle _meta({Color c = _C.muted}) => mr(13, FontWeight.w600, c, height: 1.35);

class _Module extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;
  final Widget child;
  final bool first;
  const _Module(this.title, {this.trailing, this.onTrailing, required this.child, this.first = false});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(border: first ? null : const Border(top: BorderSide(color: _C.line))),
        padding: const EdgeInsets.fromLTRB(_C.pad, 18, _C.pad, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(title, style: _t(15, c: _C.muted, w: FontWeight.w700))),
            if (trailing != null)
              InkWell(onTap: onTrailing, child: Padding(padding: const EdgeInsets.all(4), child: Text(trailing!, style: _t(14, c: _C.move)))),
          ]),
          const SizedBox(height: 14),
          child,
        ]),
      );
}

class _Primary extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData icon;
  const _Primary(this.label, this.onTap, {this.icon = Icons.play_arrow_rounded});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 52,
        child: FilledButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 20),
          label: Text(label, style: mr(15, FontWeight.w700, _C.onMove)),
          style: FilledButton.styleFrom(backgroundColor: _C.move, foregroundColor: _C.onMove, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        ),
      );
}

class _Secondary extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _Secondary(this.icon, this.tooltip, this.onTap);

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 52,
        height: 52,
        child: IconButton(
          tooltip: tooltip,
          onPressed: onTap,
          style: IconButton.styleFrom(backgroundColor: _C.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: _C.line))),
          icon: Icon(icon, color: _C.text),
        ),
      );
}

/// Material 3 gezinme çubuğu (platform deseni), marka renkleriyle.
class _Nav extends StatelessWidget {
  final int index;
  const _Nav(this.index);

  @override
  Widget build(BuildContext context) => NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: _C.surface,
          indicatorColor: (index == 2 ? _C.breath : _C.move).withValues(alpha: 0.22),
          labelTextStyle: WidgetStateProperty.resolveWith((s) => mr(12, s.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600, s.contains(WidgetState.selected) ? _C.text : _C.muted)),
          iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? _C.text : _C.muted)),
        ),
        child: NavigationBar(
          height: 72,
          selectedIndex: index,
          destinations: [
            for (var i = 0; i < navItems.length; i++) NavigationDestination(icon: Icon(navItems[i].$1), selectedIcon: Icon(navItems[i].$2), label: navLabel(i)),
          ],
        ),
      );
}

class _AppBar extends StatelessWidget {
  final String title;
  final String? sub;
  final bool premium;
  final bool profile;
  const _AppBar(this.title, {this.sub, required this.premium, this.profile = true});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(_C.pad, 12, 8, 10),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: mr(26, FontWeight.w800, _C.text, spacing: -0.4)),
              if (sub != null) Text(sub!, style: _meta()),
            ]),
          ),
          if (!premium)
            IconButton(
              tooltip: 'ev.tag.premium'.tr(),
              onPressed: () => ProtoActions.premium(context),
              icon: const Icon(Icons.workspace_premium_outlined, color: _C.text),
            ),
          if (profile) IconButton(tooltip: 'ev.nav.profile'.tr(), onPressed: () {}, icon: const Icon(Icons.account_circle_outlined, color: _C.text)),
        ]),
      );
}

Widget _shell(int tab, Widget body) => Scaffold(backgroundColor: _C.ground, body: body, bottomNavigationBar: _Nav(tab));

// ─────────────────────────── BUGÜN ───────────────────────────

class TodayC extends StatelessWidget {
  const TodayC({super.key});

  @override
  Widget build(BuildContext context) {
    final m = todayModel(context);
    final top = MediaQuery.of(context).padding.top;
    return _shell(
      0,
      ListView(padding: EdgeInsets.only(top: top, bottom: 24), children: [
        _AppBar(m.greeting, sub: m.date, premium: m.premium),
        if (m.main == TodayMain.onboarding) const _Setup() else if (m.journey != null) ...[
          _JourneyModule(m.journey!),
          _NextModule(m),
          if (m.measures.isNotEmpty) _MeasureModule(m),
        ],
        if (m.onboarded) _WeekModule(m),
        _Module(
          'ev.today.quick'.tr(),
          trailing: m.quickReason,
          child: Column(children: [for (final q in m.quick) _QuickRow(q)]),
        ),
        _Module('ev.today.mindFor'.tr(), child: _MindRow(m.mind)),
      ]),
    );
  }
}

/// İlk açılış: tek modül, fotoğraf küçük, eylem net.
class _Setup extends StatelessWidget {
  const _Setup();

  @override
  Widget build(BuildContext context) => _Module(
        'ev.today.title'.tr(),
        first: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(height: 200, child: Photo(EvenlyAssets.todayHero, radius: BorderRadius.circular(16))),
          const SizedBox(height: 18),
          Text('ev.onb.meetTitle'.tr(), style: _t(24, w: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('ev.today.meetBody'.tr(), style: _t(15, w: FontWeight.w500, c: _C.muted)),
          const SizedBox(height: 18),
          _Primary('ev.onb.start'.tr(), () => ProtoActions.onboarding(context), icon: Icons.arrow_forward_rounded),
        ]),
      );
}

/// Yolculuk şeridi: her hafta bir bölüm, faz rengiyle; bulunulan hafta işaretli.
class _JourneyModule extends StatelessWidget {
  final JourneyNext j;
  const _JourneyModule(this.j);

  @override
  Widget build(BuildContext context) => _Module(
        'ev.journey.title'.tr(),
        first: true,
        trailing: 'ev.journey.mapShort'.tr(),
        onTrailing: () => ProtoActions.journeyMap(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${j.week}', style: _num(44)),
            Padding(padding: const EdgeInsets.only(bottom: 6, left: 4), child: Text('/ ${j.totalWeeks}', style: _num(18, c: _C.muted))),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Text('ev.journey.weeksN'.tr(args: ['']).trim(), style: _meta()),
            ),
            const Spacer(),
            Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(j.phase, style: _t(15, c: j.phaseColor))),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            height: 22,
            child: Row(children: [
              for (var w = 0; w < j.totalWeeks; w++)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(
                      color: w < j.week - 1
                          ? phaseColor(j.phases[w])
                          : (w == j.week - 1 ? phaseColor(j.phases[w]).withValues(alpha: 0.55) : phaseColor(j.phases[w]).withValues(alpha: 0.16)),
                      borderRadius: BorderRadius.circular(3),
                      border: w == j.week - 1 ? Border.all(color: _C.text, width: 1.5) : null,
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 8),
          Row(children: [
            for (final p in JourneyPhase.values.where((p) => j.phases.contains(p))) ...[
              Container(width: 8, height: 8, decoration: BoxDecoration(color: phaseColor(p), borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 5),
              Text('ev.journey.phase.${p.name}'.tr(), style: _meta()),
              const SizedBox(width: 12),
            ],
          ]),
        ]),
      );
}

class _NextModule extends StatelessWidget {
  final TodayModel m;
  const _NextModule(this.m);

  @override
  Widget build(BuildContext context) {
    final j = m.journey!;
    return _Module(
      'ev.journey.next'.tr(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 96, height: 96, child: Photo(j.slot, radius: BorderRadius.circular(14))),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(j.title, style: _t(19, w: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(j.counts, style: _meta()),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.schedule_rounded, size: 16, color: _C.muted),
                const SizedBox(width: 4),
                Text('ev.unit.min'.tr(args: ['${j.minutes}']), style: _t(14, c: _C.text)),
                if (j.coachMoves > 0) ...[
                  const SizedBox(width: 14),
                  const Icon(Icons.videocam_outlined, size: 16, color: _C.coach),
                  const SizedBox(width: 4),
                  Text('${j.coachMoves}', style: _t(14, c: _C.coach)),
                ],
              ]),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        _Primary('ev.common.previewStart'.tr(), () => ProtoActions.journey(context)),
      ]),
    );
  }
}

/// Kontrol testi: ilk → son ölçüm ve fark. Evenly'nin imza verisi.
class _MeasureModule extends StatelessWidget {
  final TodayModel m;
  const _MeasureModule(this.m);

  @override
  Widget build(BuildContext context) => _Module(
        'ev.journey.checkpoint'.tr(),
        child: Column(children: [
          for (final x in m.measures)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(children: [
                Expanded(child: Text(x.label, style: _t(15, w: FontWeight.w600))),
                Text('${x.from}', style: _num(16, c: _C.muted)),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Icon(Icons.arrow_forward_rounded, size: 14, color: _C.muted)),
                SizedBox(width: 74, child: Text(x.toLabel, style: _num(16), textAlign: TextAlign.right)),
                const SizedBox(width: 12),
                Container(
                  width: 52,
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  decoration: BoxDecoration(color: _C.move.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6)),
                  child: Text('+${x.to - x.from}', style: _num(13, c: _C.move), textAlign: TextAlign.center),
                ),
              ]),
            ),
          if (m.coachText != null) ...[
            const SizedBox(height: 8),
            Text(m.coachText!, style: _meta()),
          ],
        ]),
      );
}

class _WeekModule extends StatelessWidget {
  final TodayModel m;
  const _WeekModule(this.m);

  @override
  Widget build(BuildContext context) => _Module(
        'ev.today.weekGoal'.tr(args: ['${m.weekCount}', '${m.weekGoal}']),
        child: Row(children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Column(children: [
                Container(
                  height: 36,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: m.weekDays[i] ? _C.move : _C.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: i == m.todayIndex ? Border.all(color: _C.move, width: 1.5) : null,
                  ),
                ),
                const SizedBox(height: 6),
                Text(m.dayLetters[i], style: _meta(c: i == m.todayIndex ? _C.text : _C.muted)),
              ]),
            ),
        ]),
      );
}

class _QuickRow extends StatelessWidget {
  final QuickItem q;
  const _QuickRow(this.q);

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => ProtoActions.quick(context, q.program),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            SizedBox(width: 56, height: 56, child: Photo(q.slot, radius: BorderRadius.circular(12))),
            const SizedBox(width: 14),
            Expanded(child: Text(q.name, style: _t(16, w: FontWeight.w700))),
            Text('ev.unit.min'.tr(args: ['${q.minutes}']), style: _num(14, c: _C.muted)),
            const SizedBox(width: 10),
            const Icon(Icons.play_circle_outline_rounded, color: _C.move, size: 28),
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
        child: Row(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: _C.breath.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
            child: Icon(p.icon, color: _C.breath),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.title, style: _t(16, w: FontWeight.w700)),
              Text(p.detail, style: _meta()),
            ]),
          ),
          const Icon(Icons.play_circle_outline_rounded, color: _C.breath, size: 28),
        ]),
      );
}

// ─────────────────────────── BODY ───────────────────────────

class BodyC extends StatelessWidget {
  const BodyC({super.key});

  @override
  Widget build(BuildContext context) {
    final m = bodyModel(context);
    final top = MediaQuery.of(context).padding.top;
    final lang = context.locale.languageCode;
    return _shell(
      1,
      ListView(padding: EdgeInsets.only(top: top, bottom: 24), children: [
        _AppBar('ev.nav.body'.tr(), sub: 'ev.body.title'.tr(), premium: m.premium, profile: false),
        Padding(
          padding: const EdgeInsets.fromLTRB(_C.pad, 4, _C.pad, 16),
          child: InkWell(
            onTap: () => ProtoActions.search(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: _C.surface, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const Icon(Icons.search_rounded, color: _C.muted, size: 22),
                const SizedBox(width: 10),
                Text('ev.lib.search'.tr(), style: _t(15, w: FontWeight.w500, c: _C.muted)),
              ]),
            ),
          ),
        ),
        if (!m.onboarded)
          _Module(
            'ev.onb.meetTitle'.tr(),
            child: Row(children: [
              Expanded(child: Text('ev.onb.meetSub'.tr(), style: _t(15, w: FontWeight.w500, c: _C.muted))),
              const SizedBox(width: 12),
              _Secondary(Icons.arrow_forward_rounded, 'ev.onb.start'.tr(), () => ProtoActions.onboarding(context)),
            ]),
          ),
        _Module(
          '${'ev.body.morePrograms'.tr()} · ${m.programs.length}',
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (m.onJourney) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text('ev.body.moreSub'.tr(), style: _meta())),
            SizedBox(
              height: 36,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                _Seg('ev.common.all'.tr(), m.goal == null),
                for (final g in m.goalOrder) _Seg(g.label, m.goal == g),
              ]),
            ),
            const SizedBox(height: 8),
            for (final p in m.programs) _ProgramRow(p),
          ]),
        ),
        _Module(
          'ev.custom.section'.tr(),
          trailing: 'ev.custom.create'.tr(),
          onTrailing: () => ProtoActions.createSession(context),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (m.sessions.isEmpty)
              Row(children: [
                Expanded(child: Text('ev.custom.createSub'.tr(), style: _t(15, w: FontWeight.w500, c: _C.muted))),
                _Secondary(Icons.add_rounded, 'ev.custom.create'.tr(), () => ProtoActions.createSession(context)),
              ]),
            for (final s in m.sessions)
              Builder(builder: (c) {
                final (sum, first) = customSummary(c, s);
                return InkWell(
                  onTap: () => ProtoActions.session(c, s),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      if (first != null) MovePhoto(first, size: 56, radius: 12),
                      const SizedBox(width: 14),
                      Expanded(child: Text(s.name, style: _t(16), maxLines: 2)),
                      Text(sum, style: _meta()),
                    ]),
                  ),
                );
              }),
            if (m.freeNote != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(m.freeNote!, style: _meta())),
          ]),
        ),
        if (m.favorites.isNotEmpty)
          _Module(
            'ev.body.favorites'.tr(),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final e in m.favorites)
                InkWell(
                  onTap: () => ProtoActions.exercise(context, e),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
                    decoration: BoxDecoration(color: _C.surface, borderRadius: BorderRadius.circular(12)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      MovePhoto(e, size: 40, radius: 9),
                      const SizedBox(width: 10),
                      Text(e.name.of(lang), style: _t(14)),
                    ]),
                  ),
                ),
            ]),
          ),
        _Module(
          'ev.body.categories'.tr(),
          trailing: 'ev.body.allExercises'.tr(args: ['${m.exerciseCount}']),
          onTrailing: () => ProtoActions.library(context),
          child: Column(children: [
            for (var i = 0; i < m.categories.length; i += 2)
              Row(children: [
                Expanded(child: _CatCell(m.categories[i])),
                const SizedBox(width: 10),
                Expanded(child: i + 1 < m.categories.length ? _CatCell(m.categories[i + 1]) : const SizedBox()),
              ]),
          ]),
        ),
      ]),
    );
  }
}

class _Seg extends StatelessWidget {
  final String label;
  final bool selected;
  const _Seg(this.label, this.selected);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _C.text : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? _C.text : _C.line),
          ),
          child: Text(label, style: _t(13, c: selected ? _C.ground : _C.muted)),
        ),
      );
}

class _ProgramRow extends StatelessWidget {
  final ProgramItem p;
  const _ProgramRow(this.p);

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => ProtoActions.program(context, p.program),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            SizedBox(width: 72, height: 72, child: Photo(p.slot, radius: BorderRadius.circular(14))),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: _t(16), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(p.meta, style: _meta()),
                if (p.progress > 0) ...[
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: p.progress, minHeight: 4, color: _C.move, backgroundColor: _C.line, borderRadius: BorderRadius.circular(2)),
                ],
              ]),
            ),
            if (p.tag != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: p.locked ? _C.muted : _C.move.withValues(alpha: 0.6))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (p.locked) ...[const Icon(Icons.lock_outline_rounded, size: 12, color: _C.muted), const SizedBox(width: 3)],
                  Text(p.tag!, style: _t(12, c: p.locked ? _C.muted : _C.move)),
                ]),
              ),
          ]),
        ),
      );
}

class _CatCell extends StatelessWidget {
  final CategoryItem c;
  const _CatCell(this.c);

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => ProtoActions.library(context, c.category),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: _C.surface, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            if (c.sample != null) MovePhoto(c.sample!, size: 44, radius: 10),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.label, style: _t(15), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${c.count}', style: _num(13, c: _C.muted)),
              ]),
            ),
          ]),
        ),
      );
}
