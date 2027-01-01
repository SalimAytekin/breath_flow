import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/body_models.dart';
import '../domain/exercise_goal.dart' show MoveTip;
import '../domain/home_weights.dart';
import '../domain/journey_v2/performance.dart' show ExerciseLog;
import '../domain/journey_v2/progression.dart' show lighterThan;
import '../domain/prep_set.dart';
import '../domain/same_movement.dart';
import '../domain/session_builder.dart';
import '../domain/set_tracking.dart';
import '../domain/start_load.dart';
import '../domain/strength.dart';

enum PlayerPhase { ready, work, rest, done }

/// Oynatıcı olayları: sesli rehber ve titreşim bunları dinler.
enum PlayerEvent { workStarted, restStarted, rep, targetMet, sideSwitch, countdown, finished, loadFelt }

/// "6 kg nasıl geldi?" cevabının sonucu: neyle yapıldı, sırada kaç kilo var.
class LoadStep {
  final StartMove move;
  final double from;
  final StartLoad start;

  /// Cevabı verilen hareket ve sırası.
  final Exercise exercise;
  final int index;
  const LoadStep(this.move, this.from, this.start, this.exercise, this.index);

  double get to => start.kg!;
  bool get found => start.found;
}

/// Seans oynatıcısının durum makinesi. Arayüzden bağımsızdır ve
/// [tick] elle çağrılarak test edilebilir.
///
/// Akış: hazırlan (kişi "Hazırım" deyince, [holdReady]) → çalışma → (taraf değişimi 5 sn) → set arası
/// dinlenme → … → hareketler arası dinlenme + geçiş → … → bitti.
///
/// Tekrarlı hareketlerde sayaç kameraya değil TEMPOYA dayanır: her
/// `secondsPerRep` saniyede bir tekrar sayılır; bu yalnız yol göstericidir ve
/// arayüzde açıkça "tempo" olarak yazılır. Ana hareketlerde ([userEndsSet]) sayaç
/// hedefte durur, seti kişi "Bitti" ile bitirir ve gerçek tekrarı ile ağırlığı
/// yazılır ([results]). Isınma, esneklik ve eklem hareketleri kendiliğinden akar.
class SessionPlayerController extends ChangeNotifier {
  static const readySeconds = 3;

  /// "Hazırım"dan sonra telefonu bırakıp yerini almaya zaman.
  static const placeSeconds = 5;

  /// Ayaktan (ya da oturuştan) yere, yerden ayağa geçerken en az bu kadar ara. Planın süresine
  /// katılmaz: birkaç saniye yüzünden planda hareket eksilmesin.
  static const postureSeconds = 15;

  /// [a] bitince [b] başlayana kadar geçen ara.
  static int gapBetween(BuiltItem a, BuiltItem b) {
    final gap = a.restSeconds + SessionBuilder.transitionSeconds;
    final floor = (a.exercise.position == Position.floor) != (b.exercise.position == Position.floor);
    return floor && gap < postureSeconds ? postureSeconds : gap;
  }

  /// Duraklatmadan dönünce süren setten önceki kısa geri sayım.
  static const leadInSeconds = 3;

  /// Seans ağırlıklı hareketle başlıyorsa ya da ağırlıklı harekete geçildiyse: ağırlığı alıp seçmeye zaman.
  static const loadReadySeconds = 15;
  static const sideSwitchSeconds = SessionBuilder.sideSwitchSeconds;

  final List<BuiltItem> items;
  final Map<String, Exercise> library;
  final void Function(PlayerEvent event, SessionPlayerController c)? onEvent;

  /// Bu seansta ağrı bildirilen hareketler (yarım seansa devamda öncekiler dahil).
  /// Yalnız bu seans boyunca, bellekte: hiçbiri yeniden gelmez ve önerilmez.
  final Set<String> reportedIds;

  /// Kolay sürümü kişinin ekipmanına ve tercihlerine göre çözer; yoksa null.
  final Exercise? Function(Exercise easier)? fitEasier;

  SessionPlayerController({
    required List<BuiltItem> items,
    this.library = const {},
    this.onEvent,
    Set<String> reported = const {},
    this.fitEasier,
  }) : items = List.of(items),
       reportedIds = {...reported} {
    final first = _nextAllowed(0);
    if (first > 0 && first < this.items.length) {
      removedAt.addAll([for (var i = 0; i < first; i++) i]);
      itemIndex = first;
    }
    if (itemIndex >= this.items.length) return;
    if (tracksLoad(item.exercise)) remaining = loadReadySeconds;
  }

  /// Bu seansta ağrı bildirildi mi (aynı hareketin başka kimliği de sayılır).
  bool isReported(Exercise e) => SameMovement.isIn(e, reportedIds);

