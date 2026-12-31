import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/premium/evenly_paywall.dart';
import 'package:provider/provider.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/account/guest_mode.dart';
import '../../../evenly/access/body_v2_access.dart' show FocusAccess;
import '../../../evenly/access/evenly_access.dart';
import '../../../evenly/access/free_tier.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/exercise_goal.dart';
import '../domain/home_weights.dart' show freshPlan;
import '../domain/body_models.dart';
import '../domain/body_regions.dart' show HomeSupport, SupportRules;
import '../domain/coach_messages.dart';
import '../domain/energy.dart';
import '../domain/journey.dart';
import '../domain/journey_session_builder.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/focus.dart' show asksFocus;
import '../domain/journey_v2/readiness.dart';
import '../domain/journey_v2/v2_engine.dart';
import '../domain/session_builder.dart';
import 'body_labels.dart';
import 'exercise_detail_screen.dart';
import 'exercise_media.dart';
import 'program_detail_screen.dart';
import 'session_preview_screen.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

bool isPremium(BuildContext context) => context.read<EvenlyAccess>().isPremium;

void showEvenlyPremium(BuildContext context, {String source = 'other'}) => EvenlyPaywall.open(context, source: source);

/// Kamera koçu hakkının kısa açıklaması (premium / kalan / sıradaki tarih).
String coachAllowanceText(BuildContext context, CoachAccess access, bool premium) {
  if (premium) return 'ev.coach.premiumUnlimited'.tr();
  final a = access.allowance;
  if (a.initialLeft > 0) return countText('ev.coach.sessionsLeft', a.initialLeft);
  if (a.available) return 'ev.coach.weeklyReady'.tr();
  return 'ev.coach.nextFreeShort'.tr(args: [DateFormat.MMMMd(context.locale.toString()).format(a.nextAt!)]);
}

/// Hareket detayındaki kamera denemesi: kalan tek hareket denemesi (seans hakkından ayrı).
String coachMovesText(CoachAccess access, bool premium) {
  if (premium) return 'ev.coach.premiumUnlimited'.tr();
  final n = access.movesLeft;
  return n > 0 ? countText('ev.coach.movesLeft', n) : 'ev.coach.movesUsed'.tr();
}

/// Ücretsiz kamera hakkı yokken: sıradaki ücretsiz kamera seansının zamanı.
String coachNextFreeText(BuildContext context, DateTime? next) => next == null
    ? 'ev.coach.noFreeNow'.tr()
    : 'ev.coach.nextFree'.tr(args: [DateFormat.MMMMd(context.locale.toString()).format(next)]);

/// Bir programın kullanıcıya göre kurulmuş n'inci seansı. [whole]: kişi ısınma ve soğumayı
/// kapattıysa da hepsiyle.
BuiltSession buildFor(BuildContext context, Program p, int index, {SessionLength length = SessionLength.standard, bool whole = false}) {
  final content = context.read<BodyContent>();
  final profile = context.read<BodyProfile>();
  final progress = context.read<BodyProgress>();
  final ctx = profile.buildContext(intensityStep: progress.intensityFor(p.id));
  final s = content.builder.build(p, index, ctx, length: length, goalOf: (e) =>
      programGoal(context, p, e).dosage(e, freshPlan(profile.plannedLoads[e.id], progress.lastResult(e.id))));
  return profile.skipEnds && !whole ? s.mainOnly : s;
}

/// Hazır programdaki hareketin bugünkü hedefi ve (ağırlıklıysa) ağırlığı.
ExerciseGoal programGoal(BuildContext context, Program p, Exercise e) => ExerciseGoal.forProgram(
      p,
      e,
      context.read<BodyProgress>().exerciseLog,
      dumbbells: context.read<BodyProfile>().dumbbells ?? const [],
      now: DateTime.now(),
    );

// ───────────── Hedef Yolculuğu ─────────────

