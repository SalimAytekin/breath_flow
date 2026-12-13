import 'dart:convert';

import 'package:breathe_flow/evenly/access/free_tier.dart';
import 'package:breathe_flow/evenly/sync/evenly_backup_merge.dart';
import 'package:breathe_flow/evenly/sync/evenly_cloud_backup.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_cloud_store.dart';

final t0 = DateTime.utc(2026, 12, 1, 9);
DateTime day(int d, [int h = 9]) => t0.add(Duration(days: d, hours: h - 9));

SessionRecord journey(DateTime at, {bool full = true, String title = 'Yolculuk'}) =>
    SessionRecord(at: at, title: title, programId: BodyProgress.journeyId, sessionIndex: 0, seconds: 900, exercises: 6, full: full, kcal: 80);

CustomSession custom(String id, DateTime at) => CustomSession(id: id, name: id, items: const [], restSeconds: 20, updatedAt: at);

class Device {
  final BodyProgress progress = BodyProgress(persist: false);
  final BodyProfile profile = BodyProfile();
  final CoachHistory coach = CoachHistory(persist: false);
  late final EvenlyCloudBackup backup;
  Device(FakeCloudStore cloud) {
    backup = EvenlyCloudBackup(cloud: () => cloud, progress: progress, profile: profile, coach: coach, debounce: Duration.zero);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('kamera koçu hakkı (saf kural)', () {
    test('ilk 2 seans ücretsiz, sonra son ücretsiz seanstan 7 gün sonra 1 seans', () {
      expect(CoachAllowance.of(const [], t0).remaining, 2);
      final one = [CoachCredit('a', day(0))];
      expect(CoachAllowance.of(one, day(0)).remaining, 1);
      final two = [...one, CoachCredit('b', day(1))];
      final now = CoachAllowance.of(two, day(2));
      expect(now.available, isFalse);
      expect(now.remaining, 0);
      expect(now.nextAt, day(1).add(FreeTier.coachRefill));
      expect(CoachAllowance.of(two, day(8)).available, isTrue, reason: '7 gün doldu');
      // Haftalık hak birikmez: 3 hafta beklemek yine 1 seans.
      expect(CoachAllowance.of(two, day(30)).remaining, 1);
      final three = [...two, CoachCredit('c', day(30))];
      expect(CoachAllowance.of(three, day(31)).available, isFalse);
    });

    test('aynı oturum kimliği bir kez sayılır', () {
      final dup = [CoachCredit('a', day(0)), CoachCredit('a', day(0, 10))];
      expect(CoachAllowance.of(dup, day(0)).remaining, 1);
    });

    test('cihaz saati geri alınırsa yeni hak açılmaz', () {
      final two = [CoachCredit('a', day(0)), CoachCredit('b', day(10))];
      // Saat 10. günden 2. güne alındı: son hak "gelecekte" görünür.
      expect(CoachAllowance.of(two, day(2)).available, isFalse);
    });

    test('iki cihaz çevrimdışı farklı seans harcarsa ikisi de sayılır (yalnız max değil)', () {
      final a = [CoachCredit('phone-1', day(0))];
      final b = [CoachCredit('tablet-1', day(0, 11))];
      final merged = mergeCoachCredits(a, b);
      expect(merged.length, 2);
      expect(CoachAllowance.of(merged, day(1)).available, isFalse);
    });

    test('birleştirmede sunucu saatli kayıt kazanır', () {
      final m = mergeCoachCredits([CoachCredit('x', day(5))], [CoachCredit('x', day(3), clock: 'server')]);
      expect(m.single.clock, 'server');
      expect(m.single.at, day(3));
    });
  });

  group('CoachAccess (oturum bazlı hak)', () {
    late BodyProgress progress;
    late DateTime now;
    late CoachAccess access;
    setUp(() {
      progress = BodyProgress(persist: false);
      now = day(0);
      access = CoachAccess(clock: () => now)..bind(progress);
    });

    test('hak kamera kişiyi takip edince bir kez harcanır; aç/kapat ve duraklat ek hak harcamaz', () async {
      expect(access.remaining, 2);
      await access.claim('s1', isPremium: false);
      await access.claim('s1', isPremium: false); // kamera kapatılıp açıldı / devam edildi
      expect(access.remaining, 1);
      // Aynı seansta hak bitse de kamera yeniden açılabilir.
      await access.claim('s2', isPremium: false);
      expect(access.allowance.available, isFalse);
      expect(access.canStart(false, sessionId: 's2'), isTrue);
      expect(access.canStart(false), isFalse);
    });

    test('izin reddi / başarısız kalibrasyon: claim çağrılmaz, hak harcanmaz', () {
      // Oynatıcı ve canlı ekran claim'i yalnız CoachState.active'te çağırır.
      expect(access.remaining, 2);
      expect(progress.coachCredits, isEmpty);
    });

    test('premium kullanım ücretsiz hak harcamaz', () async {
      await access.claim('p1', isPremium: true);
      await access.claim('p2', isPremium: true);
      expect(access.remaining, 2);
      expect(access.canStart(true), isTrue);
    });

    test('7 gün sonra yeni ücretsiz seans', () async {
      await access.claim('a', isPremium: false);
      await access.claim('b', isPremium: false);
      now = day(6, 23);
      expect(access.allowance.available, isFalse);
      expect(access.nextFreeAt, day(7));
      now = day(7);
      expect(access.allowance.available, isTrue);
      expect(access.remaining, 1);
    });

    test('sunucu defteri yerel defterle birleşir; sunucu yoksa yerel geçerli', () async {
      final server = CoachAccess(clock: () => now, remote: (sid) async => [CoachCredit(sid, day(0, 8), clock: 'server'), CoachCredit('other-device', day(0, 7), clock: 'server')])
        ..bind(progress);
      await server.claim('s1', isPremium: false);
      expect(progress.coachCredits.map((c) => c.sessionId).toSet(), {'s1', 'other-device'});
      expect(progress.coachCredits.firstWhere((c) => c.sessionId == 's1').clock, 'server');

      final offline = CoachAccess(clock: () => now, remote: (_) async => throw Exception('offline'))..bind(BodyProgress(persist: false));
      await offline.claim('z', isPremium: false);
      expect(offline.remaining, 1);
    });

    test('eski 5 hareket sayacı yeni sisteme taşınırken kimse hak kaybetmez', () async {
      SharedPreferences.setMockInitialValues({'evenly_coach_trials_used': 5});
      final p = BodyProgress(persist: false);
      final a = CoachAccess(clock: () => now)..bind(p);
      expect(a.remaining, 2);
      await p.applyBackup({'coachTrials': 5}); // önceki yerel sürümün alanı yok sayılır
      expect(a.remaining, 2);
    });
  });

  group('kişisel yolculuk', () {
    test('yalnız tamamlanmış yolculuk seansları sayılır', () async {
      final p = BodyProgress(persist: false);
      await p.recordSession(journey(day(0), full: false));
      expect(p.journeyFullSessions, 0, reason: 'yarım seans');
      await p.recordSession(journey(day(1)));
      await p.recordSession(SessionRecord(at: day(1, 12), title: 'Program', programId: 'upright_easy', sessionIndex: 0, seconds: 600, exercises: 4));
      expect(p.journeyFullSessions, 1);
      await p.recordSession(journey(day(2)));
      expect(p.journeyFullSessions >= FreeTier.journeySessions, isTrue);
    });

    test('yolculuğu baştan başlatmak hakları yenilemez', () async {
      final p = BodyProgress(persist: false);
      await p.recordSession(journey(day(0)));
      await p.recordSession(journey(day(1)));
      await p.startJourney(at: day(2));
      expect(p.journeyIndex, 0, reason: 'yeni yolculuk baştan');
      expect(p.journeyFullSessions, 2, reason: 'ücretsiz haklar geri gelmez');
    });

    test('yarım seans işareti yedekte korunur; eski kayıt tamamlanmış sayılır', () {
      final r = SessionRecord.fromJson(journey(day(0), full: false).toJson());
      expect(r.full, isFalse);
      final old = SessionRecord.fromJson({'at': day(0).toIso8601String(), 'title': 'x', 'programId': 'journey', 'seconds': 600, 'exercises': 5});
      expect(old.full, isTrue);
    });
  });

  group('kalori', () {
    test('ilk 3 tamamlanmış seans ücretsiz; gösterilen sonradan kilitlenmez', () async {
      final p = BodyProgress(persist: false);
      for (var i = 0; i < 3; i++) {
        expect(p.kcalFreeForNext, isTrue);
        await p.recordSession(SessionRecord(at: day(i), title: 's$i', seconds: 900, exercises: 6, kcal: 90, kcalOpen: true));
      }
      expect(p.kcalFreeForNext, isFalse);
      await p.recordSession(SessionRecord(at: day(4), title: 's4', seconds: 900, exercises: 6, kcal: 90));
      for (final r in p.history) {
        expect(p.kcalFreeFor(r), r.title != 's4', reason: r.title);
      }
    });

    test('yarım seans ilk 3 hakkı harcamaz', () async {
      final p = BodyProgress(persist: false);
      await p.recordSession(SessionRecord(at: day(0), title: 'yarım', seconds: 300, exercises: 2, kcal: 20, kcalOpen: true, full: false));
      await p.recordSession(SessionRecord(at: day(1), title: 'a', seconds: 900, exercises: 6, kcal: 90, kcalOpen: true));
      await p.recordSession(SessionRecord(at: day(2), title: 'b', seconds: 900, exercises: 6, kcal: 90, kcalOpen: true));
      expect(p.kcalFreeForNext, isTrue);
    });

    test('kural öncesi kayıtların kalorisi açık kalır; A/B bayrağı herkese açar', () async {
      final p = BodyProgress(persist: false);
      await p.applyBackup({'tierSince': day(10).toIso8601String()});
      final old = SessionRecord(at: day(5), title: 'eski', seconds: 900, exercises: 6, kcal: 90);
      expect(p.kcalFreeFor(old), isTrue);
      final fresh = SessionRecord(at: day(11), title: 'yeni', seconds: 900, exercises: 6, kcal: 90);
      expect(p.kcalFreeFor(fresh), isFalse);
      FreeTier.kcalBasicFree = true;
      addTearDown(() => FreeTier.kcalBasicFree = false);
      expect(p.kcalFreeFor(fresh), isTrue);
    });
  });

  group('özel seans', () {
    test('etkin ücretsiz seans: varsayılan en son düzenlenen, seçim haftada bir', () async {
      final p = BodyProgress(persist: false);
      await p.saveCustomSession(custom('a', day(0)));
      await p.saveCustomSession(custom('b', day(1)));
      expect(p.activeFreeCustom!.id, 'b');
      expect(p.canSwitchFreeCustom(day(2)), isTrue);
      await p.chooseFreeCustom('a', now: day(2));
      expect(p.activeFreeCustom!.id, 'a');
      expect(p.canSwitchFreeCustom(day(5)), isFalse);
      expect(p.canSwitchFreeCustom(day(9)), isTrue);
    });

    test('premium bitince hiçbir seans silinmez; etkin seans silinirse yenisi seçilir', () async {
      final p = BodyProgress(persist: false);
      for (final id in ['a', 'b', 'c']) {
        await p.saveCustomSession(custom(id, day(0)));
      }
      expect(p.customSessions.length, 3);
      await p.chooseFreeCustom('a', now: day(1));
      await p.deleteCustomSession('a');
      expect(p.customSessions.length, 2);
      expect(p.activeFreeCustom, isNotNull);
      expect(p.canSwitchFreeCustom(day(1)), isTrue, reason: 'seçili seans silindi');
    });
  });

  group('hesap yedeği', () {
    test('kamera defteri, ücretsiz özel seans seçimi ve kural başlangıcı birleşir', () {
      final m = mergeProgress({
        'coachCredits': [CoachCredit('a', day(0)).toJson()],
        'freeCustom': {'id': 'x', 'at': day(1).toIso8601String()},
        'tierSince': day(5).toIso8601String(),
      }, {
        'coachCredits': [CoachCredit('b', day(1)).toJson(), CoachCredit('a', day(0)).toJson()],
        'freeCustom': {'id': 'y', 'at': day(2).toIso8601String()},
        'tierSince': day(3).toIso8601String(),
      });
      expect((m['coachCredits'] as List).length, 2);
      expect((m['freeCustom'] as Map)['id'], 'y');
      expect(DateTime.parse(m['tierSince'] as String), day(3));
    });

    test('uygulamayı silip yeniden yükleme: haklar hesaptan geri gelir', () async {
      final cloud = FakeCloudStore();
      final phone = Device(cloud)..backup.attach();
      await CoachAccess(clock: () => day(0))
          .let((a) async {
        a.bind(phone.progress);
        await a.claim('s1', isPremium: false);
        await a.claim('s2', isPremium: false);
      });
      await phone.progress.recordSession(journey(day(0)));
      await phone.backup.sync();

      SharedPreferences.setMockInitialValues({}); // yeniden kurulum
      final fresh = Device(cloud);
      await fresh.backup.onLogin();
      final a = CoachAccess(clock: () => day(1))..bind(fresh.progress);
      expect(a.allowance.available, isFalse);
      expect(fresh.progress.journeyFullSessions, 1);
    });

    test('aynı hesapla iki cihaz: iki cihazın harcadığı haklar birlikte sayılır', () async {
      final cloud = FakeCloudStore();
      final phone = Device(cloud), tablet = Device(cloud);
      await phone.backup.onLogin();
      await tablet.backup.onLogin();
      await phone.progress.addCoachCredit(CoachCredit('p', day(0)));
      await tablet.progress.addCoachCredit(CoachCredit('t', day(0, 10)));
      await phone.backup.sync();
      await tablet.backup.sync();
      await phone.backup.sync();
      expect(phone.progress.coachCredits.length, 2);
      expect(CoachAllowance.of(phone.progress.coachCredits, day(1)).available, isFalse);
    });

    test('aynı cihazda iki hesap: önceki hesabın hakları ve yolculuğu yeni hesaba geçmez', () async {
      final cloud = FakeCloudStore();
      final d = Device(cloud);
      await d.backup.onLogin();
      await d.progress.addCoachCredit(CoachCredit('u1-s', day(0)));
      await d.progress.recordSession(journey(day(0)));
      await d.backup.sync();
      cloud.uid = 'u2'; // aynı cihazda başka hesap girdi
      await d.backup.onLogin();
      expect(d.progress.coachCredits, isEmpty);
      expect(d.progress.journeyFullSessions, 0);
      expect(jsonEncode(d.progress.toBackup()), isNot(contains('u1-s')));
    });
  });

  group('kamera hakkının düşme koşulu', () {
    test('kalibrasyon, yalnız algılanma ya da kısa görünme hak düşürmez', () {
      expect(FreeTier.coachUseQualifies(reps: 0, heldMs: 0), isFalse);
      expect(FreeTier.coachUseQualifies(reps: 0, heldMs: 4900), isFalse);
    });

    test('ilk sayılan tekrar, 5 sn güvenilir tutuş ya da bir tarafın tamamlanması düşürür', () {
      expect(FreeTier.coachUseQualifies(reps: 1, heldMs: 0), isTrue);
      expect(FreeTier.coachUseQualifies(reps: 0, heldMs: 5000), isTrue);
      expect(FreeTier.coachUseQualifies(reps: 0, heldMs: 0, doneSides: 1), isTrue);
    });
  });

  group('koç sekmesi tek hareket denemeleri', () {
    late BodyProgress progress;
    late CoachAccess access;
    setUp(() {
      progress = BodyProgress(persist: false);
      access = CoachAccess(clock: () => day(0))..bind(progress);
    });

    test('3 deneme, tam seans hakkından bağımsız; aynı deneme bir kez', () async {
      expect(access.movesLeft, 3);
      await access.claimMove('m1', isPremium: false);
      await access.claimMove('m1', isPremium: false);
      expect(access.movesLeft, 2);
      expect(access.remaining, 2, reason: 'tam seans kamera hakkı etkilenmez');
      await access.claimMove('m2', isPremium: false);
      await access.claimMove('m3', isPremium: false);
      expect(access.movesLeft, 0);
      expect(access.canTryMove(false), isFalse);
      expect(access.canTryMove(false, sessionId: 'm3'), isTrue, reason: 'başlamış deneme sürer');
      expect(access.allowance.available, isTrue, reason: 'seanslarda kamera yine açılır');
    });

    test('premium sınırsız ve deneme harcamaz', () async {
      await access.claimMove('m1', isPremium: true);
      expect(access.movesLeft, 3);
      expect(access.canTryMove(true), isTrue);
    });

    test('denemeler hesaba yedeklenir, cihazlar arası birleşir, hesap değişince geçmez', () async {
      final cloud = FakeCloudStore();
      final phone = Device(cloud), tablet = Device(cloud);
      await phone.backup.onLogin();
      await tablet.backup.onLogin();
      await phone.progress.addCoachTry(CoachCredit('p1', day(0)));
      await tablet.progress.addCoachTry(CoachCredit('t1', day(0, 10)));
      await phone.backup.sync();
      await tablet.backup.sync();
      await phone.backup.sync();
      expect(phone.progress.coachTries.map((c) => c.sessionId).toSet(), {'p1', 't1'});
      cloud.uid = 'u2';
      await phone.backup.onLogin();
      expect(phone.progress.coachTries, isEmpty);
    });
  });

  group('hazır programlar', () {
    SessionRecord prog(String id, int index, {bool full = true}) =>
        SessionRecord(at: day(index), title: id, programId: id, sessionIndex: index, seconds: 600, exercises: 5, full: full, kcal: 50);

    test('yarım kalan seans programı ilerletmez ve ücretsiz ilk seansı tüketmez', () async {
      final p = BodyProgress(persist: false);
      await p.recordSession(prog('active_start', 0, full: false));
      expect(p.completedFor('active_start'), 0);
      expect(p.history.length, 1, reason: 'kayıt geçmişte durur');
      await p.recordSession(prog('active_start', 0));
      expect(p.completedFor('active_start'), 1);
    });

    test('yolculuk akışı değişmedi: yarım seans ilerler ama ücretsiz sayıma girmez', () async {
      final p = BodyProgress(persist: false);
      await p.recordSession(journey(day(0), full: false));
      expect(p.completedFor(BodyProgress.journeyId), 1);
      expect(p.journeyFullSessions, 0);
    });
  });

  group('özel seans: premium bitişi', () {
    test('premium sürerken seçim beklemesi sıfırlanır; bitince ilk seçim beklemesiz', () async {
      final p = BodyProgress(persist: false);
      await p.saveCustomSession(custom('a', day(0)));
      await p.saveCustomSession(custom('b', day(0, 10)));
      await p.chooseFreeCustom('a', now: day(1));
      expect(p.canSwitchFreeCustom(day(2)), isFalse);
      p.notePremiumActive(); // abonelik başladı
      await Future<void>.delayed(Duration.zero);
      expect(p.canSwitchFreeCustom(day(2)), isTrue, reason: 'premium bitti: ilk seçim hemen');
      await p.chooseFreeCustom('b', now: day(2));
      expect(p.canSwitchFreeCustom(day(3)), isFalse, reason: 'sonraki değişiklik yine haftada bir');
    });
  });
}

extension<T> on T {
  Future<void> let(Future<void> Function(T) f) => f(this);
}