  int _nextAllowed(int from) {
    var i = from;
    while (i < items.length && isReported(items[i].exercise)) {
      i++;
    }
    return i;
  }

  PlayerPhase phase = PlayerPhase.ready;
  int itemIndex = 0;
  int setIndex = 0;
  int side = 0;
  int remaining = readySeconds;
  int workElapsed = 0;
  int reps = 0;
  bool paused = false;
  int totalSeconds = 0;
  int workSeconds = 0;
  int completedItems = 0;
  int skippedItems = 0;
  int easierSwaps = 0;

  // ── Hareket bazında sonuç (Exercise Journey V2 performans kaydı) ──
  /// Hareket sırası → tamamlanan set sayısı.
  final Map<int, int> setsDoneAt = {};

  /// Süreli sette "Bitti" ile erken kapatılan en kısa süre (sn).
  final Map<int, int> shortAt = {};

  /// Hareket sırası → yapılan setler. Hedef hazır yazılır, kişi düzeltir ([editLastSet]).
  final Map<int, List<SetResult>> results = {};

  /// Hareket sırası → kişinin seçtiği ağırlık (sonraki setlere taşınır).
  final Map<int, double> _loads = {};

  /// Hareket sırası → kişinin seçtiği dambıl sayısı.
  final Map<int, int> _dumbbells = {};

  /// Dinlenmede sonraki setin ağırlığı ayrıca seçildi: biten setin düzeltmesi onu değiştirmez.
  bool _nextChosen = false;

  /// Son biten set: (hareket sırası, set sırası). Dinlenmede düzeltilebilir.
  (int, int)? lastSet;

  /// Yarıda kolaylaştırılan ya da değiştirilen hareketlerin yapılmış setleri.
  final List<(BuiltItem, List<SetResult>)> leftBehind = [];

  /// Hareketin önceki sonucu ve bugün önerilen ağırlığı (oynatıcı ekranı verir).
  ExerciseLog? Function(Exercise e)? lastTime;
  double? Function(Exercise e)? suggestedLoad;

  /// Set sonundaki cevaplarla bulunan ağırlık ve ilk setin referansı (oynatıcı ekranı verir).
  StartLoad? Function(Exercise e)? startLoad;
  double? Function(Exercise e)? startKg;

  /// Önizlemede seçilen ağırlık, evdeki dambıllar ve sayısı (oynatıcı ekranı verir).
  PlannedLoad? Function(Exercise e)? plannedLoad;
  List<double> ownedLoads = const [];
  int? ownedDumbbells;

  /// Boş barın kilosu; bilinmiyorsa null.
  double? bar;

  /// Düzenli çalışan kişinin ilk set referansı ayrıdır.
  bool trained = false;

  /// Bu setin yarıştığı sayılar ([loaded]: ağırlığı yazılı mı).
  SetRace? Function(BuiltItem it, int set, {required bool loaded, int? dumbbells})? race;

  /// Süren setin yarışı; yalnız kişinin bitirdiği setlerde.
  SetRace? get rival => userEnds && prep == null ? race?.call(item, setIndex, loaded: load != null, dumbbells: dumbbellsAt(itemIndex)) : null;

  /// Geçen seferki tekrar, bugünkü sayaçla aynı ölçüde. Ağırlık değiştiyse ya da
  /// bugünün hedefinden çoksa yok.
  int? get rivalReps {
    final last = rival?.last;
    if (last == null || last.kg != load || dosage.amount <= 0) return null;
    final n = last.amount * (target ~/ dosage.amount);
    return n > 0 && n <= target ? n : null;
  }

  /// Az önce biten set bir şeyi geçti mi (kişi düzelttikçe yeniden hesaplanır).
  SetWin? get win {
    final l = lastSet, e = editable;
    if (l == null || e == null) return null;
    return race?.call(e.$1, l.$2, loaded: e.$3.kg != null, dumbbells: e.$3.dumbbells)?.win(e.$3, earlier: results[l.$1]!.take(l.$2));
  }

  // ── Hazırlık seti (bkz. [PrepSet]) ──

  /// Isınma yapılmadı: kişi kapattı (oynatıcı ekranı verir) ya da baştan atladı.
  bool coldStart = false;
  bool _warmed = false;
  int? _prepFor, _preparedAt;
  PrepSet? _prep;

  /// Sıradaki ya da süren set hazırlıksa o; yoksa null. Harekete gelince bir kez belirlenir.
  PrepSet? get prep {
    if (!coldStart || phase == PlayerPhase.done) return null;
    if (_prepFor != itemIndex) {
      _prepFor = itemIndex;
      _prep = _findPrep();
    }
    return _prep;
  }

