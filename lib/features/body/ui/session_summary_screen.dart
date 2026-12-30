import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/account/account_gate_screen.dart' show AccountPrompt;
import '../../../evenly/account/guest_mode.dart';
import '../application/first_workout.dart';
import '../../../evenly/access/body_v2_access.dart';
import '../../../evenly/access/evenly_access.dart';
import '../../../evenly/premium/intro_paywall.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/progress/muscle_map.dart' show openRegion;
import '../../../evenly/progress/progress_meadow.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_celebration.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../core/storage/local_owner.dart';
import '../application/body_state.dart';
import '../application/gains.dart' show MilestoneState;
import '../application/session_resume.dart';
import '../data/body_content.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/body_models.dart';
import '../domain/body_regions.dart';
import '../domain/journey_v2/performance.dart';
import '../domain/set_tracking.dart';
import '../domain/strength.dart';
import '../domain/energy.dart';
import '../domain/session_builder.dart';
import '../domain/session_maker.dart' show MakerMode;
import '../domain/coach_messages.dart';
import 'body_common.dart';
import 'body_labels.dart' show elapsedLabel;
import 'coach_message_widgets.dart';
import 'reminder_widgets.dart';
import 'focus/region_figure.dart';
import 'focus/worked_figure.dart';
import 'gains_widgets.dart';
import 'safety_stop_view.dart';
import 'set_entry.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Seans özeti. "Nasıl geçti?" cevabı V1 yolculukta bir sonraki seansın yoğunluğunu
/// ±%10 ayarlar; V2'de hareket bazında kayda yazılır (isteğe bağlı hareket bazında
/// zorluk). Yapılan setler burada düzeltilebilir. Rahatsızlık işareti yalnızca cihazda kalır.
class SessionSummaryScreen extends StatefulWidget {
  final BuiltSession session;
  final int seconds;
  final int workSeconds;
  final int completedItems;
  final int easierSwaps;

  /// V2 yolculuk seansı (hareket bilgisi ve yük önerisi için).
  final JourneySession? journey;

  /// Seans kurucuyla hazırlandıysa modu.
  final MakerMode? make;

  /// Hareket bazında kayıtlar (gerçek tekrar ve ağırlık). Burada düzeltilebilir;
  /// yolculukta zorluk da eklenir.
  final List<ExerciseLog> exerciseLogs;

  /// Seans bu hareketin son setiyle bittiyse kimliği: sonucu özetin başında durur.
  final String? lastSetOf;

  /// Ciddi belirti nedeniyle seans durduruldu: güvenlik mesajı gösterilir.
  final bool stoppedForSafety;

  /// Devam kaydının kimliği (bkz. [ResumePoint.keyOf]).
  final String? resumeKey;

  /// Yarım kalıp devam edilen seansta ilk bölümün geçmiş kaydı: aynı kayıt güncellenir.
  final DateTime? mergeWith;
  const SessionSummaryScreen({
    this.resumeKey,
    this.mergeWith,
    super.key,
    required this.session,
    required this.seconds,
    required this.workSeconds,
    required this.completedItems,
    this.easierSwaps = 0,
    this.journey,
    this.make,
    this.exerciseLogs = const [],
    this.lastSetOf,
    this.stoppedForSafety = false,
  });

  @override
  State<SessionSummaryScreen> createState() => _SessionSummaryScreenState();
}

class _SessionSummaryScreenState extends State<SessionSummaryScreen> {
  /// Ekran açıldığında telefondaki kişi; hesap değişirse sonuç kimseye yazılmaz.
  final int _epoch = LocalOwner.epoch.value;
  bool get _mine => _epoch == LocalOwner.epoch.value;

  Effort? _effort;
  bool _recorded = false;

  // ── Hareket bazında kayıt (V2) ──
  late List<ExerciseLog> _logs = List.of(widget.exerciseLogs);
  final Map<String, ItemEffort> _itemEffort = {};

  static ItemEffort _item(Effort e) => switch (e) {
    Effort.easy => ItemEffort.easy,
    Effort.right => ItemEffort.right,
    Effort.hard => ItemEffort.hard,
  };