/// Kullanıcının profilinden yolculuk planı (her seferinde aynı girdiyle aynı plan).
/// V2 yolculukta faz takvimi, gün adları ve toparlanma haftaları V2 motorundan gelir.
JourneyPlan journeyPlan(BuildContext context) {
  final p = context.read<BodyProfile>();
  final progress = context.read<BodyProgress>();
  if (progress.journeyIsV2) return journeyEngineV2(context).planView(journeyUserOf(p), screening: progress.screening);
  return JourneyPlanner.create(
    goals: p.goals,
    experience: p.experience,
    daysPerWeek: p.daysPerWeek,
    weightKg: p.weightKg,
    targetWeightKg: p.targetWeightKg,
  );
}

/// Motorun gördüğü kullanıcı (yaş yok: kapasite yaşla belirlenmez).
JourneyUser journeyUserOf(BodyProfile p) => JourneyUser(
      goals: p.goals,
      experience: p.experience,
      activeDays: p.activeDays,
      minutes: p.minutes,
      daysPerWeek: p.daysPerWeek,
      equipment: p.equipment,
      dumbbells: p.dumbbells ?? const [],
      preferences: p.preferences,
      weightKg: p.weightKg,
      targetWeightKg: p.targetWeightKg,
      noTowel: p.noSupports.contains(HomeSupport.towel),
      focus: FocusAccess.on && asksFocus(p.goals) ? p.focus : const [],
    );

final _v2Engines = Expando<(int, V2JourneyEngine)>();

/// İçerik başına tek V2 motoru (hareket grupları bir kez kurulur). İçerik haritası
/// yüklenince yerinde dolduğu için önbellek hareket sayısı değişince yenilenir.
V2JourneyEngine journeyEngineV2(BuildContext context) {
  final ex = context.read<BodyContent>().exercises;
  final cached = _v2Engines[ex];
  if (cached != null && cached.$1 == ex.length) return cached.$2;
  final e = V2JourneyEngine(ex);
  _v2Engines[ex] = (ex.length, e);
  return e;
}

/// Seans uzunluğu seçeneğinin dakikası (V1 ile aynı ölçek).
int lengthMinutes(int base, SessionLength length) => switch (length) {
      SessionLength.short => (base * 0.6).round().clamp(5, 60),
      SessionLength.standard => base,
      SessionLength.long => (base * 1.5).round().clamp(5, 60),
    };

/// Sıradaki yolculuk seansının yeri.
({int index, int week, int day}) journeyPosition(BuildContext context, JourneyPlan plan) {
  final i = context.read<BodyProgress>().journeyIndex;
  return (index: i, week: i ~/ plan.week.length, day: i % plan.week.length);
}

/// V2 yolculuğunun sıradaki seansı (kayıt için mutlak sıra ile).
JourneySession buildJourneyV2(BuildContext context, {Readiness today = Readiness.normal}) {
  final progress = context.read<BodyProgress>();
  // Tarama sonucu yalnızca cihazda: yoksa (yeni cihaz, hesap değişikliği, geri yükleme)
  // güvenlik kısıtları sessizce düşmesin diye seanslar kontrol yenilenene kadar açılmaz.
  if (progress.screening == null) {
    final perWeek = context.read<BodyProfile>().daysPerWeek.clamp(2, 6);
    final plan = journeyPlan(context);
    final i = progress.journeyIndex;
    return JourneySession(
      built: BuiltSession(programId: BodyProgress.journeyId, sessionIndex: progress.journeyFrom + i, title: plan.dayTitle(i % perWeek), items: const []),
      week: i ~/ perWeek,
      day: i % perWeek,
      title: plan.dayTitle(i % perWeek),
      notes: const [JourneyNote('v2.note.screeningMissing')],
      blockedReason: 'screeningMissing',
      countsForProgression: false,
    );
  }
  final s = journeyEngineV2(context)
      .session(journeyUserOf(context.read<BodyProfile>()), progress.journeyHistory(), progress.journeyIndex, today: today, now: DateTime.now());
  return JourneySession(
    built: BuiltSession(
      programId: BodyProgress.journeyId,
      sessionIndex: progress.journeyFrom + progress.journeyIndex,
      title: s.built.title,
      items: s.built.items,
      removedCount: s.built.removedCount,
    ),
    week: s.week,
    day: s.day,
    title: s.title,
    info: s.info,
    notes: s.notes,
    deload: s.deload,
    countsForProgression: s.countsForProgression,
    blockedReason: s.blockedReason,
  );
}