  /// Hazırlık az önce bitti, asıl ilk set daha yapılmadı.
  bool get prepared => _preparedAt == itemIndex && setIndex == 0;

  PrepSet? _findPrep() {
    if (setIndex > 0 || side > 0 || _preparedAt != null || !PrepSet.isHeavy(item)) return null;
    final group = PrepSet.groupOf(item.exercise);
    for (final i in setsDoneAt.keys) {
      if (i < items.length && items[i].block == BlockKind.main && (PrepSet.isHeavy(items[i]) || PrepSet.groupOf(items[i].exercise) == group)) return null;
    }
    return PrepSet.of(item, loadAt(itemIndex), owned: ownedLoads, bar: bar, trained: trained);
  }

  /// Hazırlık bitti ya da atlandı: asıl ağırlığa geçilen ara.
  bool get changesUp => _changesUp && (phase == PlayerPhase.rest || waitsReady);
  bool _changesUp = false;

  void _endPrep(int rest) {
    _prep = null;
    _preparedAt = itemIndex;
    _changesUp = true;
    side = 0;
    _rest(rest);
  }

  /// Hazırlığı atlar: asıl ilk sete geçilir. Süren dinlenme kısalmaz.
  void skipPrep() {
    if (prep == null) return;
    _endPrep(phase == PlayerPhase.work || remaining < loadReadySeconds ? loadReadySeconds : remaining);
    notifyListeners();
  }

  /// Bugün için ağırlık tavsiyesi; yoksa null.
  MoveTip? Function(Exercise e)? loadAdvice;

  /// Kullanıcının atladığı hareketler.
  final Set<int> skippedAt = {};

  /// Rahatsızlık nedeniyle durdurulan hareketler ve o ana kadar yapılan set.
  final List<(BuiltItem, int)> stoppedForDiscomfort = [];

  /// Rahatsızlıktan sonra yerine bir şey konmadan çıkarılan sıralar.
  final Set<int> removedAt = {};

  /// Seans erken bitirildiyse o andaki sıra (sonrakiler yapılmadı).
  int? endedAt;

  /// Kamera koçu açıkken tekrarları kamera sayar ([setCameraReps]); tempo
  /// sayacı durur. Kullanıcı yine "Bitti" ile seti kapatabilir.
  bool cameraReps = false;

  /// Taraf başına yapılan sette ilk tarafta kameranın saydığı tekrar.
  int? _firstSideReps;

  /// Bu tarafta kamera açıldı mı, tekrar saydı mı; sette hiç sayamadığı bir taraf oldu mu.
  bool _cameraOn = false, _cameraCounted = false, _cameraBlind = false;

  /// Kamera koçu açıkken: hazırlık/dinlenme bitince çalışmaya geçiş koçun
  /// kişiyi görüp kalibre olmasını bekler ([canStartWork]); kameranın saymadığı
  /// setlerde (süre, tempo) sayaç yalnız kişi hareketteyken işler
  /// ([canCountWork]). null = beklemez.
  bool Function()? canStartWork;
  bool Function()? canCountWork;

  /// Sayaç bitti ama koç henüz kişiyi görmedi.
  bool waitingForCoach = false;

  /// Kişi pozisyonda değil, sayaç duruyor.
  bool workTimePaused = false;

  /// Dinlenme bir taraf değişimi mi?
  bool restIsSideSwitch = false;

  Timer? _timer;

  BuiltItem get item => items[itemIndex];
  Dosage get dosage => prep == null ? item.dosage : item.dosage.withAmount(prep!.reps);
  bool get isReps => dosage.type == DosageType.reps;

  /// İki taraf ayrı ayrı mı yapılıyor (arada taraf değişimi var mı)? Sırayla yapılan
  /// harekette iki taraf tek settedir.
  bool get sided => dosage.perSide && !item.exercise.alternates;

  /// Setin hedefi: sırayla yapılan harekette iki tarafın toplamı.
  int get target => dosage.perSide && item.exercise.alternates ? dosage.amount * 2 : dosage.amount;

  /// Şu anki seti kişi mi bitiriyor.
  bool get userEnds => userEndsSet(item);

  /// Tempo hedefe ulaştı, kişi hâlâ yapıyor olabilir: "Bitti" bekleniyor.
  bool get targetMet => phase == PlayerPhase.work && userEnds && !cameraReps && reps >= target;

  /// Hareketin ağırlığı: kişinin seçtiği, yoksa [workingLoad]. Hazırlıkta hafif olan.
  double? get load => prep == null ? loadAt(itemIndex) : prep!.kg;

