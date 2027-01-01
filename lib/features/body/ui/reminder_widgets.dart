import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/shell/evenly_shell.dart' show EvenlyTabs;
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/widgets/word_text.dart';
import '../../../services/notification_service.dart';
import '../application/body_state.dart';
import '../application/journey_reminder.dart';
import '../data/body_content.dart';
import '../domain/journey_v2/volume.dart' show compoundPatterns;
import '../domain/session_builder.dart';
import '../domain/strength.dart';
import 'body_common.dart';
import 'body_labels.dart' show minutesLabel;
import 'journey_widgets.dart' show weekdayShort;
import 'set_entry.dart' show setLabel;

/// Bildirim cümlelerinin kişiden gelen kısmı: sıradaki antrenman ve onun içindeki
/// hareketlerde kişinin kendi sayıları. Kilo, ölçü ve sağlık bilgisi girmez:
/// bildirim kilit ekranında görünür.
class ReminderFacts {
  /// Sıradaki antrenman; yoksa ya da kilitliyse null (kilitli olana çağrılmaz).
  final String? session;
  final int minutes;

  /// Hareketin adı, en iyi seti ve son yapılışındaki en iyi seti.
  final List<(String name, String best, String last)> moves;
  const ReminderFacts({this.session, this.minutes = 0, this.moves = const []});

  factory ReminderFacts.of(BuildContext context) {
    final progress = context.read<BodyProgress>(), content = context.read<BodyContent>(), lang = evLang(context);
    if (!content.isLoaded) return const ReminderFacts();
    final id = progress.activeProgramId, program = id == null ? null : content.program(id);
    final BuiltSession s;
    if (progress.onJourney) {
      if (!journeySessionOpen(context)) return const ReminderFacts();
      s = buildJourneySession(context);
    } else if (program != null && programSessionOpen(context, program)) {
      s = buildFor(context, program, progress.completedFor(program.id));
    } else {
      return const ReminderFacts();
    }
    if (s.items.isEmpty) return const ReminderFacts();
    final ids = {for (final it in s.items) if (it.block == BlockKind.main) it.exercise.id};
    final trends = MoveTrend.of(progress.exerciseLog.where((l) => ids.contains(l.exerciseId)), content.exercises);
    // Ana hareketler önce; süreli olanlar en sonda.
    int rank(MoveTrend m) => (m.timed ? 2 : 0) + (compoundPatterns.contains(m.exercise.pattern) ? 0 : 1);
    return ReminderFacts(
      // "Üst vücut (göğüs, sırt ve kollar)": bildirimde yalnız adı.
      session: s.title.of(lang).split('(').first.trim(),
      minutes: s.totalMinutes,
      moves: [
        for (final m in trends.toList()..sort((a, b) => rank(a).compareTo(rank(b))))
          (m.exercise.name.of(lang), setLabel(m.best.top, lang, timed: m.timed), setLabel(m.points.last.top, lang, timed: m.timed)),
      ],
    );
  }
}

/// Bildirimin başlığı, cümlesi ve dokununca açılacak sekme.
class ReminderText {
  final String title, body;
  final int tab;
  const ReminderText(this.title, this.body, this.tab);

  /// Bütün cümleler (`ev.reminder.m.<id>`).
  static const ids = [
    'train1', 'train2', 'train3', 'trainAny', 'last1', 'missed1', 'breath1', 'breath2', 'breath3', //
    'pause1', 'pause2', 'sleep1', 'sleep2', 'week1', 'back1', 'back2',
  ];

