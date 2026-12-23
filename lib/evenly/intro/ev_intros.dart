import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../models/breathing_exercise.dart';
import '../../features/body/domain/body_models.dart' show Exercise;
import '../../features/coach/ui/camera_setup_scene.dart';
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
        EvenlyTabs.mind => _mind(),
        // Bugün ve Body tanıtımı kaldırıldı: tanışmanın "Planın hazır" ekranı aynı
        // şeyi kullanıcının kendi planıyla anlatıyor. Boş Progress kendini açıklıyor.
        _ => null,
      };

  static Future<void> maybeShow(BuildContext context, int tab) async {
    final spec = forTab(tab);
    if (spec != null) await EvIntro.maybeShow(context, spec);
  }

  /// İlk kamera kullanımında: kısa kurulum ve gizlilik (bir kez). Seans ve tek
  /// hareket akışları kamera iznini istemeden önce çağırır.
  static Future<void> maybeShowCamera(BuildContext context, [Exercise? exercise]) => EvIntro.maybeShow(context, camera(exercise));

  /// Kamera yardımı: her zaman yeniden açılabilir.
  static Future<void> showCameraHelp(BuildContext context, [Exercise? exercise]) => EvIntro.show(context, camera(exercise));

  static String _t(String k) => 'ev.intro.$k'.tr();

  /// Kurulum görseli [exercise]'in kamera açısına göredir (seansta ilk izlenen hareket).
  static EvIntroSpec camera([Exercise? exercise]) => EvIntroSpec(
        id: 'camera',
        accent: EvenlyColors.coach,
        pages: [
          EvIntroPage(
            visual: (_) => IntroSetupPhoto(CameraSetup.of(exercise)),
            visualHeight: (screen, top) => IntroSetupPhoto.heightFor(CameraSetup.of(exercise), screen, top),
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

  /// Ağrı / rahatsızlık bilgisi: ilk antrenman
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
