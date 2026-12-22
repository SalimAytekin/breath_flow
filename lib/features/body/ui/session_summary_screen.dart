import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/access/evenly_access.dart';
import '../../../evenly/premium/intro_paywall.dart';
import '../../../evenly/widgets/ev_coach.dart';
import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_celebration.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../application/gains.dart' show MilestoneState;
import '../application/journey_logs.dart';
import '../application/session_resume.dart';
import '../data/body_content.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/performance.dart';
import '../domain/energy.dart';
import '../domain/session_builder.dart';
import '../domain/coach_messages.dart';
import 'body_common.dart';
import 'body_labels.dart' show elapsedLabel;
import 'coach_message_widgets.dart';
import 'gains_widgets.dart';
import 'safety_stop_view.dart';

/// Seans özeti. "Nasıl geçti?" cevabı V1 yolculukta bir sonraki seansın yoğunluğunu
/// ±%10 ayarlar; V2'de hareket bazında kayda yazılır (isteğe bağlı hareket bazında
/// zorluk ve kg). Rahatsızlık işareti yalnızca cihazda kalır.
class SessionSummaryScreen extends StatefulWidget {
  final BuiltSession session;
  final int seconds;
  final int workSeconds;
  final int completedItems;
  final int easierSwaps;

  /// V2 yolculuk seansı (hareket bilgisi ve yük önerisi için).
  final JourneySession? journey;

  /// Hareket bazında kayıtlar (yolculuk seansları). Zorluk ve kg burada eklenir.
  final List<ExerciseLog> exerciseLogs;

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
    this.exerciseLogs = const [],
    this.stoppedForSafety = false,
  });

  /// Bu kadar kısa seanslar geçmişe yazılmaz (yanlışlıkla başlatıp kapatma).
  static const minRecordSeconds = 45;

  @override
  State<SessionSummaryScreen> createState() => _SessionSummaryScreenState();
}

class _SessionSummaryScreenState extends State<SessionSummaryScreen> {
  Effort? _effort;
  bool _recorded = false;

  // ── Hareket bazında kayıt (V2) ──
  late List<ExerciseLog> _logs = List.of(widget.exerciseLogs);
  final Map<String, ItemEffort> _itemEffort = {};
  final Map<String, double> _kg = {};
  bool _perItem = false;

  static ItemEffort _item(Effort e) => switch (e) { Effort.easy => ItemEffort.easy, Effort.right => ItemEffort.right, Effort.hard => ItemEffort.hard };

  /// Genel cevap, hareket bazında seçilmeyenlere uygulanır; kg girildiyse yazılır.
  List<ExerciseLog> _resolved() => [
        for (final l in _logs)
          l.discomfort
              ? l
              : l.copyWith(
                  effort: _itemEffort[l.exerciseId] ?? (_effort == null ? null : _item(_effort!)),
                  loadKg: _kg[l.exerciseId],
                ),
      ];

  Future<void> _saveLogs() async {
    if (_logs.isEmpty) return;
    _logs = _resolved();
    await context.read<BodyProgress>().updateExerciseLogs(_logs);
  }

  /// Yolculuk seansıysa koçun satırı (kayıttan önce, seansın sırasından hesaplanır).
  CoachMessage? _coach;

  /// Bu seansla yeni kazanılan rozetler.
  List<MilestoneState> _newBadges = const [];

  bool get _counts => widget.workSeconds >= SessionSummaryScreen.minRecordSeconds;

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

  int _kcal(EnergyBasis basis) => EnergyEstimate.display(EnergyEstimate.forPerformed(widget.session.items,
      seconds: widget.seconds, workSeconds: widget.workSeconds, basis: basis));

  /// İlk başarılı tam antrenman sonucu: tanıtım Premium teklifi bu sonuçtan
  /// sonra, "Bitti"ye basınca bir kez (UX V2 §4).
  bool get _paywallEligible =>
      IntroPaywall.qualifies(full: _full, counts: _counts, safetyStop: widget.stoppedForSafety, items: widget.session.items.length);

