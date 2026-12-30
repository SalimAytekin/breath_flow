import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../evenly/access/body_v2_access.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/widgets/word_text.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart' show Equipment;
import '../domain/session_builder.dart' show BlockKind, BuiltSession;
import '../domain/session_maker.dart';
import '../domain/session_options.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'body_onboarding_screen.dart';
import 'focus/region_figure.dart';
import 'make_session_data.dart';
import 'make_session_widgets.dart';
import 'session_preview_screen.dart';

/// Body'nin dört girişi (K-52): ne çalışılacağı, süre ve ekipman seçilir; seans ortak
/// önizlemede açılır. Seçim sessizce değiştirilmez: karşılanamayan bölge nedeni ve gerçekten
/// işe yarayan seçenekleriyle gösterilir.
class MakeSessionScreen extends StatefulWidget {
  final MakerMode mode;
  const MakeSessionScreen({super.key, required this.mode});

  /// Dört modun tek giriş kapısı ([BodyV2Access.canStart]).
  static void open(BuildContext context, MakerMode mode) {
    if (!BodyV2Access.canStart(mode, premium: isPremium(context))) return showEvenlyPremium(context, source: 'make_${mode.name}');
    Navigator.of(context).push(EvPageRoute(builder: (_) => MakeSessionScreen(mode: mode)));
  }

  @override
  State<MakeSessionScreen> createState() => _MakeSessionScreenState();
}

class _MakeSessionScreenState extends State<MakeSessionScreen> {
  late final MakeDraft _d = MakeDraft.of(context, widget.mode);
  final _issue = GlobalKey();

  /// Seçilenler. Esnemede yalnız gerçekten dolan süreler sunulur; seçili süre onlardan biri
  /// değilse en yakını geçer.
  MakeRequest _request(BodyProfile p) {
    final q = _d.request(p);
    if (q.mode != MakerMode.mobility || !p.onboardingDone) return q;
    return q.copyWith(minutes: makerFor(context, q).minuteChoices.reduce((a, b) => (b - q.minutes).abs() < (a - q.minutes).abs() ? b : a));
  }

  void _set(VoidCallback f) {
    HapticFeedback.selectionClick();
    setState(f);
  }