  /// Hazır programda ve kurulan seansta "Nasıl geçti?" cevabı hareketlere de yazılır; yolculukta
  /// yarıda bırakılan harekete yazılmaz.
  bool get _program => widget.make != null || (widget.session.programId != null && widget.session.programId != BodyProgress.journeyId);

  /// Genel cevap, hareket bazında seçilmeyenlere uygulanır.
  List<ExerciseLog> _resolved() => [
    for (final l in _logs)
      l.discomfort || (l.offPlan && !_program) ? l : l.copyWith(effort: _itemEffort[l.exerciseId] ?? (_effort == null ? null : _item(_effort!))),
  ];

  Future<void> _saveLogs() async {
    if (_logs.isEmpty || !_mine) return;
    _logs = _resolved();
    final profile = context.read<BodyProfile>(), library = context.read<BodyContent>().exercises;
    await context.read<BodyProgress>().updateExerciseLogs(_logs);
    await profile.learnDumbbells([
      for (final l in _logs)
        if (library[l.exerciseId]?.equipment.contains(Equipment.dumbbell) ?? false) ...l.sets.map((s) => s.kg).whereType<double>(),
    ]);
  }

  /// Yolculuk seansıysa koçun satırı (kayıttan önce, seansın sırasından hesaplanır).
  CoachMessage? _coach;

  /// Bugünden önceki kayıtlar (seans yazılmadan alınır): rekorlar bunlara göre.
  late final List<ExerciseLog> _past = () {
    final keys = {for (final l in widget.exerciseLogs) l.key};
    return context.read<BodyProgress>().exerciseLog.where((l) => !keys.contains(l.key)).toList();
  }();

  /// Bugün çalışan bölgeler; figür kapalıyken ve kas çalışması yoksa boştur. Yarım kalıp sürdürülen
  /// antrenmanın ilk parçası da sayılır.
  late final Worked _worked = () {
    final from = widget.mergeWith;
    final before = from == null ? const <ExerciseLog>[] : _past.where((l) => DateUtils.isSameDay(l.at, from));
    if (!_counts || !FocusAccess.on) return (direct: const <BodyRegion>[], helped: const <BodyRegion>[]);
    return workedRegions([...before, ...widget.exerciseLogs], context.read<BodyContent>().exercises);
  }();

  /// Bu seansla yeni kazanılan rozetler.
  List<MilestoneState> _newBadges = const [];

  bool get _counts => widget.workSeconds >= ResumePoint.minRecordSeconds;

  /// Seans sonuna kadar yapıldı mı (ücretsiz hak ve kalori sayımı için).
  /// Erken bitirilen ya da güvenlik nedeniyle durdurulan seans tamamlanmış sayılmaz.
  bool get _full => !widget.stoppedForSafety && widget.completedItems >= widget.session.items.length;

  /// Bu seansın kalorisi ücretsiz gösterilir mi (kayıttan önce karar verilir,
  /// sonradan kilitlenmez).
  late final bool _kcalShown = context.read<EvenlyAccess>().isPremium || context.read<BodyProgress>().kcalFreeForNext;

  /// Başlık: tam seans, yarım seans ve kayda girmeyen kısa seans ayrı (güvenlik durdurması: [SafetyStopView]).
  String get _titleKey {
    if (!_counts) return 'ev.summary.shortTitle';
    return _full ? 'ev.summary.title' : 'ev.summary.partialTitle';
  }

  /// Bu seans için cihazda gerçekten devam edilebilir bir kayıt var mı
  /// (yalnız anahtarın varlığı yetmez: kayıt [ResumeStore]'da bulunmalı ve bugün geçerli olmalı).
  bool _resumable(BuildContext context) {
    final key = widget.resumeKey;
    if (key == null || widget.stoppedForSafety || _full) return false;
    final run = ResumeStore.instance.runFor(context.read<BodyContent>().exercises, DateTime.now());
    return run != null && run.point.key == key;
  }

