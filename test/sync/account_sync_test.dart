// Hesap ve cihaz senaryoları: eski hesap yeni telefonda, yeni hesap, çıkış,
// tekrar giriş, hesap değişimi, misafir kaydı ve silinen hesap. Hiçbirinde
// plan ezilmez, kilo geçmişi silinmez, veriler hesaplar arasında karışmaz.
import 'dart:convert';

import 'package:breathe_flow/core/storage/device_only_store.dart';
import 'package:breathe_flow/evenly/sync/account_sync.dart';
import 'package:breathe_flow/evenly/sync/evenly_backup_merge.dart';
import 'package:breathe_flow/evenly/sync/evenly_cloud_backup.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:breathe_flow/providers/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_cloud_store.dart';

/// Gerçek depo gibi: bağlanmamış cihaz hesaba yazamaz.
class GatedCloud extends FakeCloudStore {
  String? claimed;
  @override
  bool get isUserLoggedIn => uid != null && uid == claimed;
  @override
  Future<bool> writeDoc(String c, String id, Map<String, dynamic> d) async {
    expect(isUserLoggedIn, isTrue, reason: 'bağlanmadan hesaba yazıldı');
    return super.writeDoc(c, id, d);
  }

  Map<String, dynamic>? doc(String uid, String id) {
    final raw = data['$uid/evenly']?[id]?['json'] as String?;
    if (raw == null) return null;
    final v = jsonDecode(raw);
    return v is Map<String, dynamic> ? v : {'list': v};
  }
}

/// Uyku/günlük gibi hesaba bağlı başka bir küme.
class Diary {
  List<String> rows = [];
  int clears = 0;
}

/// Telefon: kalıcı deposu [open] ile yeniden açılınca (uygulama kapanıp açılınca) durur.
class Phone {
  final GatedCloud cloud;
  Map<String, Object> prefs = {};
  Map<String, String> files = {};
  final Diary diary = Diary();
  late BodyProgress progress;
  late BodyProfile profile;
  late CoachHistory coach;
  late AccountSync sync;
  Phone(this.cloud);

  Future<void> open() async {
    SharedPreferences.setMockInitialValues(prefs);
    DeviceOnlyStore.resetForTest(memoryStore: files);
    cloud.claimed = null;
    progress = BodyProgress();
    profile = BodyProfile();
    coach = CoachHistory();
    await Future.wait([progress.ready, profile.ready, coach.ready]);
    sync = AccountSync(
      onClaim: (u) => cloud.claimed = u,
      backup: EvenlyCloudBackup(cloud: () => cloud, progress: progress, profile: profile, coach: coach, debounce: const Duration(days: 1))..attach(),
      scopes: [
        AccountScope(sync: () async {}, clear: () async => {diary.rows = [], diary.clears++}, hasData: () => diary.rows.isNotEmpty),
      ],
    );
    await sync.ready;
  }

  /// Telefonu bırak (başka telefona geç ya da uygulamayı kapat).
  Future<void> leave() async {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final p = await SharedPreferences.getInstance();
    prefs = {for (final k in p.getKeys()) 'flutter.$k': p.get(k)!};
    sync.backup.dispose();
  }

  Future<void> restart() async {
    await leave();
    await open();
  }

  Future<void> onboard({List<Goal> goals = const [Goal.posture], int minutes = 45, Set<Equipment> eq = const {Equipment.dumbbell}}) async {
    profile
      ..goals = List.of(goals)
      ..minutes = minutes
      ..equipment = Set.of(eq)
      ..onboardingDone = true;
    await profile.save();
    await progress.startJourney();
    await progress.setScreening('clear');
  }

  Future<void> workout(int index, {DateTime? at, bool pain = false}) async {
    final t = at ?? DateTime.now().add(Duration(minutes: ++_tick));
    await progress.recordSession(
      SessionRecord(at: t, title: 'Seans', programId: BodyProgress.journeyId, sessionIndex: index, seconds: 900, exercises: 6),
    );
    await progress.recordExerciseLogs([
      ExerciseLog(at: t, exerciseId: 'x$index', index: index, setsPlanned: 2, setsDone: 2, target: 10, done: 10, discomfort: pain),
    ]);
  }

  Future<void> login(String uid, {bool isNew = false}) async {
    cloud.uid = uid;
    await sync.onLogin(uid, isNew: isNew);
  }

  Future<void> logout({bool deleted = false}) async {
    cloud.uid = null;
    await sync.onLogout(deleted: deleted);
  }
}

/// Seanslar dakikalar arayla (aynı milisaniye tek kayıt sayılır).
var _tick = 0;