  void _done() {
    final nav = Navigator.of(context);
    nav.pop();
    if (_paywallEligible) {
      Future.microtask(() {
        if (nav.mounted) IntroPaywall.maybeShow(nav.context);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _kcalShown; // kayıttan ÖNCE hesaplanır
    if (_paywallEligible) IntroPaywall.markFirstFullResult();
    if (_counts) {
      final coach = CoachAfterSessionLine.forSession(context, widget.session.programId, widget.session.sessionIndex);
      // "N. hafta tamam" gibi kutlamalar yalnız tam seansta: yarım seans haftayı kutlatmaz.
      _coach = (coach != null && coach.celebrate && !_full) ? null : coach;
    }
    // Rahatsızlık kaydı seans kısa olsa da tutulur (bir sonraki seansın güvenliği için; yalnızca cihazda).
    if (!_counts && _logs.any((l) => l.discomfort)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.read<BodyProgress>().recordExerciseLogs(_logs.where((l) => l.discomfort).toList()));
    }
    if (_counts) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final before = milestonesOf(context, listen: false).where((m) => m.done).map((m) => m.m).toSet();
        final progress = context.read<BodyProgress>();
        final at = DateTime.now();
        final record = SessionRecord(
              at: at,
              title: widget.session.title.of(evLang(context)),
              programId: widget.session.programId,
              sessionIndex: widget.session.sessionIndex,
              seconds: widget.seconds,
              exercises: widget.completedItems,
              kcal: _kcal(context.read<BodyProfile>().energyBasis),
              full: _full,
              kcalOpen: _kcalShown,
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
        if (!mounted) return;
        await _saveLogs();
        if (!mounted) return;
        final fresh = milestonesOf(context, listen: false).where((m) => m.done && !before.contains(m.m)).toList();
        if (fresh.isNotEmpty) setState(() => _newBadges = fresh);
      });
    }
  }

  Future<void> _rate(Effort e) async {
    setState(() => _effort = e);
    if (_recorded) {
      await context.read<BodyProgress>().updateLastEffort(e);
      if (mounted) await _saveLogs();
    }
  }

