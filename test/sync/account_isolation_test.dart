// Aynı telefonu kullanan kişilerin hesaba gitmeyen kayıtları karışmaz: yarım
// seans, ağrı işaretleri, sağlık sonucu, hatırlatma, karışımlar, ertelenen
// test, nefes görseli, koç sesi ve görülen tanıtımlar.
import 'dart:convert';

import 'package:breathe_flow/core/storage/device_only_store.dart';
import 'package:breathe_flow/core/storage/local_owner.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/evenly/mind/breath_visual.dart';
import 'package:breathe_flow/evenly/mind/sounds/saved_mixes.dart';
import 'package:breathe_flow/evenly/sync/account_sync.dart';
import 'package:breathe_flow/evenly/sync/personal_prefs.dart';
import 'package:breathe_flow/evenly/today/today_state.dart';
import 'package:breathe_flow/features/body/application/evenly_voice.dart';
import 'package:breathe_flow/features/body/application/journey_reminder.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/phone.dart';

Future<SharedPreferences> get _p => SharedPreferences.getInstance();

/// Çözülmesi gerekmeyen, yalnız sahibine bakılan yarım seans.
Map<String, dynamic> _point(String key, {List<String> pain = const []}) => {
  'owner': LocalOwner.id,
  'key': key,
  'savedAt': DateTime.now().toIso8601String(),
  if (pain.isNotEmpty) 'discomfort': pain,
};

String? get _resumeKey => ResumeStore.instance.raw?['key'] as String?;

/// Bir kişinin bütün yerel ayarları.
Future<void> _personalise(Phone t, String who) async {
  await ResumeStore.instance.replace(_point('seans-$who', pain: ['agri-$who']));
  await const JourneyReminderPrefs(on: true, weekdays: [2, 4], hour: 7).save();
  t.reminderSet = true;
  await SavedMixStore.instance.save('Karışım $who', {'rain': 0.5});
  await CheckpointPostpone.instance.postpone(4);
  await BreathStylePref.next(); // bloom → wave
  final p = await _p;
  await p.setString(EvenlyVoice.prefKey('tr'), 'ses-$who');
  await p.setBool(EvIntro.key('safety'), true);
}

/// Telefonda önceki kişiden hiçbir yerel ayar kalmadı.
Future<void> _expectClean(Phone t) async {
  expect(ResumeStore.instance.raw, isNull);
  expect(await JourneyReminderPrefs.asked(), isFalse);
  expect(t.reminderSet, isFalse, reason: 'kurulu bildirim de kapanır');
  expect(SavedMixStore.instance.mixes, isEmpty);
  expect(CheckpointPostpone.instance.postponed(4), isFalse);
  expect(BreathStylePref.notifier.value, BreathStyle.bloom);
  final p = await _p;
  expect(p.getString(EvenlyVoice.prefKey('tr')), isNull);
  expect(await EvIntro.seen('safety'), isFalse, reason: 'güvenlik tanıtımını yeni kişi de görür');
  expect(t.progress.hasDiscomfort, isFalse);
  expect(t.progress.screening, isNull);
}

Future<void> _expectOwn(Phone t, String who) async {
  expect(_resumeKey, 'seans-$who');
  expect(ResumeStore.instance.raw!['discomfort'], ['agri-$who']);
  final r = await JourneyReminderPrefs.load();
  expect((r.on, r.weekdays.join(','), r.hour, t.reminderSet), (true, '2,4', 7, true));
  expect(SavedMixStore.instance.mixes.map((m) => m.name), ['Karışım $who']);
  expect(CheckpointPostpone.instance.postponed(4), isTrue);
  expect(BreathStylePref.notifier.value, BreathStyle.wave);
  expect((await _p).getString(EvenlyVoice.prefKey('tr')), 'ses-$who');
}

/// A hesabı: planı, ağrılı bir antrenmanı ve kişisel ayarları var.
Future<(GatedCloud, Phone)> _accountA() async {
  final cloud = GatedCloud();
  final t = Phone(cloud);
  await t.open();
  await t.onboard();
  await t.login('a', isNew: true);
  await t.workout(0, pain: true);
  await t.workout(1);
  await _personalise(t, 'A');
  expect(await t.sync.backup.sync(), isTrue);
  return (cloud, t);
}