DateTime d(int day) => DateTime(2026, 11, day, 9);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => DeviceOnlyStore.resetForTest());

  /// Üç seans, dört kilo kaydı ve rızası olan eski hesap.
  Future<(GatedCloud, Phone)> oldAccount({bool consent = true}) async {
    final cloud = GatedCloud();
    final a = Phone(cloud);
    await a.open();
    await a.onboard();
    await a.login('eski', isNew: true);
    if (consent) await a.profile.setMetricsConsent(true);
    for (var i = 0; i < 4; i++) {
      await a.profile.setWeight(82.0 - i, at: d(1 + i * 7));
    }
    await a.profile.setMetrics(heightCm: 178, age: 40, sex: Sex.male);
    for (var i = 0; i < 3; i++) {
      await a.workout(i);
    }
    expect(await a.sync.backup.sync(), isTrue);
    await a.leave();
    return (cloud, a);
  }

  group('eski hesap, yeni telefon', () {
    test('"Hesabım var": soru doldurmadan plan, geçmiş ve ölçüler gelir', () async {
      final (cloud, a) = await oldAccount();
      final before = cloud.doc('eski', 'profile');
      final b = Phone(cloud);
      await b.open();
      await b.login('eski');
      expect(b.sync.phase, AccountPhase.idle);
      expect(b.profile.onboardingDone, isTrue, reason: 'tanışma yeniden sorulmaz');
      expect(
        [b.profile.goals, b.profile.minutes, b.profile.equipment],
        [
          [Goal.posture],
          45,
          {Equipment.dumbbell},
        ],
      );
      expect(b.progress.journeyIndex, 3);
      expect(b.progress.journeyAt, a.progress.journeyAt);
      expect(b.profile.weightLog.map((e) => e.kg), [82, 81, 80, 79]);
      expect((b.profile.weightKg, b.profile.heightCm), (79, 178));
      expect(b.progress.screening, isNull, reason: 'sağlık sonucu hesaba gitmez; bu telefonda yeniden sorulur');
      expect(cloud.doc('eski', 'profile'), before);
    });

    test('önce tanışmayı doldurup giren eski kullanıcının planı ezilmez', () async {
      final (cloud, a) = await oldAccount();
      final b = Phone(cloud);
      await b.open();
      await b.onboard(goals: [Goal.loseWeight], minutes: 20, eq: {Equipment.none}); // daha yeni
      await b.login('eski');
      expect(b.sync.phase, AccountPhase.idle, reason: 'yalnız cevap var, antrenman yok: soru çıkmaz');
      expect(
        [b.profile.goals, b.profile.minutes, b.profile.equipment],
        [
          [Goal.posture],
          45,
          {Equipment.dumbbell},
        ],
      );
      expect(b.progress.journeyAt, a.progress.journeyAt);
      expect(b.progress.journeyIndex, 3);
      expect(cloud.doc('eski', 'profile')!['minutes'], 45);
    });

    test('rıza kutusu boşken kilo geçmişi hesaptan silinmez', () async {
      final (cloud, _) = await oldAccount();
      final b = Phone(cloud);
      await b.open();
      b.profile.pendingMetricsConsent = false;
      await b.login('eski');
      // Bu telefonda sonradan yapılan plan değişikliği de silmez.
      b.profile.minutes = 30;
      await b.profile.save();
      expect(await b.sync.backup.sync(), isTrue);
      final p = cloud.doc('eski', 'profile')!;
      expect(p['minutes'], 30);
      expect((p['metrics']['log'] as List), hasLength(4));
      expect(p['metrics']['height'], 178);
    });

    test('rızayı ayarlardan açıkça geri almak hesaptaki kopyayı siler', () async {
      final (cloud, _) = await oldAccount();
      final b = Phone(cloud);
      await b.open();
      await b.login('eski');
      await b.profile.setMetricsConsent(false);
      await b.sync.backup.sync();
      expect(cloud.doc('eski', 'profile')!.containsKey('metrics'), isFalse);
      expect(b.profile.weightLog, hasLength(4), reason: 'telefonda kalır');
    });

    test('hesaba ulaşılamazsa hiçbir şey değişmez, yeniden denenir', () async {
      final (cloud, _) = await oldAccount();
      final before = jsonEncode(cloud.data);
      final b = Phone(cloud);
      await b.open();
      cloud.online = false;
      await b.login('eski');
      expect(b.sync.phase, AccountPhase.failed);
      expect(b.sync.isClaimedBy('eski'), isFalse);
      expect(jsonEncode(cloud.data), before);
      cloud.online = true;
      await b.sync.retry();
      expect(b.sync.phase, AccountPhase.idle);
      expect(b.profile.minutes, 45);
    });
  });

  group('misafir antrenmanı', () {
    test('yeni hesap: her şey sorulmadan aktarılır, sağlık sonucu telefonda kalır', () async {
      final cloud = GatedCloud()..uid = null;
      final b = Phone(cloud);
      await b.open();
      await b.onboard();
      await b.workout(0, pain: true);
      await b.profile.setWeight(70.5);
      await b.login('yeni', isNew: true);
      expect(b.sync.phase, AccountPhase.idle);
      expect(b.progress.journeyIndex, 1);
      expect(b.progress.screening, 'clear');
      expect(cloud.doc('yeni', 'progress')!['history'], hasLength(1));
      expect(cloud.doc('yeni', 'profile')!.containsKey('metrics'), isFalse, reason: 'rıza yok');
      final raw = jsonEncode(cloud.data);
      expect(raw.contains('screening') || raw.contains('discomfort'), isFalse);
      expect(raw.contains('70.5'), isFalse);
    });

    test('hesap açılırken bağlantı koparsa ilk antrenman kaybolmaz ve iki kez yazılmaz', () async {
      final cloud = GatedCloud();
      final b = Phone(cloud);
      await b.open();
      await b.onboard();
      await b.workout(0);
      expect(cloud.data, isEmpty, reason: 'misafirken hesaba hiçbir şey yazılmaz');
      cloud.online = false;
      await b.login('yeni', isNew: true);
      expect(b.progress.history.length, 1);
      await b.restart(); // oturum açık, uygulama yeniden başladı
      expect(b.progress.history.length, 1);
      cloud.online = true;
      await b.login('yeni');
      await b.login('yeni');
      expect(b.progress.history.length, 1);
      expect(b.progress.journeyIndex, 1);
      await b.leave();
      final c = Phone(cloud);
      await c.open();
      await c.login('yeni');
      expect(c.progress.history.length, 1, reason: 'öbür telefonda da tek kayıt');
      expect(c.progress.journeyIndex, 1);
    });

    test('kullanılmış hesap: sormadan ne yazılır ne silinir', () async {
      final (cloud, _) = await oldAccount();
      final before = jsonEncode(cloud.data);
      final b = Phone(cloud);
      await b.open();
      await b.onboard(minutes: 20);
      await b.workout(0);
      b.diary.rows = ['misafirin uykusu'];
      await b.login('eski');
      expect(b.sync.phase, AccountPhase.askGuest);
      expect(jsonEncode(cloud.data), before);
      // Soru yanıtlanmadan uygulama kapanıp açılsa da veri durur, yine sorulur.
      await b.restart();
      await b.login('eski');
      expect(b.sync.phase, AccountPhase.askGuest);
      expect(b.progress.history, hasLength(1));
      expect(b.diary.rows, isNotEmpty);
      expect(jsonEncode(cloud.data), before);
    });

    test('"Evet": antrenman bir kez eklenir, hesabın planı ilerlemez', () async {
      final (cloud, a) = await oldAccount();
      final b = Phone(cloud);
      await b.open();
      await b.onboard(minutes: 20);
      await b.workout(0);
      await b.profile.setWeight(78);
      await b.login('eski');
      await b.sync.answerGuest(keep: true);
      expect(b.progress.history, hasLength(4));
      expect((b.progress.journeyIndex, b.progress.journeyAt), (3, a.progress.journeyAt));
      expect(b.profile.minutes, 45);
      // Tekrar tekrar eşitleme, yeniden açılış ve diğer telefon: hep dört antrenman.
      for (var i = 0; i < 3; i++) {
        await b.restart();
        await b.login('eski');
      }
      expect(cloud.doc('eski', 'progress')!['history'], hasLength(4));
      expect(cloud.doc('eski', 'progress')!['completed'], {'journey': 3});
      expect(cloud.doc('eski', 'profile')!['metrics']['log'], hasLength(5));
      await b.leave();
      await a.open();
      await a.login('eski');
      expect(a.progress.history, hasLength(4));
      expect(a.progress.journeyIndex, 3);
    });

    test('"Evet" yazılırken bağlantı koparsa sonra mükerrer olmaz', () async {
      final (cloud, _) = await oldAccount();
      final b = Phone(cloud);
      await b.open();
      await b.onboard(minutes: 20);
      await b.workout(0);
      await b.login('eski');
      cloud.online = false;
      await b.sync.answerGuest(keep: true);
      expect(b.progress.history, isNotEmpty);
      cloud.online = true;
      await b.restart();
      await b.login('eski');
      await b.sync.backup.sync();
      expect(cloud.doc('eski', 'progress')!['history'], hasLength(4));
      expect(cloud.doc('eski', 'profile')!['minutes'], 45);
      expect(b.progress.journeyIndex, 3);
    });

    test('"Hayır": misafir verisi silinir, hesaba tek satırı geçmez', () async {
      final (cloud, _) = await oldAccount();
      final b = Phone(cloud);
      await b.open();
      await b.onboard(minutes: 20);
      await b.workout(0, pain: true);
      await b.profile.setWeight(55.5);
      b.diary.rows = ['misafirin uykusu'];
      await b.login('eski');
      await b.sync.answerGuest(keep: false);
      expect(b.progress.history, hasLength(3));
      expect(b.progress.exerciseLog.any((l) => l.discomfort), isFalse);
      expect(b.progress.screening, isNull);
      expect(b.profile.weightLog.any((e) => e.kg == 55.5), isFalse);
      expect(b.diary.rows, isEmpty);
      expect(jsonEncode(cloud.data).contains('55.5'), isFalse);
    });

    test('vazgeçip çıkış yapmak misafir verisini silmez', () async {
      final (cloud, _) = await oldAccount();
      final b = Phone(cloud);
      await b.open();
      await b.onboard();
      await b.workout(0);
      b.diary.rows = ['x'];
      await b.login('eski');
      await b.logout();
      expect(b.sync.phase, AccountPhase.idle);
      expect(b.sync.signedOut, isFalse);
      expect((b.progress.history.length, b.diary.rows.length, b.progress.screening), (1, 1, 'clear'));
    });

    test('uygulamayı kapatıp açmak misafir verisini silmez', () async {
      final cloud = GatedCloud()..uid = null;
      final b = Phone(cloud);
      await b.open();
      await b.onboard();
      await b.workout(0, pain: true);
      b.diary.rows = ['x'];
      for (var i = 0; i < 3; i++) {
        await b.restart();
        await b.sync.onLogout(); // Firebase her açılışta "oturum yok" bildirir
      }
      expect(b.progress.history, hasLength(1));
      expect(b.progress.screening, 'clear');
      expect(b.progress.exerciseLog.single.discomfort, isTrue);
      expect(b.profile.onboardingDone, isTrue);
      expect((b.diary.rows.length, b.diary.clears), (1, 0));
    });
  });

  group('çıkış ve hesap değişimi', () {
    test('çıkışta telefon temizlenir; aynı hesap girince rızasız ölçüler de döner', () async {
      final (cloud, a) = await oldAccount(consent: false);
      expect(cloud.doc('eski', 'profile')!.containsKey('metrics'), isFalse);
      await a.open();
      await a.login('eski');
      await a.logout();
      expect(a.sync.signedOut, isTrue);
      expect(a.progress.history, isEmpty);
      expect((a.profile.weightKg, a.profile.weightLog.length, a.profile.onboardingDone), (null, 0, false));
      await a.restart();
      expect(a.sync.signedOut, isTrue, reason: 'açılışta giriş ekranı gelir');
      await a.login('eski');
      expect(a.sync.phase, AccountPhase.idle);
      expect(a.profile.weightLog, hasLength(4));
      expect(a.profile.heightCm, 178);
      expect(a.progress.journeyIndex, 3);
    });

    test('çevrimdışı yapılan antrenman çıkıştan sonra kaybolmaz', () async {
      final (cloud, a) = await oldAccount();
      await a.open();
      await a.login('eski');
      cloud.online = false;
      await a.workout(3);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await a.logout();
      expect(a.progress.history, isEmpty, reason: 'sonraki kişi görmez');
      cloud.online = true;
      await a.login('eski');
      expect(a.progress.history, hasLength(4));
      expect(cloud.doc('eski', 'progress')!['history'], hasLength(4));
      expect(a.progress.journeyIndex, 4);
    });

    test('başka kişi aynı telefonda: hiçbir sağlık verisi karışmaz, ilk kişi verisini geri alır', () async {
      final (cloud, a) = await oldAccount(consent: false);
      await a.open();
      await a.login('eski');
      await a.logout();
      await a.login('ikinci', isNew: true);
      expect(a.sync.phase, AccountPhase.idle);
      expect(a.profile.onboardingDone, isFalse, reason: 'kendi tanışmasını yapar');
      expect(a.profile.hasMetrics, isFalse);
      await a.onboard(goals: [Goal.balance], minutes: 10);
      await a.profile.setMetricsConsent(true);
      await a.profile.setWeight(60.25);
      await a.sync.backup.sync();
      expect(cloud.doc('ikinci', 'profile')!['metrics']['log'], hasLength(1));
      expect(cloud.doc('ikinci', 'progress')!['history'], isEmpty);
      await a.logout();
      await a.login('eski');
      expect(a.profile.weightLog.map((e) => e.kg), [82, 81, 80, 79]);
      expect(
        [a.profile.goals, a.profile.minutes],
        [
          [Goal.posture],
          45,
        ],
      );
      expect(jsonEncode(cloud.data['eski/evenly']).contains('60.25'), isFalse);
    });

    test('çıkış yapılmadan başka hesap açılırsa da karışmaz', () async {
      final (cloud, a) = await oldAccount();
      await a.open();
      await a.login('eski');
      a.diary.rows = ['eskinin uykusu'];
      await a.login('ikinci', isNew: true);
      expect(a.progress.history, isEmpty);
      expect(a.profile.hasMetrics, isFalse);
      expect(a.diary.rows, isEmpty);
      expect(cloud.doc('ikinci', 'progress')!['history'], isEmpty);
    });

    test('çıkıştan sonra misafir başlayıp eski hesaba dönen kişi kasadaki ölçüleri kaybetmez', () async {
      final (cloud, a) = await oldAccount(consent: false);
      await a.open();
      await a.login('eski');
      await a.logout();
      await a.sync.startFresh();
      await a.onboard(minutes: 15);
      await a.workout(0);
      await a.login('eski');
      expect(a.sync.phase, AccountPhase.askGuest);
      await a.sync.answerGuest(keep: true);
      expect(a.progress.history, hasLength(4));
      expect(a.profile.minutes, 45);
      expect(a.profile.weightLog, hasLength(4));
    });

    test('silinen hesaptan telefonda hiçbir şey kalmaz', () async {
      final (_, a) = await oldAccount(consent: false);
      await a.open();
      await a.login('eski');
      await a.logout(deleted: true);
      expect(a.sync.signedOut, isFalse);
      expect(a.profile.hasMetrics || a.profile.onboardingDone || a.progress.history.isNotEmpty, isFalse);
      expect(a.files.containsKey('${EvenlyCloudBackup.vaultFile}.json'), isFalse);
    });

    test('bu sürümden önce bağlı olan telefon yeniden sorulmadan devam eder', () async {
      final (cloud, a) = await oldAccount();
      a.prefs.remove('flutter.${AccountSync.claimKey}');
      await a.open();
      expect(a.sync.isClaimedBy('eski'), isTrue);
      await a.login('eski');
      expect(a.sync.phase, AccountPhase.idle);
      expect(cloud.doc('eski', 'progress')!['history'], hasLength(3));
    });
  });

  group('kayıt kuralları', () {
    test('girilmeyen yaş, boy, kilo kaydedilmez; 70 kg geçmişe yazılmaz', () async {
      SharedPreferences.setMockInitialValues({});
      final p = BodyProfile();
      await p.ready;
      await p.setMetrics(sex: Sex.female);
      expect((p.weightKg, p.heightCm, p.birthYear, p.sex), (null, null, null, Sex.female));
      expect(p.weightLog, isEmpty);
      expect(p.energyBasis.kg, isNull);
      await p.setMetrics(heightCm: 170);
      expect((p.heightCm, p.sex, p.weightLog.length), (170, Sex.female, 0));
    });

    test('iki telefonun kilo kayıtları birleşir; aynı gün tek, silinen geri gelmez', () {
      Map<String, dynamic> e(int day, double kg, [int h = 9]) => {'at': DateTime(2026, 11, day, h).toIso8601String(), 'kg': kg};
      final m =
          mergeMetrics(
            {
              'kg': 80,
              'log': [e(1, 82), e(8, 80, 20)],
            },
            {
              'kg': 81,
              'height': 178,
              'log': [e(8, 81), e(9, 79)],
            },
          )!;
      expect((m['log'] as List).map((x) => x['kg']), [82, 80, 79]);
      expect((m['kg'], m['height']), (80, 178));
      final c =
          mergeMetrics(
            {'log': [], 'logClearedAt': DateTime(2026, 11, 8, 23).toIso8601String()},
            {
              'log': [e(1, 82), e(9, 79)],
            },
          )!;
      expect((c['log'] as List).map((x) => x['kg']), [79]);
    });

    test('yeni hesap, oluşturma ve ilk giriş anından anlaşılır', () {
      final t = DateTime(2026, 12, 1, 10);
      expect(AuthProvider.isJustCreated(t, t.add(const Duration(milliseconds: 300))), isTrue);
      expect(AuthProvider.isJustCreated(t, t.add(const Duration(days: 2))), isFalse);
      expect(AuthProvider.isJustCreated(null, t), isFalse);
    });
  });
}
