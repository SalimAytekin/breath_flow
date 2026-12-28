import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/body_models.dart';
import '../domain/exercise_goal.dart' show MoveTip;
import '../domain/home_weights.dart';
import '../domain/journey_v2/performance.dart' show ExerciseLog;
import '../domain/journey_v2/progression.dart' show lighterThan;
import '../domain/same_movement.dart';
import '../domain/session_builder.dart';
import '../domain/set_tracking.dart';
import '../domain/start_trial.dart';
import '../domain/strength.dart';

/// [check] ve [review] yalnız başlangıç ağırlığı denemesinde: soru ile sonucu, ardından
/// bugünkü ağırlıklar.
enum PlayerPhase { ready, work, rest, check, review, done }

/// Oynatıcı olayları: sesli rehber ve titreşim bunları dinler.
enum PlayerEvent { workStarted, restStarted, rep, targetMet, sideSwitch, countdown, finished, trialStarted, trialAsked, trialsDone, needLoad }

/// Seans oynatıcısının durum makinesi. Arayüzden bağımsızdır ve
/// [tick] elle çağrılarak test edilebilir.
///
/// Akış: hazırlan (3 sn) → çalışma → (taraf değişimi 5 sn) → set arası
/// dinlenme → … → hareketler arası dinlenme + geçiş → … → bitti.
///
/// Tekrarlı hareketlerde sayaç kameraya değil TEMPOYA dayanır: her
/// `secondsPerRep` saniyede bir tekrar sayılır; bu yalnız yol göstericidir ve
/// arayüzde açıkça "tempo" olarak yazılır. Ana hareketlerde ([userEndsSet]) sayaç
/// hedefte durur, seti kişi "Bitti" ile bitirir ve gerçek tekrarı ile ağırlığı
/// yazılır ([results]). Isınma, esneklik ve eklem hareketleri kendiliğinden akar.
class SessionPlayerController extends ChangeNotifier {
  static const readySeconds = 3;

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
    Set<String> trials = const {},
  }) : items = List.of(items),
       reportedIds = {...reported} {
    final first = _nextAllowed(0);
    if (first > 0 && first < this.items.length) {
      removedAt.addAll([for (var i = 0; i < first; i++) i]);
      itemIndex = first;
    }
    if (itemIndex >= this.items.length) return;
    if (tracksLoad(item.exercise)) remaining = loadReadySeconds;
    for (var i = itemIndex; i < this.items.length && _trialQueue.length < TrialRules.maxMoves; i++) {
      final it = this.items[i];
      if (trials.contains(it.exercise.id) && TrialRules.canTry(it) && _trialQueue.every((x) => this.items[x].exercise.id != it.exercise.id)) _trialQueue.add(i);
    }
    // Isınması olmayan seans doğrudan denemeyle başlar.
    if (_trialQueue.isNotEmpty && item.block == BlockKind.main) {
      _quiet = true;
      _nextTrial();
      _quiet = false;
    }
  }

  /// Kurulurken olay gönderilmez: dinleyen henüz hazır değildir.
  bool _quiet = false;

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

  /// Önizlemede seçilen ağırlık, evdeki dambıllar ve sayısı (oynatıcı ekranı verir).
  PlannedLoad? Function(Exercise e)? plannedLoad;
  List<double> ownedLoads = const [];
  int? ownedDumbbells;

  /// Bu setin yarıştığı sayılar ([loaded]: ağırlığı yazılı mı).
  SetRace? Function(BuiltItem it, int set, {required bool loaded, int? dumbbells})? race;

  /// Süren setin yarışı; yalnız kişinin bitirdiği setlerde.
  SetRace? get rival => userEnds && !trialing ? race?.call(item, setIndex, loaded: load != null, dumbbells: dumbbellsAt(itemIndex)) : null;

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

  /// Ekrandaki hareketin sırası; denemede denenen hareket. [itemIndex] denemede ana bölümün
  /// başında durur: kayıt ve devam denemeden etkilenmez.
  int get at => _trialAt ?? itemIndex;
  BuiltItem get item => items[at];
  Dosage get dosage => item.dosage;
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

  /// Hareketin ağırlığı: kişinin seçtiği, yoksa [workingLoad].
  double? get load => loadAt(at);
  double? loadAt(int i) => tracksLoad(items[i].exercise) ? _loads[i] ?? workingAt(i).kg ?? (i == _trialAt && phase != PlayerPhase.review ? _trialStart : null) : null;

  /// Dambıllı harekette kaç dambıl; diğerlerinde null.
  int? dumbbellsAt(int i) => usesDumbbells(items[i].exercise) ? _dumbbells[i] ?? workingAt(i).dumbbells : null;

  WorkingLoad workingAt(int i) {
    final e = items[i].exercise;
    return workingLoad(e, planned: plannedLoad?.call(e), last: lastTime?.call(e), suggested: suggestedLoad?.call(e), owned: ownedDumbbells);
  }

  /// Sıradaki setin ağırlığı. Dinlenmede de seçilebilir; biten setin kaydı değişmez.
  void setLoad(double kg, {int? dumbbells}) {
    if (!tracksLoad(item.exercise)) return;
    _loads[at] = kg;
    if (dumbbells != null) _dumbbells[at] = dumbbells;
    _nextChosen = phase == PlayerPhase.rest;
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

  void _emit(PlayerEvent e) => _quiet ? null : onEvent?.call(e, this);

  void tick() {
    if (paused || phase == PlayerPhase.done) return;
    // Soru ve ağırlık listesi beklerken süre işlemez, yalnız dinlenmeye sayılır.
    if (phase == PlayerPhase.check || phase == PlayerPhase.review) {
      _sinceTrial++;
      return;
    }
    if (needsTrialLoad) return;
    totalSeconds++;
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
        if (!isReps || workElapsed <= target * spr * 3) trialing ? trialSeconds++ : workSeconds++;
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
      case PlayerPhase.check:
      case PlayerPhase.review:
      case PlayerPhase.done:
        break;
    }
    notifyListeners();
  }

  void _beginWork() {
    waitingForCoach = false;
    workTimePaused = false;
    phase = PlayerPhase.work;
    lastSet = null;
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
    phase = PlayerPhase.rest;
    restIsSideSwitch = sideSwitch;
    remaining = seconds < 1 ? 1 : seconds;
    _emit(sideSwitch ? PlayerEvent.sideSwitch : PlayerEvent.restStarted);
  }

  /// Biten sette yazılan sonuç (taraf başına). Kamera saydıysa sayılan yazılır. Kamera
  /// açıktı ama hiç tekrar görmediyse hedef yapılmış sayılmaz: tekrar bilinmiyor diye
  /// yazılır, kişi isterse doğrular. Kamerasız sette hedef hazır gelir, kişi düzeltir.
  SetResult _doneSet() {
    final kg = load, n = dumbbellsAt(at);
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
    side = 0;
    if (trialing) {
      phase = PlayerPhase.check;
      _sinceTrial = 0;
      _emit(PlayerEvent.trialAsked);
      return;
    }
    setsDoneAt[itemIndex] = (setsDoneAt[itemIndex] ?? 0) + 1;
    if (item.block == BlockKind.main) {
      final list = results.putIfAbsent(itemIndex, () => []);
      list.add(_doneSet());
      lastSet = (itemIndex, list.length - 1);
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
    final rest = item.restSeconds + SessionBuilder.transitionSeconds;
    itemIndex = next;
    setIndex = 0;
    side = 0;
    if (_trialQueue.isNotEmpty && item.block == BlockKind.main) {
      _nextTrial();
      return;
    }
    _rest(rest);
  }

  // ── Başlangıç ağırlığı denemesi (bkz. [TrialRules]) ──
  // Isınmadan sonra, ana bölümden önce. Deneme setleri [results], [setsDoneAt] ve
  // [workSeconds] içine yazılmaz: kayda, rekora, haftalık hedefe ve ilerlemeye girmez.

  final List<int> _trialQueue = [];
  int? _trialAt;

  /// Bugün denenen hareketler: aynı harekette ikinci kez başlatılmaz.
  final Set<String> _tried = {};

  /// Denemeden çıkan sonuçlar (hareket kimliği → kayıt).
  final Map<String, StartTrial> trialResults = {};

  /// Deneme yerine bir seti azalan hareketler: sıra → asıl set sayısı.
  final Map<int, int> replacedSets = {};

  /// Kaçıncı hareket deneniyor, toplam kaç hareket; bu harekette kaçıncı deneme.
  int trialNo = 0, trialCount = 0;
  int get attempt => _sets.length + (_advice == null ? 1 : 0);
  final List<TrialSet> _sets = [];

  /// Denemelerde çalışılan süre: kaloriye girer, kayda değer çalışma süresine girmez.
  int trialSeconds = 0;

  /// Son deneme setinden bu yana ekranda geçen süre.
  int _sinceTrial = 0;

  /// Cevaptan sonraki sonuç; soru beklenirken null.
  TrialAdvice? get advice => phase == PlayerPhase.check ? _advice : null;
  TrialAdvice? _advice;

  /// Düzenli çalışan kişinin deneme referansı ayrıdır; [planned]: seansı kişisel plan verdi.
  bool trained = false, planned = false;
  void Function(Exercise e, StartTrial t, int? dumbbells)? onTrial;

  bool get trialing => _trialAt != null;
  double? get _trialStart => TrialRules.startKg(item.exercise, ownedLoads, trained: trained);

  /// Denemenin ağırlığı seçilmedi (evdeki dambıllar bilinmiyor): sayaç bekler.
  bool get needsTrialLoad => trialing && (phase == PlayerPhase.ready || phase == PlayerPhase.rest) && load == null;

  /// Evdeki dambılların hepsi deneme referansından ağır: hiçbiri önerilmez, kişi karar verir.
  bool get trialTooHeavy => needsTrialLoad && ownedLoads.isNotEmpty;

  /// Kişi referansın üstündeki en hafif dambılını seçti.
  bool get trialMayBeHeavy {
    final kg = load, most = TrialRules.referenceKg(item.exercise, trained: trained);
    return trialing && _sets.isEmpty && kg != null && most != null && workingAt(at).kg == null && kg > most && ownedLoads.isNotEmpty && ownedLoads.every((x) => x >= kg);
  }

  /// Ağırlık penceresinden deneme başlatılabilir mi: hareketin ilk setinden önce.
  bool get canTryNow =>
      !trialing &&
      (phase == PlayerPhase.ready || phase == PlayerPhase.rest) &&
      !restIsSideSwitch &&
      setIndex == 0 &&
      TrialRules.canTry(item) &&
      TrialRules.suits(item.exercise, trained: trained, planned: planned) &&
      !_tried.contains(item.exercise.id) &&
      (results[itemIndex]?.isEmpty ?? true);

  void tryNow() {
    if (!canTryNow) return;
    _trialQueue
      ..clear()
      ..add(itemIndex);
    _nextTrial();
    notifyListeners();
  }

  void _nextTrial() {
    if (!trialing) {
      trialNo = 0;
      trialCount = _trialQueue.length;
    }
    _sets.clear();
    _advice = null;
    lastSet = null;
    setIndex = 0;
    side = 0;
    while (_trialQueue.isNotEmpty) {
      final i = _trialQueue.removeAt(0);
      if (isReported(items[i].exercise)) continue;
      _trialAt = i;
      _tried.add(items[i].exercise.id);
      trialNo++;
      phase = PlayerPhase.ready;
      restIsSideSwitch = false;
      waitingForCoach = false;
      remaining = TrialRules.readySeconds;
      _emit(PlayerEvent.trialStarted);
      return;
    }
    if (trialResults.isEmpty || reviewItems.isEmpty) {
      startMain();
      return;
    }
    phase = PlayerPhase.review;
    _emit(PlayerEvent.trialsDone);
  }

  /// "Kaç tekrar daha yapabilirdin?"
  void answerTrial(TrialAnswer a) {
    if (phase != PlayerPhase.check || _advice != null) return;
    final done = _doneSet();
    // Tamamlayamadıysa tekrar ancak kamera saydıysa bilinir.
    _sets.add(TrialSet(load!, a, reps: done.verified && (a != TrialAnswer.failed || done.source == PerfSource.camera) ? done.amount : null));
    _advice = TrialRules.advise(item.exercise, _sets, ownedLoads);
    notifyListeners();
  }

  /// Yanlış dokunuldu: soruya dönülür.
  void undoTrialAnswer() {
    if (advice == null) return;
    _sets.removeLast();
    _advice = null;
    notifyListeners();
  }

  /// Sonuçta önerilenin yerine kişinin seçtiği ağırlık; hakkı varsa onu da deneyebilir.
  void chooseTrialLoad(double kg, {int? dumbbells}) {
    final a = advice;
    if (a == null) return;
    if (dumbbells != null) _dumbbells[at] = dumbbells;
    _advice = TrialAdvice(a.verdict, kg, retry: _sets.length < TrialRules.maxAttempts && kg != _sets.last.kg ? kg : null, gap: a.gap);
    notifyListeners();
  }

  /// Tek ek deneme, dinlendikten sonra.
  void retryTrial() {
    final kg = advice?.retry;
    if (kg == null) return;
    _loads[at] = kg;
    // Vazgeçilirse ilk denemenin sonucu geçerlidir.
    _before = _advice;
    _advice = null;
    final rest = item.restSeconds > TrialRules.minRest ? item.restSeconds : TrialRules.minRest;
    _rest(rest - _sinceTrial < loadReadySeconds ? loadReadySeconds : rest - _sinceTrial);
    notifyListeners();
  }

  TrialAdvice? _before;

  /// Sonucu kabul eder. [fewer]: bugün daha az tekrarla.
  void acceptTrial({bool fewer = false}) {
    if (advice == null) return;
    if (fewer) {
      final n = fewerOption;
      if (n != null) items[at] = item.copyWith(dosage: dosage.withAmount(n), fullAmount: item.plannedAmount);
    }
    _closeTrial(_advice!.kg);
    notifyListeners();
  }

  /// Elindeki en hafif dambıl da ağır: daha kolay hareketle değiştirir.
  void easierTrial() {
    final e = easierOption;
    if (e == null || (advice == null && !trialTooHeavy)) return;
    if (_sets.isNotEmpty) _record(null);
    _loads.remove(at);
    _dumbbells.remove(at);
    items[at] = item.copyWith(exercise: e, dosage: e.dosage, adaptedFrom: item.adaptedFrom ?? item.exercise);
    easierSwaps++;
    _nextTrial();
    notifyListeners();
  }

  /// Denemeyi atlar; ilk denemesi yapıldıysa onun sonucu kalır.
  void skipTrial() {
    if (!trialing || phase == PlayerPhase.review) return;
    final kept = _sets.isEmpty ? null : (_advice ?? _before);
    kept == null ? _nextTrial() : _closeTrial(kept.kg);
    notifyListeners();
  }

  void _closeTrial(double kg) {
    setLoadAt(at, kg);
    if (TrialRules.replacesSet(item.sets, _sets)) {
      replacedSets[at] = item.sets;
      items[at] = item.copyWith(sets: item.sets - 1);
    }
    _record(kg);
    _nextTrial();
  }

  void _record(double? kg) {
    final t = trialResults[item.exercise.id] = StartTrial(at: DateTime.now(), kg: kg, sets: List.of(_sets));
    onTrial?.call(item.exercise, t, dumbbellsAt(at));
  }

  /// Bugünkü ağırlıklı ana hareketler (kalanlar), her hareket bir kez.
  List<int> get reviewItems {
    final seen = <String>{};
    return [
      for (var i = itemIndex; i < items.length; i++)
        if (items[i].block == BlockKind.main && tracksLoad(items[i].exercise) && !isReported(items[i].exercise) && seen.add(items[i].exercise.id)) i,
    ];
  }

  /// Evdeki dambıllar değişti.
  void refreshOwned() => notifyListeners();

  /// Listede düzenlenen ağırlık; seansta yinelenen aynı harekete de geçer.
  void setLoadAt(int i, double kg, {int? dumbbells}) {
    final id = items[i].exercise.id;
    for (var k = itemIndex; k < items.length; k++) {
      if (items[k].exercise.id != id) continue;
      _loads[k] = kg;
      if (dumbbells != null) _dumbbells[k] = dumbbells;
    }
    notifyListeners();
  }

  /// Deneme yerine sayılan seti geri verir.
  void restoreSet(int i) {
    final n = replacedSets.remove(i);
    if (n == null) return;
    items[i] = items[i].copyWith(sets: n);
    notifyListeners();
  }

  /// Ağırlıklar onaylandı: ana bölüm başlar. Az önce denenen hareketle başlıyorsa dinlenme
  /// tamamlanır.
  void startMain() {
    if (!trialing) return;
    final tried = _trialAt;
    _trialAt = null;
    _trialQueue.clear();
    final from = _nextAllowed(itemIndex);
    removedAt.addAll([for (var i = itemIndex; i < from; i++) i]);
    if (from >= items.length) {
      _finish();
      notifyListeners();
      return;
    }
    itemIndex = from;
    final full = item.restSeconds > TrialRules.minRest ? item.restSeconds : TrialRules.minRest;
    final rest = tried == from && trialResults.containsKey(item.exercise.id) ? full - _sinceTrial : 0;
    _rest(rest < loadReadySeconds ? loadReadySeconds : rest);
    notifyListeners();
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
    if (phase == PlayerPhase.done || phase == PlayerPhase.check || phase == PlayerPhase.review) return;
    if (needsTrialLoad) return _emit(PlayerEvent.needLoad);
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

  /// Hareketin kalan setlerini atlar.
  void skipItem() {
    if (phase == PlayerPhase.done) return;
    if (trialing) return skipTrial();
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
  }

  // ── "Zor geldi" (ağırlıklı hareketler): önce daha hafif ağırlık, sonra daha az tekrar ──

  /// Bir önceki hafif ağırlık: evdeki dambıl ya da halterde bir adım. Bilinmiyorsa null.
  double? get lighterOption => load == null ? null : lighterThan(item.exercise, load!, ownedLoads);

  /// Evdeki dambıllar ya da bu hareketin ağırlığı bilinmiyor: hafifini kişi seçer.
  bool get picksLighter => tracksLoad(item.exercise) && (load == null || (usesDumbbells(item.exercise) && ownedLoads.isEmpty && load! > minLoadKg));

  /// Azaltılmış hedef; zaten çok azsa null.
  int? get fewerOption {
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
    stoppedForDiscomfort.add((item, trialing ? 0 : setsDoneAt[itemIndex] ?? 0));
    reportedIds.add(item.exercise.id);
    if (_trialAt case final t?) {
      _loads.remove(t);
      _dumbbells.remove(t);
      trialResults.remove(item.exercise.id);
      replacedSets.remove(t);
      replacement == null ? removedAt.add(t) : items[t] = replacement;
      _nextTrial();
      notifyListeners();
      return;
    }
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
    // Denemede ana bölüm başlamamıştır.
    endedAt = trialing ? itemIndex - 1 : itemIndex;
    _trialAt = null;
    _finish();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
