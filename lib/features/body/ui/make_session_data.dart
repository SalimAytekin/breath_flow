/// Seans kurucunun uygulama tarafı: taslak, kişinin sınırları ve kayıtları, adlar ve görseller.
library;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../core/calendar.dart' show daysBetween, mondayOf;
import '../../../evenly/assets/evenly_assets.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/journey_v2/clinical_rules.dart';
import '../domain/session_builder.dart';
import '../domain/session_maker.dart';
import 'body_common.dart';
import 'body_labels.dart';

/// Önizlemede yapılan değişiklikler, sırasıyla: (hareket, yerine geçen).
typedef MakeSwaps = List<(String, String)>;

/// Hazırlanmakta olan seans: seçim ve önizlemede değiştirilen hareketler. Uygulama açıkken
/// durur; geri dönen kişi aynı seansı bulur. Antrenman başlayınca silinir ([clear]).
class MakeDraft {
  final MakerMode mode;
  MakeDraft._(this.mode);

  static final _open = Expando<Map<MakerMode, MakeDraft>>();
  static MakeDraft of(BuildContext context, MakerMode mode) => (_open[context.read<BodyProfile>()] ??= {})[mode] ??= MakeDraft._(mode);
  static void clear(BuildContext context, MakerMode mode) => _open[context.read<BodyProfile>()]?.remove(mode);

  List<BodyRegion> regions = [];
  Tempo tempo = Tempo.medium;
  bool noJump = false;
  StretchArea area = StretchArea.whole;

  /// Yalnız bu seans için değiştirilenler; null: profildeki.
  int? minutes, dumbbells;
  Set<Equipment>? equipment;

  /// Araç tercihi (K-55) ve yardımcı katkıyla kabul edilen bölgeler.
  GearUse use = GearUse.auto;
  bool plain = false, towel = false;
  final Set<BodyRegion> partial = {};

  String? _key;
  final MakeSwaps _swaps = [];

  MakeRequest request(BodyProfile p) => MakeRequest(
        mode: mode,
        regions: List.of(regions),
        minutes: minutes ?? usualMinutes(p),
        equipment: equipment ?? p.equipment,
        supports: p.supports,
        dumbbells: dumbbells ?? p.dumbbellCount ?? 1,
        tempo: tempo,
        noJump: noJump || alwaysNoJump(p),
        area: area,
        use: use,
        plain: plain,
        towel: towel,
        partial: {...partial.where(regions.contains)},
      );

  /// [q] için yapılan değişiklikler; seçim değiştiyse baştan başlar.
  MakeSwaps swapsFor(MakeRequest q) {
    if (_key != q.key) _swaps.clear();
    _key = q.key;
    return _swaps;
  }

  /// Profildeki süreye en yakın seçenek; esnemede kısa başlar.
  int usualMinutes(BodyProfile p) {
    final stretch = mode == MakerMode.mobility, want = stretch && p.minutes > 10 ? 10 : p.minutes;
    return (stretch ? MakeRequest.stretchMinutes : MakeRequest.minuteOptions).reduce((a, b) => (b - want).abs() < (a - want).abs() ? b : a);
  }

  /// Profilinde zıplamak istemeyen kişide seçenek hep açıktır.
  static bool alwaysNoJump(BodyProfile p) => p.preferences.contains(MovementPreference.noJumping) || p.preferences.contains(MovementPreference.quiet);
}

/// Kişinin bugünkü sınırları ve kayıtlarıyla kurucu. Yolculuktaysa planının haftası, değilse
/// antrenman yaptığı hafta sayısı esas alınır.
SessionMaker makerFor(BuildContext context, MakeRequest q) {
  final profile = context.read<BodyProfile>(), progress = context.read<BodyProgress>(), now = DateTime.now();
  final index = progress.onJourney && progress.journeyIsV2 ? progress.journeyIndex : _trainedWeeks(progress, now) * profile.daysPerWeek.clamp(2, 6);
  return SessionMaker(
    context.read<BodyContent>().exercises,
    q,
    MakerPerson(
      limits: journeyEngineV2(context).limitsFor(journeyUserOf(profile), progress.journeyHistory(), index, now: now),
      log: progress.exerciseLog,
      dumbbells: profile.dumbbells ?? const [],
      planned: profile.plannedLoads,
      prefs: progress.exercisePrefs,
    ),
    now,
  );
}

int _trainedWeeks(BodyProgress p, DateTime now) =>
    {for (final r in p.history) if (!r.isMind && r.exercises >= 3) mondayOf(r.at)}.where((w) => w.isBefore(mondayOf(now))).length;

