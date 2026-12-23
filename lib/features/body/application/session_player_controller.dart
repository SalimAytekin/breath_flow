import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/body_models.dart';
import '../domain/same_movement.dart';
import '../domain/session_builder.dart';

enum PlayerPhase { ready, work, rest, done }

/// Oynatıcı olayları: sesli rehber ve titreşim bunları dinler.
enum PlayerEvent { workStarted, restStarted, rep, sideSwitch, countdown, finished }

/// Seans oynatıcısının durum makinesi. Arayüzden bağımsızdır ve
/// [tick] elle çağrılarak test edilebilir.
///
/// Akış: hazırlan (3 sn) → çalışma → (taraf değişimi 5 sn) → set arası
/// dinlenme → … → hareketler arası dinlenme + geçiş → … → bitti.
///
/// Tekrarlı hareketlerde sayaç kameraya değil TEMPOYA dayanır: her
/// `secondsPerRep` saniyede bir tekrar sayılır; kullanıcı "Bitti" ile erken
/// geçebilir. Bu, arayüzde açıkça "tempo" olarak gösterilir.
class SessionPlayerController extends ChangeNotifier {
  static const readySeconds = 3;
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

  /// Kamera koçu açıkken: hazırlık/dinlenme bitince çalışmaya geçiş koçun
  /// kişiyi görüp kalibre olmasını bekler ([canStartWork]); süreli setlerde
  /// süre yalnız kişi pozisyondayken işler ([canCountWork]). null = beklemez.
  bool Function()? canStartWork;
  bool Function()? canCountWork;

  /// Sayaç bitti ama koç henüz kişiyi görmedi.
  bool waitingForCoach = false;

  /// Süreli sette kişi pozisyonda değil, süre duruyor.
  bool workTimePaused = false;

  /// Dinlenme bir taraf değişimi mi?
  bool restIsSideSwitch = false;

  Timer? _timer;

  BuiltItem get item => items[itemIndex];
  Dosage get dosage => item.dosage;
  bool get isReps => dosage.type == DosageType.reps;
  bool get isLastItem => _nextAllowed(itemIndex + 1) >= items.length;

  /// Dinlenmede sıradaki hareket (aynı hareketin sonraki seti dahil).
  BuiltItem get upcoming => item;

  /// 0..1, tüm seans içindeki konum (hareket bazında).
  double get overallProgress => items.isEmpty ? 1 : (itemIndex + (phase == PlayerPhase.done ? 1 : 0)) / items.length;

  /// Çalışma fazında 0..1.
  double get workProgress {
    if (phase != PlayerPhase.work) return 0;
    if (isReps) return dosage.amount == 0 ? 1 : reps / dosage.amount;
    return dosage.amount == 0 ? 1 : 1 - remaining / dosage.amount;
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
        if (!isReps && !(canCountWork?.call() ?? true)) {
          workTimePaused = true;
          break;
        }
        workTimePaused = false;
        workSeconds++;
        workElapsed++;
        if (isReps && cameraReps) {
          // sayım kameradan gelir
        } else if (isReps) {
          final spr = dosage.secondsPerRep < 1 ? 1 : dosage.secondsPerRep;
          if (workElapsed % spr == 0) {
            reps++;
            _emit(PlayerEvent.rep);
          }
          if (reps >= dosage.amount) _completeWork();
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
    workElapsed = 0;
    reps = 0;
    remaining = isReps ? 0 : dosage.amount;
    restIsSideSwitch = false;
    _emit(PlayerEvent.workStarted);
  }

  void _rest(int seconds, {bool sideSwitch = false}) {
    phase = PlayerPhase.rest;
    restIsSideSwitch = sideSwitch;
    remaining = seconds < 1 ? 1 : seconds;
    _emit(sideSwitch ? PlayerEvent.sideSwitch : PlayerEvent.restStarted);
  }

  void _completeWork() {
    if (dosage.perSide && side == 0) {
      side = 1;
      _rest(sideSwitchSeconds, sideSwitch: true);
      return;
    }
    side = 0;
    setsDoneAt[itemIndex] = (setsDoneAt[itemIndex] ?? 0) + 1;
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
    reps = n;
    _emit(PlayerEvent.rep);
    if (reps >= dosage.amount) _completeWork();
    notifyListeners();
  }

  void setCameraMode(bool on) {
    cameraReps = on;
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

  /// Şu anki hareketi kolay versiyonuyla değiştirir ve seti baştan başlatır.
  bool makeEasier() {
    final e = easierOption;
    if (e == null || phase == PlayerPhase.done) return false;
    items[itemIndex] = item.copyWith(exercise: e, dosage: e.dosage, adaptedFrom: item.adaptedFrom ?? item.exercise);
    easierSwaps++;
    side = 0;
    _rest(readySeconds);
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
    items[itemIndex] = replacement;
    setsDoneAt.remove(itemIndex);
    shortAt.remove(itemIndex);
    setIndex = 0;
    side = 0;
    _rest(readySeconds);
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