/// Sıradaki yolculuk seansı. Uzunluk, profildeki dakikayı ölçekler.
BuiltSession buildJourneySession(BuildContext context, {SessionLength length = SessionLength.standard}) {
  final profile = context.read<BodyProfile>();
  final s = _journeySession(context, length);
  return profile.skipEnds ? s.mainOnly : s;
}

BuiltSession _journeySession(BuildContext context, SessionLength length) {
  final profile = context.read<BodyProfile>();
  final progress = context.read<BodyProgress>();
  final minutes = lengthMinutes(profile.minutes, length);
  if (progress.journeyIsV2) return buildJourneyV2(context, today: Readiness(minutes: minutes)).built;
  final plan = journeyPlan(context);
  final pos = journeyPosition(context, plan);
  final content = context.read<BodyContent>();
  // Bir haftadan uzun aradan sonra ilk seans %20 hafif (koç mesajıyla aynı kural).
  final step = CoachMessages.comebackStep(progress.intensityFor(BodyProgress.journeyId), lastJourneySession(progress)?.at, DateTime.now());
  final ctx = profile.buildContext(intensityStep: step);
  final s = JourneySessionBuilder(content.exercises).build(plan, pos.week, pos.day, ctx, minutes: minutes);
  // Kayıt için mutlak sıra: yolculuk başlangıcındaki sayaç + yolculuk içindeki sıra.
  return BuiltSession(
    programId: BodyProgress.journeyId,
    sessionIndex: progress.journeyFrom + pos.index,
    title: s.title,
    items: s.items,
    removedCount: s.removedCount,
  );
}

/// Bu yolculuğun son seansı (yeniden başlatılmış yolculuğun eskileri hariç).
SessionRecord? lastJourneySession(BodyProgress progress) {
  final from = progress.journeyAt;
  for (final r in progress.history) {
    if (r.programId == BodyProgress.journeyId && (from == null || !r.at.isBefore(from))) return r;
  }
  return null;
}

/// Kişisel yolculuk: ücretsiz kullanıcının ilk [FreeTier.journeySessions]
/// TAMAMLANMIŞ seansı açık. Yarım bırakılan seans sayılmaz; yolculuğu baştan
/// başlatmak ya da değiştirmek hakkı yenilemez (tüm yolculuklar birlikte sayılır).
bool journeySessionOpen(BuildContext context) =>
    isPremium(context) || context.read<BodyProgress>().journeyFullSessions < FreeTier.journeySessions;

/// Premium programda ücretsiz kullanıcıya yalnız ilk seans açıktır.
bool programSessionOpen(BuildContext context, Program p) =>
    isPremium(context) || p.isSessionFree(doneSessions: context.read<BodyProgress>().completedFor(p.id));

/// Yolculuğun sıradaki seansının ön izlemesi her zaman ücretsiz; kilit
/// "Başla"dadır (bkz. SessionPreviewScreen).
void openJourneySession(BuildContext context) =>
    Navigator.of(context).push(EvPageRoute(builder: (_) => const SessionPreviewScreen.journey()));

/// Seans ön izlemesini açar (ücretsiz); kilitliyse "Başla" premium ekranını açar.
void openSession(BuildContext context, Program p, int index) =>
    Navigator.of(context).push(EvPageRoute(builder: (_) => SessionPreviewScreen(program: p, sessionIndex: index)));

/// Programın içinde bulunulan haftadaki farklı seansları, önizlemenin kurduğu hâliyle.
List<BuiltSession> programWeek(BuildContext context, Program p) {
  if (!p.isPlan) return [buildFor(context, p, 0)];
  final next = context.read<BodyProgress>().completedFor(p.id).clamp(0, p.totalSessions - 1);
  final from = next ~/ p.sessionsPerWeek * p.sessionsPerWeek;
  return [for (var i = 0; i < p.sessions.length; i++) buildFor(context, p, (from + i).clamp(0, p.totalSessions - 1))];
}