  /// Bu sette ağırlık gösterilir ve seçilir mi (ağırlıksız hazırlıkta hayır).
  bool get showsLoad => tracksLoad(item.exercise) && (prep == null || prep!.kg != null);
  double? loadAt(int i) => tracksLoad(items[i].exercise) ? _loads[i] ?? workingAt(i).kg : null;

  /// Dambıllı harekette kaç dambıl; diğerlerinde null.
  int? dumbbellsAt(int i) => usesDumbbells(items[i].exercise) ? _dumbbells[i] ?? workingAt(i).dumbbells : null;

  WorkingLoad workingAt(int i) {
    final e = items[i].exercise;
    return workingLoad(
      e,
      planned: plannedLoad?.call(e),
      last: lastTime?.call(e),
      suggested: suggestedLoad?.call(e),
      owned: ownedDumbbells,
      start: startOf(e),
      startKg: startKg?.call(e),
    );
  }

  /// Sıradaki setin ağırlığı. Dinlenmede de seçilebilir; biten setin kaydı değişmez.
  void setLoad(double kg, {int? dumbbells}) {
    if (!tracksLoad(item.exercise)) return;
    if (dumbbells != null) _dumbbells[itemIndex] = dumbbells;
    if (prep case final p?) {
      // Hazırlığın ağırlığı değişir; asıl setlerinki yerinde kalır.
      _prep = PrepSet(kg: kg, reps: p.reps);
      notifyListeners();
      return;
    }
    _loads[itemIndex] = kg;
    _nextChosen = phase == PlayerPhase.rest;
    // Cevaptan sonra kişi başka kilo seçtiyse bir dahaki sefere de o gelir.
    final e = item.exercise;
    if (_felt.contains(e.id)) {
      final v = startOf(e)!.withKg(kg);
      _saveStart(e, v);
      if (_step case final s? when s.exercise.id == e.id) _step = LoadStep(s.move, s.from, v, e, s.index);
    }
    notifyListeners();
  }

  /// Az önce biten setin sonucu (düzeltilebilir olan); yoksa null.
  (BuiltItem, int, SetResult)? get editable {
    final l = lastSet;
    if (l == null || phase == PlayerPhase.work || l.$2 >= (results[l.$1]?.length ?? 0)) return null;
    final it = items[l.$1];
    return userEndsSet(it) || tracksLoad(it.exercise) ? (it, l.$2, results[l.$1]![l.$2]) : null;
  }

  /// Dinlenmede: az önceki setin gerçek tekrarı ve ağırlığı. Ağırlık sonraki sete de
  /// taşınır; o ayrıca seçildiyse taşınmaz. [amount] verildiyse tekrarı kişi yazmıştır.
  void editLastSet({int? amount, double? kg, int? dumbbells}) {
    final l = lastSet;
    if (l == null || editable == null) return;
    final list = results[l.$1]!, old = list[l.$2];
    list[l.$2] = (amount == null ? old : old.entered(amount.clamp(0, maxSetReps))).copyWith(
      kg: kg?.clamp(minLoadKg, maxLoadKg).toDouble(),
      dumbbells: dumbbells,
    );
    if (!(_nextChosen && l.$1 == itemIndex)) {
      if (kg != null) _loads[l.$1] = list[l.$2].kg!;
      if (dumbbells != null) _dumbbells[l.$1] = dumbbells;
    }
    notifyListeners();
  }

  bool get isLastItem => _nextAllowed(itemIndex + 1) >= items.length;

  /// Dinlenmede sıradaki hareket (aynı hareketin sonraki seti dahil).
  BuiltItem get upcoming => item;

  /// 0..1, tüm seans içindeki konum (hareket bazında).
  double get overallProgress => items.isEmpty ? 1 : (itemIndex + (phase == PlayerPhase.done ? 1 : 0)) / items.length;

