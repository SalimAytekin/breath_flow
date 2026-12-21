import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/today/today_state.dart';
import 'package:breathe_flow/features/body/ui/body_labels.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'proto_common.dart';
import 'proto_data.dart';

/// B — Calm Wellness.
///
/// Fikir: antrenman bir bakım ritüeli. Ortalanmış, nefes alan kompozisyon;
/// yumuşak tonal yüzeyler (kenar çizgisi yok), büyük yarıçaplar, kemer
/// biçimli fotoğraf pencereleri, cümle düzeni (hiç büyük harf yok), tek
/// karakter: Evenly maskotu. Butonlar hap; birincil dolu, ikincil yazı.
abstract final class _B {
  static const ground = Color(0xFF1B1714);
  static const ground2 = Color(0xFF231D19);
  static const tone = Color(0xFF2A231E); // tonal yüzey
  static const toneMove = Color(0xFF223028);
  static const toneBreath = Color(0xFF33281D);
  static const text = Color(0xFFF2EADF);
  static const muted = Color(0xFFBDB2A4);
  static const move = Color(0xFF8FC1A1);
  static const onMove = Color(0xFF13211A);
  static const breath = Color(0xFFD9A66C);
  static const pad = 24.0;
}

TextStyle _h(double s, {Color c = _B.text}) => mr(s, FontWeight.w700, c, height: 1.2, spacing: -0.2);
TextStyle _body(double s, {Color c = _B.muted}) => mr(s, FontWeight.w500, c, height: 1.55);

class _Pill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  const _Pill(this.label, this.onTap, {this.icon});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 54,
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(backgroundColor: _B.move, foregroundColor: _B.onMove, shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 28)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
            Text(label, style: mr(16, FontWeight.w700, _B.onMove)),
          ]),
        ),
      );
}

class _Link extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _Link(this.label, this.onTap);

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        child: Text(label, style: mr(15, FontWeight.w700, _B.move)),
      );
}

class _Header extends StatelessWidget {
  final String title;
  final String? sub;
  final String? action;
  final VoidCallback? onAction;
  const _Header(this.title, {this.sub, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(_B.pad, 44, _B.pad, 16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: _h(21)),
              if (sub != null) ...[const SizedBox(height: 4), Text(sub!, style: _body(14))],
            ]),
          ),
          if (action != null) _Link(action!, onAction ?? () {}),
        ]),
      );
}

/// Yüzen hap menü: etkin sekme ikon + ad, diğerleri yalnız ikon (ad erişilebilirlikte).
class _Nav extends StatelessWidget {
  final int index;
  const _Nav(this.index);

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.of(context).padding.bottom),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: _B.tone,
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 8))],
          ),
          child: Row(children: [
            for (var i = 0; i < navItems.length; i++)
              Expanded(
                flex: i == index ? 2 : 1,
                child: Semantics(
                  selected: i == index,
                  button: true,
                  label: navLabel(i),
                  excludeSemantics: true,
                  child: Center(
                    child: i == index
                        ? Container(
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(color: (i == 2 ? _B.breath : _B.move).withValues(alpha: 0.2), borderRadius: BorderRadius.circular(23)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(navItems[i].$2, color: i == 2 ? _B.breath : _B.move, size: 22),
                              const SizedBox(width: 8),
                              Text(navLabel(i), style: mr(14, FontWeight.w700, _B.text)),
                            ]),
                          )
                        : Icon(navItems[i].$1, color: _B.muted, size: 24),
                  ),
                ),
              ),
          ]),
        ),
      );
}

Widget _shell(int tab, Widget body) => Scaffold(
      backgroundColor: _B.ground,
      extendBody: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_B.ground2, _B.ground]),
        ),
        child: body,
      ),
      bottomNavigationBar: _Nav(tab),
    );

class _TopRow extends StatelessWidget {
  final bool premium;
  final bool profile;
  const _TopRow({required this.premium, this.profile = true});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(_B.pad, 8, 12, 0),
        child: Row(children: [
          Image.asset('assets/evenly/brand/mark.png', width: 28, height: 28, errorBuilder: (_, __, ___) => const SizedBox(width: 28)),
          const Spacer(),
          if (!premium)
            TextButton.icon(
              onPressed: () => ProtoActions.premium(context),
              icon: const Icon(Icons.auto_awesome_outlined, size: 18, color: _B.breath),
              label: Text('ev.tag.premium'.tr(), style: mr(14, FontWeight.w700, _B.text)),
            ),
          if (profile)
            IconButton(onPressed: () {}, tooltip: 'ev.nav.profile'.tr(), icon: const Icon(Icons.person_outline_rounded, color: _B.text)),
        ]),
      );
}