/// "10-12 dk": haftanın en kısa ve en uzun seansı; aynıysa tek sayı.
String programMinutesLabel(BuildContext context, Program p) {
  final all = [for (final s in programWeek(context, p)) s.totalMinutes]..sort();
  return all.first == all.last ? minutesLabel(all.first) : 'ev.unit.min'.tr(args: ['${all.first}-${all.last}']);
}

/// Alet listesinde görünmeyen gerçek ihtiyaçlar: sandalye, kapı kasası, duvar, yer. Yerine gelen
/// hareket havlu istiyorsa o da yazılır.
List<String> programNeeds(BuildContext context, Program p) {
  final all = context.read<BodyContent>().exercises;
  final asked = [for (final s in p.sessions) for (final i in [...s.warmup, ...s.main, ...s.cooldown]) all[i.exerciseId]].nonNulls;
  final now = [for (final s in programWeek(context, p)) for (final i in s.items) i.exercise];
  bool wall(Exercise e) => e.id != 'doorway_chest_stretch' && (e.equipment.contains(Equipment.wall) || e.id == 'hip_circles' || e.id == 'standing_bird_dog');
  return [
    if (asked.any((e) => e.equipment.contains(Equipment.chair) || SupportRules.needsSeat(e))) 'chair',
    if (asked.any((e) => e.id == 'doorway_chest_stretch')) 'door',
    if (asked.any(wall)) 'wall',
    if (asked.any((e) => e.position == Position.floor)) 'floor',
    if (now.any((e) => SupportRules.supportOf(e) == HomeSupport.towel)) 'towel',
  ].map((k) => 'ev.plan.need.$k'.tr()).toList();
}

void openProgram(BuildContext context, Program p) =>
    Navigator.of(context).push(EvPageRoute(builder: (_) => ProgramDetailScreen(program: p)));

void openExercise(BuildContext context, Exercise e) =>
    Navigator.of(context).push(EvPageRoute(builder: (_) => ExerciseDetailScreen(exercise: e)));

/// Yatay program listelerinin yüksekliği; yazı ölçeği büyüdükçe artar.
double programCardHeight(BuildContext context, {bool compact = false}) =>
    (compact ? 168 : 196) + 54 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);

/// Program kartı (yatay listelerde): fotoğraf kartın tamamını kaplar, ad ve
/// kısa bilgi alttaki koyu geçişin üstünde durur. Açıklama detay sayfasında.
class ProgramCard extends StatelessWidget {
  final Program program;
  final double width;
  const ProgramCard({super.key, required this.program, this.width = 260});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final done = context.watch<BodyProgress>().completedFor(program.id);
    final premium = context.watch<EvenlyAccess>().isPremium;
    final mainGoal = program.goals.isEmpty ? Goal.posture : program.goals.first;
    final name = program.name.of(lang);
    final meta = [
      programMinutesLabel(context, program),
      if (program.isPlan) 'ev.unit.weeks'.tr(args: ['${program.weeks}']),
      levelLabel(program.level),
    ].join(' · ');
    final tried = done > 0;
    // Premium program: ilk seans ücretsiz olduğu için denenmeden etiket yok
    // (yeni kullanıcıyı ürkütmesin); ilk seans yapıldıktan sonra kilit görünür.
    final Widget? tag = program.premium && !premium
        ? (tried ? EvPill('ev.tag.premium'.tr(), color: EvenlyColors.breath, onColor: EvenlyColors.background, icon: Icons.lock_rounded) : null)
        : (!program.premium ? EvPill('ev.tag.free'.tr(), color: EvenlyColors.background.withValues(alpha: 0.72), onColor: EvenlyColors.move) : null);
    return SizedBox(
      width: width,
      child: EvOverlayCard(
        slot: EvenlyAssets.program(program.id),
        fallbackIcon: mainGoal.icon,
        onTap: () => openProgram(context, program),
        badge: tag,
        semanticsLabel: '$name. $meta',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: EvenlyText.heading.copyWith(height: 1.2), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(meta, style: EvenlyText.small.copyWith(color: EvenlyColors.textBody), maxLines: 1, overflow: TextOverflow.ellipsis),
            if (program.isPlan && done > 0) ...[
              const SizedBox(height: 10),
              EvProgressBar(done / program.totalSessions),
            ],
          ],
        ),
      ),
    );
  }
}