  int _kcal(EnergyBasis basis) => EnergyEstimate.display(
    EnergyEstimate.forPerformed(widget.session.items, seconds: widget.seconds, workSeconds: widget.workSeconds, basis: basis),
  );

  /// İlk başarılı tam antrenman sonucu: tanıtım Premium teklifi bu sonuçtan
  /// sonra, "Bitti"ye basınca bir kez (UX V2 §4).
  bool get _paywallEligible =>
      IntroPaywall.qualifies(full: _full, counts: _counts, safetyStop: widget.stoppedForSafety, items: widget.session.items.length);

  /// Misafirin tamamladığı antrenman (hesap önerilir, hakkı sayılır).
  late final bool _guestWorkout = _paywallEligible && GuestMode.isGuest(context) && GuestMode.isWorkout(context, widget.session);

  void _done() {
    final nav = Navigator.of(context);
    nav.pop();
    if (!_paywallEligible) return;
    final offer = _guestWorkout;
    Future.microtask(() {
      if (!nav.mounted) return;
      // Misafire yalnız hesap önerilir (ertelenebilir); Premium teklifi aynı anda çıkmaz.
      offer ? GuestMode.openGate(nav.context, AccountPrompt.firstResult) : IntroPaywall.maybeShow(nav.context);
    });
  }