// ─────────────────────────── BUGÜN ───────────────────────────

class TodayB extends StatelessWidget {
  const TodayB({super.key});

  @override
  Widget build(BuildContext context) {
    final m = todayModel(context);
    final top = MediaQuery.of(context).padding.top;
    return _shell(
      0,
      ListView(padding: EdgeInsets.only(top: top, bottom: 120), children: [
        _TopRow(premium: m.premium),
        const SizedBox(height: 20),
        Center(child: Text(m.greeting, style: _h(32), textAlign: TextAlign.center)),
        const SizedBox(height: 6),
        Center(child: Text(m.date, style: _body(15))),
        if (m.onboarded) ...[
          const SizedBox(height: 16),
          _WeekDots(m),
        ],
        const SizedBox(height: 28),
        if (m.main == TodayMain.onboarding) const _FirstWelcome() else if (m.journey != null) _JourneyPanel(m),
        if (m.coachText != null) _CoachNote(m.coachText!),
        _Header('ev.today.quick'.tr(), sub: m.quickReason),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _B.pad),
          child: LayoutBuilder(
            builder: (_, box) => Wrap(spacing: 14, runSpacing: 18, children: [for (final q in m.quick.take(4)) _QuickTile(q, width: (box.maxWidth - 14) / 2)]),
          ),
        ),
        _Header('ev.today.mindFor'.tr()),
        _MindPanel(m.mind),
      ]),
    );
  }
}

class _WeekDots extends StatelessWidget {
  final TodayModel m;
  const _WeekDots(this.m);

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'ev.today.weekGoal'.tr(args: ['${m.weekCount}', '${m.weekGoal}']),
        excludeSemantics: true,
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < 7; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 5),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: m.weekDays[i] ? _B.move : (i == m.todayIndex ? _B.text.withValues(alpha: 0.7) : _B.tone),
                ),
              ),
          ]),
          const SizedBox(height: 8),
          Text('ev.today.weekGoal'.tr(args: ['${m.weekCount}', '${m.weekGoal}']), style: _body(13)),
        ]),
      );
}

/// İlk açılış: tek karakter (Evenly), tek cümle, tek eylem.
class _FirstWelcome extends StatelessWidget {
  const _FirstWelcome();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: _B.pad),
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        decoration: BoxDecoration(color: _B.toneMove, borderRadius: BorderRadius.circular(36)),
        child: Column(children: [
          Container(
            width: 168,
            height: 168,
            decoration: BoxDecoration(color: _B.move.withValues(alpha: 0.16), shape: BoxShape.circle),
            child: ClipOval(child: Photo(EvenlyAssets.coach(CoachPose.hello))),
          ),
          const SizedBox(height: 22),
          Text('ev.onb.meetTitle'.tr(), style: _h(26), textAlign: TextAlign.center),
          const SizedBox(height: 10),
          Text('ev.today.meetBody'.tr(), style: _body(16), textAlign: TextAlign.center),
          const SizedBox(height: 22),
          _Pill('ev.onb.start'.tr(), () => ProtoActions.onboarding(context)),
          const SizedBox(height: 14),
          Text('ev.brand.tagline'.tr(), style: _body(13, c: _B.move), textAlign: TextAlign.center),
        ]),
      );
}

/// Kemer biçimli fotoğraf penceresi + ortalanmış seans.
class _JourneyPanel extends StatelessWidget {
  final TodayModel m;
  const _JourneyPanel(this.m);

  @override
  Widget build(BuildContext context) {
    final j = m.journey!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: _B.pad),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(color: _B.tone, borderRadius: BorderRadius.circular(36)),
      child: Column(children: [
        SizedBox(
          height: 250,
          width: double.infinity,
          child: Photo(j.slot, radius: const BorderRadius.vertical(top: Radius.circular(140), bottom: Radius.circular(24))),
        ),
        const SizedBox(height: 20),
        Text('${'ev.journey.weekN'.tr(args: ['${j.week}'])} · ${j.phase}', style: _body(14, c: j.phaseColor)),
        const SizedBox(height: 6),
        Text(j.title, style: _h(25), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('${'ev.unit.min'.tr(args: ['${j.minutes}'])} · ${j.counts}', style: _body(14), textAlign: TextAlign.center),
        if (j.coachMoves > 0) ...[
          const SizedBox(height: 6),
          Text('ev.today.coachTag'.tr(), style: _body(13, c: const Color(0xFF9DB8E0))),
        ],
        const SizedBox(height: 18),
        _Pill('ev.common.previewStart'.tr(), () => ProtoActions.journey(context), icon: Icons.play_arrow_rounded),
        const SizedBox(height: 4),
        _Link('ev.journey.map'.tr(), () => ProtoActions.journeyMap(context)),
        // Yolculuk ilerlemesi: ince, yumuşak.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: j.fraction, minHeight: 6, backgroundColor: _B.ground, color: _B.move.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 6),
            Text('ev.journey.weekProgress'.tr(args: ['${j.week}', '${j.totalWeeks}']), style: _body(12)),
          ]),
        ),
      ]),
    );
  }
}