/// Vücut bilgileri şu an hesaba yedekleniyor mu: rıza açık ve oturum var.
/// Hesapsız kullanıcının rızası giriş yapana kadar beklemededir.
bool metricsInAccount(BuildContext context) => context.read<BodyProfile>().metricsConsent && !GuestMode.isGuest(context);

/// Kalori tahmini için kilo penceresi. Kaydırıcı: klavye açılmaz.
Future<void> showWeightSheet(BuildContext context) {
  final profile = context.read<BodyProfile>();
  double tenth(double v) => (v * 10).round() / 10;
  final locale = context.locale.toString();
  var kg = tenth(profile.weightKg ?? EnergyEstimate.referenceKg).clamp(35.0, 180.0);
  return showEvSheet<void>(
    context,
    title: 'ev.energy.sheetTitle'.tr(),
    subtitle: (metricsInAccount(context) ? 'ev.energy.sheetBodyBackup' : 'ev.energy.sheetBody').tr(),
    builder:
        (ctx) => StatefulBuilder(
          builder: (ctx, setState) {
            // Haftalık gidiş çoğu zaman bir kilodan azdır: düğmeler 100 gram, çubuk 1 kilo.
            void step(double d) => setState(() => kg = tenth(kg + d).clamp(35.0, 180.0));
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GlassIconButton(icon: Icons.remove_rounded, onTap: () => step(-0.1), label: '-${evNumber(0.1, locale)} kg'),
                      SizedBox(
                        width: 164,
                        child: FittedBox(fit: BoxFit.scaleDown, child: Text('${evNumber(kg, locale)} kg', style: GlassType.strong(34))),
                      ),
                      GlassIconButton(icon: Icons.add_rounded, onTap: () => step(0.1), label: '+${evNumber(0.1, locale)} kg'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Slider(
                    value: kg,
                    min: 35,
                    max: 180,
                    divisions: 145,
                    activeColor: GlassColors.mint,
                    inactiveColor: GlassColors.trackOff,
                    label: '${evNumber(kg, locale)} kg',
                    onChanged: (v) => setState(() => kg = v.roundToDouble()),
                  ),
                  const SizedBox(height: 10),
                  EvButton(
                    'ev.common.save'.tr(),
                    onPressed: () {
                      profile.setWeight(kg);
                      Navigator.of(ctx).pop();
                    },
                  ),
                  if (profile.weightKg != null)
                    EvTextButton(
                      'ev.energy.remove'.tr(),
                      onPressed: () {
                        profile.setWeight(null);
                        Navigator.of(ctx).pop();
                      },
                    ),
                ],
              ),
            );
          },
        ),
  );
}

/// Kalori tahmini premium'da (ilk seanslardan sonra): değer üretilmez,
/// dokununca kalori analizini öne çıkaran premium ekranı açılır.
class KcalLockedNote extends StatelessWidget {
  final bool compact;
  const KcalLockedNote({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showEvenlyPremium(context, source: 'kcal'),
      borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          const Icon(Icons.local_fire_department_rounded, color: EvenlyColors.textFaint, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: compact ? 'ev.energy.lockedShort'.tr() : 'ev.energy.locked'.tr()),
                TextSpan(text: '  ${'ev.pay.see'.tr()}', style: EvenlyText.small.copyWith(color: EvenlyColors.move, fontWeight: FontWeight.w800)),
              ]),
              style: EvenlyText.small,
            ),
          ),
          const Icon(Icons.lock_outline_rounded, color: EvenlyColors.textFaint, size: 16),
        ]),
      ),
    );
  }
}

