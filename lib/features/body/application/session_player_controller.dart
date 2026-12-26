import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/body_models.dart';
import '../domain/journey_v2/performance.dart' show ExerciseLog;
import '../domain/same_movement.dart';
import '../domain/session_builder.dart';
import '../domain/set_tracking.dart';
import '../domain/strength.dart';

enum PlayerPhase { ready, work, rest, done }

/// Oynatıcı olayları: sesli rehber ve titreşim bunları dinler.
enum PlayerEvent { workStarted, restStarted, rep, targetMet, sideSwitch, countdown, finished }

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
  static const sideSwitchSeconds = 5;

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
    if (itemIndex < this.items.length && tracksLoad(item.exercise)) remaining = loadReadySeconds;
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

  /// Son biten set: (hareket sırası, set sırası). Dinlenmede düzeltilebilir.
  (int, int)? lastSet;

  /// Yarıda kolaylaştırılan ya da değiştirilen hareketlerin yapılmış setleri.
  final List<(BuiltItem, List<SetResult>)> leftBehind = [];

  /// Hareketin önceki sonucu ve bugün önerilen ağırlığı (oynatıcı ekranı verir).
  ExerciseLog? Function(Exercise e)? lastTime;
  double? Function(Exercise e)? suggestedLoad;

  /// Bu setin yarıştığı sayılar ([loaded]: ağırlığı yazılı mı).
  SetRace? Function(BuiltItem it, int set, {required bool loaded})? race;

  /// Süren setin yarışı; yalnız kişinin bitirdiği setlerde.
  SetRace? get rival => userEnds ? race?.call(item, setIndex, loaded: load != null) : null;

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
    return race?.call(e.$1, l.$2, loaded: e.$3.kg != null)?.win(e.$3, earlier: results[l.$1]!.take(l.$2));
  }

  /// Bugün için ağırlık tavsiyesi ('heavier' | 'lighter'); yoksa null.
  String? Function(Exercise e)? loadAdvice;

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

  /// Hareketin ağırlığı: kişinin seçtiği, yoksa önerilen, yoksa geçen seferki.
  double? get load => loadAt(itemIndex);
  double? loadAt(int i) {
    final e = items[i].exercise;
    if (!tracksLoad(e)) return null;
    return _loads[i] ?? suggestedLoad?.call(e) ?? lastTime?.call(e)?.loadKg;
  }

  void setLoad(double kg) {
    if (!tracksLoad(item.exercise)) return;
    _loads[itemIndex] = kg;
    notifyListeners();
  }

  /// Az önce biten setin sonucu (düzeltilebilir olan); yoksa null.
  (BuiltItem, int, SetResult)? get editable {
    final l = lastSet;
    if (l == null || phase == PlayerPhase.work || l.$2 >= (results[l.$1]?.length ?? 0)) return null;
    final it = items[l.$1];
    return userEndsSet(it) || tracksLoad(it.exercise) ? (it, l.$2, results[l.$1]![l.$2]) : null;
  }

  /// Dinlenmede: az önceki setin gerçek tekrarı ve ağırlığı.
  void editLastSet({int? amount, double? kg}) {
    final l = lastSet;
    if (l == null || editable == null) return;
    final list = results[l.$1]!;
    list[l.$2] = list[l.$2].copyWith(amount: amount?.clamp(0, maxSetReps), kg: kg?.clamp(minLoadKg, maxLoadKg).toDouble());
    if (kg != null) _loads[l.$1] = list[l.$2].kg!;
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

  void tick() {
    if (paused || phase == PlayerPhase.done) return;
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
    phase = PlayerPhase.work;
    lastSet = null;
    workElapsed = 0;
    reps = 0;
    remaining = isReps ? 0 : target;
    if (side == 0) _firstSideReps = null;
    restIsSideSwitch = false;
    _emit(PlayerEvent.workStarted);
  }

  void _rest(int seconds, {bool sideSwitch = false}) {
    phase = PlayerPhase.rest;
    restIsSideSwitch = sideSwitch;
    remaining = seconds < 1 ? 1 : seconds;
    _emit(sideSwitch ? PlayerEvent.sideSwitch : PlayerEvent.restStarted);
  }

  /// Biten sette yazılan sonuç (taraf başına). Kamera sayıyorsa ve set hedeften önce
  /// bitirildiyse gerçekten sayılan yazılır; kamera hiç sayamadıysa hedef yazılır, kişi düzeltir.
  int _doneAmount() {
    if (!isReps) return dosage.amount - remaining.clamp(0, dosage.amount);
    final counted = [
      if (cameraReps && reps > 0) sided || !dosage.perSide ? reps : (reps / 2).ceil(),
      if (_firstSideReps != null) _firstSideReps!,
    ];
    return counted.fold(dosage.amount, (a, b) => b < a ? b : a);
  }

  void _completeWork() {
    if (sided && side == 0) {
      if (isReps && cameraReps && reps > 0) _firstSideReps = reps;
      side = 1;
      _rest(sideSwitchSeconds, sideSwitch: true);
      return;
    }
    side = 0;
    setsDoneAt[itemIndex] = (setsDoneAt[itemIndex] ?? 0) + 1;
    if (item.block == BlockKind.main) {
      final list = results.putIfAbsent(itemIndex, () => []);
      list.add(SetResult(_doneAmount(), kg: load));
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
    _rest(rest);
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
    _emit(PlayerEvent.rep);
    if (reps >= target) _completeWork();
    notifyListeners();
  }

  void setCameraMode(bool on) {
    cameraReps = on;
    notifyListeners();
  }

  /// Kamera bu sette hiç sayamadı: geçen çalışma süresi kadar tekrar yapılmış sayılır,
  /// gerisi tempoyla sürer. Hedef tamamlanmaz; son sözü kişi ya da tempo söyler.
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
    lastSet = null;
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