class _CoachNote extends StatelessWidget {
  final String text;
  const _CoachNote(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(_B.pad, 18, _B.pad, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 44, height: 44, child: ClipOval(child: Photo(EvenlyAssets.coach(CoachPose.avatar)))),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                color: _B.toneMove,
                borderRadius: BorderRadius.only(topRight: Radius.circular(22), bottomLeft: Radius.circular(22), bottomRight: Radius.circular(22), topLeft: Radius.circular(6)),
              ),
              child: Text(text, style: _body(15, c: _B.text)),
            ),
          ),
        ]),
      );
}

class _QuickTile extends StatelessWidget {
  final QuickItem q;
  final double width;
  const _QuickTile(this.q, {required this.width});

  @override
  Widget build(BuildContext context) {
    final w = width;
    return InkWell(
      onTap: () => ProtoActions.quick(context, q.program),
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        width: w,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(height: w, width: w, child: Photo(q.slot, radius: BorderRadius.circular(28))),
          const SizedBox(height: 10),
          Text(q.name, style: mr(16, FontWeight.w700, _B.text), maxLines: 2, overflow: TextOverflow.ellipsis),
          Text('ev.unit.min'.tr(args: ['${q.minutes}']), style: _body(13)),
        ]),
      ),
    );
  }
}

class _MindPanel extends StatelessWidget {
  final MindPick p;
  const _MindPanel(this.p);

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => ProtoActions.mind(context, p.need),
        borderRadius: BorderRadius.circular(32),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: _B.pad),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: _B.toneBreath, borderRadius: BorderRadius.circular(32)),
          child: Row(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: _B.breath.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: Icon(p.icon, color: _B.breath),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.title, style: _h(18)),
                const SizedBox(height: 2),
                Text(p.detail, style: _body(14)),
              ]),
            ),
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(color: _B.breath, shape: BoxShape.circle),
              child: const Icon(Icons.play_arrow_rounded, color: _B.ground, size: 28),
            ),
          ]),
        ),
      );
}

// ─────────────────────────── BODY ───────────────────────────

class BodyB extends StatelessWidget {
  const BodyB({super.key});

