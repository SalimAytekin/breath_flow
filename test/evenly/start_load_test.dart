import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/journey_logs.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/home_weights.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/domain/start_load.dart';
import 'package:breathe_flow/features/body/ui/home_weights_form.dart';
import 'package:breathe_flow/features/body/ui/load_ask_view.dart';
import 'package:breathe_flow/features/body/ui/load_sheet.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

/// Yeni bir hareketin kilosu: ihtiyatlı bir kiloyla başlanır, set sonunda "6 kg nasıl geldi?"
/// sorulur, "Tam" denince bulunmuş olur. Setler gerçek settir; kayda kendi kilosuyla girer.
const _curl = 'dumbbell_biceps_curl', _squat = 'goblet_squat', _row = 'dumbbell_row', _press = 'dumbbell_shoulder_press', _floor = 'dumbbell_floor_press';
const _bar = 'barbell_row', _carry = 'farmer_carry_march';

final _all = [for (var x = 1.0; x <= 30; x += 1) x];

Exercise _ex(String id) => uxContent.exercise(id)!;

BuiltItem _it(String id, {int sets = 4, BlockKind block = BlockKind.main}) {
  final e = _ex(id);
  return BuiltItem(exercise: e, block: block, sets: sets, dosage: e.dosage, restSeconds: 90);
}

(StartMove, StartLoad) _say(String id, double kg, LoadFeel feel, List<double> owned, {List<FeltSet> before = const [], double? bar}) =>
    StartRules.answer(_ex(id), kg, feel, before: before, owned: owned, bar: bar, at: DateTime(2026, 12, 29, 18));

/// Profile bağlı oynatıcı: ekranın yaptığı bağlantının aynısı.
SessionPlayerController _player(List<BuiltItem> items, BodyProfile p, BodyProgress g, {bool planned = false}) =>
    SessionPlayerController(items: items, library: uxContent.exercises)
      ..ownedLoads = p.dumbbells ?? const []
      ..bar = p.bar
      ..lastTime = ((e) => g.lastResult(e.id))
      ..plannedLoad = ((e) => p.plannedLoads[e.id])
      ..startLoad = ((e) => p.startLoads[e.id])
      ..startKg = ((e) => p.startKg(e, planned: planned))
      ..seeksLoad = g.seeksLoad
      ..onStart = ((e, v) => p.saveStart(e.id, v));

/// Seti bitirir (iki taraflı harekette iki taraf).
void _set(SessionPlayerController c) {
  while (c.phase != PlayerPhase.rest || c.restIsSideSwitch) {
    if (c.phase == PlayerPhase.done) return;
    c.skip();
  }
}

/// [strong]: bu kiloyu zorlanarak kaldırabilen kişi, hedefin üstünde kaç tekrar kaldığını söyler.
LoadFeel _person(double strong, double kg) {
  final spare = (strong / kg - 1) * 30;
  return spare >= 10 ? LoadFeel.veryLight : (spare >= 5 ? LoadFeel.light : (spare >= 1.5 ? LoadFeel.right : LoadFeel.heavy));
}

