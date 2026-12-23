import 'package:flutter/material.dart';

import '../assets/evenly_assets.dart';
import '../widgets/evenly_widgets.dart';

/// Karşılamanın görsel alanı. Bugün tek fotoğraf; yeni görsel gelince yalnız
/// [poster] değişir.
///
/// İleride sessiz tanıtım videosu için [motion] verilir: fotoğraf video hazır
/// olana kadar (ve "animasyonları azalt" açıkken hep) görünen ilk karedir,
/// video aynı alanda, aynı sönme maskesiyle üstüne çizilir. Yerleşim ve metin
/// değişmez. Video oynatıcı bağımlılığı bilerek eklenmedi.
class WelcomeMedia extends StatelessWidget {
  final AssetSlot poster;
  final WidgetBuilder? motion;
  final double height;

  /// Dar ekranda kırpılınca hem kişi hem telefon görünsün.
  final Alignment alignment;
  const WelcomeMedia({
    super.key,
    this.poster = EvenlyAssets.coachHero,
    this.motion,
    required this.height,
    this.alignment = const Alignment(0.45, -1),
  });

  @override
  Widget build(BuildContext context) {
    final m = evReduceMotion(context) ? null : motion;
    return EvScene(poster.path, height: height, alignment: alignment, overlay: m == null ? null : m(context));
  }
}