  Widget _perItemSection(BuildContext context) {
    final lang = evLang(context);
    final content = context.read<BodyContent>();
    final rows = [for (final l in _logs) if (!l.discomfort && !l.skipped) l];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _perItem = !_perItem),
          icon: Icon(_perItem ? Icons.expand_less_rounded : Icons.expand_more_rounded),
          label: Text('ev.summary.perItem'.tr()),
        ),
        if (_perItem)
          for (final l in rows)
            Builder(builder: (context) {
              final ex = content.exercises[l.exerciseId];
              final info = widget.journey?.infoFor(l.exerciseId);
              final current = _itemEffort[l.exerciseId] ?? (_effort == null ? null : _item(_effort!));
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ex?.name.of(lang) ?? l.exerciseId, style: EvenlyText.bodyStrong),
                    const SizedBox(height: 6),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      for (final e in ItemEffort.values)
                        EvChip('ev.effort.${e.name}'.tr(), selected: current == e, onTap: () {
                          setState(() => _itemEffort[l.exerciseId] = e);
                          if (_recorded) _saveLogs();
                        }),
                    ]),
                    if (ex != null && tracksLoad(ex)) ...[
                      const SizedBox(height: 6),
                      Row(children: [
                        SizedBox(
                          width: 110,
                          child: TextField(
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            // Boşken de ne girileceği görünsün (suffix yalnız odakta görünür).
                            decoration: InputDecoration(
                                isDense: true, suffixText: 'kg', hintText: info?.loadKg != null ? '${info!.loadKg!.toStringAsFixed(1)} kg' : 'kg'),
                            onChanged: (v) {
                              final kg = double.tryParse(v.replaceAll(',', '.'));
                              if (kg == null || kg <= 0 || kg > 300) {
                                _kg.remove(l.exerciseId);
                              } else {
                                _kg[l.exerciseId] = kg;
                              }
                              if (_recorded) _saveLogs();
                            },
                          ),
                        ),
                        if (info?.loadAdvice != null && info!.loadAdvice != 'none') ...[
                          const SizedBox(width: 10),
                          Expanded(child: Text('ev.load.${info.loadAdvice}'.tr(), style: EvenlyText.small)),
                        ],
                      ]),
                    ],
                  ],
                ),
              );
            }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Kayıt (initState) değişmez; yalnız gösterilen ekran ayrıdır.
    if (widget.stoppedForSafety) {
      return SafetyStopView(
        session: widget.session.title.of(evLang(context)),
        facts: '${elapsedLabel(widget.seconds)} · ${widget.completedItems} ${(widget.completedItems == 1 ? 'ev.summary.move1' : 'ev.summary.moves').tr()}',
        note: _counts ? null : 'ev.summary.notRecorded'.tr(),
        onDone: _done,
      );
    }
    final kcal = _kcal(context.watch<BodyProfile>().energyBasis);
    final hasProgram = widget.session.programId != null;
    return EvPage(
      title: '',
      bottom: EvButton('ev.summary.done'.tr(), onPressed: _done),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          Center(
            // Hafta, faz ya da yolculuk bitince parçacıklı kutlama; diğer seanslarda yalnızca simge gelir.
            child: EvCelebration(
              burst: _coach?.celebrate ?? false,
              child: EvCoachAvatar(
                size: 120,
                pose: CoachPose.cheer,
                ring: EvenlyColors.move.withValues(alpha: 0.6),
                fallback: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(color: EvenlyColors.move.withValues(alpha: 0.16), shape: BoxShape.circle),
                  child: Icon(_coach?.celebrate ?? false ? Icons.emoji_events_rounded : Icons.check_rounded, color: EvenlyColors.move, size: 48),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(_titleKey.tr(), style: EvenlyText.title, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(widget.session.title.of(evLang(context)), style: EvenlyText.caption, textAlign: TextAlign.center),
          const SizedBox(height: 22),
          EvCard(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Row(
              children: [
                // Gerçek geçen süre: 1 dakikanın altında saniye, üstünde dakika ve saniye.
                _TextStat(elapsedLabel(widget.seconds), 'ev.mind.durationLabel'.tr()),
                _Stat(widget.completedItems, (widget.completedItems == 1 ? 'ev.summary.move1' : 'ev.summary.moves').tr()),
                if (_kcalShown) _Stat(kcal, 'ev.summary.kcal'.tr()),
              ],
            ),
          ),
          const SizedBox(height: 4),
          if (_kcalShown) EnergyNote(kcal: kcal, showValue: false) else const KcalLockedNote(),
          if (_coach != null) ...[
            const SizedBox(height: 12),
            CoachAfterSessionLine(message: _coach!),
          ],
          if (_newBadges.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('ev.badge.new'.tr(), style: EvenlyText.heading, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final b in _newBadges.take(3))
                  SizedBox(width: 104, child: _Pop(child: BadgeTile(state: b, highlight: true))),
              ],
            ),
          ],
          if (widget.easierSwaps > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('ev.summary.easierNote'.tr(args: ['${widget.easierSwaps}']), style: EvenlyText.small),
            ),
          if (_counts && hasProgram) ...[
            const SizedBox(height: 26),
            Text('ev.summary.how'.tr(), style: EvenlyText.heading, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text('ev.summary.howSub'.tr(), style: EvenlyText.small, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final e in Effort.values) ...[
                  Expanded(
                    child: EvCard(
                      onTap: () => _rate(e),
                      radius: EvenlySpace.radiusTile,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                      color: _effort == e ? EvenlyColors.move.withValues(alpha: 0.16) : EvenlyColors.surface,
                      borderColor: _effort == e ? EvenlyColors.move : EvenlyColors.line,
                      child: Column(
                        children: [
                          Icon(
                            switch (e) {
                              Effort.easy => Icons.sentiment_satisfied_alt_rounded,
                              Effort.right => Icons.thumb_up_alt_outlined,
                              Effort.hard => Icons.local_fire_department_outlined,
                            },
                            color: _effort == e ? EvenlyColors.move : EvenlyColors.textMuted,
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('ev.effort.${e.name}'.tr(), style: EvenlyText.caption.copyWith(color: EvenlyColors.text)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (e != Effort.hard) const SizedBox(width: 10),
                ],
              ],
            ),
            if (_effort != null) ...[
              const SizedBox(height: 12),
              Text('ev.effortResult.${_effort!.name}'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.move), textAlign: TextAlign.center),
            ],
            if (widget.journey != null && _logs.isNotEmpty) ...[
              const SizedBox(height: 12),
              _perItemSection(context),
            ],
          ],
          if (!_counts) ...[
            const SizedBox(height: 16),
            Text('ev.summary.notRecorded'.tr(), style: EvenlyText.small, textAlign: TextAlign.center),
          ],
          // Yarım seans: geçmişe ne yazıldı, cihazda ne saklandı (açıkça). "Kaldığın
          // yer saklanıyor" yalnız devam kaydı gerçekten varsa yazılır.
          if (!_full && widget.session.items.length >= ResumePoint.minItems)
            ListenableBuilder(
              listenable: ResumeStore.instance,
              builder: (context, _) {
                final parts = [
                  if (_counts) 'ev.summary.partialSaved'.tr(),
                  if (_resumable(context)) 'ev.summary.resumeKept'.tr(),
                ];
                if (parts.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: EvCard(
                    padding: const EdgeInsets.all(14),
                    radius: EvenlySpace.radiusTile,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.bookmark_outline_rounded, color: EvenlyColors.move, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(parts.join(' '), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody))),
                    ]),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            EvCountUp(value, style: EvenlyText.number),
            const SizedBox(height: 2),
            Text(label, style: EvenlyText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      );
}

/// Metin değerli istatistik (süre gibi): uzun metin küçülerek sığar.
class _TextStat extends StatelessWidget {
  final String value;
  final String label;
  const _TextStat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: EvenlyText.number, maxLines: 1)),
            ),
            const SizedBox(height: 2),
            Text(label, style: EvenlyText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      );
}

/// Yeni rozet hafif bir büyümeyle gelir.
class _Pop extends StatelessWidget {
  final Widget child;
  const _Pop({required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.6, end: 1),
        duration: const Duration(milliseconds: 520),
        curve: Curves.elasticOut,
        builder: (_, v, c) => Transform.scale(scale: v, child: c),
        child: child,
      );
}