  /// Çalışma fazında 0..1.
  double get workProgress {
    if (phase != PlayerPhase.work) return 0;
    if (target == 0) return 1;
    return isReps ? reps / target : 1 - remaining / target;
  }

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    notifyListeners();
  }

  void _emit(PlayerEvent e) => onEvent?.call(e, this);

  /// Başlarken kişi beklenir: "Hazırım" demeden süre ve hareket işlemez (oynatıcı ekranı
  /// kamerasız başlarken açar; kamerada yerini alan kişi zaten görülür).
  bool holdReady = false;
  bool get waitsReady => holdReady && phase == PlayerPhase.ready;

  /// "Hazırım": kısa geri sayım başlar.
  void confirmReady() {
    if (!waitsReady) return;
    holdReady = false;
    remaining = placeSeconds;
    notifyListeners();
  }

  /// Kamera başlamayı beklerken kapatıldı: kişi telefonun başında, yerini almasını bekle.
  void askReady() {
    if (!waitingForCoach && phase != PlayerPhase.ready) return;
    waitingForCoach = false;
    phase = PlayerPhase.ready;
    holdReady = true;
    remaining = readySeconds;
    notifyListeners();
  }

  /// Süren sete dönmeden önce kalan geri sayım; bu sırada süre ve tekrar işlemez.
  int leadIn = 0;
  void startLeadIn() {
    if (phase != PlayerPhase.work) return;
    leadIn = leadInSeconds;
    notifyListeners();
  }

  void tick() {
    if (paused || phase == PlayerPhase.done || waitsReady) return;
    totalSeconds++;
    if (leadIn > 0 && phase == PlayerPhase.work) {
      if (--leadIn > 0) _emit(PlayerEvent.countdown);
      notifyListeners();
      return;
    }
    switch (phase) {
      case PlayerPhase.ready:
      case PlayerPhase.rest:
        remaining--;
        if (remaining > 0 && remaining <= 3) _emit(PlayerEvent.countdown);
        if (remaining <= 0) {
          if (canStartWork?.call() ?? true) {
            _beginWork();
          } else {
            remaining = 0;
            waitingForCoach = true;
          }
        }
      case PlayerPhase.work:
        if (!(isReps && cameraReps) && !(canCountWork?.call() ?? true)) {
          workTimePaused = true;
          break;
        }
        workTimePaused = false;
        workElapsed++;
        final spr = dosage.secondsPerRep < 1 ? 1 : dosage.secondsPerRep;
        // Telefon unutulursa bekleyen set çalışma süresini (ve kaloriyi) şişirmez.
        if (!isReps || workElapsed <= target * spr * 3) workSeconds++;
        if (isReps && cameraReps) {
          // sayım kameradan gelir
        } else if (isReps) {
          // İlk taraf bitince karşıya geçilir; setin kendisini kişi bitirir.
          final waits = userEnds && !(sided && side == 0);
          if (workElapsed % spr == 0 && reps < target) {
            reps++;
            _emit(PlayerEvent.rep);
            if (waits && reps == target) _emit(PlayerEvent.targetMet);
          }
          if (reps >= target && !waits) _completeWork();
        } else {
          remaining--;
          if (remaining > 0 && remaining <= 3) _emit(PlayerEvent.countdown);
          if (remaining <= 0) _completeWork();
        }
      case PlayerPhase.done:
        break;
    }
    notifyListeners();
  }

  void _beginWork() {
    waitingForCoach = false;
    workTimePaused = false;
    holdReady = false;
    leadIn = 0;
    phase = PlayerPhase.work;
    lastSet = null;
    _step = null;
    _changesUp = false;
    workElapsed = 0;
    reps = 0;
    remaining = isReps ? 0 : target;
    if (side == 0) {
      _firstSideReps = null;
      _cameraBlind = false;
    }
    _cameraOn = isReps && cameraReps;
    _cameraCounted = false;
    _nextChosen = false;
    restIsSideSwitch = false;
    _emit(PlayerEvent.workStarted);
  }

  void _rest(int seconds, {bool sideSwitch = false}) {
    // Daha "Hazırım" denmediyse (ısınma atlandı, hareket değişti) yeni harekette de beklenir.
    phase = waitsReady ? PlayerPhase.ready : PlayerPhase.rest;
    leadIn = 0;
    restIsSideSwitch = sideSwitch;
    remaining = seconds < 1 ? 1 : seconds;
    _emit(sideSwitch ? PlayerEvent.sideSwitch : PlayerEvent.restStarted);
  }

  /// Biten sette yazılan sonuç (taraf başına). Kamera saydıysa sayılan yazılır. Kamera
  /// açıktı ama hiç tekrar görmediyse hedef yapılmış sayılmaz: tekrar bilinmiyor diye
  /// yazılır, kişi isterse doğrular. Kamerasız sette hedef hazır gelir, kişi düzeltir.
  SetResult _doneSet() {
    final kg = load, n = dumbbellsAt(itemIndex);
    if (!isReps) return SetResult(dosage.amount - remaining.clamp(0, dosage.amount), kg: kg, dumbbells: n);
    if (_cameraBlind) return SetResult(0, kg: kg, dumbbells: n, source: PerfSource.unverified);
    final counted = [
      if (cameraReps && reps > 0) sided || !dosage.perSide ? reps : (reps / 2).ceil(),
      if (_firstSideReps != null) _firstSideReps!,
    ];
    final amount = counted.fold(dosage.amount, (a, b) => b < a ? b : a);
    final source =
        cameraReps || amount < dosage.amount
            ? PerfSource.camera
            : userEnds
            ? PerfSource.self
            : PerfSource.tempo;
    return SetResult(amount, kg: kg, dumbbells: n, source: source);
  }

  void _completeWork() {
    if (_cameraOn && !_cameraCounted) _cameraBlind = true;
    if (sided && side == 0) {
      if (isReps && cameraReps && reps > 0) _firstSideReps = reps;
      side = 1;
      _rest(sideSwitchSeconds, sideSwitch: true);
      return;
    }
    if (prep != null) return _endPrep(PrepSet.rest(item.exercise));
    side = 0;
    if (item.block == BlockKind.warmup) _warmed = true;
    setsDoneAt[itemIndex] = (setsDoneAt[itemIndex] ?? 0) + 1;
    if (item.block == BlockKind.main) {
      final list = results.putIfAbsent(itemIndex, () => []);
      list.add(_doneSet());
      lastSet = (itemIndex, list.length - 1);
      _step = null;
      // Soru göründü: bugün cevaplanmazsa bir dahaki sefere yine sorulur.
      final e = item.exercise;
      if (seeks(e) && startOf(e) == null) _saveStart(e, StartLoad(at: DateTime.now()));
    }
    if (setIndex < item.sets - 1) {
      setIndex++;
      _rest(item.restSeconds);
      return;
    }
    completedItems++;
    _nextItem();
  }

  void _nextItem() {
    // Ağrı bildirilen hareket seansın ilerisinde yeniden varsa çıkarılır.
    final next = _nextAllowed(itemIndex + 1);
    for (var i = itemIndex + 1; i < next; i++) {
      removedAt.add(i);
    }
    if (next >= items.length) {
      _finish();
      return;
    }
    final rest = gapBetween(item, items[next]);
    itemIndex = next;
    setIndex = 0;
    side = 0;
    _rest(rest);
  }

  // ── Yeni hareketin ağırlığını bulma (bkz. [StartRules]) ──

  /// Bu harekette set sonunda sorulur mu (oynatıcı ekranı verir); verilmezse hiç sorulmaz.
  bool Function(Exercise e, StartLoad? start)? seeksLoad;

  /// Cevap (null: geri alındı) kişinin kaydına yazılır.
  void Function(Exercise e, StartLoad? v)? onStart;

  /// Bu seansta verilen cevaplar; geri alınan cevapta null.
  final Map<String, StartLoad?> _starts = {};

  /// Bu seansta en az bir kez cevaplanan hareketler.
  final Set<String> _felt = {};

  StartLoad? startOf(Exercise e) => _starts.containsKey(e.id) ? _starts[e.id] : startLoad?.call(e);

  void _saveStart(Exercise e, StartLoad? v) {
    _starts[e.id] = v;
    onStart?.call(e, v);
  }

  /// Hareketin çalışma ağırlığı daha aranıyor.
  bool seeks(Exercise e) => !isReported(e) && (seeksLoad?.call(e, startOf(e)) ?? false);

  /// Yeni hareketin hafif ilk seti: "Isınma seti".
  bool get warmUpSet {
    final e = item.exercise, first = startKg?.call(e);
    return prep == null && !prepared && setIndex == 0 && first != null && (load ?? first + 1) <= first && !(results[itemIndex]?.isNotEmpty ?? false) && (startOf(e)?.sets.isEmpty ?? true) && seeks(e);
  }

  /// Kişi referansın üstündeki en hafif dambılını seçti: önerilmez, uyarılır.
  bool get mayBeHeavy {
    final e = item.exercise, kg = load, most = StartRules.referenceKg(e, trained: trained);
    return prep == null && kg != null && most != null && kg > most && startKg?.call(e) == null && ownedLoads.isNotEmpty && ownedLoads.every((x) => x >= kg) && seeks(e);
  }

  /// Az önce biten set için sorulacak hareket; [asksKg] ise kilosu hiç yazılmamıştır.
  /// Kameranın sayamadığı sette önce tekrar onaylanır.
  BuiltItem? get asked {
    final done = editable;
    return done == null || !done.$3.verified || phase != PlayerPhase.rest || restIsSideSwitch || _step != null || done.$1.block != BlockKind.main || !seeks(done.$1.exercise) ? null : done.$1;
  }

  double? get askedKg => asked == null ? null : editable!.$3.kg;
  bool get asksKg => asked != null && askedKg == null;

  /// Son cevabın sonucu; sıradaki set başlayınca silinir.
  LoadStep? get step => phase == PlayerPhase.rest ? _step : null;
  LoadStep? _step;
  (StartLoad?, double?, bool)? _beforeStep;

  /// "6 kg nasıl geldi?"
  void feel(LoadFeel f) {
    final it = asked, kg = askedKg;
    if (it == null || kg == null) return;
    final e = it.exercise, i = lastSet!.$1, old = startOf(e);
    final (move, start) = StartRules.answer(e, kg, f, before: old?.sets ?? const [], owned: ownedLoads, bar: bar, at: DateTime.now());
    _beforeStep = (old, _loads[i], _nextChosen);
    _felt.add(e.id);
    _saveStart(e, start);
    _carry(i, start.kg);
    _step = LoadStep(move, kg, start, e, i);
    _emit(PlayerEvent.loadFelt);
    notifyListeners();
  }

  /// Yanlış dokunuldu: soruya dönülür.
  void undoFeel() {
    final s = step, b = _beforeStep;
    if (s == null || b == null) return;
    _step = null;
    _saveStart(s.exercise, b.$1);
    _carry(s.index, b.$2);
    _nextChosen = b.$3;
    notifyListeners();
  }

  /// Bulunan kilo hareketin kalan setlerine ve seansta yinelenen aynı harekete geçer.
  void _carry(int from, double? kg) {
    final id = items[from].exercise.id;
    for (var k = from; k < items.length; k++) {
      if (items[k].exercise.id != id) continue;
      kg == null ? _loads.remove(k) : _loads[k] = kg;
    }
  }

  void _finish() {
    phase = PlayerPhase.done;
    remaining = 0;
    _timer?.cancel();
    _emit(PlayerEvent.finished);
  }

  /// Kameranın bu sette saydığı tekrar sayısı. Hedefe ulaşınca set biter.
  void setCameraReps(int n) {
    if (!cameraReps || !isReps || phase != PlayerPhase.work || paused || n <= reps) return;
    reps = n > target ? target : n;
    _cameraCounted = true;
    _emit(PlayerEvent.rep);
    if (reps >= target) _completeWork();
    notifyListeners();
  }

  void setCameraMode(bool on) {
    cameraReps = on;
    if (on && phase == PlayerPhase.work && isReps) _cameraOn = true;
    notifyListeners();
  }

  /// Kamera bu sette hiç sayamadı: ekrandaki sayaç geçen süreden devralır, gerisi
  /// tempoyla sürer. Setin tekrarı bilinmiyor diye yazılır, son sözü kişi söyler.
  void continueByTempo() {
    cameraReps = false;
    if (phase == PlayerPhase.work && isReps) {
      final spr = dosage.secondsPerRep < 1 ? 1 : dosage.secondsPerRep;
      final done = (workElapsed ~/ spr).clamp(0, target - 1);
      if (done > reps) reps = done;
    }
    notifyListeners();
  }

  /// Çalışmada: seti bitirir. Dinlenmede: dinlenmeyi atlar.
  void skip() {
    if (phase == PlayerPhase.done) return;
    if (phase == PlayerPhase.work) {
      if (!isReps && remaining > 0) {
        final done = dosage.amount - remaining;
        final prev = shortAt[itemIndex];
        shortAt[itemIndex] = prev == null || done < prev ? done : prev;
      }
      _completeWork();
    } else {
      _beginWork();
    }
    notifyListeners();
  }

  /// Kişinin toptan atladığı ısınma ya da soğuma hareketleri: seansın eksiği sayılmaz.
  final Set<int> waivedAt = {};

  bool get canSkipBlock => phase != PlayerPhase.done && item.block != BlockKind.main && items.any((i) => i.block == BlockKind.main);

  /// Isınmanın ya da soğumanın kalanını atlar.
  void skipBlock() {
    if (!canSkipBlock) return;
    final block = item.block;
    if (block == BlockKind.warmup && !_warmed) coldStart = true;
    waivedAt.add(itemIndex);
    while (itemIndex + 1 < items.length && items[itemIndex + 1].block == block) {
      waivedAt.add(++itemIndex);
    }
    _nextItem();
    notifyListeners();
  }

  /// Hareketin kalan setlerini atlar.
  void skipItem() {
    if (phase == PlayerPhase.done) return;
    skippedItems++;
    skippedAt.add(itemIndex);
    _nextItem();
    notifyListeners();
  }

  void addRest(int seconds) {
    if (phase == PlayerPhase.rest) {
      remaining += seconds;
      notifyListeners();
    }
  }

  /// Daha kolay versiyon var mı?
  Exercise? get easierOption {
    final id = item.exercise.easier;
    final e = id == null ? null : library[id];
    final fit = e == null || fitEasier == null ? e : fitEasier!(e);
    return fit == null || fit.id == item.exercise.id || isReported(fit) ? null : fit;
  }

  /// Hareket yerinden ayrılıyor: yapılmış setleri kaybolmaz.
  void _leave() {
    final done = results.remove(itemIndex);
    if (done != null && done.isNotEmpty) leftBehind.add((item, done));
    _loads.remove(itemIndex);
    _dumbbells.remove(itemIndex);
    lastSet = null;
    _step = null;
    _prepFor = null;
    _changesUp = false;
    if (_preparedAt == itemIndex) _preparedAt = -1;
  }

  // ── "Zor geldi" (ağırlıklı hareketler): önce daha hafif ağırlık, sonra daha az tekrar ──

  /// Bir önceki hafif ağırlık: evdeki dambıl ya da halterde bir adım. Bilinmiyorsa null.
  double? get lighterOption => load == null || prep != null ? null : lighterThan(item.exercise, load!, ownedLoads);

  /// Evdeki dambıllar ya da bu hareketin ağırlığı bilinmiyor: hafifini kişi seçer.
  bool get picksLighter => prep == null && tracksLoad(item.exercise) && (load == null || (usesDumbbells(item.exercise) && ownedLoads.isEmpty && load! > minLoadKg));

  /// Azaltılmış hedef; zaten çok azsa null.
  int? get fewerOption {
    if (prep != null) return null;
    final n = dosage.amount;
    if (isReps) return n < 3 ? null : n - (n < 6 ? 1 : 2);
    return n < 15 ? null : n - (n < 30 ? 5 : 10);
  }

  /// Hafif ağırlıkla sürer. Çalışırken seçildiyse ağırlığı değiştirmeye zaman verilir ve
  /// set (iki taraflıda yalnız o taraf) baştan başlar.
  void useLighter(double kg, {int? dumbbells}) {
    if (phase == PlayerPhase.done) return;
    final working = phase == PlayerPhase.work;
    setLoad(kg, dumbbells: dumbbells);
    if (working) _rest(loadReadySeconds);
    notifyListeners();
  }

  /// Bu ve kalan setlerin hedefini azaltır; süren set kesilmez. Kayıt asıl hedefe göre yazılır.
  void useFewer() {
    final n = fewerOption;
    if (n == null || phase == PlayerPhase.done) return;
    final cut = dosage.amount - n;
    items[itemIndex] = item.copyWith(dosage: dosage.withAmount(n), fullAmount: item.plannedAmount);
    if (phase == PlayerPhase.work) {
      if (!isReps) {
        remaining -= cut;
        if (remaining <= 0) {
          remaining = 0;
          _completeWork();
        }
      } else if (reps >= target) {
        reps = target;
        if (cameraReps) _completeWork();
      }
    }
    notifyListeners();
  }

  /// Şu anki hareketi kolay versiyonuyla değiştirir ve seti baştan başlatır.
  bool makeEasier() {
    final e = easierOption;
    if (e == null || phase == PlayerPhase.done) return false;
    _leave();
    items[itemIndex] = item.copyWith(exercise: e, dosage: e.dosage, adaptedFrom: item.adaptedFrom ?? item.exercise);
    easierSwaps++;
    side = 0;
    _rest(tracksLoad(item.exercise) ? loadReadySeconds : readySeconds);
    notifyListeners();
    return true;
  }

  void setPaused(bool v) {
    paused = v;
    notifyListeners();
  }

  /// Şu anki hareketi başka bir hareketle değiştirir (seans içi değiştirme) ve seti baştan başlatır.
  void replaceCurrent(BuiltItem replacement) {
    if (phase == PlayerPhase.done) return;
    _leave();
    items[itemIndex] = replacement;
    setsDoneAt.remove(itemIndex);
    shortAt.remove(itemIndex);
    setIndex = 0;
    side = 0;
    _rest(tracksLoad(item.exercise) ? loadReadySeconds : readySeconds);
    notifyListeners();
  }

  /// Ağrı/rahatsızlık: hareket durur. [replacement] varsa onunla devam edilir,
  /// yoksa hareket bu seanstan çıkarılır. Kayıt yalnızca cihazda tutulur.
  void reportDiscomfort({BuiltItem? replacement}) {
    if (phase == PlayerPhase.done) return;
    stoppedForDiscomfort.add((item, setsDoneAt[itemIndex] ?? 0));
    reportedIds.add(item.exercise.id);
    // Ağrı yapan hareketin bulunan kilosu bir dahaki sefere taşınmaz.
    if (startOf(item.exercise) != null) _saveStart(item.exercise, null);
    if (replacement != null) {
      replaceCurrent(replacement);
      return;
    }
    _leave();
    setsDoneAt.remove(itemIndex);
    shortAt.remove(itemIndex);
    removedAt.add(itemIndex);
    _nextItem();
    notifyListeners();
  }

  /// Kullanıcı seansı erken bitirir.
  void finishNow() {
    if (phase == PlayerPhase.done) return;
    endedAt = itemIndex;
    _finish();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