/// "~65 kcal" ve neye göre hesaplandığı; dokununca kilo penceresi açılır.
class EnergyNote extends StatelessWidget {
  final int kcal;
  final bool showValue;
  const EnergyNote({super.key, required this.kcal, this.showValue = true});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<BodyProfile>();
    final kg = profile.weightKg;
    final full = profile.energyBasis.hasRmr;
    return InkWell(
      onTap: () => showWeightSheet(context),
      borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.local_fire_department_rounded, color: EvenlyColors.breath, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  if (showValue) TextSpan(text: '${'ev.energy.kcal'.tr(args: ['$kcal'])} · ', style: EvenlyText.caption.copyWith(color: EvenlyColors.text)),
                  TextSpan(
                      text: full
                          ? 'ev.energy.basisFull'.tr()
                          : kg == null
                              ? 'ev.energy.basisRef'.tr()
                              : 'ev.energy.basisKg'.tr(args: ['${kg.round()}'])),
                  TextSpan(
                    text: '  ${kg == null ? 'ev.energy.setWeight'.tr() : 'ev.energy.editWeight'.tr()}',
                    style: EvenlyText.small.copyWith(color: EvenlyColors.move, fontWeight: FontWeight.w800),
                  ),
                ]),
                style: EvenlyText.small,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hareket satırı (kütüphane ve program detayında).
class ExerciseTile extends StatelessWidget {
  final Exercise exercise;

  /// Doz ("3 × 11 tekrar"); adın hemen altında yazar.
  final String? trailingText;
  final String? note;

  /// Verilirse dokunma hareket detayı yerine bunu yapar (ör. seçme).
  final VoidCallback? onTap;
  final Widget? trailing;

  /// Yazıların altındaki küçük düğme (seansta hareketin ağırlığı).
  final Widget? extra;

  /// Kamera simgesi: tek tek hareket aranan listelerde. Seansta bir kez özetlenir.
  final bool camera;
  const ExerciseTile({super.key, required this.exercise, this.trailingText, this.note, this.onTap, this.trailing, this.extra, this.camera = true});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final dose = trailingText;
    final info = note ?? (dose == null ? '${exercise.category.label} · ${levelLabel(exercise.level)}' : null);
    return GlassTouch(
      borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
      onTap: onTap ?? () => openExercise(context, exercise),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            // Fotoğrafın kendi oranı: baş ve ayak kesilmez.
            ExerciseThumb(exercise),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WordText(exercise.name.of(lang), style: GlassType.strong(16).copyWith(height: 1.25)),
                  if (dose != null) ...[
                    const SizedBox(height: 2),
                    Text(dose, style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                  ],
                  if (info != null || (camera && coachTagOf(exercise) != null)) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (info != null) Flexible(child: WordText(info, style: GlassType.soft)),
                        // Kamera koçu bu cihazda açılabiliyorsa metinsiz küçük ikon (F6).
                        if (camera && coachTagOf(exercise) != null) ...[const SizedBox(width: 8), CoachCameraBadge(exercise: exercise)],
                      ],
                    ),
                  ],
                  if (extra != null) ...[const SizedBox(height: 4), extra!],
                ],
              ),
            ),
            // Düğmenin kendi iç boşluğu vardır; dar ekranda o yer hareketin adına kalır.
            if (trailing is! IconButton) const SizedBox(width: 8),
            trailing ?? const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
          ],
        ),
      ),
    );
  }
}

/// Hareketin küçük görseli: 4:3, kırpılmadan.
class ExerciseThumb extends StatelessWidget {
  final Exercise exercise;
  final double width;
  const ExerciseThumb(this.exercise, {super.key, this.width = 92});

  @override
  Widget build(BuildContext context) {
    // Dar ekran ya da büyük yazıda yer ada kalır; uzun adlar kelime ortasından bölünmez.
    final room = MediaQuery.sizeOf(context).width / (MediaQuery.textScalerOf(context).scale(16) / 16);
    final w = room < 300 ? width * 0.7 : width;
    return SizedBox(width: w, height: w * 3 / 4, child: ExerciseMedia(exercise: exercise, height: w * 3 / 4, radius: 14, showLabel: false));
  }
}

/// İçerik yüklenmediyse gösterilen durum.
class ContentGate extends StatelessWidget {
  final Widget Function(BodyContent content) builder;
  const ContentGate({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final content = context.watch<BodyContent>();
    if (content.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text('ev.common.loadError'.tr(), style: EvenlyText.body, textAlign: TextAlign.center),
        ),
      );
    }
    if (!content.isLoaded) {
      return const Center(child: CircularProgressIndicator(color: EvenlyColors.move));
    }
    return builder(content);
  }
}