  @override
  void initState() {
    super.initState();
    // kayıttan ÖNCE hesaplanır
    _kcalShown;
    _past;
    if (_paywallEligible) IntroPaywall.markFirstFullResult();
    if (GuestMode.isWorkout(context, widget.session)) {
      // Seans geçmişe yazılmadan önce: "ilk" olup olmadığı geçmişten anlaşılır.
      FirstWorkout.ended(context.read<BodyProgress>(), full: _full && _counts, seconds: widget.seconds, guest: GuestMode.isGuest(context));
    }
    if (_guestWorkout && BodyV2Access.spends(made: widget.make != null)) GuestMode.record();
    if (_counts) {
      final coach = CoachAfterSessionLine.forSession(context, widget.session.programId, _step);
      // "N. hafta tamam" gibi kutlamalar yalnız tam seansta: yarım seans haftayı kutlatmaz.
      _coach = (coach != null && coach.celebrate && !_full) ? null : coach;
    }
    // Rahatsızlık kaydı seans kısa olsa da tutulur (bir sonraki seansın güvenliği için; yalnızca cihazda).
    if (!_counts && _logs.any((l) => l.discomfort)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_mine) context.read<BodyProgress>().recordExerciseLogs(_logs.where((l) => l.discomfort).toList());
      });
    }
    if (_counts) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!_mine) return;
        final before = milestonesOf(context, listen: false).where((m) => m.done).map((m) => m.m).toSet();
        final progress = context.read<BodyProgress>();
        final at = DateTime.now();
        final record = SessionRecord(
          at: at,
          title: widget.session.title.of(evLang(context)),
          programId: widget.session.programId,
          sessionIndex: _step,
          seconds: widget.seconds,
          exercises: widget.completedItems,
          kcal: _kcal(context.read<BodyProfile>().energyBasis),
          full: _full,
          kcalOpen: _kcalShown,
          make: widget.make,
        );
        if (widget.mergeWith != null) {
          await progress.mergeSession(record, partialAt: widget.mergeWith);
        } else {
          await progress.recordSession(record);
        }
        // Erken bitirildiyse bu kayıt devam bitince güncellenir (iki ayrı seans olmaz).
        if (!_full && !widget.stoppedForSafety && widget.resumeKey != null) {
          await ResumeStore.instance.attachRecord(widget.resumeKey!, widget.mergeWith ?? at);
        }
        _recorded = true;
        FirstWorkout.reportStage(progress);
        if (!mounted) return;
        await _saveLogs();
        if (!mounted) return;
        final fresh = milestonesOf(context, listen: false).where((m) => m.done && !before.contains(m.m)).toList();
        if (fresh.isNotEmpty) setState(() => _newBadges = fresh);
      });
    }
  }

  /// Yolculukta hangi adım bitti; seansın yarısından azı yapıldıysa null (aynı seans yeniden gelir).
  int? get _step => _full ? widget.session.sessionIndex : stepIndex(widget.session, widget.completedItems);

  Future<void> _rate(Effort e) async {
    setState(() => _effort = e);
    if (_recorded && _mine) {
      await context.read<BodyProgress>().updateLastEffort(e);
      if (mounted) await _saveLogs();
    }
  }

  void _replace(ExerciseLog from, ExerciseLog to) {
    final i = _logs.indexWhere((l) => l.key == from.key);
    if (i < 0) return;
    setState(() => _logs[i] = to);
    if (_recorded) _saveLogs();
  }

  void _editSet(ExerciseLog l, int i, SetResult r) => _replace(l, l.withSets(List.of(l.sets)..[i] = r));

  static Dosage _dosageOf(ExerciseLog l, Exercise e) =>
      Dosage(type: l.timed ? DosageType.time : DosageType.reps, amount: l.target, perSide: e.dosage.perSide, secondsPerRep: e.dosage.secondsPerRep, style: l.style);

  List<double> get _owned => context.read<BodyProfile>().dumbbells ?? const [];

  /// Seansın son seti: ardından dinlenme ekranı gelmediği için burada düzeltilir.
  Widget _lastSet(BuildContext context) {
    final i = widget.lastSetOf == null ? -1 : _logs.lastIndexWhere((l) => l.exerciseId == widget.lastSetOf && l.sets.isNotEmpty);
    final ex = i < 0 ? null : context.read<BodyContent>().exercises[_logs[i].exerciseId];
    if (ex == null) return const SizedBox.shrink();
    final l = _logs[i], n = l.sets.length - 1, lang = evLang(context);
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.player.justDone'.tr(args: [ex.name.of(lang), '${n + 1}']), style: GlassType.strong(17)),
          const SizedBox(height: 8),
          SetEntry(exercise: ex, dosage: _dosageOf(l, ex), result: l.sets[n], lang: lang, owned: _owned, onChanged: (r) => _editSet(l, n, r)),
        ],
      ),
    );
  }

  /// Bugün geçilen sayılar: rekor varsa yalnız rekorlar, yoksa geçen seferi geçenler.
  /// Hiçbiri yoksa bir şey yazmaz.
  Widget _wins(BuildContext context) {
    final library = context.read<BodyContent>().exercises, lang = evLang(context);
    final all = sessionWins(_logs, _past, library), record = all.any((w) => w.$2.record);
    final shown = all.where((w) => w.$2.record == record).take(3).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    final color = record ? GlassColors.amber : GlassColors.mintText;
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: _Pop(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(record ? Icons.emoji_events_rounded : Icons.trending_up_rounded, size: 20, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      (!record ? 'ev.summary.win.better' : (shown.length == 1 ? 'ev.summary.win.record' : 'ev.summary.win.records')).tr(),
                      style: GlassType.strong(15).copyWith(color: color),
                    ),
                  ),
                ),
              ],
            ),
            for (final (l, w) in shown)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(library[l.exerciseId]!.name.of(lang), style: GlassType.body.copyWith(fontSize: 16)),
                      Text(
                        w.change == null ? setLabel(w.to, lang, timed: l.timed) : fromToLabel(w.from, w.to, lang, timed: l.timed),
                        style: GlassType.strong(26).copyWith(height: 1.2),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Yapılanlar: her hareketin gerçek setleri. Dokununca düzeltilir; yolculukta
  /// hareketin zorluğu da orada seçilir.
  Widget _did(BuildContext context) {
    final lang = evLang(context);
    final content = context.read<BodyContent>();
    final rows = [
      for (final l in _logs)
        if (!l.discomfort && !l.skipped && content.exercises[l.exerciseId] != null) l,
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text('ev.summary.did'.tr(), style: GlassType.section)),
          const SizedBox(height: 4),
          Text('ev.summary.didSub'.tr(), style: GlassType.body),
          const SizedBox(height: 6),
          for (final l in rows)
            EvSheetOption(
              title: content.exercises[l.exerciseId]!.name.of(lang),
              subtitle: [
                resultsLabel(l, lang) ?? countText('ev.custom.sets', l.setsDone),
                if (l.unverified) 'ev.player.uncounted'.tr(),
              ].join(' · '),
              trailing: const Icon(Icons.edit_outlined, color: GlassColors.textSoft, size: 20),
              onTap: () => _openLog(l.key, content.exercises[l.exerciseId]!),
            ),
        ],
      ),
    );
  }

  Future<void> _openLog(String key, Exercise ex) {
    final lang = evLang(context);
    return showEvSheet<void>(
      context,
      title: ex.name.of(lang),
      builder:
          (c) => StatefulBuilder(
            builder: (c, refresh) {
              final l = _logs.firstWhere((x) => x.key == key);
              final d = _dosageOf(l, ex);
              final effort = _itemEffort[l.exerciseId] ?? (_effort == null ? null : _item(_effort!));
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!l.timed || tracksLoad(ex))
                      for (var i = 0; i < l.sets.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              SizedBox(width: 26, child: Text('${i + 1}', style: GlassType.strong(17).copyWith(color: GlassColors.textSoft))),
                              Expanded(
                                child: SetEntry(
                                  exercise: ex,
                                  dosage: d,
                                  result: l.sets[i],
                                  lang: lang,
                                  owned: _owned,
                                  showSource: true,
                                  onChanged: (r) {
                                    _editSet(l, i, r);
                                    refresh(() {});
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                    if (widget.journey != null && !l.offPlan) ...[
                      const SizedBox(height: 6),
                      Text('ev.summary.itemEffort'.tr(), style: GlassType.body),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final e in ItemEffort.values)
                            EvChip(
                              'ev.effort.${e.name}'.tr(),
                              selected: effort == e,
                              onTap: () {
                                setState(() => _itemEffort[l.exerciseId] = e);
                                refresh(() {});
                                if (_recorded) _saveLogs();
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                    EvButton('ev.result.done'.tr(), onPressed: () => Navigator.of(c).pop()),
                  ],
                ),
              );
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Kayıt (initState) değişmez; yalnız gösterilen ekran ayrıdır.
    if (widget.stoppedForSafety) {
      return SafetyStopView(
        session: widget.session.title.of(evLang(context)),
        facts:
            '${elapsedLabel(widget.seconds)} · ${widget.completedItems} ${(widget.completedItems == 1 ? 'ev.summary.move1' : 'ev.summary.moves').tr()}',
        note: _counts ? null : 'ev.summary.notRecorded'.tr(),
        onDone: _done,
      );
    }
    final kcal = _kcal(context.watch<BodyProfile>().energyBasis);
    final hasProgram = widget.session.programId != null;
    final celebrate = _coach?.celebrate ?? false;
    const page = EdgeInsets.symmetric(horizontal: GlassSpace.page);
    // Kas çalıştıysa ekranı vücut açar, çayır sonuçların altına iner.
    final body = _worked.direct.isNotEmpty && RegionFigure.fits(context);
    final meadow = _counts ? _WeekMeadow(goal: context.watch<BodyProfile>().daysPerWeek, celebrate: celebrate && !body) : null;
    Widget text(List<Widget> children) => Padding(padding: page, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children));
    return EvPage(
      title: '',
      behindBar: _counts,
      bottom: EvButton('ev.summary.done'.tr(), onPressed: _done),
      child: ListView(
        padding: EdgeInsets.only(top: _counts ? MediaQuery.paddingOf(context).top + (body ? 8 : 22) : 24, bottom: 32),
        children: [
          // Yalnız kayda geçen seans bu haftanın sapına yaprak ekler; kutlama yazıyı örtmez.
          if (body)
            Stack(
              children: [
                // Parçacıklar vücudun arkasından açılır.
                if (celebrate)
                  const Positioned.fill(child: IgnorePointer(child: Align(alignment: Alignment(0, -0.62), child: EvCelebration(size: 240, child: SizedBox.shrink())))),
                WorkedFigure(worked: _worked, onTap: (r) => openRegion(context, r, train: false)),
              ],
            )
          else if (meadow != null) ...[meadow, const SizedBox(height: 18)],
          text([
                Text(_titleKey.tr(), style: GlassType.hero.copyWith(fontSize: 30)),
                const SizedBox(height: 4),
                Text(widget.session.title.of(evLang(context)), style: GlassType.body.copyWith(fontSize: 16)),
                if (_worked.direct.isNotEmpty) ...[const SizedBox(height: 14), WorkedText(_worked)],
                const SizedBox(height: 22),
                // Gerçek geçen süre: 1 dakikanın altında saniye, üstünde dakika ve saniye.
                Wrap(
                  spacing: 30,
                  runSpacing: 14,
                  children: [
                    _Fact(elapsedLabel(widget.seconds), 'ev.mind.durationLabel'.tr()),
                    _Fact('${widget.completedItems}', (widget.completedItems == 1 ? 'ev.summary.move1' : 'ev.summary.moves').tr()),
                    if (_kcalShown) _Fact('$kcal', 'ev.summary.kcal'.tr()),
                  ],
                ),
                if (!_counts) ...[const SizedBox(height: 20), Text('ev.summary.notRecorded'.tr(), style: GlassType.body.copyWith(fontSize: 16))],
                if (_coach != null) ...[const SizedBox(height: 20), CoachAfterSessionLine(message: _coach!)],
                if (widget.easierSwaps > 0) ...[
                  const SizedBox(height: 10),
                  Text(countText('ev.summary.easierNote', widget.easierSwaps), style: GlassType.body),
                ],
                _saved(context),
                if (_counts) _wins(context),
                if (_counts) _lastSet(context),
                for (final b in _newBadges.take(3)) _Pop(child: _NewBadge(b)),
          ]),
          if (body && meadow != null) ...[const SizedBox(height: 28), meadow],
          text([
                if (_counts && hasProgram) ..._feeling(context),
                if (_counts) _did(context),
                // Bildirim izni ilk antrenmandan sonra, bir kez sorulur.
                if (_counts) const ReminderOffer(),
                if (_counts) ...[const SizedBox(height: 22), if (_kcalShown) EnergyNote(kcal: kcal, showValue: false) else const KcalLockedNote()],
          ]),
        ],
      ),
    );
  }

  /// Yarım seans: geçmişe ne yazıldı, cihazda ne saklandı (açıkça). "Kaldığın yer
  /// saklanıyor" yalnız devam kaydı gerçekten varsa yazılır.
  Widget _saved(BuildContext context) {
    if (_full || widget.session.items.length < ResumePoint.minItems) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: ResumeStore.instance,
      builder: (context, _) {
        final parts = [if (_counts) 'ev.summary.partialSaved'.tr(), if (_resumable(context)) 'ev.summary.resumeKept'.tr()];
        if (parts.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.bookmark_outline_rounded, color: GlassColors.mintText, size: 22),
              const SizedBox(width: 12),
              Expanded(child: Text(parts.join(' '), style: GlassType.body)),
            ],
          ),
        );
      },
    );
  }

  /// Hazır programda cevap hedefi yüzdeyle değiştirmez: tamamlanan hareket artar, zor gelen
  /// iki kez tamamlanınca artar (K-59). Yalnız esneme, eklem ya da nefesten oluşan seansta doz hep aynıdır.
  String get _effortNote {
    if (!_program) return _effort!.name;
    final repeats = widget.make != null || context.read<BodyContent>().program(widget.session.programId!)?.isPlan == true;
    final grows = repeats && widget.session.block(BlockKind.main).any((it) => !isGuided(it.exercise));
    return !grows ? 'right' : (_effort == Effort.hard ? 'hard' : 'program');
  }

  List<Widget> _feeling(BuildContext context) => [
    const SizedBox(height: 30),
    Text('ev.summary.how'.tr(), style: GlassType.section),
    const SizedBox(height: 4),
    Text((_effort == null ? 'ev.summary.howSub' : 'ev.effortResult.$_effortNote').tr(), style: GlassType.body),
    const SizedBox(height: 14),
    IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final e in Effort.values) ...[
            Expanded(child: _EffortChoice(e, selected: _effort == e, onTap: () => _rate(e))),
            if (e != Effort.hard) const SizedBox(width: 8),
          ],
        ],
      ),
    ),
  ];
}

