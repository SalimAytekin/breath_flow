import 'package:flutter/material.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../../body/domain/body_models.dart';
import '../engine/movement_spec.dart';
import '../engine/specs/specs.dart';

/// Kurulum fotoğrafı: telefonun yeri ve kişinin duruşu.
enum CameraSetup {
  front(EvenlyAssets.cameraSetupFront),
  side(EvenlyAssets.cameraSetupSide),
  floor(EvenlyAssets.cameraSetupFloor);

  final AssetSlot art;
  const CameraSetup(this.art);

  /// Ayakta da yapılan yer hareketleri: telefon bel hizasında durmalı.
  static const _needsStanding = {'burpee', 'step_back_burpee', 'floor_to_stand'};

  /// Açı, analizin beklediği açıdır ([MovementSpec.view]); yerde yapılanlarda
  /// (önden izlenen yan plank dahil) kişi kadraja boydan boya uzanır.
  static CameraSetup of(Exercise? e) {
    if (e == null) return front;
    if (e.position == Position.floor && !_needsStanding.contains(e.id)) return floor;
    return CoachSpecs.byAnalyzerKey(e.camera.analyzerKey)?.view == CameraView.side ? side : front;
  }
}

/// Kurulum fotoğrafı; kırpılmadan ve karartılmadan gösterilir. Yer yetmezse
/// yalnız alttaki boş zeminden kısalır, kişi ve telefon hep bütündür.
class CameraSetupScene extends StatelessWidget {
  final CameraSetup setup;
  final double maxHeight;
  const CameraSetupScene(this.setup, {super.key, required this.maxHeight});

  /// Görselin üstünden, kişinin ve telefonun bittiği yere kadar gereken pay.
  static double needed(CameraSetup s) => s == CameraSetup.floor ? 0.93 : 0.8;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, c) {
        final full = c.maxWidth / setup.art.aspect;
        final least = full * needed(setup);
        final h = maxHeight.clamp(least < maxHeight ? least : maxHeight, full);
        // Çok kısa ekranda kırpmak yerine küçülür.
        final w = h < least ? h / needed(setup) * setup.art.aspect : c.maxWidth;
        return Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(width: w, height: h, child: SizedAssetImage(setup.art.path, alignment: Alignment.topCenter)),
          ),
        );
      },
    ),
  );
}

/// Tanıtım sayfasının üstünde kenardan kenara kurulum fotoğrafı. Alttaki boş
/// zemin sayfaya söner; kişinin ve telefonun üstüne sönme gelmez. Kısa ekranda
/// "Atla" düğmesinin altında, küçülmüş hâliyle durur: ne yüz ne metin kapanır.
class IntroSetupPhoto extends StatelessWidget {
  final CameraSetup setup;
  const IntroSetupPhoto(this.setup, {super.key});

  static const _skip = 54.0;
  static bool _short(Size screen) => screen.height < 700;
  static double _show(CameraSetup s) => s == CameraSetup.floor ? 1 : 0.86;

  static double heightFor(CameraSetup s, Size screen, double top) =>
      _short(screen) ? top + _skip + screen.height * 0.34 : screen.width / s.art.aspect * _show(s);

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    if (_short(screen)) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + _skip, 20, 0),
        child: CameraSetupScene(setup, maxHeight: screen.height * 0.34 - 8),
      );
    }
    return ExcludeSemantics(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback:
            (r) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [CameraSetupScene.needed(setup) / _show(setup) - 0.02, 1],
              colors: const [Color(0xFF000000), Color(0x00000000)],
            ).createShader(r),
        child: SizedAssetImage(setup.art.path, alignment: Alignment.topCenter),
      ),
    );
  }
}