  @override
  Widget build(BuildContext context) {
    final m = bodyModel(context);
    final top = MediaQuery.of(context).padding.top;
    final lang = context.locale.languageCode;
    return _shell(
      1,
      ListView(padding: EdgeInsets.only(top: top, bottom: 120), children: [
        _TopRow(premium: m.premium, profile: false),
        Padding(
          padding: const EdgeInsets.fromLTRB(_B.pad, 12, _B.pad, 0),
          child: Text('ev.body.title'.tr(), style: _h(30)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(_B.pad, 18, _B.pad, 0),
          child: InkWell(
            onTap: () => ProtoActions.search(context),
            borderRadius: BorderRadius.circular(28),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(color: _B.tone, borderRadius: BorderRadius.circular(28)),
              child: Row(children: [
                const Icon(Icons.search_rounded, color: _B.muted),
                const SizedBox(width: 12),
                Text('ev.lib.search'.tr(), style: _body(16)),
              ]),
            ),
          ),
        ),
        if (!m.onboarded)
          Padding(
            padding: const EdgeInsets.fromLTRB(_B.pad, 18, _B.pad, 0),
            child: InkWell(
              onTap: () => ProtoActions.onboarding(context),
              borderRadius: BorderRadius.circular(28),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: _B.toneMove, borderRadius: BorderRadius.circular(28)),
                child: Row(children: [
                  SizedBox(width: 52, height: 52, child: ClipOval(child: Photo(EvenlyAssets.coach(CoachPose.avatar)))),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('ev.onb.meetTitle'.tr(), style: _h(17)),
                      Text('ev.onb.meetSub'.tr(), style: _body(13)),
                    ]),
                  ),
                  const Icon(Icons.arrow_forward_rounded, color: _B.move),
                ]),
              ),
            ),
          ),
        _Header('ev.body.morePrograms'.tr(), sub: m.onJourney ? 'ev.body.moreSub'.tr() : null),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: _B.pad),
            children: [
              _SoftChip('ev.common.all'.tr(), m.goal == null),
              for (final g in m.goalOrder) _SoftChip(g.label, m.goal == g),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final p in m.programs.take(5)) _ProgramRow(p),
        if (m.programs.length > 5) Center(child: _Link('${'ev.common.all'.tr()} (${m.programs.length})', () {})),
        _Header('ev.custom.section'.tr()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _B.pad),
          child: Column(children: [
            for (final s in m.sessions)
              Builder(builder: (c) {
                final (sum, first) = customSummary(c, s);
                return _SoftRow(
                  leading: first == null ? null : MovePhoto(first, size: 52, radius: 26),
                  title: s.name,
                  sub: sum,
                  onTap: () => ProtoActions.session(c, s),
                );
              }),
            _SoftRow(
              leading: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: _B.move.withValues(alpha: 0.18), shape: BoxShape.circle),
                child: const Icon(Icons.add_rounded, color: _B.move),
              ),
              title: 'ev.custom.create'.tr(),
              sub: 'ev.custom.createSub'.tr(),
              onTap: () => ProtoActions.createSession(context),
              tone: _B.toneMove,
            ),
            if (m.freeNote != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(m.freeNote!, style: _body(13))),
          ]),
        ),
        if (m.favorites.isNotEmpty) ...[
          _Header('ev.body.favorites'.tr()),
          SizedBox(
            height: 128,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: _B.pad),
              children: [
                for (final e in m.favorites)
                  Padding(
                    padding: const EdgeInsets.only(right: 18),
                    child: InkWell(
                      onTap: () => ProtoActions.exercise(context, e),
                      child: Column(children: [
                        MovePhoto(e, size: 88, radius: 44),
                        const SizedBox(height: 8),
                        Text(e.name.of(lang), style: mr(14, FontWeight.w600, _B.text)),
                      ]),
                    ),
                  ),
              ],
            ),
          ),
        ],
        _Header('ev.body.categories'.tr(), sub: 'ev.body.librarySub'.tr(), action: 'ev.body.allExercises'.tr(args: ['${m.exerciseCount}']), onAction: () => ProtoActions.library(context)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _B.pad),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [for (final c in m.categories) _CategoryTile(c)],
          ),
        ),
      ]),
    );
  }
}

class _SoftChip extends StatelessWidget {
  final String label;
  final bool selected;
  const _SoftChip(this.label, this.selected);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: selected ? _B.move.withValues(alpha: 0.22) : _B.tone, borderRadius: BorderRadius.circular(22)),
          child: Text(label, style: mr(14, FontWeight.w600, selected ? _B.text : _B.muted)),
        ),
      );
}

class _ProgramRow extends StatelessWidget {
  final ProgramItem p;
  const _ProgramRow(this.p);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(_B.pad, 0, _B.pad, 12),
        child: InkWell(
          onTap: () => ProtoActions.program(context, p.program),
          borderRadius: BorderRadius.circular(28),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: _B.tone, borderRadius: BorderRadius.circular(28)),
            child: Row(children: [
              SizedBox(width: 104, height: 104, child: Photo(p.slot, radius: BorderRadius.circular(22))),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (p.tag != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: (p.locked ? _B.breath : _B.move).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (p.locked) ...[const Icon(Icons.lock_rounded, size: 12, color: _B.breath), const SizedBox(width: 4)],
                        Text(p.tag!, style: mr(12, FontWeight.w700, p.locked ? _B.breath : _B.move)),
                      ]),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(p.name, style: _h(17), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(p.meta, style: _body(13)),
                ]),
              ),
              const SizedBox(width: 6),
            ]),
          ),
        ),
      );
}

class _SoftRow extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final Color tone;
  const _SoftRow({this.leading, required this.title, required this.sub, required this.onTap, this.tone = _B.tone});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(28)),
            child: Row(children: [
              if (leading != null) ...[leading!, const SizedBox(width: 14)],
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: mr(16, FontWeight.w700, _B.text), maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(sub, style: _body(13), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: _B.muted),
            ]),
          ),
        ),
      );
}

/// Kategori: fotoğrafsız, tek çizgi ikonlu yumuşak karo (görsel dil çakışması yok).
class _CategoryTile extends StatelessWidget {
  final CategoryItem c;
  const _CategoryTile(this.c);

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => ProtoActions.library(context, c.category),
        borderRadius: BorderRadius.circular(26),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: _B.tone, borderRadius: BorderRadius.circular(26)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: _B.move.withValues(alpha: 0.16), shape: BoxShape.circle),
              child: Icon(c.icon, color: _B.move, size: 20),
            ),
            const Spacer(),
            Text(c.label, style: _h(16)),
            Text('ev.unit.moves'.tr(args: ['${c.count}']), style: _body(13)),
          ]),
        ),
      );
}