  factory ReminderText.of(Reminder r, ReminderFacts f) {
    final move = f.moves.isEmpty ? null : f.moves[r.variant ~/ 2 % f.moves.length];
    final String id = switch (r.kind) {
      ReminderKind.week => 'week1',
      ReminderKind.breath => 'breath${r.variant % 3 + 1}',
      ReminderKind.pause => 'pause${r.variant % 2 + 1}',
      ReminderKind.sleep => 'sleep${r.variant % 2 + 1}',
      ReminderKind.back => f.session == null ? 'back2' : 'back${r.variant % 2 + 1}',
      _ when f.session == null => 'trainAny',
      ReminderKind.lastOne => 'last1',
      ReminderKind.missed => 'missed1',
      ReminderKind.train => move == null ? 'train3' : 'train${r.variant % 2 + 1}',
    };
    final args = {
      'session': f.session ?? '',
      'min': minutesLabel(f.minutes),
      'move': move?.$1 ?? '',
      'result': (id == 'train2' ? move?.$3 : move?.$2) ?? '',
      'done': countText('ev.reminder.workouts', r.weekDone),
      'time': minutesLabel(r.weekMinutes < 1 ? 1 : r.weekMinutes),
    };
    // "12 Wdh." gibi noktayla biten birim cümle sonunda çift nokta bırakmasın.
    String text(String part) => 'ev.reminder.m.$id.$part'.tr(namedArgs: args).replaceAll('..', '.');
    return ReminderText(text('t'), text('b'), switch (r.kind) {
      ReminderKind.breath || ReminderKind.sleep => EvenlyTabs.mind,
      ReminderKind.week => EvenlyTabs.progress,
      _ => EvenlyTabs.today,
    });
  }
}

/// Üst üste gelen kurulumlar sıraya girer: biri silerken öteki yazmaz.
Future<void> _queue = Future.value();

@visibleForTesting
void resetReminderQueue() => _queue = Future.value();

Future<T> _inTurn<T>(Future<T> Function() run) {
  final out = _queue.then((_) => run());
  _queue = out.then<void>((_) {}, onError: (_) {});
  return out;
}

/// Eski takvimi siler, yenisini kurar. Biri bile kurulamazsa hiçbiri kalmaz.
Future<bool> _install(List<(Reminder, ReminderText)> plan, String channel) async {
  final ns = NotificationService.instance;
  await ns.cancelReminders();
  for (final (i, (r, t)) in plan.indexed) {
    final ok = await ns.schedule(
      NotificationService.reminderIds.$1 + i,
      at: r.at,
      title: t.title,
      body: t.body,
      channelName: channel,
      tab: EvenlyTabs.names[t.tab],
    );
    if (ok) continue;
    await ns.cancelReminders();
    return false;
  }
  return true;
}

/// Hatırlatmayı kurar ya da kapatır ve kaydeder. İzin verilmezse ya da kurulamazsa
/// kapalı olarak kaydedip öyle döndürür. Takvim ve metinler çağrı anında hazırlanır;
/// ekran kapanırken de güvenle tamamlanır.
Future<JourneyReminderPrefs> applyJourneyReminder(BuildContext context, JourneyReminderPrefs next) {
  final plan = next.on ? _plan(context, next) : const <(Reminder, ReminderText)>[];
  final channel = 'ev.reminder.channel'.tr();
  return _inTurn(() async {
    final ok = (!next.on || await NotificationService.instance.requestPermissions()) && await _install(plan, channel);
    final p = ok ? next : next.copyWith(on: false);
    await p.save();
    return p;
  });
}

/// Açık hatırlatmanın takvimini baştan kurar: bugün yapıldıysa, plan ya da dil
/// değiştiyse eski bildirim kalmasın. İzin sormaz ve ayarı kapatmaz.
Future<void> refreshJourneyReminder(BuildContext context) => _inTurn(() async {
  final ns = NotificationService.instance;
  if (!ns.isInitialized) return;
  final p = await JourneyReminderPrefs.load();
  if (!p.on || !await ns.checkNotificationsEnabled() || !context.mounted) return;
  await _install(_plan(context, p), 'ev.reminder.channel'.tr());
});

List<(Reminder, ReminderText)> _plan(BuildContext context, JourneyReminderPrefs prefs) {
  final profile = context.read<BodyProfile>(), progress = context.read<BodyProgress>(), now = DateTime.now();
  final from = now.subtract(const Duration(days: 15));
  final facts = ReminderFacts.of(context);
  return [
    for (final r in ReminderPlanner.plan(
      now: now,
      prefs: prefs,
      trainingDays: profile.weekdays,
      goal: profile.daysPerWeek,
      workouts: [for (final s in progress.bodyHistory) if (!s.isBreak && s.at.isAfter(from)) (s.at, s.seconds)],
      breaths: [for (final s in progress.history) if ((s.isMind || s.isBreak) && s.at.isAfter(from)) s.at],
    ))
      (r, ReminderText.of(r, facts)),
  ];
}