  void _toggle(BodyRegion r) {
    final on = _d.regions.contains(r);
    if (!on && _d.regions.length >= MakeRequest.maxRegions) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text('ev.make.max'.tr())));
      return;
    }
    _set(() {
      on ? _d.regions.remove(r) : _d.regions.add(r);
      _d.partial.remove(r);
      // Ortak arka omuz çalışması sırtla birlikte seçilir.
      if (r == BodyRegion.back) _d.partial.remove(BodyRegion.shoulders);
    });
  }

  Future<void> _gear(MakeRequest q) async {
    final to = await showMakeGearSheet(context, q);
    if (to == null || !mounted) return;
    final profile = context.read<BodyProfile>();
    // Alet yalnız bu seansta değişir. Profilin hiç sormadığı destekler ve dambıl sayısı hatırlanır.
    if (profile.dumbbellCount == null && to.equipment.contains(Equipment.dumbbell)) {
      await profile.setDumbbellKind(count: to.dumbbells, range: profile.dumbbellRange);
    }
    // Sorulup işaretlenmeyen destek "yok" demektir; Yolculuk da buna uyar.
    await profile.setSupports(to.supports, asked: {for (final s in HomeSupport.values) if (s.usefulIn(to.use, to.equipment)) s});
    if (!mounted) return;
    setState(() {
      final usual = {...profile.equipment}..remove(Equipment.none), now = {...to.equipment}..remove(Equipment.none);
      _d.equipment = now.length == usual.length && now.containsAll(usual) ? null : to.equipment;
      _d.dumbbells = to.dumbbells == (profile.dumbbellCount ?? 1) ? null : to.dumbbells;
      _d
        ..use = to.use
        ..plain = to.plain
        ..towel = to.towel
        ..partial.clear(); // başka aletle katkıyı başka hareket verir: yeniden sorulur
    });
  }

  /// Seansı hazırlar. Profil yoksa önce kurulum açılır; seçim burada durur.
  Future<void> _prepare() async {
    final nav = Navigator.of(context), profile = context.read<BodyProfile>();
    if (!profile.onboardingDone) {
      await nav.push(EvPageRoute(builder: (_) => const BodyOnboardingScreen(returnAfter: true)));
      if (!mounted || !profile.onboardingDone) return;
    }
    final q = _request(profile);
    if (makeSession(context, q).session == null) {
      setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final at = _issue.currentContext;
        if (at != null) Scrollable.ensureVisible(at, alignment: 0.3, duration: evReduceMotion(at) ? Duration.zero : const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
      });
      return;
    }
    final started = await nav.push<bool>(EvPageRoute(builder: (_) => SessionPreviewScreen.made(request: q, swaps: _d.swapsFor(q))));
    if (started != true || !mounted) return;
    // Antrenman başladı: bittiğinde Body'ye dönülür, taslak kapanır.
    MakeDraft.clear(context, widget.mode);
    nav.removeRoute(ModalRoute.of(context)!);
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode, profile = context.watch<BodyProfile>();
    context.watch<BodyProgress>();
    final q = _request(profile), photo = mode != MakerMode.region, picked = photo || _d.regions.isNotEmpty;
    return ContentGate(
      builder: (content) {
        final maker = makerFor(context, q);
        // Profil kurulmadan kişiye uygunluk söylenmez; seçim yine incelenir.
        final made = profile.onboardingDone && picked ? maker.make() : null;
        final s = made?.session;
        final body = [
          _head(mode),
          switch (mode) {
            MakerMode.region => _regions(content, maker, made, known: profile.onboardingDone),
            MakerMode.full => _notices(made),
            MakerMode.cardio => _cardio(profile, made),
            MakerMode.mobility => _areas(made),
          },
          _duration(q, maker, made, known: profile.onboardingDone),
          _gearRow(q),
        ];
        return EvPage(
          title: photo ? '' : mode.label,
          behindBar: photo,
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (s != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    [_summary(s), if (onlyFit(maker)) 'ev.make.single.why'.tr()].join('\n'),
                    style: GlassType.soft,
                    textAlign: TextAlign.center,
                  ),
                ),
              EvButton((picked ? 'ev.make.prepare' : 'ev.make.pick').tr(), onPressed: picked ? _prepare : null),
            ],
          ),
          child: ListView(padding: const EdgeInsets.only(bottom: 28), children: body),
        );
      },
    );
  }

  static Widget _page(Widget child, {double top = 0}) => Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);

  Widget _head(MakerMode mode) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mode != MakerMode.region) Text(mode.label, style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
        Semantics(header: true, child: WordText('ev.make.head.${mode.name}'.tr(), style: GlassType.greeting)),
        const SizedBox(height: 4),
        Text('ev.make.sub.${mode.name}'.tr(), style: GlassType.body),
      ],
    );
    if (mode == MakerMode.region) return _page(text, top: 8);
    final h = EvSceneHeader.fit(context, share: 0.32, max: 300);
    return EvSceneHeader(mode.photo.path, height: h, alignment: mode.photo.focal, child: text);
  }

  Widget _label(String text) => Semantics(header: true, child: Text(text, style: GlassType.strong(16)));

  /// Tek hareketlik seans adıyla yazılır: "Yerde dambıl presi · 3 set · yaklaşık 9 dk".
  String _summary(BuiltSession s) {
    final main = s.block(BlockKind.main);
    if (_d.regions.isEmpty || main.length != 1) return '${minutesLabel(s.totalMinutes)} · ${sessionCountsLabel(sessionCounts(s))}';
    return 'ev.make.single.line'.tr(args: [main.single.exercise.name.of(evLang(context)), '${main.single.sets}', '${s.totalMinutes}']);
  }

  // ───────────── Bölgesel ─────────────

  Widget _regions(BodyContent content, SessionMaker maker, MadeSession? made, {required bool known}) {
    final now = DateTime.now(), log = context.read<BodyProgress>().exerciseLog, open = maker.selectable;
    final recent = <BodyRegion, RegionWork>{};
    for (final w in recentRegionWork(log, content.exercises, now)) {
      recent.putIfAbsent(w.region, () => w);
    }
    final idle = _d.regions.isEmpty && known ? longestIdleRegion(log, content.exercises, now, open) : null;
    String? note(BodyRegion r) => known && !open.contains(r) ? (maker.helpersOf(r).isEmpty ? 'ev.make.tileNone' : 'ev.make.tilePart').tr() : (recent[r] == null ? null : regionWorkLabel(context, recent[r]!, short: true));
    final same = made?.issues.where((i) => i.kind == MakerIssueKind.sameMove).firstOrNull;
    final none = [...?made?.issues.where((i) => i.kind == MakerIssueKind.noMove)];
    final figure = RegionFigure.fits(context);
    final tiles = MakeTiles(
      children: [
        for (final r in BodyRegion.values)
          MakeTile(
            figure: BodyFigure.region(r),
            title: r.label,
            note: note(r),
            warn: known && !open.contains(r),
            selected: _d.regions.contains(r),
            onTap: () => _toggle(r),
          ),
      ],
    );
    final rest = _page(
      top: figure ? 4 : 18,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (idle != null) ...[
            GlassPanel(
              tone: GlassTone.dark,
              padding: EdgeInsets.zero,
              child: GlassRow(
                leading: figure ? const Icon(Icons.history_rounded, color: GlassColors.mintText, size: 26) : GlassThumb(radius: 14, child: BodyFigure.region(idle.region)),
                title: idle.region.label,
                subtitle: 'ev.make.idle'.tr(args: [dayLabel(context, idle.at)]),
                trailing: const Icon(Icons.add_circle_outline_rounded, color: GlassColors.mintText, size: 26),
                onTap: () => _toggle(idle.region),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (!figure) tiles,
          if (_d.regions.isNotEmpty) ...[
            const SizedBox(height: 14),
            GlassPanel(
              tone: GlassTone.dark,
              padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
              child: Column(
                children: [
                  for (final (i, r) in _d.regions.indexed) ...[
                    if (i > 0) const Padding(padding: EdgeInsets.only(right: 10), child: Divider(height: 1, color: Color(0x1FEDF7F0))),
                    _picked(
                      maker,
                      r,
                      recent[r],
                      none.where((x) => x.regions.contains(r)).firstOrNull,
                      key: none.firstOrNull?.regions.first == r ? _issue : null,
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (same != null) Padding(key: _issue, padding: const EdgeInsets.only(top: 16), child: _issueNotice(same, maker.q, 'ev.make.sameMove'.tr())),
        ],
      ),
    );
    if (!figure) return rest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegionFigure(
          selected: _d.regions,
          warn: known ? {for (final r in BodyRegion.values) if (!open.contains(r)) r} : const {},
          onTap: _toggle,
          plain: (_) => _page(tiles, top: 14),
        ),
        rest,
      ],
    );
  }

  Widget _picked(SessionMaker maker, BodyRegion r, RegionWork? recent, MakerIssue? none, {Key? key}) => Padding(
    key: key,
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              WordText(r.label, style: GlassType.strong(16)),
              Text(r.muscles, style: GlassType.soft),
              if (recent != null) Text(regionWorkLabel(context, recent), style: GlassType.soft.copyWith(color: GlassColors.mintText)),
              if (maker.helped.contains(r)) Text(r.partialLabel, style: GlassType.soft.copyWith(color: GlassColors.amber)),
              if (none != null) ...[
                const SizedBox(height: 8),
                _issueNotice(none, maker.q, 'ev.make.none.${none.reason.name}'.tr(args: [r.label])),
                const SizedBox(height: 6),
              ],
            ],
          ),
        ),
        IconButton(tooltip: r.removeLabel, icon: const Icon(Icons.close_rounded, color: GlassColors.textSoft, size: 22), onPressed: () => _toggle(r)),
      ],
    ),
  );

  /// Sorunun metni ve denenmiş çözümleri: alet eklemek, süre ya da bir bölgeyi çıkarmak.
  /// Yardımcı katkı ancak burada açıklanıp kabul edilirse seansa girer.
  Widget _issueNotice(MakerIssue i, MakeRequest q, String text) {
    final gear = i.of(const [MakerFixKind.gear, MakerFixKind.support, MakerFixKind.pair]).map((f) => f.gearLabel).toSet();
    final part = i.of(const [MakerFixKind.partial]).firstOrNull;
    final front = i.kind == MakerIssueKind.noMove && i.regions.contains(BodyRegion.shoulders) && q.regions.contains(BodyRegion.chest);
    final more = [
      if (gear.isNotEmpty) 'ev.make.helps'.tr(args: [gear.join(', ')]),
      if (part != null) partialWhy(part, evLang(context)),
      if (front) 'ev.make.part.front'.tr(),
    ];
    return MakeNotice(
      text,
      more: more.isEmpty ? null : more.join('\n'),
      actions: [
        if (i.of(const [MakerFixKind.auto]).isNotEmpty) _autoAction,
        if (part != null) (partialAccept(part), () => _accept(part)),
        for (final f in i.of(const [MakerFixKind.minutes])) ('ev.make.pickMinutes'.tr(args: [minutesLabel(f.to.minutes)]), () => _set(() => _d.minutes = f.to.minutes)),
        if (gear.isNotEmpty) ('ev.make.changeGear'.tr(), () => _gear(q)),
        for (final f in i.of(const [MakerFixKind.remove])) (f.region!.removeLabel, () => _toggle(f.region!)),
      ],
    );
  }

  /// Yardımcı katkı kabul edilir. Düğme kısa seansı göstermeyi söylüyorsa seans da açılır.
  void _accept(MakerFix part) {
    _set(() => _d.partial.add(part.region!));
    if (part.region == BodyRegion.shoulders) _prepare();
  }

  (String, VoidCallback) get _autoAction => ('ev.make.useAuto'.tr(), () => _set(() => _d.use = GearUse.auto));

  // ───────────── Tüm vücut, kondisyon, esneme ─────────────

  /// Eksik yönün çözümü: araç tercihini açmak ya da alet eklemek.
  Widget _missing(MakerNote n, MakeRequest q) {
    final gear = n.fixes.map((f) => f.gearLabel).where((l) => l.isNotEmpty).toSet();
    return MakeNotice(
      'ev.make.missing.${n.missing!.name}'.tr(),
      more: gear.isEmpty ? null : 'ev.make.helps'.tr(args: [gear.join(', ')]),
      warn: false,
      actions: [
        if (n.fixes.any((f) => f.kind == MakerFixKind.auto)) _autoAction,
        if (gear.isNotEmpty) ('ev.make.changeGear'.tr(), () => _gear(q)),
      ],
    );
  }

  Widget _notices(MadeSession? made) {
    final i = made?.issues.firstOrNull;
    final text = switch (i?.kind) {
      MakerIssueKind.halfBody => (i!.noLegs ? 'ev.make.half.legs' : 'ev.make.half.upper').tr(),
      MakerIssueKind.empty => 'ev.make.empty'.tr(),
      _ => null,
    };
    return _page(
      top: 14,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (text != null) Padding(key: _issue, padding: EdgeInsets.zero, child: _issueNotice(i!, made!.request, text)),
          for (final n in made?.notes ?? const <MakerNote>[])
            if (n.kind == MakerNoteKind.missing)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _missing(n, made!.request),
              ),
        ],
      ),
    );
  }

  Widget _cardio(BodyProfile profile, MadeSession? made) {
    final always = MakeDraft.alwaysNoJump(profile), on = always || _d.noJump;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _notices(made),
        _page(
          GlassPanel(
            padding: const EdgeInsets.fromLTRB(18, 6, 16, 6),
            child: Column(
              children: [
                for (final t in Tempo.values)
                  EvSheetOption(
                    title: t.label,
                    subtitle: t.hint,
                    selected: _d.tempo == t,
                    trailing: _d.tempo == t ? null : const Icon(Icons.radio_button_off_rounded, color: GlassColors.textSoft, size: 24),
                    onTap: () => _set(() => _d.tempo = t),
                  ),
              ],
            ),
          ),
        ),
        _page(
          top: 12,
          GlassPanel(
            padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
            child: MergeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ev.make.noJump'.tr(), style: EvenlyText.bodyStrong),
                        Text((always ? 'ev.make.noJumpAlways' : 'ev.make.noJumpSub').tr(), style: GlassType.soft),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(value: on, onChanged: always ? null : (v) => _set(() => _d.noJump = v)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _areas(MadeSession? made) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _notices(made),
      _page(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MakeTile(title: StretchArea.whole.label, selected: _d.area == StretchArea.whole, onTap: () => _set(() => _d.area = StretchArea.whole)),
            const SizedBox(height: 10),
            MakeTiles(
              children: [
                for (final a in StretchArea.values)
                  if (a != StretchArea.whole) MakeTile(figure: BodyFigure.stretch(a), title: a.label, selected: _d.area == a, onTap: () => _set(() => _d.area = a)),
              ],
            ),
          ],
        ),
      ),
    ],
  );

  // ───────────── Süre ve ekipman ─────────────

  Widget _duration(MakeRequest q, SessionMaker maker, MadeSession? made, {required bool known}) {
    final options = known ? maker.minuteChoices : (q.mode == MakerMode.mobility ? MakeRequest.stretchMinutes : MakeRequest.minuteOptions);
    final short = made?.issues.where((i) => i.kind == MakerIssueKind.tooShort).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _page(_label('ev.make.duration'.tr()), top: 26),
        const SizedBox(height: 10),
        GlassChoiceRail<int>(
          items: [for (final m in options) (m, minutesLabel(m), null)],
          selected: q.minutes,
          onChanged: (m) => _set(() => _d.minutes = m),
        ),
        if (short != null)
          _page(Padding(key: _issue, padding: EdgeInsets.zero, child: _issueNotice(short, q, 'ev.make.tooShort'.tr(args: [minutesLabel(q.minutes)]))), top: 14)
        else if (q.wantsMoreTime)
          _page(
            top: 14,
            MakeNotice(
              'ev.make.moreTime'.tr(args: [minutesLabel(MakeRequest.roomyMinutes)]),
              warn: false,
              actions: [('ev.make.pickMinutes'.tr(args: [minutesLabel(MakeRequest.roomyMinutes)]), () => _set(() => _d.minutes = MakeRequest.roomyMinutes))],
            ),
          ),
      ],
    );
  }

  Widget _gearRow(MakeRequest q) => _page(
    top: 24,
    GlassPanel(
      padding: EdgeInsets.zero,
      child: GlassRow(
        leading: DecoratedBox(
          decoration: BoxDecoration(color: GlassColors.mint.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.fitness_center_rounded, color: GlassColors.mintText),
        ),
        title: 'ev.make.gear'.tr(),
        subtitle: gearSummary(q),
        onTap: () => _gear(q),
      ),
    ),
  );
}
