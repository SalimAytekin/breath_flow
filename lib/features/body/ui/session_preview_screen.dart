import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../evenly/access/body_v2_access.dart';
import '../../../evenly/access/evenly_access.dart';
import '../../../evenly/access/free_tier.dart';
import '../../../evenly/intro/ev_intros.dart';
import '../../coach/application/coach_support.dart';
import '../domain/prep_set.dart';
import '../domain/session_options.dart';
import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/energy.dart';
import '../domain/body_models.dart';
import '../domain/custom_session.dart';
import '../domain/session_builder.dart';
import '../domain/session_maker.dart';
import '../domain/set_tracking.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'custom_session_widgets.dart';
import 'load_sheet.dart';
import 'make_session_data.dart';
import 'make_session_widgets.dart' show MakeNotice;
import '../data/body_content.dart' show loadedGear;
import '../domain/journey_v2/clinical_rules.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/readiness.dart';
import '../domain/journey_v2/screening.dart';
import '../domain/journey_v2/swap.dart';
import 'journey_v2_widgets.dart';
import 'journey_widgets.dart' show dayFocusImage;
import 'session_player_screen.dart';
import 'set_entry.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Seans önizleme: süre seçimi (kısa / standart / uzun), uyarlama bilgisi ve
/// hareket listesi. Süre etikete yazılmaz, kurulan seanstan hesaplanır.
class SessionPreviewScreen extends StatefulWidget {
  final Program? program;
  final int sessionIndex;

  /// Body'de seçilen tek seans (K-52) ve burada yapılan değişiklikler; liste taslağındır.
  final MakeRequest? request;
  final MakeSwaps swaps;
  const SessionPreviewScreen({super.key, required Program this.program, required this.sessionIndex}) : request = null, swaps = const [];

  /// Hedef Yolculuğu'nun sıradaki seansı.
  const SessionPreviewScreen.journey({super.key}) : program = null, sessionIndex = 0, request = null, swaps = const [];

  /// Antrenman başlayınca true ile kapanır.
  const SessionPreviewScreen.made({super.key, required MakeRequest this.request, required this.swaps}) : program = null, sessionIndex = 0;

  bool get isJourney => program == null && request == null;

  @override
  State<SessionPreviewScreen> createState() => _SessionPreviewScreenState();
}

class _SessionPreviewScreenState extends State<SessionPreviewScreen> {
  SessionLength _length = SessionLength.standard;

  // ── V2 yolculuk: günün uyarlaması ve bugünlük değişiklikler ──
  Readiness _today = Readiness.normal;

  /// (yuva ya da hareket id, yeni hareket id; null = bugün atla)
  final List<(String, String?)> _ops = [];