/// Takvimi güncel tutar: antrenman ya da nefes kaydedilince, plan değişince ve
/// uygulama öne gelince yeniden kurar. Ana ekranı sarar.
class ReminderKeeper extends StatefulWidget {
  final Widget child;
  const ReminderKeeper({super.key, required this.child});

  @override
  State<ReminderKeeper> createState() => _ReminderKeeperState();
}

class _ReminderKeeperState extends State<ReminderKeeper> with WidgetsBindingObserver {
  late final List<Listenable> _sources = [context.read<BodyProgress>(), context.read<BodyProfile>()];
  Timer? _wait;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    for (final s in _sources) {
      s.addListener(_changed);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final s in _sources) {
      s.removeListener(_changed);
    }
    _wait?.cancel();
    super.dispose();
  }

  /// Bir seans birkaç kayıt yazar; hepsi bitince bir kez kurulur.
  void _changed() {
    _wait?.cancel();
    _wait = Timer(const Duration(seconds: 2), _refresh);
  }

  void _refresh() {
    _wait?.cancel();
    _wait = null;
    if (mounted) refreshJourneyReminder(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Arka plana geçerken bekleyen kurulum yapılır: uygulama sonra kapatılabilir.
    if (state == AppLifecycleState.resumed || (state == AppLifecycleState.inactive && _wait != null)) _refresh();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

String _when(BuildContext context, bool daily, TimeOfDay at) {
  final days = daily ? 'ev.reminder.everyDay'.tr() : context.read<BodyProfile>().weekdays.map((d) => weekdayShort(context, d)).join(', ');
  final time = MaterialLocalizations.of(context).formatTimeOfDay(at, alwaysUse24HourFormat: true);
  return '$days · $time';
}

/// Profilde ve haritada: hatırlatma açık mı, hangi günler, saat kaçta.
class JourneyReminderTile extends StatefulWidget {
  const JourneyReminderTile({super.key});

  @override
  State<JourneyReminderTile> createState() => _JourneyReminderTileState();
}

class _JourneyReminderTileState extends State<JourneyReminderTile> {
  JourneyReminderPrefs? _prefs;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    JourneyReminderPrefs.load().then((p) {
      if (mounted) setState(() => _prefs = p);
    });
  }

  Future<void> _apply(JourneyReminderPrefs next) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final p = await applyJourneyReminder(context, next);
    AnalyticsService.instance.logEvent('reminder_set', {'on': p.on ? 1 : 0, 'daily': p.daily ? 1 : 0});
    if (next.on && !p.on) messenger?.showSnackBar(SnackBar(content: Text('ev.reminder.failed'.tr())));
    if (mounted) {
      setState(() {
        _prefs = p;
        _busy = false;
      });
    }
  }

  Future<void> _pickTime() async {
    final p = _prefs!;
    final t = await showEvTimePicker(
      context,
      title: 'ev.reminder.tile'.tr(),
      initial: TimeOfDay(hour: p.hour, minute: p.minute),
      action: 'ev.sleep.pick'.tr(),
    );
    if (t == null || !mounted) return;
    await _apply(p.copyWith(hour: t.hour, minute: t.minute, on: true));
  }

  @override
  Widget build(BuildContext context) {
    final p = _prefs;
    if (p == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassTouch(
          borderRadius: BorderRadius.circular(18),
          onTap: _busy || !p.on ? null : _pickTime,
          child: Row(
            children: [
              const Icon(Icons.notifications_none_rounded, color: EvenlyColors.move),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WordText('ev.reminder.tile'.tr(), style: GlassType.strong(16)),
                    Text(
                      p.on ? _when(context, p.daily, TimeOfDay(hour: p.hour, minute: p.minute)) : 'ev.reminder.off'.tr(),
                      style: GlassType.soft,
                    ),
                  ],
                ),
              ),
              Switch(value: p.on, onChanged: _busy ? null : (v) => _apply(p.copyWith(on: v))),
            ],
          ),
        ),
        if (p.on)
          Padding(
            padding: const EdgeInsets.fromLTRB(36, 6, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final daily in const [true, false])
                      EvChip(
                        (daily ? 'ev.reminder.everyDay' : 'ev.reminder.trainDays').tr(),
                        selected: p.daily == daily,
                        onTap: _busy || p.daily == daily ? null : () => _apply(p.copyWith(daily: daily)),
                      ),
                  ],
                ),
                if (p.daily) ...[const SizedBox(height: 8), Text('ev.reminder.dailySub'.tr(), style: GlassType.soft)],
              ],
            ),
          ),
      ],
    );
  }
}