void main() {
  setUpAll(uxSetUpAll);
  setUp(() => SharedPreferences.setMockInitialValues({for (final id in ['safety', 'camera']) EvIntro.key(id): true}));

  group('kurallar', () {
    test('ilk set: yeni başlayan / düzenli çalışan, tek dambıl; halterde boş bar', () {
      final table = {
        (4.0, 8.0): ['goblet_squat', 'goblet_box_squat', 'dumbbell_sumo_squat', 'dumbbell_glute_bridge'],
        (3.0, 6.0): ['dumbbell_rdl', 'dumbbell_row', 'dumbbell_floor_press', 'farmer_carry_march', 'dumbbell_suitcase_carry'],
        (4.0, 6.0): ['dumbbell_calf_raise'],
        (2.0, 4.0): [
          'dumbbell_reverse_lunge', 'dumbbell_split_squat', 'dumbbell_single_leg_rdl', 'dumbbell_biceps_curl', 'hammer_curl', 'concentration_curl', //
          'dumbbell_shoulder_press', 'dumbbell_thruster',
        ],
        (1.0, 2.0): ['dumbbell_lateral_raise', 'dumbbell_reverse_fly', 'dumbbell_kickback', 'dumbbell_lying_triceps_extension'],
      };
      for (final MapEntry(key: (first, regular), value: ids) in table.entries) {
        for (final id in ids) {
          expect((StartRules.referenceKg(_ex(id)), StartRules.referenceKg(_ex(id), trained: true)), (first, regular), reason: id);
        }
      }
      final loaded = [for (final e in uxContent.exerciseList) if (tracksLoad(e)) e];
      expect({for (final ids in table.values) ...ids}, {for (final e in loaded) if (usesDumbbells(e)) e.id}, reason: 'değeri olmayan dambıllı hareket kalmaz');
      // Evdekilerden referansı aşmayan en ağırı; hepsi ağırsa hiçbiri önerilmez.
      expect(StartRules.startKg(_ex(_curl), [1, 2, 4]), 2);
      expect(StartRules.startKg(_ex(_curl), [1, 2, 4], trained: true), 4);
      expect(StartRules.startKg(_ex(_curl), [2.5, 5]), 2.5, reason: 'hepsi daha ağırsa en hafifi (K-59)');
      expect(StartRules.startKg(_ex(_curl), const []), isNull, reason: 'evdekiler bilinmiyorsa kişi seçer');
      final bars = [for (final e in loaded) if (!usesDumbbells(e)) e];
      expect(bars, isNotEmpty);
      for (final e in bars) {
        expect((usesBarbell(e), StartRules.startKg(e, [2, 4], bar: 10), StartRules.startKg(e, [2, 4])), (true, 10, null), reason: e.id);
      }
    });

    test('thruster kilosu yalnız düzenli çalışanda ya da kişisel plan verdiyse hazır gelir', () {
      final e = _ex('dumbbell_thruster');
      expect(StartRules.startKg(e, [2, 4]), isNull);
      expect(StartRules.startKg(e, [2, 4], planned: true), 2);
      expect(StartRules.startKg(e, [2, 4], trained: true), 4);
    });

    test('"Biraz hafif": alt vücutta %25, üst vücutta %20, izolasyonda %15; en çok 2,5 kg', () {
      for (final (id, kg, ok, no) in const [(_squat, 8.0, 10.0, 10.5), ('dumbbell_rdl', 6.0, 7.5, 8.0), (_row, 10.0, 12.0, 12.5), (_press, 5.0, 6.0, 6.5), (_curl, 10.0, 11.5, 12.0), ('dumbbell_calf_raise', 10.0, 11.5, 12.0)]) {
        final (up, s) = _say(id, kg, LoadFeel.light, [kg, ok]);
        expect((up, s.kg, s.found), (StartMove.up, ok, false), reason: id);
        final (gap, t) = _say(id, kg, LoadFeel.light, [kg, no]);
        expect((gap, t.kg, t.found), (StartMove.bigStep, kg, true), reason: '$id: aynı ağırlık kalır');
      }
      expect(_say(_squat, 20, LoadFeel.light, [20, 22.5]).$2.kg, 22.5);
      expect(_say(_squat, 20, LoadFeel.light, [20, 24]).$2.kg, 20);
    });

    test('"Çok hafif": büyük kaslarda en çok %50, küçük kaslarda 1 kg; halterde bir adım', () {
      expect(_say(_floor, 6, LoadFeel.veryLight, _all).$2.kg, 9);
      expect(_say(_squat, 8, LoadFeel.veryLight, [8, 13]).$1, StartMove.bigStep);
      for (final id in [_curl, 'dumbbell_lateral_raise', 'dumbbell_kickback', 'dumbbell_reverse_fly']) {
        expect(_say(id, 4, LoadFeel.veryLight, _all).$2.kg, 5, reason: id);
        expect(_say(id, 4, LoadFeel.veryLight, [4, 6]).$2.kg, 4, reason: id);
      }
      expect(_say(_bar, 20, LoadFeel.veryLight, const [], bar: 20).$2.kg, 30);
      expect(_say(_bar, 20, LoadFeel.light, const [], bar: 20).$2.kg, 22.5);
      expect(_say('barbell_curl', 10, LoadFeel.veryLight, const [], bar: 10).$2.kg, 12.5);
      // Hiçbir hareket ve ağırlıkta sınır aşılmaz.
      for (final e in uxContent.exercises.values.where(tracksLoad)) {
        for (var kg = 1.0; kg <= 40; kg += 0.5) {
          for (final f in [LoadFeel.veryLight, LoadFeel.light]) {
            final up = StartRules.heavier(e, kg, f, [for (var x = 0.5; x <= 80; x += 0.5) x]);
            if (up == null) continue;
            final most =
                f == LoadFeel.light
                    ? (kg * StartRules.raiseShare(e)).clamp(0, 2.5)
                    : (StartRules.small(e) ? (usesBarbell(e) ? 2.5 : 1.0) : kg * 0.5);
            expect(up - kg, lessThanOrEqualTo(most + 0.01), reason: '${e.id} $kg $f');
          }
        }
      }
    });

    test('"Tam" bitirir; "Ağır" hafif gelen kiloya döner, yoksa bir hafifini verir', () {
      final (m, s) = _say(_floor, 9, LoadFeel.right, _all, before: const [FeltSet(6, LoadFeel.veryLight)]);
      expect((m, s.kg, s.found, s.sets.length), (StartMove.right, 9, true, 2));
      expect(_say(_floor, 9, LoadFeel.heavy, [6, 9], before: const [FeltSet(6, LoadFeel.veryLight)]).$2.kg, 6);
      expect(_say(_floor, 9, LoadFeel.heavy, [6, 9], before: const [FeltSet(6, LoadFeel.veryLight)]).$2.found, isTrue, reason: 'arada denenmemiş kilo yok');
      expect(_say(_floor, 9, LoadFeel.heavy, _all, before: const [FeltSet(6, LoadFeel.veryLight)]).$2.found, isFalse, reason: '7 ve 8 var');
      final (down, d) = _say(_floor, 6, LoadFeel.heavy, _all);
      expect((down, d.kg, d.found), (StartMove.down, 5, false));
      // Ağır gelen kiloya yeniden çıkılmaz.
      expect(_say(_floor, 8, LoadFeel.veryLight, _all, before: const [FeltSet(9, LoadFeel.heavy)]).$2.kg, 8);
      expect(_say(_curl, 8, LoadFeel.heavy, [8, 12]).$1, StartMove.lightest);
      expect(_say(_curl, 8, LoadFeel.light, [6, 8]).$1, StartMove.heaviest);
      expect((_say(_curl, 8, LoadFeel.heavy, const []).$1, _say(_curl, 8, LoadFeel.light, const []).$1), (StartMove.pickDown, StartMove.pickUp), reason: 'evdekiler bilinmiyorsa kişi seçer');
      expect(_say(_bar, 20, LoadFeel.heavy, const [], bar: 20).$1, StartMove.lightest, reason: 'boş barın altına inilmez');
    });
  });

  group('antrenman', () {
    late BodyProfile p;
    late BodyProgress g;
    setUp(() async {
      p = BodyProfile()
        ..goals = [Goal.buildMuscle]
        ..equipment = {Equipment.dumbbell}
        ..dumbbells = List.of(_all);
      await p.ready;
      p.dumbbells = List.of(_all);
      g = BodyProgress(persist: false);
    });

    /// Antrenmanı yapar; [strong] verilirse her soruyu o güçteki kişi gibi cevaplar.
    List<double> train(String id, {double? strong, int sets = 4, DateTime? at}) {
      final c = _player([_it(id, sets: sets)], p, g)..start();
      for (var i = 0; i < sets; i++) {
        _set(c);
        if (strong != null && c.asked != null && c.askedKg != null) c.feel(_person(strong, c.askedKg!));
        if (c.phase == PlayerPhase.rest) c.skip();
      }
      while (c.phase != PlayerPhase.done) {
        c.skip();
      }
      final kgs = [for (final s in c.results[0]!) if (s.kg != null) s.kg!];
      g.exerciseLog.addAll(logsFromPlayer(c, index: g.exerciseLog.length, at: at ?? DateTime.now(), offPlan: true));
      c.dispose();
      return kgs;
    }

    test('set sonunda bir kez sorulur; kilo artar, "Tam" denince soru biter ve kayıt gerçektir', () {
      final c = _player([_it(_floor)], p, g)..start();
      expect((c.load, c.warmUpSet), (3, true), reason: 'ihtiyatlı referans');
      _set(c);
      expect((c.asked?.exercise.id, c.askedKg, c.step), (_floor, 3, null));
      c.feel(LoadFeel.veryLight);
      expect((c.asked, c.load, c.step!.move, c.step!.to, c.step!.found), (null, 4, StartMove.up, 4, false));
      c.setLoad(5); // kişi − ve + ile kendi istediğine çevirir
      expect((c.load, c.step!.to), (5, 5));
      c.skip();
      _set(c);
      expect(c.askedKg, 5);
      c.feel(LoadFeel.right);
      expect((c.step!.found, c.load, c.warmUpSet), (true, 5, false));
      c.skip();
      _set(c);
      expect(c.asked, isNull, reason: 'bulunan kilo bir daha sorulmaz');
      expect([for (final s in c.results[0]!) s.kg], [3, 5, 5]);
      c.dispose();
    });

    test('cevap verilmezse aynı kiloyla sürer ve sonraki setten sonra yine sorulur', () {
      final c = _player([_it(_floor)], p, g)..start();
      _set(c);
      c.skip();
      expect(c.load, 3);
      _set(c);
      expect(c.askedKg, 3);
      c.dispose();
    });

    test('üst dambıl iki katıysa kendiliğinden verilmez; kişi denerse o kilo da sorulur', () {
      p.dumbbells = const [2.5, 5, 7.5];
      final c = _player([_it(_press)], p, g)..start();
      c.setLoad(2.5);
      _set(c);
      c.feel(LoadFeel.veryLight);
      expect((c.step!.move, c.step!.found, c.load), (StartMove.bigStep, true, 2.5));
      c.setLoad(5);
      expect((c.step!.found, c.load), (false, 5));
      c.skip();
      _set(c);
      expect(c.askedKg, 5);
      c.feel(LoadFeel.heavy);
      expect((c.load, c.step!.found), (2.5, true), reason: 'hafif gelene döner, arada kilo yok');
      c.dispose();
    });

    test('yanlış dokunuş geri alınır: soru ve kilo eski hâline döner', () {
      final c = _player([_it(_floor)], p, g)..start();
      _set(c);
      c.feel(LoadFeel.veryLight);
      c.undoFeel();
      expect((c.asked?.exercise.id, c.askedKg, c.step, c.load), (_floor, 3, null, 3));
      expect(p.startLoads[_floor]?.sets ?? const [], isEmpty);
      c.feel(LoadFeel.heavy);
      expect(c.load, 2);
      c.dispose();
    });

    test('kilosu yazılmamış sette önce kilo sorulur; yazılmadan da devam edilir', () {
      p.dumbbells = const [];
      final c = _player([_it(_floor)], p, g)..start();
      expect(c.load, isNull);
      _set(c);
      expect((c.asksKg, c.askedKg), (true, null));
      c.editLastSet(kg: 6);
      expect((c.asksKg, c.askedKg), (false, 6));
      c.feel(LoadFeel.light);
      expect((c.step!.move, c.load), (StartMove.pickUp, 6), reason: 'evdekiler bilinmiyor: yenisini kişi seçer');
      c.dispose();
    });

    test('ağrı bildirilen harekette kilo aranmaz ve kaydı silinir', () {
      final c = _player([_it(_floor), _it(_row)], p, g)..start();
      _set(c);
      c.feel(LoadFeel.veryLight);
      c.skip();
      c.reportDiscomfort();
      expect(p.startLoads[_floor]?.kg, isNull);
      expect(c.items.every((i) => i.exercise.id != _floor) || c.itemIndex > 0, isTrue);
      c.dispose();
    });

    test('düşük kiloyla başlayan herkes en çok üç antrenmanda kendi kilosunu bulur, bir dahaki sefer onunla başlar', () {
      for (final id in [_floor, _squat, _row, _curl, _press]) {
        for (final strong in [3.0, 5.0, 8.0, 12.0, 18.0, 25.0]) {
          p.startLoads = {};
          g.exerciseLog.clear();
          final all = <double>[];
          var day = DateTime.now().subtract(const Duration(days: 20)), asked = 0;
          while (g.seeksLoad(_ex(id), p.startLoads[id]) && asked < 5) {
            all.addAll(train(id, strong: strong, at: day));
            final s = p.startLoads[id]!;
            p.startLoads = {id: StartLoad(at: day.subtract(const Duration(minutes: 20)), kg: s.kg, found: s.found, sets: s.sets)};
            expect(p.loadFor(_ex(id), last: g.lastResult(id)).kg, s.kg, reason: '$id $strong: sonraki antrenman bulunan kiloyla başlar');
            day = day.add(const Duration(days: 2));
            asked++;
          }
          final kg = p.startLoads[id]!.kg!;
          expect(asked, lessThanOrEqualTo(StartRules.maxWorkouts), reason: '$id $strong $all');
          expect(kg, lessThanOrEqualTo(strong), reason: '$id $strong $all: kaldıramayacağı kiloda kalmaz');
        }
      }
    });

    test('halter boş barla başlar ve adım adım çıkar', () async {
      p.equipment = {Equipment.barbell};
      expect(p.loadFor(_ex(_bar)).kg, isNull);
      await p.setBar(20);
      final kgs = train(_bar, strong: 45);
      expect(kgs.first, 20);
      expect(kgs, [20, 30, 45, 30], reason: 'ağır gelince hafif gelene döner');
      expect(_say(_bar, 30, LoadFeel.veryLight, const [], bar: 20, before: const [FeltSet(45, LoadFeel.heavy)]).$2.kg, 37.5, reason: 'aradaki ortadan denenir');
    });

    test('süreli taşıma da sorulur', () {
      expect(_ex(_carry).dosage.type, DosageType.time);
      final c = _player([_it(_carry)], p, g)..start();
      expect(c.load, 3);
      _set(c);
      expect(c.askedKg, 3);
      c.dispose();
    });

    test('geçmişi olan harekette sorulmaz; elle seçilen kilo cevaptan sonra gelir', () async {
      train(_floor);
      p.startLoads = {};
      expect(g.seeksLoad(_ex(_floor), null), isFalse);
      await p.saveStart(_row, StartLoad(at: DateTime.now().subtract(const Duration(minutes: 1)), kg: 9, found: true));
      expect(p.loadFor(_ex(_row)).kg, 9);
      await p.planLoad(_row, 12);
      expect(p.loadFor(_ex(_row)).kg, 12);
    });

    test('yedekte durur; eski deneme kaydı okunur, bozuk kayıt atılır', () async {
      await p.setBar(null);
      await p.saveStart(_curl, StartLoad(at: DateTime(2026, 12, 27), kg: 6, found: true, sets: const [FeltSet(4, LoadFeel.light), FeltSet(6, LoadFeel.right)]));
      final q = BodyProfile();
      await q.ready;
      await q.applyBackup(p.toBackup());
      expect((q.startLoads[_curl]!.kg, q.startLoads[_curl]!.found, q.startLoads[_curl]!.sets.last.feel), (6, true, LoadFeel.right));
      expect((q.barKg, q.bar), (0, null), reason: 'bilmiyor: bir daha sorulmaz, kilo uydurulmaz');
      await q.applyBackup({
        ...p.toBackup(),
        'trials': {
          'a': 3,
          'b': {'at': 'x'},
          'c': {'at': '2026-12-27', 'kg': -4, 'sets': [1, {'kg': 5, 'a': 'yok'}]},
          'd': {'at': '2026-12-27', 'kg': 6, 'sets': [{'kg': 5, 'a': 'easy'}, {'kg': 7, 'a': 'failed'}, {'kg': 6, 'a': 'unsure'}]},
        },
      });
      expect(q.startLoads.keys, {'c', 'd'});
      expect((q.startLoads['c']!.kg, q.startLoads['c']!.found), (null, false));
      expect(q.startLoads['d']!.found, isTrue);
      expect([for (final s in q.startLoads['d']!.sets) s.feel], [LoadFeel.light, LoadFeel.heavy]);
    });
  });

  test('ayarlanabilir dambıl en ağırı ve artışıyla yazılır; bilinmiyorsa 2 kg\'dan birer kilo', () {
    final d = HomeDumbbells()..adjustable = true;
    expect((d.kg, d.loads.first, d.loads.last, d.loads.length), (20, 2, 20, 19));
    d.step = 2.5;
    expect(d.loads, [2.5, 5, 7.5, 10, 12.5, 15, 17.5, 20]);
    d
      ..step = 0.5
      ..from = 1;
    expect(d.loads.take(3), [1, 1.5, 2]);
    d.kg = 0;
    expect(d.valid, isFalse);
    final f = HomeDumbbells(owned: const [4, 6, 10]);
    expect((f.adjustable, f.kg, f.range), (false, 10.0, null));
    expect(f.loads, [4, 6, 10]);
    final r = HomeDumbbells(owned: const [2.5, 5], range: const DumbbellRange(2.5, 5, 2.5));
    expect(r.adjustable, isTrue);
    expect(r.loads, [2.5, 5]);
  });

  group('ekran', () {
    late BodyProfile profile;
    late BodyProgress progress;
    void fresh({List<double>? owned = const [1, 2, 3, 4, 5, 6, 8, 10]}) {
      ResumeStore.instance.debugReset();
      profile = BodyProfile()
        ..goals = [Goal.buildMuscle]
        ..equipment = {Equipment.dumbbell}
        ..dumbbells = owned;
      progress = BodyProgress(persist: false);
    }

    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        (c) async => c.method == 'getVoices' ? <Object>[] : 1,
      );
      fresh();
    });

    Future<void> open(WidgetTester t, Widget w, {Size size = const Size(412, 915), Locale locale = const Locale('tr', 'TR'), double text = 1}) async {
      t.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpUx(t, w, access: EvenlyAccess(premium: true), profile: profile, progress: progress, size: size, locale: locale);
      await t.pump(const Duration(milliseconds: 50));
    }

    Future<void> settle(WidgetTester t) async {
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
    }

    Future<void> tap(WidgetTester t, Finder f) async {
      await t.tap(f);
      await settle(t);
    }

    Future<void> close(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    }

    SessionPlayerController player(WidgetTester t) => t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
    Widget session(List<BuiltItem> items) => SessionPlayerScreen(session: BuiltSession(title: const LText({'tr': 'a'}), items: items));

    testWidgets('set biter, soru ekranda gelir, cevap kiloyu değiştirir ve saklar; yazılan tekrar düzeltilebilir', (t) async {
      await open(t, session([_it(_floor), _it(_row)]));
      final c = player(t);
      _set(c);
      await settle(t);
      expect(find.text('ev.start.ask'.tr(args: ['3 kg'])), findsOneWidget);
      expect(find.byType(LoadAsk), findsOneWidget);
      await tap(t, find.text('ev.start.veryLight'.tr()));
      expect(find.byType(LoadChange), findsOneWidget);
      expect(c.load, 4);
      expect(profile.startLoads[_floor]!.kg, 4);
      c.skip();
      _set(c);
      await settle(t);
      await tap(t, find.text('ev.start.right'.tr()));
      expect(find.text('ev.start.found'.tr()), findsOneWidget);
      expect(profile.startLoads[_floor]!.found, isTrue);
      await tap(t, find.text('ev.start.undo'.tr()));
      expect(find.byType(LoadAsk), findsOneWidget);
      await close(t);
    });

    testWidgets('hazır program: kilolar baştan hazır, deneme kartı yok, "Başla" antrenmana götürür', (t) async {
      await open(t, SessionPreviewScreen(program: uxContent.program('dumbbell_strength')!, sessionIndex: 0));
      expect(find.text('ev.start.ready'.tr()), findsOneWidget);
      expect(find.byType(KgText), findsWidgets);
      expect(find.byType(HomeDumbbellForm), findsNothing);
      await tap(t, find.text('ev.start.edit'.tr()));
      expect(find.byType(PlannedLoadChip), findsWidgets);
      await close(t);
    });

    testWidgets('evdeki dambıllar sorulmadıysa önizlemede bir kez sorulur; çarpıyla kapanır', (t) async {
      fresh(owned: null);
      await open(t, SessionPreviewScreen(program: uxContent.program('dumbbell_strength')!, sessionIndex: 0));
      await tap(t, find.text('ev.home.title'.tr()));
      await tap(t, find.text('ev.home.adjust'.tr()));
      await tap(t, find.text('ev.common.save'.tr()));
      expect((profile.dumbbells!.first, profile.dumbbells!.last, profile.dumbbellRange), (2, 20, const DumbbellRange(2, 20, 1)));
      expect(find.text('ev.start.ready'.tr()), findsOneWidget, reason: 'cevaptan sonra kilolar gelir');
      await close(t);
    });

    for (final locale in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      testWidgets('küçük ekranda taşma yok: ${locale.languageCode}', (t) async {
        for (final (size, text) in const [(Size(320, 568), 1.0), (Size(320, 640), 1.5), (Size(360, 640), 1.3), (Size(412, 915), 1.0)]) {
          for (final (owned, id, a) in const [
            ([2.0, 3.0, 4.0, 5.0], _floor, LoadFeel.veryLight), //
            ([3.0, 20.0], _floor, LoadFeel.light),
            ([3.0], _floor, LoadFeel.heavy),
            ([2.0, 3.0], _carry, LoadFeel.right),
            (<double>[], _floor, LoadFeel.heavy),
          ]) {
            final where = '$size $text $id ${a.name}';
            // Önceki turun cevabı cihaz kaydından gelmesin.
            SharedPreferences.setMockInitialValues({for (final id in ['safety', 'camera']) EvIntro.key(id): true});
            fresh(owned: owned);
            await open(t, session([_it(id), _it(_row)]), size: size, locale: locale, text: text);
            final c = player(t);
            expect(t.takeException(), isNull, reason: '$where hazırlık');
            _set(c);
            await settle(t);
            expect(t.takeException(), isNull, reason: '$where soru');
            if (c.asksKg) {
              expect(find.text('ev.start.askKg'.tr()), findsOneWidget);
              c.editLastSet(kg: 6);
              await settle(t);
            }
            final tile = find.text('ev.start.${a.name}'.tr());
            expect(tile.hitTestable(), findsOneWidget, reason: where);
            await tap(t, tile);
            expect(c.step, isNotNull, reason: where);
            expect(t.takeException(), isNull, reason: '$where sonuç');
            await close(t);
          }
        }
      });
    }
  });
}
