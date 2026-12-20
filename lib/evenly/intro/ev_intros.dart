import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../models/breathing_exercise.dart';
import '../assets/evenly_assets.dart';
import '../mind/breath_setup_screen.dart';
import '../mind/breath_visual.dart';
import '../mind/mind_catalog.dart';
import '../shell/evenly_shell.dart' show EvenlyTabs;
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart' show EvPageRoute;
import 'ev_intro.dart';

/// Sekmelere ilk girişte gösterilen tanıtımların içeriği.
/// Görseller uygulamanın mevcut fotoğraflarıdır (çizim değil).
abstract final class EvTabIntros {
  static EvIntroSpec? forTab(int tab) => switch (tab) {
        EvenlyTabs.today => _today(),
        EvenlyTabs.body => _body(),
        EvenlyTabs.mind => _mind(),
        EvenlyTabs.progress => _progress(),
        _ => null,
      };

  static Future<void> maybeShow(BuildContext context, int tab) async {
    final spec = forTab(tab);
    if (spec != null) await EvIntro.maybeShow(context, spec);
  }

  /// İlk kamera kullanımında: kısa kurulum ve gizlilik (bir kez). Seans ve tek
  /// hareket akışları kamera iznini istemeden önce çağırır.
  static Future<void> maybeShowCamera(BuildContext context) => EvIntro.maybeShow(context, camera());

  /// Kamera yardımı: her zaman yeniden açılabilir.
  static Future<void> showCameraHelp(BuildContext context) => EvIntro.show(context, camera());

  static String _t(String k) => 'ev.intro.$k'.tr();

  static EvIntroSpec camera() => EvIntroSpec(
        id: 'camera',
        accent: EvenlyColors.coach,
        pages: [
          EvIntroPage(
            art: EvenlyAssets.coachHero,
            overline: _t('camera.o1'),
            title: _t('camera.t1'),
            body: _t('camera.b1'),
            points: [
              (Icons.straighten_rounded, _t('camera.p1a')),
              (Icons.accessibility_rounded, _t('camera.p1b')),
              (Icons.wb_incandescent_outlined, _t('camera.p1c')),
            ],
          ),
          EvIntroPage(
            art: EvenlyAssets.coachTeaser,
            overline: _t('camera.o2'),
            title: _t('camera.t2'),
            body: _t('camera.b2'),
            points: [
              (Icons.lock_outline_rounded, _t('camera.p2a')),
              (Icons.videocam_off_outlined, _t('camera.p2b')),
            ],
          ),
        ],
      );

  static EvIntroSpec _today() => EvIntroSpec(
        id: 'today',
        accent: EvenlyColors.move,
        pages: [
          EvIntroPage(
            art: EvenlyAssets.todayHero,
            overline: _t('today.o1'),
            title: _t('today.t1'),
            body: _t('today.b1'),
            points: [
              (Icons.play_circle_outline_rounded, _t('today.p1a')),
              (Icons.flag_outlined, _t('today.p1b')),
            ],
          ),
          EvIntroPage(
            art: EvenlyAssets.program('desk_break'),
            overline: _t('today.o2'),
            title: _t('today.t2'),
            body: _t('today.b2'),
            points: [
              (Icons.timer_outlined, _t('today.p2a')),
              (Icons.notifications_none_rounded, _t('today.p2b')),
            ],
          ),
        ],
      );

  static EvIntroSpec _body() => EvIntroSpec(
        id: 'body',
        accent: EvenlyColors.move,
        pages: [
          EvIntroPage(
            art: EvenlyAssets.program('morning_opener'),
            overline: _t('body.o1'),
            title: _t('body.t1'),
            body: _t('body.b1'),
            points: [
              (Icons.track_changes_rounded, _t('body.p1a')),
              (Icons.accessibility_new_rounded, _t('body.p1b')),
            ],
          ),
          EvIntroPage(
            art: EvenlyAssets.program('strength_start'),
            overline: _t('body.o2'),
            title: _t('body.t2'),
            body: _t('body.b2'),
            points: [
              (Icons.menu_book_rounded, _t('body.p2a')),
              (Icons.favorite_border_rounded, _t('body.p2b')),
            ],
          ),
        ],
      );