/// Bugün'de ve ilk antrenmanın sonucunda, cevaplanana kadar: her gün hatırlatma.
/// Bildirim izni yalnız "Hatırlat"a basınca istenir. Ayrı ekran ya da pencere
/// değildir; cevaplanmadan da geçilebilir, bir sonraki sonuçta yeniden sorulur.
class ReminderOffer extends StatefulWidget {
  /// Bugün ekranında: kendi yüzeyinde durur, cevaptan biraz sonra kalkar.
  final bool panel;
  const ReminderOffer({super.key, this.panel = false});

  @override
  State<ReminderOffer> createState() => _ReminderOfferState();
}

class _ReminderOfferState extends State<ReminderOffer> {
  bool _show = false;
  bool _busy = false;
  String? _result;
  TimeOfDay _at = const TimeOfDay(hour: 19, minute: 0);

  @override
  void initState() {
    super.initState();
    JourneyReminderPrefs.changes.addListener(_check);
    _check();
  }

  @override
  void dispose() {
    JourneyReminderPrefs.changes.removeListener(_check);
    _hide?.cancel();
    super.dispose();
  }

  Timer? _hide;

  void _check() {
    if (_busy || !context.read<BodyProfile>().onboardingDone) return;
    JourneyReminderPrefs.asked().then((asked) {
      if (mounted && !_busy && _show == asked) setState(() => _show = !asked);
    });
  }

  Future<void> _yes() async {
    setState(() => _busy = true);
    final next = JourneyReminderPrefs(on: true, hour: _at.hour, minute: _at.minute);
    final p = await applyJourneyReminder(context, next);
    AnalyticsService.instance.logEvent('reminder_set', {'on': p.on ? 1 : 0});
    if (!mounted) return;
    setState(() => _result = (p.on ? 'ev.reminder.set' : 'ev.reminder.failed').tr());
    if (widget.panel) {
      _hide = Timer(const Duration(seconds: 6), () {
        if (mounted) setState(() => _show = false);
      });
    }
  }

  Future<void> _no() async {
    await const JourneyReminderPrefs().save();
    if (mounted) setState(() => _show = false);
  }

  Future<void> _pick() async {
    final t = await showEvTimePicker(context, title: 'ev.reminder.tile'.tr(), initial: _at, action: 'ev.sleep.pick'.tr());
    if (t != null && mounted) setState(() => _at = t);
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    final body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.notifications_none_rounded, color: GlassColors.mint, size: 24)),
          const SizedBox(width: 14),
          Expanded(
            child:
                _result != null
                    ? Semantics(liveRegion: true, child: Text(_result!, style: GlassType.strong(16)))
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WordText('ev.reminder.ask'.tr(), style: GlassType.strong(16.5)),
                        // Bugün'de kısa durur; ne geleceği Profil'de ve sonuçta yazar.
                        if (!widget.panel) ...[const SizedBox(height: 4), Text('ev.reminder.askWhy'.tr(), style: GlassType.body)],
                        GlassTouch(
                          borderRadius: BorderRadius.circular(12),
                          onTap: _busy ? null : _pick,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text('ev.reminder.askSub'.tr(args: [_when(context, true, _at)]), style: GlassType.body),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            EvChip('ev.reminder.yes'.tr(), selected: true, onTap: _busy ? () {} : _yes),
                            EvChip('ev.reminder.later'.tr(), selected: false, onTap: _busy ? () {} : _no),
                          ],
                        ),
                      ],
                    ),
          ),
        ],
      );
    return Padding(
      padding: EdgeInsets.only(top: widget.panel ? GlassSpace.block : 28),
      child: widget.panel ? GlassPanel(radius: 26, padding: const EdgeInsets.fromLTRB(16, 15, 16, 13), shadow: false, child: body) : body,
    );
  }
}