void _expectNoHealthInCloud(GatedCloud cloud) {
  final raw = jsonEncode(cloud.data);
  for (final w in ['discomfort', 'screening', 'agri-', 'seans-', 'Karışım']) {
    expect(raw.contains(w), isFalse, reason: 'hesaba gitti: $w');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    DeviceOnlyStore.resetForTest();
    LocalOwner.id = LocalOwner.guest;
  });

  group('A → çıkış → B', () {
    test('B hiçbir kişisel kaydı görmez, B\'nin kayıtları A\'ya geçmez', () async {
      final (cloud, t) = await _accountA();
      await t.logout();
      await _expectClean(t);
      await t.login('b', isNew: true);
      await _expectClean(t);
      expect(t.progress.history, isEmpty);
      await t.onboard();
      await ResumeStore.instance.replace(_point('seans-B'));
      await SavedMixStore.instance.save('B karışımı', {'fire': 0.4});
      await t.logout();
      await t.login('a');
      await _expectOwn(t, 'A');
      await t.logout();
      await t.login('b');
      expect(_resumeKey, 'seans-B');
      expect(SavedMixStore.instance.mixes.map((m) => m.name), ['B karışımı']);
      expect(await JourneyReminderPrefs.asked(), isFalse);
      _expectNoHealthInCloud(cloud);
    });

    test('çıkış yapılmadan B girerse de karışmaz', () async {
      final (_, t) = await _accountA();
      await t.login('b', isNew: true);
      await _expectClean(t);
      await t.login('a');
      await _expectOwn(t, 'A');
      expect(t.progress.hasDiscomfort, isTrue);
    });

    test('haftalık etkinliğin yedek kopyası sonraki kişiye geri yüklenmez', () async {
      final (_, t) = await _accountA();
      await (await _p).setString('weekly_activities_backup', '[{"x":1}]');
      await t.logout();
      expect((await _p).containsKey('weekly_activities_backup'), isFalse);
    });
  });

  group('A → çıkış → tekrar A', () {
    test('ağrı işareti, sağlık sonucu ve bütün ayarlar döner; hesaba gitmez', () async {
      final (cloud, t) = await _accountA();
      final pain = t.progress.exerciseLog.firstWhere((l) => l.discomfort).key;
      await t.logout();
      await t.restart();
      await t.login('a');
      expect([for (final l in t.progress.exerciseLog) if (l.discomfort) l.key], [pain]);
      expect(t.progress.exerciseLog, hasLength(2), reason: 'kayıt iki kez eklenmez');
      expect(t.progress.history, hasLength(2));
      expect(t.progress.screening, 'clear');
      await _expectOwn(t, 'A');
      await t.sync.backup.sync();
      expect(t.progress.hasDiscomfort, isTrue, reason: 'sonraki eşitlemede de silinmez');
      expect(t.files.containsKey('${PersonalPrefs.vaultFile}.json'), isFalse, reason: 'kasa boşalır');
      _expectNoHealthInCloud(cloud);
    });

    test('art arda çıkış ve giriş hiçbir şeyi çoğaltmaz ya da düşürmez', () async {
      final (_, t) = await _accountA();
      for (var i = 0; i < 4; i++) {
        await t.logout();
        await t.login('a');
      }
      expect((t.progress.exerciseLog.length, t.progress.history.length), (2, 2));
      expect(t.progress.exerciseLog.where((l) => l.discomfort), hasLength(1));
      await _expectOwn(t, 'A');
    });

    test('kapatılmış hatırlatma kapalı döner, bildirim kurulmaz', () async {
      final (_, t) = await _accountA();
      await const JourneyReminderPrefs(on: false).save();
      t.reminderSet = false;
      await t.logout();
      await t.login('a');
      expect(await JourneyReminderPrefs.asked(), isTrue, reason: 'yeniden sorulmaz');
      expect(t.reminderSet, isFalse);
    });

    test('dördüncü hesaptan sonra telefonda en çok üç hesabın kaydı bekler', () async {
      final (_, t) = await _accountA();
      await t.logout();
      for (final u in ['b', 'c', 'd']) {
        await t.login(u, isNew: true);
        await t.onboard();
        await t.logout();
      }
      final v = jsonDecode(t.files['${PersonalPrefs.vaultFile}.json']!) as Map;
      expect(v.keys.toSet(), {'b', 'c', 'd'});
    });
  });

  group('misafir → yeni hesap', () {
    test('her şey bu kişinin: yarım seans dahil hesabında sürer', () async {
      final cloud = GatedCloud();
      final t = Phone(cloud);
      await t.open();
      await t.onboard();
      await t.workout(0, pain: true);
      await _personalise(t, 'M');
      final epoch = LocalOwner.epoch.value;
      await t.login('yeni', isNew: true);
      expect(LocalOwner.epoch.value, epoch, reason: 'açık ekranlar kapanmaz');
      await _expectOwn(t, 'M');
      expect(ResumeStore.instance.raw!['owner'], 'yeni');
      expect((t.progress.hasDiscomfort, t.progress.screening), (true, 'clear'));
      await t.logout();
      await _expectClean(t);
      await t.login('yeni');
      await _expectOwn(t, 'M');
      _expectNoHealthInCloud(cloud);
    });
  });

  group('misafir → mevcut hesap', () {
    /// A'nın kasası telefonda; sonra misafir ağrılı bir antrenman yapıp giriyor.
    Future<(GatedCloud, Phone)> guestThenA() async {
      final (cloud, t) = await _accountA();
      await t.profile.setMetricsConsent(true);
      await t.profile.setWeight(80);
      await t.sync.backup.sync();
      await t.logout();
      await t.sync.startFresh();
      await t.onboard();
      await t.workout(5, pain: true);
      await t.profile.setWeight(55.5);
      await t.progress.setScreening('needsClearance');
      await ResumeStore.instance.replace(_point('seans-M'));
      await CheckpointPostpone.instance.postpone(8);
      await SavedMixStore.instance.save('Karışım M', {'fire': 0.4});
      await t.login('a');
      return (cloud, t);
    }

    test('sorulmadan hiçbir şey birleşmez; vazgeçilirse misafir kaydı durur', () async {
      final (cloud, t) = await guestThenA();
      expect(t.sync.phase, AccountPhase.askGuest);
      await t.sync.answerGuest(keep: true);
      expect(t.sync.phase, AccountPhase.askHealth);
      expect(t.sync.claimedUid, isNull);
      expect(jsonEncode(cloud.data).contains('55.5'), isFalse);
      await t.logout();
      expect((_resumeKey, t.progress.screening, t.profile.weightKg), ('seans-M', 'needsClearance', 55.5));
    });

    test('antrenman eklenir, sağlık "Hayır": yalnız hesabın kendi sağlık kaydı kalır', () async {
      final (cloud, t) = await guestThenA();
      await t.sync.answerGuest(keep: true);
      await t.sync.answerHealth(keep: false);
      expect(t.sync.phase, AccountPhase.idle);
      expect(t.progress.history, hasLength(3));
      expect([for (final l in t.progress.exerciseLog) if (l.discomfort) l.exerciseId], ['x0']);
      expect(t.progress.screening, 'clear', reason: 'hesabın kendi cevabı');
      expect(t.profile.weightLog.map((e) => e.kg), [80]);
      expect(_resumeKey, 'seans-A', reason: 'misafirin yarım seansı hesaba geçmez');
      expect((CheckpointPostpone.instance.postponed(8), CheckpointPostpone.instance.postponed(4)), (false, true));
      expect(SavedMixStore.instance.mixes.map((m) => m.name).toSet(), {'Karışım M', 'Karışım A'});
      expect(jsonEncode(cloud.data).contains('55.5'), isFalse);
      _expectNoHealthInCloud(cloud);
    });

    test('sağlık "Evet": ağrı işareti telefonda kalır, sağlık sonucu yine geçmez', () async {
      final (cloud, t) = await guestThenA();
      await t.sync.answerGuest(keep: true);
      await t.sync.answerHealth(keep: true);
      expect(t.progress.exerciseLog.where((l) => l.discomfort).map((l) => l.exerciseId).toSet(), {'x0', 'x5'});
      expect(t.progress.screening, 'clear');
      _expectNoHealthInCloud(cloud);
    });

    test('"Hayır, bu telefondan sil": hesap kendi kaydıyla açılır', () async {
      final (_, t) = await guestThenA();
      await t.sync.answerGuest(keep: false);
      expect(t.sync.phase, AccountPhase.idle);
      expect(t.progress.history, hasLength(2));
      await _expectOwn(t, 'A');
    });

    test('bu telefonda kasası olmayan hesapta sağlık sorusu yeniden sorulur', () async {
      final (cloud, a) = await _accountA();
      await a.leave();
      final t = Phone(cloud);
      await t.open();
      await t.onboard();
      await t.workout(3);
      await t.login('a');
      await t.sync.answerGuest(keep: true);
      expect(t.sync.phase, AccountPhase.idle, reason: 'sağlık kaydı yok: ikinci soru çıkmaz');
      expect(t.progress.screening, isNull);
    });

    test('yalnız karışım ya da kısa seansta ağrı işareti varsa da sormadan silinmez', () async {
      final (cloud, a) = await _accountA();
      await a.leave();
      final t = Phone(cloud);
      await t.open();
      await SavedMixStore.instance.save('Misafir', {'rain': 0.3});
      await t.login('a');
      expect(t.sync.phase, AccountPhase.askGuest);
    });
  });

  group('kapatıp açma ve çevrimdışı', () {
    test('giriş açıkken yeniden başlatınca her şey yerinde', () async {
      final (_, t) = await _accountA();
      await t.restart();
      await t.login('a');
      await _expectOwn(t, 'A');
      expect((t.progress.hasDiscomfort, t.progress.screening), (true, 'clear'));
    });

    test('internetsiz çıkışta da saklanır; internet gelince girişte döner', () async {
      final (cloud, t) = await _accountA();
      cloud.online = false;
      await t.workout(2, pain: true);
      await t.logout();
      await _expectClean(t);
      await t.restart();
      await t.login('a');
      expect(t.sync.phase, AccountPhase.failed);
      expect(_resumeKey, isNull, reason: 'hesap doğrulanmadan gösterilmez');
      cloud.online = true;
      await t.sync.retry();
      await _expectOwn(t, 'A');
      expect(t.progress.exerciseLog.where((l) => l.discomfort), hasLength(2));
      expect(t.progress.history, hasLength(3));
    });

    test('girişten sonra bağlantı koparsa geri gelen kayıtlar kaybolmaz', () async {
      final (cloud, t) = await _accountA();
      await t.logout();
      // Hesap okunur, yazma sırasında bağlantı gider; uygulama kapanır.
      await t.login('a');
      cloud.online = false;
      await t.restart();
      await t.login('a');
      await _expectOwn(t, 'A');
      expect(t.progress.hasDiscomfort, isTrue);
    });

    test('bitmeyen internetsiz yazma çıkış temizliğini bekletmez, kayıt kaybolmaz', () async {
      final (cloud, t) = await _accountA();
      cloud.hang = true;
      await t.workout(2);
      t.sync.backup.sync().ignore(); // askıda
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await t.logout().timeout(const Duration(seconds: 2));
      expect(t.progress.history, isEmpty);
      await _expectClean(t);
      cloud.hang = false;
      await t.login('b', isNew: true);
      expect(t.progress.history, isEmpty);
      await t.login('a');
      expect(t.progress.history, hasLength(3));
      await _expectOwn(t, 'A');
    });

    test('girişteki eşitleme askıdayken de çıkış çalışır', () async {
      final (cloud, t) = await _accountA();
      await t.workout(2);
      cloud.hang = true;
      await t.login('a');
      await t.logout().timeout(const Duration(seconds: 2));
      expect(t.sync.claimedUid, isNull);
      await _expectClean(t);
    });

    test('cihaz içi depo yazılamazsa da kayıt kaybolmaz ve sonraki kişiye kalmaz', () async {
      final (_, t) = await _accountA();
      DeviceOnlyStore.resetForTest(); // platform klasörü yok: yazma başarısız
      await t.logout();
      await _expectClean(t);
      await t.login('b', isNew: true);
      await _expectClean(t);
      await t.login('a');
      await _expectOwn(t, 'A');
      expect(t.progress.hasDiscomfort, isTrue);
    });
  });

  group('hesap silme', () {
    test('silinen hesaptan kasada, ayarlarda ve sahipsizlerde iz kalmaz', () async {
      final (_, t) = await _accountA();
      await t.logout(deleted: true);
      await _expectClean(t);
      expect(t.files.keys.where((k) => k.contains('vault') || k.contains('unowned') || k.contains('resume')), isEmpty);
      final p = await _p;
      final all = jsonEncode({for (final k in p.getKeys()) k: p.get(k)}) + jsonEncode(t.files);
      for (final w in ['seans-A', 'agri-A', 'Karışım A', 'ses-A']) {
        expect(all.contains(w), isFalse, reason: w);
      }
    });

    test('başka hesabın bekleyen kaydına dokunulmaz', () async {
      final (_, t) = await _accountA();
      await t.logout();
      await t.login('b', isNew: true);
      await _personalise(t, 'B');
      await t.logout(deleted: true);
      await t.login('a');
      await _expectOwn(t, 'A');
    });
  });

  group('sahibi bilinmeyen eski kayıtlar', () {
    /// Önceki sürümün bıraktığı telefon.
    Future<Phone> old({String? uid, bool signedOut = false}) async {
      final cloud = GatedCloud();
      final t = Phone(cloud);
      t.prefs = {
        if (uid != null) 'flutter.${AccountSync.claimKey}': uid,
        if (signedOut) 'flutter.${AccountSync.signedOutKey}': true,
        'flutter.${ResumeStore.prefKey}': jsonEncode({'key': 'eski-seans', 'savedAt': DateTime.now().toIso8601String()}),
        'flutter.${SavedMixStore.key}': jsonEncode([
          {'id': 'm1', 'name': 'Eski', 'volumes': {'rain': 0.5}, 'at': '2026-11-01T00:00:00.000'},
        ]),
        'flutter.${CheckpointPostpone.key}': 4,
        'flutter.${JourneyReminderPrefs.key}': jsonEncode(const JourneyReminderPrefs(on: true).toJson()),
      };
      t.reminderSet = true;
      await t.open();
      return t;
    }

    test('yarım seans ve erteleme kimseye gösterilmez; karışım çalışmaya devam eder', () async {
      final t = await old(uid: 'a');
      expect(ResumeStore.instance.raw, isNull);
      expect(CheckpointPostpone.instance.postponed(4), isFalse);
      expect(SavedMixStore.instance.mixes, hasLength(1));
      expect((await JourneyReminderPrefs.load()).on, isTrue);
      // Yeni yazılanlar sahibinindir; eskiler hiçbir hesabın kasasına girmez.
      await SavedMixStore.instance.save('Yeni', {'fire': 0.5});
      await t.logout();
      await _expectClean(t);
      await t.login('b', isNew: true);
      await _expectClean(t);
      await t.login('a');
      expect(SavedMixStore.instance.mixes.map((m) => m.name), ['Yeni']);
      expect(await JourneyReminderPrefs.asked(), isFalse);
      expect(t.files['${PersonalPrefs.unownedFile}.json'], contains('Eski'), reason: 'silinmez, kenara konur');
    });

    test('çıkış yapılmış telefonda eski ayarlar sonraki kişiye kalmaz', () async {
      final t = await old(signedOut: true);
      await _expectClean(t);
      expect(t.files['${PersonalPrefs.unownedFile}.json'], contains('Eski'));
    });

    test('geçiş bir kez yapılır', () async {
      final t = await old(uid: 'a');
      await CheckpointPostpone.instance.postpone(4);
      await ResumeStore.instance.replace(_point('yeni-seans'));
      await t.restart();
      expect(CheckpointPostpone.instance.postponed(4), isTrue);
      expect(_resumeKey, 'yeni-seans');
    });
  });

  group('yarım seansta ağrı', () {
    test('yedeğe giren ayarlara yazılmaz; işaret okunamıyorsa devam teklif edilmez', () async {
      final t = Phone(GatedCloud());
      await t.open();
      await ResumeStore.instance.replace(_point('s', pain: ['agri']));
      expect((await _p).getString(ResumeStore.prefKey), isNot(contains('agri')));
      await ResumeStore.instance.load();
      expect(ResumeStore.instance.raw!['discomfort'], ['agri']);
      t.files.clear(); // yedekten dönen telefon: cihaz içi depo yok
      await ResumeStore.instance.load();
      expect(ResumeStore.instance.raw, isNull);
    });
  });
}