  /// Ağrı / rahatsızlık bilgisi: Body tanıtımından çıkarıldı, ilk antrenman
  /// başlarken (ilk kullanım anında) bir kez gösterilir. Uyarı kaybolmaz.
  static EvIntroSpec safety() => EvIntroSpec(
        id: 'safety',
        accent: EvenlyColors.move,
        pages: [
          EvIntroPage(
            art: EvenlyAssets.program('neck_shoulder_break'),
            overline: _t('body.o3'),
            title: _t('body.t3'),
            body: _t('body.b3'),
            points: [
              (Icons.healing_outlined, _t('body.p3a')),
              (Icons.south_rounded, _t('body.p3b')),
            ],
          ),
        ],
      );

  /// İlk antrenman başlamadan önce güvenlik bilgisi (bir kez).
  static Future<void> maybeShowSafety(BuildContext context) => EvIntro.maybeShow(context, safety());

  static EvIntroSpec _mind() {
    final exercise = _starterBreath();
    return EvIntroSpec(
      id: 'mind',
      accent: EvenlyColors.breath,
      pages: [
        EvIntroPage(
          art: const AssetSlot('mind_card', '${EvenlyAssets.root}/cards/mind_card.webp', aspect: 16 / 9, focal: Alignment(0.55, 0)),
          overline: _t('mind.o1'),
          title: _t('mind.t1'),
          body: _t('mind.b1'),
          points: [
            (Icons.air_rounded, _t('mind.p1a')),
            (Icons.graphic_eq_rounded, _t('mind.p1b')),
            (Icons.bedtime_outlined, _t('mind.p1c')),
          ],
        ),
        EvIntroPage(
          visual: (_) => const _LiveBreath(),
          overline: _t('mind.o2'),
          title: _t('mind.t2'),
          body: _t('mind.b2'),
        ),
      ],
      cta: exercise == null
          ? null
          : EvIntroCta(
              label: _t('mind.cta'),
              icon: Icons.play_arrow_rounded,
              onTap: (context) => Navigator.of(context).push(EvPageRoute(builder: (_) => BreathSetupScreen(exercise: exercise, initialMinutes: 1))),
            ),
    );
  }

  static EvIntroSpec _progress() => EvIntroSpec(
        id: 'progress',
        accent: EvenlyColors.move,
        pages: [
          EvIntroPage(
            art: EvenlyAssets.progressCard,
            overline: _t('progress.o1'),
            title: _t('progress.t1'),
            body: _t('progress.b1'),
            points: [
              (Icons.calendar_month_outlined, _t('progress.p1a')),
              (Icons.show_chart_rounded, _t('progress.p1b')),
            ],
          ),
        ],
      );

  /// Ücretsiz, sakinleştirici ilk nefes: varsa 4-6 uzun nefes verme.
  static BreathingExercise? _starterBreath() {
    final free = MindCatalog.exercises().where((e) => !e.isPremium).toList();
    if (free.isEmpty) return null;
    return free.firstWhere((e) => e.type == BreathingType.extendedExhale, orElse: () => free.first);
  }
}

/// Mind tanıtımında gerçek nefes küresi: 4 sn al, 6 sn ver. Kullanıcı
/// okurken birlikte nefes alır; tanıtım bir deneyime dönüşür.
class _LiveBreath extends StatefulWidget {
  const _LiveBreath();

  @override
  State<_LiveBreath> createState() => _LiveBreathState();
}

class _LiveBreathState extends State<_LiveBreath> {
  static const _inhale = 4, _exhale = 6;
  Timer? _timer;
  int _cycle = 0;
  int _sec = 0; // tur içindeki saniye

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _sec++;
        if (_sec >= _inhale + _exhale) {
          _sec = 0;
          _cycle++;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inhale = _sec < _inhale;
    final type = inhale ? BreathingStepType.inhale : BreathingStepType.exhale;
    final remaining = inhale ? _inhale - _sec : _inhale + _exhale - _sec;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, 0.1),
          radius: 0.9,
          colors: [Color(0xFF3A2C1E), EvenlyColors.background],
        ),
      ),
      child: LayoutBuilder(
        builder: (_, c) => Center(
          child: Padding(
            padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 24),
            child: BreathOrb(
              size: (c.maxHeight * 0.78).clamp(160.0, 320.0),
              phase: type,
              phaseSeconds: inhale ? _inhale : _exhale,
              phaseKey: (_cycle, inhale),
              running: true,
              label: MindCatalog.phaseLabel(type),
              value: '$remaining',
            ),
          ),
        ),
      ),
    );
  }
}
