import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../assets/evenly_assets.dart';
import '../widgets/evenly_widgets.dart';

/// Karşılamanın görsel alanı: kişi ve telefon üstte, metin için koyu alan altta.
/// Fotoğraf enine sığar (kişi ve telefon kırpılmaz) ve karartılmaz; yalnız
/// koyu alt kenarı zemine söner.
///
/// İleride sessiz tanıtım videosu için [motion] verilir: fotoğraf video hazır
/// olana kadar (ve "animasyonları azalt" açıkken hep) görünen ilk karedir,
/// video aynı alanda, aynı sönme maskesiyle üstüne çizilir. Yerleşim ve metin
/// değişmez. Video oynatıcı bağımlılığı bilerek eklenmedi.
class WelcomeMedia extends StatelessWidget {
  final AssetSlot poster;
  final WidgetBuilder? motion;
  const WelcomeMedia({super.key, this.poster = EvenlyAssets.welcomeHero, this.motion});

  /// Telefon ayağının bittiği yer: solda işaret buradan, başlık ayakların altından başlar.
  static const _subjectEnd = 0.49;

  static double _full(BuildContext context) => MediaQuery.sizeOf(context).width / EvenlyAssets.welcomeHero.aspect;

  /// Metnin başlayabileceği en üst nokta: kişinin üstüne binmez.
  static double textFrom(BuildContext context) => _full(context) * _subjectEnd;

  @override
  Widget build(BuildContext context) {
    final m = evReduceMotion(context) ? null : motion;
    return ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: math.min(_full(context), MediaQuery.sizeOf(context).height),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback:
              (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.66, 1],
                colors: [Color(0xFF000000), Color(0x00000000)],
              ).createShader(r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              SizedAssetImage(poster.path, alignment: Alignment.topCenter, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              if (m != null) m(context),
            ],
          ),
        ),
      ),
    );
  }
}