/// Bu haftanın sapı ve hedefe göre yeri. Sayılar [BodyProgress]'in kendi hesabıdır.
class _WeekMeadow extends StatelessWidget {
  final int goal;

  /// Hafta, faz ya da yolculuk bitti: çayırın üstünde açılıp sönen parçacıklar.
  final bool celebrate;
  const _WeekMeadow({required this.goal, required this.celebrate});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<BodyProgress>();
    final now = DateTime.now();
    final done = progress.inWeek(now).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            MeadowGlimpse(progress: progress, goal: goal, now: now),
            if (celebrate) const Positioned.fill(child: IgnorePointer(child: Center(child: EvCelebration(size: 180, child: SizedBox.shrink())))),
          ],
        ),
        if (goal > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(GlassSpace.page, 8, GlassSpace.page, 0),
            child: Wrap(
              spacing: 14,
              children: [
                Text('ev.today.weekGoal'.tr(args: ['$done', '$goal']), style: GlassType.strong(15).copyWith(color: GlassColors.mintText)),
                if (done >= goal) MeadowLegend.entry(MeadowMark.light, 'ev.today.goalMet'.tr(), GlassType.strong(15)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Kutusuz istatistik: büyük değer, altında adı.
class _Fact extends StatelessWidget {
  final String value;
  final String label;
  const _Fact(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [Text(value, style: GlassType.strong(26).copyWith(height: 1.15)), Text(label, style: GlassType.soft)],
  );
}

class _EffortChoice extends StatelessWidget {
  final Effort effort;
  final bool selected;
  final VoidCallback onTap;
  const _EffortChoice(this.effort, {required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = selected ? GlassColors.mintText : EvenlyColors.text;
    return EvPressable(
      child: Semantics(
        button: true,
        selected: selected,
        child: GlassPanel(
          tone: selected ? GlassTone.mint : GlassTone.clear,
          radius: 22,
          shadow: false,
          padding: EdgeInsets.zero,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 88),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  switch (effort) {
                    Effort.easy => Icons.sentiment_satisfied_alt_rounded,
                    Effort.right => Icons.thumb_up_alt_outlined,
                    Effort.hard => Icons.local_fire_department_outlined,
                  },
                  size: 26,
                  color: color,
                ),
                const SizedBox(height: 8),
                WordText('ev.effort.${effort.name}'.tr(), style: GlassType.strong(14).copyWith(color: color, height: 1.2), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Yeni rozet: kendi simgesi, adı ve ne için verildiği.
class _NewBadge extends StatelessWidget {
  final MilestoneState badge;
  const _NewBadge(this.badge);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22),
    child: MergeSemantics(
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [EvenlyColors.moveStrong, EvenlyColors.breath], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Icon(milestoneIcon(badge.m), color: EvenlyColors.onMove, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.badge.new'.tr(), style: GlassType.strong(13).copyWith(color: GlassColors.amber)),
                Text('ev.badge.${badge.m.name}'.tr(), style: GlassType.strong(17)),
                Text('ev.badge.${badge.m.name}Sub'.tr(), style: GlassType.soft),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Yeni rozet hafif bir büyümeyle gelir.
class _Pop extends StatelessWidget {
  final Widget child;
  const _Pop({required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: evReduceMotion(context) ? 1 : 0.9, end: 1),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutBack,
    builder: (_, v, c) => Transform.scale(scale: v, alignment: Alignment.centerLeft, child: c),
    child: child,
  );
}