/// Seansı kurar ve önizlemedeki değişiklikleri yeniden uygular. Uygunluğu kalmayan değişiklik atlanır.
MadeSession makeSession(BuildContext context, MakeRequest q, [MakeSwaps swaps = const []]) {
  final maker = makerFor(context, q);
  var m = maker.make(title: makeTitleText(q));
  for (final (from, to) in swaps) {
    final s = m.session;
    final o = s == null ? null : maker.alternatives(s, from).where((o) => o.exercise.id == to).firstOrNull;
    if (o != null) m = maker.swap(m, from, o);
  }
  return m;
}

String makeTitle(MakeRequest q) => switch (q.mode) {
      // Sırtla ortak arka omuz çalışması iki bölgenin yerine tek adla yazılır.
      MakerMode.region => [
          for (final r in q.regions)
            if (q.partial.contains(r)) r.partialLabel else if (r != BodyRegion.back || !q.partial.contains(BodyRegion.shoulders)) r.label,
        ].join(' + '),
      MakerMode.mobility when q.area != StretchArea.whole => '${q.mode.label} · ${q.area.label}',
      _ => q.mode.label,
    };

/// Seansın kayda geçen adı: hazırlandığı dilde.
LText makeTitleText(MakeRequest q) {
  final name = makeTitle(q);
  return LText({'tr': name, 'en': name});
}

/// Seçime uyan fotoğraf.
AssetSlot makePhoto(MakeRequest q) => EvenlyAssets.program(switch (q.mode) {
      MakerMode.region => switch (q.regions.firstOrNull) {
          BodyRegion.chest => 'bodyweight_strength',
          BodyRegion.back => 'back_scapula',
          BodyRegion.shoulders => 'upper_posture',
          BodyRegion.abs => 'core_pelvis',
          BodyRegion.glutes || BodyRegion.quads || BodyRegion.hamstrings || BodyRegion.calves => 'lower_body',
          _ => 'dumbbell_strength',
        },
      MakerMode.full => 'strength_start',
      MakerMode.cardio => switch (q.tempo) { Tempo.light => 'conditioning_base', Tempo.medium => 'quiet_cardio', Tempo.high => 'conditioning_two' },
      MakerMode.mobility => switch (q.area) {
          StretchArea.neckShoulders => 'neck_shoulder_break',
          StretchArea.backTrunk => 'morning_opener',
          StretchArea.legs => 'low_back_hips_break',
          _ => 'hip_opener',
        },
    });

extension MakerModeUi on MakerMode {
  String get label => 'ev.make.mode.$name'.tr();
  String get hint => 'ev.make.modeSub.$name'.tr();

  /// Body'deki girişin ve seçim ekranının fotoğrafı.
  AssetSlot get photo => EvenlyAssets.program(switch (this) {
        MakerMode.region => 'dumbbell_strength',
        MakerMode.full => 'strength_start',
        MakerMode.cardio => 'quiet_cardio',
        MakerMode.mobility => 'hip_opener',
      });
}

extension TempoUi on Tempo {
  String get label => 'ev.make.tempo.$name'.tr();

  /// "30 sn çalış, 30 sn dinlen": süreler seans kurallarından gelir.
  String get hint {
    final (work, rest) = ClinicalRules.interval(index);
    return 'ev.make.interval'.tr(args: ['$work', '$rest']);
  }
}

extension StretchAreaUi on StretchArea {
  String get label => 'ev.make.area.$name'.tr();
}

extension BodyRegionUi on BodyRegion {
  String get label => 'ev.make.region.$name'.tr();
  String get muscles => 'ev.make.muscles.$name'.tr();
  String get removeLabel => 'ev.make.remove.$name'.tr();

  /// Yardımcı katkıyla karşılanınca: "Triceps yardımcı" ([helpsRegion]).
  String get partialLabel => 'ev.make.part.name.$name'.tr();
}

/// Bölgesel seçimde bu ekipmanla uygun tek bir hareket var.
bool onlyFit(SessionMaker m) =>
    m.q.mode == MakerMode.region && {for (final r in m.q.regions) for (final e in m.helped.contains(r) ? m.helpersOf(r) : m.poolOf(r)) e.id}.length == 1;

/// Yardımcı katkının açıklaması. Triceps'e göğüs de omuz da yardım edebilir: hareketin kendi bölgesi yazılır.
String partialWhy(MakerFix f, String lang) {
  final e = f.move!, shoulders = f.region == BodyRegion.triceps && !regionsOf(e).contains(BodyRegion.chest);
  return 'ev.make.part.why.${shoulders ? 'tricepsPress' : f.region!.name}'.tr(args: [e.name.of(lang)]);
}