  /// Düzenleniyor: süre, bugünkü durum, hareket değiştirme ve ağırlık düğmeleri görünür.
  bool _editing = false;

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _edit() {
    setState(() => _editing = !_editing);
    if (!_scroll.hasClients) return;
    evReduceMotion(context) ? _scroll.jumpTo(0) : _scroll.animateTo(0, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  // Önizlemeden geri çıkışta artık Premium teklifi gösterilmez (UX V2 §4):
  // teklif ilk başarılı tam antrenman sonucundan sonra bir kez açılır
  // (bkz. IntroPaywall.maybeShowAfterSession).

  Readiness _todayFor(SessionLength l) => _today.copyWith(minutes: lengthMinutes(context.read<BodyProfile>().minutes, l));

  List<SwapOption> _alternatives(JourneySession s, String from, Readiness today, {bool afterDiscomfort = false}) {
    final progress = context.read<BodyProgress>();
    return journeyEngineV2(context).alternatives(
      journeyUserOf(context.read<BodyProfile>()),
      progress.journeyHistory(),
      s,
      progress.journeyIndex,
      from,
      today: today,
      afterDiscomfort: afterDiscomfort,
    );
  }

  String? _idAt(JourneySession s, String key) {
    for (final i in s.info) {
      if (i.slot == key) return i.exerciseId;
    }
    return s.built.items.any((i) => i.exercise.id == key) ? key : null;
  }

  JourneySession _v2For(SessionLength l) {
    final today = _todayFor(l);
    var s = buildJourneyV2(context, today: today);
    for (final (key, to) in _ops) {
      final from = _idAt(s, key);
      if (from == null) continue;
      if (to == null) {
        s = removeFromSession(s, from);
        continue;
      }
      final o = _alternatives(s, from, today).where((x) => x.exercise.id == to).firstOrNull;
      if (o != null) s = applySwap(s, from, o, limitSeconds: (today.minutes ?? 0) * 60 + ClinicalRules.durationGraceSeconds);
    }
    return s;
  }

  Future<void> _swap(JourneySession s, BuiltItem it) async {
    final progress = context.read<BodyProgress>();
    final options = _alternatives(s, it.exercise.id, _todayFor(_length));
    final c = await showSwapSheet(context, from: it.exercise, options: options, currentDose: _dose(it));
    if (c == null || !mounted) return;
    final key = s.infoFor(it.exercise.id)?.slot ?? it.exercise.id;
    if (c.reset) {
      await progress.setExercisePrefs(resetPrefs(DateTime.now()));
      setState(_ops.clear);
      return;
    }
    if (c.skip) {
      setState(() => _ops.add((key, null)));
      return;
    }
    final o = c.option!;
    if (c.scope != SwapScope.today) {
      await progress.setExercisePrefs(prefsAfterSwap(progress.exercisePrefs, it.exercise, o.exercise, c.scope, DateTime.now()));
    }
    setState(() => _ops.add((key, o.exercise.id)));
  }

  Future<void> _swapMade(SessionMaker maker, BuiltSession s, BuiltItem it) async {
    final options = maker.alternatives(s, it.exercise.id);
    final c = await showSwapSheet(context, from: it.exercise, options: options, persist: false, canSkip: false, currentDose: _dose(it));
    final to = c?.option?.exercise.id;
    if (to != null && mounted) setState(() => widget.swaps.add((it.exercise.id, to)));
  }

  /// Bu önizlemeden kaydedilen seans ve o anki içeriği.
  String? _savedId, _savedItems;

  static String _content(CustomSession c) => jsonEncode([for (final i in c.items) i.toJson(), c.rules?.toJson()]);

  /// Ekrandaki seans Seanslarım'da duruyorsa o kayıt.
  CustomSession? _savedAs(BuiltSession s) {
    final c = _savedId == null ? null : context.watch<BodyProgress>().customSession(_savedId!);
    return c != null && _savedItems == _content(CustomSession.built(s, id: c.id, name: c.name, at: c.updatedAt, rules: widget.request)) ? c : null;
  }

  /// Seansı ısınması, dozu ve dinlenmesiyle saklar; performans kaydı üretmez. Kaydettikten sonra
  /// hareket değiştirildiyse aynı kayıt yenilenir, elle düzenlenmişse ona dokunulmaz.
  Future<void> _keep(BuiltSession s, String lang) async {
    final progress = context.read<BodyProgress>();
    final old = _savedId == null ? null : progress.customSession(_savedId!);
    final same = old != null && _content(old) == _savedItems;
    if (!same) {
      if (!canCreateCustomSession(context)) return showEvenlyPremium(context, source: 'custom_session');
      if (customSessionsFull(context)) return;
    }
    final now = DateTime.now();
    final c = CustomSession.built(s, id: same ? old.id : 'c${now.millisecondsSinceEpoch}', name: s.title.of(lang), at: now, rules: widget.request);
    setState(() {
      _savedId = c.id;
      _savedItems = _content(c);
    });
    await progress.saveCustomSession(c);
    AnalyticsService.instance.logEvent('custom_session_saved', {'items': c.items.length, 'start': 0});
    if (mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('ev.make.saved'.tr())));
  }

  /// "Geçen sefer: 10 kg × 12 · 12 · 9".
  static String? _lastTime(BodyProgress progress, String id, String lang) {
    final last = progress.lastResult(id);
    final text = last == null ? null : resultsLabel(last, lang);
    return text == null ? null : 'ev.player.lastTime'.tr(args: [text]);
  }

  static String _dose(BuiltItem it) => it.sets > 1 ? '${it.sets} × ${dosageLabel(it.dosage)}' : dosageLabel(it.dosage);

  Future<void> _start(BuiltSession s, JourneySession? js, {required bool camera}) async {
    final nav = Navigator.of(context);
    if (!await SessionPlayerScreen.beforeStart(context, s) || !mounted) return;
    final profile = context.read<BodyProfile>();
    // Hakkı biten kişinin kamera seçimi silinmez: hak yenilenince yine kamerayla açılır.
    final chose = SessionPlayerScreen.coachAvailable(s) && context.read<CoachAccess>().canStart(isPremium(context));
    final coach = camera && await SessionPlayerScreen.wantsCoach(context, s);
    if (chose) unawaited(profile.setCamera(coach));
    nav.pushReplacement(
      EvPageRoute(
        builder:
            (_) => SessionPlayerScreen(
              session: s,
              coach: coach,
              journey: js,
              made: widget.request,
              lowEnergy: js != null && _today.energy == Energy.low,
            ),
      ),
      result: widget.request == null ? null : true,
    );
  }

  /// "Kamerayla başla": hak yoksa antrenman kamerasız başlatılmaz, ne zaman yenileneceği söylenir.
  Future<void> _startWithCamera(BuiltSession s, JourneySession? js) async {
    final access = context.read<CoachAccess>();
    if (access.canStart(isPremium(context))) return _start(s, js, camera: true);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(coachNextFreeText(context, access.nextFreeAt))));
  }

  /// Havlu hareketin parçasıysa baştan yazılır; evde olduğu varsayılmaz. "Yok" cevabı saklanır ve geri alınabilir.
  List<Widget> _towelNote(BuiltSession s, String lang) {
    final profile = context.watch<BodyProfile>(), home = profile.supports;
    final moves = {for (final i in s.items) if (SupportRules.supportOf(i.exercise) == HomeSupport.towel) i.exercise.name.of(lang)};
    final denied = profile.noSupports.contains(HomeSupport.towel);
    if (denied ? profile.equipment.any(loadedGear.contains) : moves.isEmpty) return const [];
    return [
      const SizedBox(height: 14),
      MakeNotice(
        denied ? 'ev.journey.towel.without'.tr() : 'ev.journey.towel.needs'.tr(args: [moves.join(', ')]),
        warn: false,
        actions: [
          if (denied)
            ('ev.journey.towel.have'.tr(), () => profile.setSupports({...home, HomeSupport.towel}))
          else if (!home.contains(HomeSupport.towel))
            ('ev.journey.towel.none'.tr(), () => profile.setSupports(home, asked: const {HomeSupport.towel})),
        ],
      ),
    ];
  }

  /// Seçilen seansta söylenmesi gerekenler: ne lazım, neden kısa, ne eksik kaldı.
  List<Widget> _madeNotes(SessionMaker maker, MadeSession m, BuiltSession s, String lang) {
    final needs = needsOfSession(s, m.request, lang), minutes = minutesLabel(m.request.minutes);
    return [
      const SizedBox(height: 14),
      if (needs.isNotEmpty) SessionNote('ev.make.needs'.tr(args: [needs.join(', ')]), icon: Icons.fitness_center_rounded),
      for (final n in m.notes)
        SessionNote(switch (n.kind) {
          MakerNoteKind.short => onlyFit(maker) ? 'ev.make.single.why'.tr() : 'ev.make.note.short'.tr(args: [minutes]),
          MakerNoteKind.enough => 'ev.make.note.enough'.tr(args: [minutes]),
          MakerNoteKind.week => 'ev.make.note.week'.tr(args: [minutes]),
          MakerNoteKind.rearDelts => 'ev.make.note.rearDelts'.tr(),
          MakerNoteKind.sideDelts => 'ev.make.note.sideDelts'.tr(),
          MakerNoteKind.carry => 'ev.make.note.carry'.tr(),
          MakerNoteKind.partial => 'ev.make.part.note.${n.region!.name}'.tr(args: [n.moves.map((e) => e.name.of(lang)).join(', ')]),
          MakerNoteKind.missing => 'ev.make.missing.${n.missing!.name}'.tr(),
        }),
    ];
  }

  static Widget _heading(String text) =>
      Padding(padding: const EdgeInsets.only(top: 24, bottom: 4), child: Semantics(header: true, child: Text(text, style: GlassType.section)));

  /// Hareketin altındaki tek satır: değişiklik ve yapılış; geçen sefer ile alet yalnız düzenlerken.
  String? _note(BuiltItem it, JourneySession? js, BodyProgress progress, String lang) {
    final q = widget.request, cue = styleCue(it.exercise, it.dosage.style);
    if (q != null) return _editing ? _madeInfo(it, q, lang) : cue;
    if (it.adaptedFrom case final from?) return 'ev.plan.adaptedFrom'.tr(args: [from.name.of(lang)]);
    return switch (js?.infoFor(it.exercise.id)?.levelChange ?? 0) {
      > 0 => 'ev.v2.levelUp'.tr(),
      < 0 => 'ev.v2.levelDown'.tr(),
      _ => cue ?? (_editing && userEndsSet(it) ? _lastTime(progress, it.exercise.id, lang) : null),
    };
  }

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final p = widget.program, q = widget.request, journey = widget.isJourney;
    final progress = context.watch<BodyProgress>();
    final v2 = journey && progress.journeyIsV2;
    // Tek seans da kişisel planın sağlık kontrolüne uyar.
    final screening = parseScreening(progress.screening);
    final unscreened = q != null && screening == null, stopped = q != null && (screening?.blocksSessions ?? false);
    final maker = q == null ? null : makerFor(context, q);
    final made = q == null ? null : makeSession(context, q, widget.swaps);
    if (made != null && made.session == null) {
      // Ayarlar bu arada değişti: seçime dönülür, nedeni orada yazar.
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? Navigator.of(context).pop() : null);
    }
    final v2Sessions = v2 ? {for (final l in SessionLength.values) l: _v2For(l)} : null;
    final whole = {
      for (final l in SessionLength.values)
        l:
            v2Sessions != null
                ? v2Sessions[l]!.built
                : made != null
                ? (unscreened || stopped ? null : made.session) ?? BuiltSession(title: makeTitleText(q!), items: const [])
                : (p == null ? buildJourneySession(context, length: l) : buildFor(context, p, widget.sessionIndex, length: l, whole: true)),
    };
    // Isınma ve soğumayı kapatan kişinin seansı ana hareketlerle başlar ve biter.
    final profile = context.watch<BodyProfile>();
    final sessions = profile.skipEnds ? {for (final e in whole.entries) e.key: e.value.mainOnly} : whole;
    // Aynı içerik ve dozu veren uzunluklar tek seçenek olur; seçim ve oynatıcı
    // aynı seansı kullanır (UX V2 · D4).
    final choices = distinctLengths(sessions);
    final length = resolveLength(choices, _length);
    final s = sessions[length]!;
    final js = v2Sessions?[length];
    final counts = sessionCounts(s);
    final missing = unscreened || js?.blockedReason == 'screeningMissing', blocked = missing || stopped || js?.blockedReason == 'screening';
    // Hazır programda hedefi yüzde değil, kişinin kendi performansı belirler.
    final goals = {
      if (!journey)
        for (final it in s.block(BlockKind.main)) it.exercise.id: maker?.goalOf(it.exercise) ?? programGoal(context, p!, it.exercise),
    };
    final step = journey ? progress.intensityFor(BodyProgress.journeyId) : 0;
    final plan = journey ? journeyPlan(context) : null;
    final pos = plan == null ? null : journeyPosition(context, plan);
    final premium = context.watch<EvenlyAccess>().isPremium;
    // Ön izleme ücretsiz; kilit yalnız "Başla"da.
    final locked =
        q != null
            ? !BodyV2Access.canStart(q.mode, premium: premium)
            : p == null
            ? !journeySessionOpen(context)
            : !programSessionOpen(context, p);
    final source = q != null ? 'make_${q.mode.name}' : (p == null ? 'journey' : 'program');
    final withCoach = s.items.isNotEmpty && SessionPlayerScreen.coachAvailable(s);
    final coachText = !premium && withCoach ? coachAllowanceText(context, context.watch<CoachAccess>(), false) : null;
    final levelChanges = js == null ? const <ItemInfo>[] : js.info.where((i) => i.levelChange != 0).toList();
    final slot =
        q != null
            ? makePhoto(q)
            : p != null
            ? EvenlyAssets.program(p.id)
            : dayFocusImage(plan!.week[(js?.day ?? pos!.day).clamp(0, plan.week.length - 1)]);
    final eyebrow =
        q != null
            ? (q.mode == MakerMode.region ? q.mode.label : null)
            : p != null
            ? (p.isPlan
                ? 'ev.plan.weekSessionShort'.tr(args: ['${widget.sessionIndex ~/ p.sessionsPerWeek + 1}', '${widget.sessionIndex + 1}'])
                : null)
            : js != null
            ? [
              'ev.journey.weekN'.tr(args: ['${js.week + 1}']),
              'ev.journey.phase.${plan!.phaseAt(js.week).phase.name}'.tr(),
              if (js.deload) 'ev.journey.recovery'.tr(),
            ].join(' · ')
            : [
              'ev.journey.weekN'.tr(args: ['${pos!.week + 1}']),
              'ev.journey.phase.${plan!.phaseAt(pos.week).phase.name}'.tr(),
              if (plan.isRecoveryWeek(pos.week)) 'ev.journey.recovery'.tr(),
            ].join(' · ');
    final open = !blocked;
    final kcalShown = premium || progress.kcalFreeForNext;
    final kcal = EnergyEstimate.display(EnergyEstimate.forItems(s.items, basis: context.watch<BodyProfile>().energyBasis));
    // Kamera kişinin son seçimidir; hiç seçmediyse antrenman kamerasız başlar.
    final camera = withCoach && context.watch<CoachAccess>().canStart(premium) && SessionPlayerScreen.prefersCamera(profile, progress);
    // Ağırlıklı hareketlerin kiloları hazır gelir; hiçbirinin kilosu yoksa başlık bölümün adıdır.
    final moves = s.block(BlockKind.main);
    double? suggested(Exercise e) => js?.infoFor(e.id)?.loadKg ?? goals[e.id]?.loadKg;
    final planned = js != null || made != null;
    final ready = moves.any(
      (i) => tracksLoad(i.exercise) && profile.loadFor(i.exercise, last: progress.lastResult(i.exercise.id), suggested: suggested(i.exercise), planned: planned).kg != null,
    );
    // Isınmasız seans ilk ağır harekette hafif bir setle başlar.
    final prep =
        profile.skipEnds &&
        PrepSet.find(
              moves,
              (e) => profile.loadFor(e, last: progress.lastResult(e.id), suggested: suggested(e), planned: planned).kg,
              owned: profile.dumbbells ?? const [],
              bar: profile.bar,
              trained: profile.experience == Experience.regular,
            ) !=
            null;
    // Ana bölümü olmayan seansta (esneme, mola) bütün hareketler doğrudan listelenir.
    final all = _editing || moves.isEmpty;
    final homeLoads = homeLoadsOf(s, lang);
    final ends = moves.isEmpty ? 0 : whole[length]!.items.length - moves.length;
    final saved = q == null || s.items.isEmpty ? null : _savedAs(s);
    final height = MediaQuery.sizeOf(context).height;
    final photo = (height * 0.40).clamp(250.0, 380.0);
    return EvPage(
      title: q?.mode.label ?? p?.name.of(lang) ?? 'ev.journey.title'.tr(),
      behindBar: true,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (locked)
            EvButton(
              'ev.pay.unlockStart'.tr(),
              icon: Icons.lock_open_rounded,
              onPressed: s.items.isEmpty ? null : () => showEvenlyPremium(context, source: source),
            )
          else
            EvButton(
              (camera ? 'ev.start.goCamera' : 'ev.start.go').tr(),
              icon: camera ? Icons.videocam_rounded : Icons.play_arrow_rounded,
              onPressed: s.items.isEmpty ? null : () => _start(s, js, camera: camera),
            ),
          const SizedBox(height: 2),
          // İkincil eylemler tek satırda. Başlamak için kayıt gerekmez.
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            children: [
              if (!locked && withCoach)
                camera
                    ? EvTextButton('ev.player.noCamera'.tr(), icon: Icons.videocam_off_rounded, onPressed: s.items.isEmpty ? null : () => _start(s, js, camera: false))
                    : EvTextButton('ev.start.withCamera'.tr(), icon: Icons.videocam_rounded, onPressed: s.items.isEmpty ? null : () => _startWithCamera(s, js)),
              // Kaydedilen seans kendi düzenleme ekranında değiştirilir.
              if (saved != null)
                EvTextButton('ev.start.edit'.tr(), icon: Icons.tune_rounded, onPressed: () => openCustomSessionEditor(context, session: saved))
              else if (open && s.items.isNotEmpty) ...[
                EvTextButton((_editing ? 'ev.start.editDone' : 'ev.start.edit').tr(), icon: _editing ? Icons.check_rounded : Icons.tune_rounded, onPressed: _edit),
                if (q != null) EvTextButton('ev.make.save'.tr(), icon: Icons.bookmark_add_outlined, onPressed: () => _keep(s, lang)),
              ],
            ],
          ),
        ],
      ),
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Stack(
            children: [
              EvScene(slot.path, height: photo, alignment: slot.focal),
              Padding(
                padding: EdgeInsets.fromLTRB(GlassSpace.page, photo * 0.62, GlassSpace.page, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (eyebrow != null) Text(eyebrow, style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                    Text(s.title.of(lang), style: GlassType.hero.copyWith(fontSize: 29)),
                    if (open) ...[
                      const SizedBox(height: 6),
                      Text(
                        [
                          if (made != null || !_editing) minutesLabel(s.totalMinutes),
                          // Isınma ve soğumanın sayısı düzenlemezken aşağıdaki satırdadır.
                          all ? sessionCountsLabel(counts) : countText('ev.count.main', counts.mainMoves),
                          if (step != 0) 'ev.player.intensity'.tr(args: ['${step > 0 ? '+' : ''}${step * 10}']),
                          if (kcalShown) 'ev.energy.kcal'.tr(args: ['$kcal']),
                        ].join(' · '),
                        style: GlassType.body,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (locked) ...[
                  const SizedBox(height: 12),
                  SessionNote(
                    p == null ? 'ev.journey.freeUsed'.tr(args: ['${FreeTier.journeySessions}']) : 'ev.plan.lockedPreview'.tr(),
                    icon: Icons.lock_outline_rounded,
                    color: GlassColors.amber,
                  ),
                ],
                if (made != null && open) ..._madeNotes(maker!, made, s, lang),
                if (journey && open) ..._towelNote(s, lang),
                if (made == null && open && homeLoads.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SessionNote('ev.make.needs'.tr(args: [homeLoads.join(', ')]), icon: Icons.home_outlined),
                ],
                if (open && made == null && _editing) ...[
                  const SizedBox(height: 18),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var k = 0; k < choices.length; k++) ...[
                          Expanded(
                            child: _LengthOption(
                              label: lengthChoiceLabel(choices[k], single: choices.length == 1),
                              minutes: choices[k].session.totalMinutes,
                              note:
                                  choices.length == 1
                                      ? 'ev.length.singleNote'.tr()
                                      : switch (choices[k].sameMinutesDiff) {
                                        'sets' => 'ev.length.diffSets'.tr(),
                                        'moves' => 'ev.length.diffMoves'.tr(),
                                        'dosage' => 'ev.length.diffDosage'.tr(),
                                        _ => null,
                                      },
                              selected: length == choices[k].rep,
                              onTap: () => setState(() => _length = choices[k].rep),
                            ),
                          ),
                          if (k != choices.length - 1) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                ],
                if (missing) ...[
                  const SizedBox(height: 18),
                  Text('ev.screen.missing'.tr(), style: GlassType.body.copyWith(fontSize: 16)),
                  const SizedBox(height: 14),
                  EvButton(
                    'ev.screen.start'.tr(),
                    kind: EvButtonKind.secondary,
                    onPressed: () async {
                      final progress = context.read<BodyProgress>();
                      final r = await showScreeningSheet(context);
                      if (r != null) await progress.setScreening(r.name);
                    },
                  ),
                ] else if (blocked) ...[
                  const SizedBox(height: 18),
                  Text('ev.screen.blocked'.tr(), style: GlassType.body.copyWith(fontSize: 16)),
                  const SizedBox(height: 14),
                  EvButton(
                    'ev.screen.cleared'.tr(),
                    kind: EvButtonKind.secondary,
                    onPressed: () => context.read<BodyProgress>().setScreening(ScreeningResult.cleared.name),
                  ),
                ] else if (js != null && _editing) ...[
                  const SizedBox(height: 20),
                  ReadinessRow(today: _today, gear: context.watch<BodyProfile>().equipment, onChanged: (r) => setState(() => _today = r)),
                ],
                if (!blocked) HomeWeightsCard(exercises: s.items.map((i) => i.exercise)),
                if (js != null && !blocked && js.notes.isNotEmpty) ...[const SizedBox(height: 10), JourneyNotesCard(notes: js.notes)],
                // Motor önceki seanslara göre gerçekten basamak değiştirdiyse (yalnız o zaman).
                if (!blocked && levelChanges.isNotEmpty)
                  SessionNote(countText('ev.v2.adaptedSummary', levelChanges.length), icon: Icons.auto_graph_rounded),
                if (s.adaptedCount > 0 || s.removedCount > 0)
                  SessionNote(
                    [
                      if (s.adaptedCount > 0) countText('ev.plan.adaptedCount', s.adaptedCount),
                      if (s.removedCount > 0) countText('ev.plan.removedCount', s.removedCount),
                    ].join(' '),
                    icon: Icons.tune_rounded,
                  ),
                for (final k in all ? BlockKind.values : const [BlockKind.main])
                  if (s.block(k).isNotEmpty) ...[
                    _heading(k == BlockKind.main && ready ? 'ev.start.ready'.tr() : 'ev.block.${k.name}'.tr()),
                    for (final it in s.block(k))
                      ExerciseTile(
                        exercise: it.exercise,
                        camera: false,
                        note: _note(it, js, progress, lang),
                        trailingText: _dose(it),
                        extra:
                            _editing && k == BlockKind.main && tracksLoad(it.exercise)
                                ? PlannedLoadChip(exercise: it.exercise, suggested: suggested(it.exercise), planned: planned)
                                : null,
                        trailing:
                            k != BlockKind.main
                                ? null
                                : !_editing
                                ? (tracksLoad(it.exercise)
                                    ? PlannedLoadChip(exercise: it.exercise, suggested: suggested(it.exercise), planned: planned, plain: true)
                                    : null)
                                : js == null && (maker == null || maker.alternatives(s, it.exercise.id).isEmpty)
                                ? null
                                : IconButton(
                                  tooltip: 'ev.swap.title'.tr(),
                                  icon: const Icon(Icons.swap_horiz_rounded, color: EvenlyColors.text, size: 26),
                                  onPressed: () => js == null ? _swapMade(maker!, s, it) : _swap(js, it),
                                ),
                      ),
                  ],
                // Isınma ve soğuma tek satırdır; istemeyen kapatır, seçim sonraki seanslarda da geçerlidir.
                if (ends > 0) ...[
                  const SizedBox(height: 16),
                  EvSheetOption(
                    icon: Icons.self_improvement_rounded,
                    title: 'ev.start.ends'.tr(),
                    subtitle:
                        profile.skipEnds
                            ? (prep ? 'ev.start.endsPrep' : 'ev.start.endsOff').tr()
                            : [
                              countText('ev.unit.moves', ends),
                              minutesLabel(((whole[length]!.totalSeconds - whole[length]!.mainOnly.totalSeconds) / 60).round().clamp(1, 99)),
                            ].join(' · '),
                    trailing: Switch(value: !profile.skipEnds, onChanged: (on) => profile.setSkipEnds(!on)),
                    onTap: () => profile.setSkipEnds(!profile.skipEnds),
                  ),
                ],
                if (!locked && withCoach) ...[const SizedBox(height: 12), _CameraLine(session: s, allowance: coachText)],
                if (open) ...[const SizedBox(height: 18), if (kcalShown) EnergyNote(kcal: kcal, showValue: false) else const KcalLockedNote()],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Hareketin istediği alet ve destek, varsa yapılış ritmi ve dinlenmesi.
String _madeInfo(BuiltItem it, MakeRequest q, String lang) => [
  ...needsOf(it.exercise, q, lang),
  if (styleCue(it.exercise, it.dosage.style) case final cue?) cue,
  if (it.block == BlockKind.main && it.restSeconds > 0) 'ev.make.rest'.tr(args: ['${it.restSeconds}']),
].join(' · ');

/// Kamera desteği bir kez, seansın tamamı için; hangi hareketler olduğu dokununca açılır.
class _CameraLine extends StatelessWidget {
  final BuiltSession session;
  final String? allowance;
  const _CameraLine({required this.session, this.allowance});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final seen = <String>{};
    final moves = [
      for (final i in session.items)
        if (coachSupportOf(i.exercise) == CoachSupport.available && seen.add(i.exercise.id)) i.exercise,
    ];
    return EvSheetOption(
      icon: Icons.videocam_outlined,
      title: coachMovesLabel(moves.length),
      subtitle: allowance,
      trailing: const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
      onTap:
          () => showEvSheet<void>(
            context,
            title: 'ev.player.cameraMoves'.tr(),
            subtitle: 'ev.player.coachBeta'.tr(),
            builder:
                (c) => SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final e in moves)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              ExerciseThumb(e, width: 76),
                              const SizedBox(width: 14),
                              Expanded(child: WordText(e.name.of(lang), style: GlassType.strong(16))),
                            ],
                          ),
                        ),
                      const SizedBox(height: 6),
                      EvTextButton('ev.player.cameraHelp'.tr(), onPressed: () => EvTabIntros.showCameraHelp(c, moves.firstOrNull)),
                    ],
                  ),
                ),
          ),
    );
  }
}

class _LengthOption extends StatelessWidget {
  final String label;
  final int minutes;
  final String? note;
  final bool selected;
  final VoidCallback onTap;
  const _LengthOption({required this.label, required this.minutes, required this.selected, required this.onTap, this.note});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: GlassPanel(
        tone: selected ? GlassTone.mint : GlassTone.clear,
        radius: 20,
        shadow: false,
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          foregroundDecoration:
              selected ? BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: GlassColors.mint, width: 1.6)) : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(fit: BoxFit.scaleDown, child: Text(minutesLabel(minutes), style: GlassType.strong(19))),
              FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: GlassType.soft.copyWith(color: selected ? GlassColors.mintText : null))),
              if (note != null) ...[const SizedBox(height: 2), Text(note!, style: GlassType.soft, textAlign: TextAlign.center)],
            ],
          ),
        ),
      ),
    );
  }
}
