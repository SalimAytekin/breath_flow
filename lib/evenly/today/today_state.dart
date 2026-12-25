import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/calendar.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/domain/coach_messages.dart';
import 'quick_breaks.dart';

/// Bugün sekmesinin TEK ana görevi (UX V2 §4).
///
/// Çakışma önceliği (yukarıdaki kazanır; testlerle belgelenir —
/// test/evenly/today_state_test.dart):
///  1. [onboarding]  — profil kurulmadı.
///  1b. [partial]    — bugün kaydedilmiş bir devam yeri var ([TodayInputs.resumable]). Seans
///                     bitirilirken "Bugün ekranından devam edebilirsin" denir; bu söz her
///                     durumda tutulur. Bekleyen test kaybolmaz, devam kartında ikincil kalır.
///  2. [baseline]    — yolculukta henüz antrenman yok, başlangıç testi bekliyor: gün ne olursa
///                     olsun ilk antrenman birincil. Test, yapılana kadar kartın altında
///                     isteğe bağlı durur; ilk antrenmandan sonra olağan sıra işler.
///  3. [completed]   — bugün tam bir antrenman yapıldı: önce özet; sıradaki isteğe bağlı.
///  4. [checkpoint]  — kontrol haftası, test bekliyor ve ertelenmedi: değerlendirme öne çıkar.
///  5. [partial]     — bugün yarım kalmış bir antrenman var. Hareket konumu
///                     kaydedilmediği için "kaldığın yerden" denmez; seans yeniden başlar.
///  6. [rest]        — planlı antrenman günü değil: önce mola; sıradaki seans isteğe bağlı.
///  7. [missed]      — bu hafta geçmiş planlı bir gün boş kaldı: nazik dönüş + sıradaki seans.
///  8. [planned]     — yolculukta planlı gün.
///  9. [program]     — yolculuk yok, aktif hazır program var.
/// 10. [suggested]   — öneri.
/// 11. [none]
///
/// Aktif bir ek program ve kişisel yolculuk birlikteyse ana görev yolculuktur;
/// ek program büyük ikinci kart olarak değil, kısa bir satır olarak gösterilir.
enum TodayMain { onboarding, baseline, completed, checkpoint, partial, rest, missed, planned, program, suggested, none }

@immutable
class TodayInputs {
  final bool onboardingDone;
  final bool onJourney;

  /// Bu yolculukta en az bir antrenman tamamlandı.
  final bool started;

  /// Bekleyen kontrol testi haftası (0 = başlangıç testi), yoksa null.
  final int? dueCheckpoint;
  final bool checkpointPostponed;
  final bool fullToday;
  final bool partialToday;

  /// Bugün için gerçek bir devam kaydı var (yalnız "yarım" kayıt değil).
  final bool resumable;
  final bool restDay;
  final bool missedThisWeek;
  final bool hasActiveProgram;
  final bool hasSuggestion;

  const TodayInputs({
    required this.onboardingDone,
    required this.onJourney,
    this.started = false,
    this.dueCheckpoint,
    this.checkpointPostponed = false,
    this.fullToday = false,
    this.partialToday = false,
    this.resumable = false,
    this.restDay = false,
    this.missedThisWeek = false,
    this.hasActiveProgram = false,
    this.hasSuggestion = false,
  });
}

TodayMain resolveToday(TodayInputs i) {
  if (!i.onboardingDone) return TodayMain.onboarding;
  if (i.resumable) return TodayMain.partial;
  final due = i.onJourney ? i.dueCheckpoint : null;
  if (due == 0 && !i.started && !i.checkpointPostponed) return TodayMain.baseline;
  if (i.fullToday) return TodayMain.completed;
  if (due != null && due > 0 && !i.checkpointPostponed) return TodayMain.checkpoint;
  if (i.partialToday) return TodayMain.partial;
  if (i.onJourney || i.hasActiveProgram) {
    if (i.restDay) return TodayMain.rest;
    if (i.missedThisWeek) return TodayMain.missed;
  }
  if (i.onJourney) return TodayMain.planned;
  if (i.hasActiveProgram) return TodayMain.program;
  if (i.hasSuggestion) return TodayMain.suggested;
  return TodayMain.none;
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Bugünün antrenman kayıtları (nefes hariç).
Iterable<SessionRecord> bodyToday(BodyProgress p, DateTime now) => p.history.where((r) => !r.isMind && _sameDay(r.at, now));

/// Günün antrenmanı bitti mi. Kısa mola günün antrenmanı değildir: tamamlanınca
/// planın seansını gizlemez.
bool fullToday(BodyProgress p, DateTime now) => bodyToday(p, now).any((r) => r.full && !QuickBreaks.all.contains(r.programId));

/// Planın seansı bugün yarım mı kaldı. Yarım mola, tek seans ya da kendi kurduğu
/// seans ana kartı değiştirmez.
bool partialToday(BodyProgress p, DateTime now) =>
    !fullToday(p, now) && bodyToday(p, now).any((r) => !r.full && (r.programId == BodyProgress.journeyId || (r.programId != null && r.programId == p.activeProgramId)));

/// Bu hafta bugünden önceki planlı günlerden biri boş kaldı mı.
bool missedThisWeek(BodyProgress p, List<int> weekdays, DateTime now) {
  final start = BodyProgress.weekStart(now);
  final days = p.weekDays(now);
  for (final wd in weekdays) {
    if (wd >= now.weekday) continue;
    final idx = wd - 1;
    if (idx >= 0 && idx < 7 && !days[idx] && !addDays(start, idx).isAfter(now)) return true;
  }
  return false;
}

/// Koç mesajı yalnız kartta zaten olmayan, veriye dayalı bilgi veriyorsa gösterilir.
/// (Hoş geldin, bugünün seansı, kontrol hatırlatması ve "bugün tamam" mesajları
/// ana kartla aynı şeyi söyler.)
bool coachMessageAddsInfo(CoachMsg id, TodayMain main) {
  const duplicates = {
    CoachMsg.welcome,
    CoachMsg.welcomeTest,
    CoachMsg.today,
    CoachMsg.checkpointDue,
    CoachMsg.checkpointDueRef,
    CoachMsg.doneToday,
    CoachMsg.weekDoneToday,
    CoachMsg.remaining,
    CoachMsg.remainingOne,
    CoachMsg.nextUp,
  };
  if (duplicates.contains(id)) return false;
  if (main == TodayMain.missed && id == CoachMsg.missed) return false;
  return true;
}

/// Ertelenmiş test (başlangıç ya da kontrol): hafta başına bir kez ertelenir;
/// test erişimi kalır, yeniden zorlanmaz. Cihazda saklanır.
class CheckpointPostpone extends ChangeNotifier {
  static const key = 'evenly_checkpoint_postponed_v1';
  static final CheckpointPostpone instance = CheckpointPostpone();

  int? _week;
  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _week = p.getInt(key);
    _loaded = true;
    notifyListeners();
  }

  /// Bu kontrol haftası ertelendi mi.
  bool postponed(int? week) => week != null && _week == week;

  Future<void> postpone(int week) async {
    _week = week;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setInt(key, week);
  }
}