/// "Şınavla devam et"; şınav dışındaki harekette adsız yazılır.
String partialAccept(MakerFix f) =>
    'ev.make.part.accept.${f.region == BodyRegion.triceps && f.move!.id.contains('push_up') ? 'pushUp' : f.region!.name}'.tr();

extension GearUseUi on GearUse {
  String get label => 'ev.make.use.$name'.tr();
  String get hint => 'ev.make.useSub.$name'.tr();
}

extension HomeSupportUi on HomeSupport {
  String get label => 'ev.make.support.$name'.tr();

  /// Bu seçimde bir işe yarıyor mu: yaramayan destek sorulmaz.
  bool usefulIn(GearUse use, Set<Equipment> gear) => switch (this) {
        HomeSupport.towel => use.tool == null,
        HomeSupport.lean => use == GearUse.auto || use == GearUse.dumbbell || use == GearUse.custom,
        HomeSupport.anchor => use == GearUse.band || (use != GearUse.bodyweight && use.tool == null && gear.contains(Equipment.band)),
      };
}

extension MakerFixUi on MakerFix {
  /// Eksiği gideren aletin adı.
  String get gearLabel => kind == MakerFixKind.pair ? 'ev.load.kindPair'.tr() : (support?.label ?? gear?.label ?? '');
}

/// Araç tercihi, seçilen alet ve destekler tek satırda: "Sadece dambıl (2), sandalye".
String gearSummary(MakeRequest q) {
  final use = q.strength ? q.use : GearUse.auto, only = use.tool != null || use == GearUse.bodyweight;
  String count(String label) => '$label (${q.dumbbells})';
  final all = [
    if (only) use == GearUse.dumbbell ? count(use.label) : use.label,
    if (use == GearUse.custom && q.plain) GearUse.bodyweight.label,
    if (use == GearUse.custom && q.towel) 'ev.make.towelWork'.tr(),
    for (final e in Equipment.values)
      if (q.equipment.contains(e) && e != Equipment.none && e != Equipment.wall && e != Equipment.mat && (!only || e == Equipment.chair))
        e == Equipment.dumbbell ? count(e.label) : e.label,
    for (final s in HomeSupport.values) if (q.supports.contains(s) && s.usefulIn(use, q.equipment)) s.label,
  ];
  return all.isEmpty ? Equipment.none.label : all.join(', ');
}

/// Hareketin istediği alet ve destek: "Çift dambıl", "Sandalye". Duvar her evdedir, yazılmaz.
List<String> needsOf(Exercise e, MakeRequest q, String lang) {
  final support = SupportRules.supportOf(e);
  final leanOnChair = support == HomeSupport.lean && !q.supports.contains(HomeSupport.lean);
  return [
    for (final g in e.equipment)
      if (g != Equipment.none && g != Equipment.wall && g != Equipment.mat)
        g == Equipment.dumbbell ? (e.dumbbells == 2 ? 'ev.load.kindPair' : 'ev.load.kindOne').tr() : g.label,
    if (support != null) leanOnChair ? Equipment.chair.label : support.label,
    if (SupportRules.needsSeat(e) && !e.equipment.contains(Equipment.chair)) Equipment.chair.label,
    if (homeLoadMoves.contains(e.id)) e.requires.of(lang),
  ];
}

/// Seansın bütün ihtiyacı, tekrarsız.
List<String> needsOfSession(BuiltSession s, MakeRequest q, String lang) => {for (final i in s.items) ...needsOf(i.exercise, q, lang)}.toList();

/// Seansın evdeki eşyadan istedikleri (sırt çantası, su şişesi), tekrarsız.
List<String> homeLoadsOf(BuiltSession s, String lang) => {for (final i in s.items) if (homeLoadMoves.contains(i.exercise.id)) i.exercise.requires.of(lang)}.toList();

/// "Bugün", "Dün" ya da "26 Aralık".
String dayLabel(BuildContext context, DateTime d) => switch (daysBetween(d, DateTime.now())) {
      0 => 'ev.make.today'.tr(),
      1 => 'ev.make.yesterday'.tr(),
      _ => DateFormat.MMMMd(context.locale.toString()).format(d),
    };

/// "Dün, 27 Aralık · 6 set".
String regionWorkLabel(BuildContext context, RegionWork w, {bool short = false}) {
  final day = dayLabel(context, w.at), date = DateFormat.MMMMd(context.locale.toString()).format(w.at);
  return countText('ev.make.sets', w.sets, args: [short || day == date ? day : '$day, $date', '${w.sets}']);
}
