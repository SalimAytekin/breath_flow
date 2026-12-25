import 'package:breathe_flow/evenly/premium/intro_paywall.dart';
import 'package:breathe_flow/evenly/today/today_state.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/coach_messages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// UX V2 §4: Bugün'ün tek ana görevi ve çakışma önceliği.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const base = TodayInputs(onboardingDone: true, onJourney: true);
  TodayInputs w({
    bool onboardingDone = true,
    bool onJourney = true,
    int? due,
    bool postponed = false,
    bool full = false,
    bool partial = false,
    bool resumable = false,
    bool rest = false,
    bool missed = false,
    bool active = false,
    bool rec = false,
    bool started = false,
  }) =>
      TodayInputs(
        onboardingDone: onboardingDone,
        onJourney: onJourney,
        started: started,
        dueCheckpoint: due,
        checkpointPostponed: postponed,
        fullToday: full,
        partialToday: partial,
        resumable: resumable,
        restDay: rest,
        missedThisWeek: missed,
        hasActiveProgram: active,
        hasSuggestion: rec,
      );

  group('öncelik', () {
    test('profil yoksa her şeyin önünde onboarding', () {
      expect(resolveToday(w(onboardingDone: false, due: 0, full: true)), TodayMain.onboarding);
    });
    test('henüz antrenman yokken ilk antrenman kartı (test altında)', () {
      expect(resolveToday(w(due: 0)), TodayMain.baseline);
      expect(resolveToday(w(due: 0, rest: true, missed: true)), TodayMain.baseline);
    });
    test('ilk antrenmandan sonra bekleyen başlangıç testi günün sırasını bozmaz', () {
      expect(resolveToday(w(due: 0, started: true, full: true)), TodayMain.completed);
      expect(resolveToday(w(due: 0, started: true, rest: true)), TodayMain.rest);
      expect(resolveToday(w(due: 0, started: true)), TodayMain.planned);
    });
    test('ertelenen başlangıç testi yeniden zorlanmaz', () {
      expect(resolveToday(w(due: 0, postponed: true)), TodayMain.planned);
    });
    test('tamamlanan gün özetle başlar; kontrol haftasının önüne geçer', () {
      expect(resolveToday(w(full: true)), TodayMain.completed);
      expect(resolveToday(w(full: true, due: 4)), TodayMain.completed);
      expect(resolveToday(w(full: true, partial: true)), TodayMain.completed);
    });
    test('kontrol haftası değerlendirmeyi öne çıkarır (ertelenmediyse)', () {
      expect(resolveToday(w(due: 4)), TodayMain.checkpoint);
      expect(resolveToday(w(due: 4, postponed: true)), TodayMain.planned);
    });
    test('devam kaydı varsa "Bugün ekranından devam" sözü her durumda tutulur', () {
      expect(resolveToday(w(due: 0, partial: true, resumable: true)), TodayMain.partial, reason: 'başlangıç testi kartı devamı gizlememeli');
      expect(resolveToday(w(due: 4, partial: true, resumable: true)), TodayMain.partial);
      expect(resolveToday(w(full: true, partial: true, resumable: true)), TodayMain.partial);
      expect(resolveToday(w(onboardingDone: false, resumable: true)), TodayMain.onboarding);
      // Devam kaydı yoksa test önceliği aynen sürer.
      expect(resolveToday(w(due: 0, partial: true)), TodayMain.baseline);
    });
    test('yarım seans, dinlenme ve kaçırılan günün önüne geçer', () {
      expect(resolveToday(w(partial: true, rest: true, missed: true)), TodayMain.partial);
    });
    test('dinlenme günü kaçırılan günün önünde', () {
      expect(resolveToday(w(rest: true, missed: true)), TodayMain.rest);
      expect(resolveToday(w(missed: true)), TodayMain.missed);
    });
    test('yolculuk + ek program: ana görev yolculuk', () {
      expect(resolveToday(w(active: true)), TodayMain.planned);
    });
    test('yolculuk yoksa program, sonra öneri', () {
      expect(resolveToday(w(onJourney: false, active: true)), TodayMain.program);
      expect(resolveToday(w(onJourney: false, rec: true)), TodayMain.suggested);
      expect(resolveToday(w(onJourney: false)), TodayMain.none);
      // yolculuk yokken kontrol testi ana görev olmaz
      expect(resolveToday(w(onJourney: false, due: 0, rec: true)), TodayMain.suggested);
    });
    test('varsayılan girdi', () => expect(resolveToday(base), TodayMain.planned));
  });

  group('sabit test zamanı (cihaz saati değişmez)', () {
    // Profil: duruş, başlangıç, ekipmansız, 20 dk, Pzt/Çar/Cum
    const weekdays = [1, 3, 5];
    final wed = DateTime(2026, 12, 16, 10); // Çarşamba (planlı)
    final sun = DateTime(2026, 12, 20, 10); // Pazar (dinlenme)

    test('Çarşamba planlı, Pazar dinlenme günü', () {
      expect(weekdays.contains(wed.weekday), isTrue);
      expect(weekdays.contains(sun.weekday), isFalse);
    });

    test('Pazartesi boşsa Çarşamba "kaçırıldı"; yapıldıysa değil', () {
      final empty = BodyProgress(persist: false);
      expect(missedThisWeek(empty, weekdays, wed), isTrue);
      final done = BodyProgress(persist: false)
        ..history.add(SessionRecord(at: DateTime(2026, 12, 14, 9), title: 't', seconds: 1200, exercises: 5));
      expect(missedThisWeek(done, weekdays, wed), isFalse);
    });

    test('bugün tam / yarım ayrımı; nefes antrenman sayılmaz', () {
      final p = BodyProgress(persist: false)
        ..history.add(SessionRecord(at: wed, title: 'n', seconds: 300, exercises: 1, kind: SessionRecord.kindMind));
      expect(fullToday(p, wed), isFalse);
      expect(partialToday(p, wed), isFalse);
      // Yarım kalan mola, tek seans ya da kendi kurduğu seans ana kartı değiştirmez.
      p.history.add(SessionRecord(at: wed, title: 'm', programId: 'desk_break', seconds: 90, exercises: 1, full: false));
      p.history.add(SessionRecord(at: wed, title: 'k', seconds: 300, exercises: 5, full: false));
      expect(partialToday(p, wed), isFalse);
      // Tamamlanan mola günün antrenmanı sayılmaz.
      p.history.add(SessionRecord(at: wed, title: 'm', programId: 'desk_break', seconds: 240, exercises: 4));
      expect(fullToday(p, wed), isFalse);
      p.history.add(SessionRecord(at: wed, title: 't', programId: BodyProgress.journeyId, seconds: 300, exercises: 5, full: false));
      expect(partialToday(p, wed), isTrue);
      p.history.add(SessionRecord(at: wed, title: 't', seconds: 1200, exercises: 5));
      expect(fullToday(p, wed), isTrue);
      expect(partialToday(p, wed), isFalse);
    });
  });

  test('koç mesajı kartı tekrar ediyorsa gizlenir', () {
    for (final id in [CoachMsg.welcome, CoachMsg.welcomeTest, CoachMsg.today, CoachMsg.checkpointDue, CoachMsg.doneToday]) {
      expect(coachMessageAddsInfo(id, TodayMain.planned), isFalse, reason: id.name);
    }
    for (final id in [CoachMsg.improved, CoachMsg.effortHard, CoachMsg.recoveryWeek, CoachMsg.streak, CoachMsg.comeback]) {
      expect(coachMessageAddsInfo(id, TodayMain.planned), isTrue, reason: id.name);
    }
    expect(coachMessageAddsInfo(CoachMsg.missed, TodayMain.missed), isFalse);
  });

  test('test ertelemesi cihazda kalır ve yalnız o haftaya uygulanır', () async {
    SharedPreferences.setMockInitialValues({});
    final a = CheckpointPostpone();
    await a.load();
    expect(a.postponed(0), isFalse);
    await a.postpone(0);
    final b = CheckpointPostpone();
    await b.load();
    expect(b.postponed(0), isTrue);
    expect(b.postponed(4), isFalse);
  });

  group('Premium teklifi', () {
    test('yalnız ilk başarılı tam antrenman sonucu', () {
      expect(IntroPaywall.qualifies(full: true, counts: true, safetyStop: false, items: 12), isTrue);
      expect(IntroPaywall.qualifies(full: false, counts: true, safetyStop: false, items: 12), isFalse, reason: 'yarım');
      expect(IntroPaywall.qualifies(full: true, counts: false, safetyStop: false, items: 12), isFalse, reason: 'çok kısa');
      expect(IntroPaywall.qualifies(full: true, counts: true, safetyStop: true, items: 12), isFalse, reason: 'güvenlik');
      expect(IntroPaywall.qualifies(full: true, counts: true, safetyStop: false, items: 1), isFalse, reason: 'tek hareket');
    });
    test('eski "gösterildi" bayrağı ve anahtarları korunur', () {
      expect(IntroPaywall.shownKey, 'evenly_intro_paywall_shown_v1');
      expect(IntroPaywall.firstResultKey, isNot(IntroPaywall.planSeenKey));
    });
  });
}
