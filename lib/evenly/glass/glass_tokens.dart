import 'package:flutter/material.dart';

import '../theme/evenly_theme.dart';

/// Cam yüzeylerin renkleri. Metin ve marka renkleri [EvenlyColors]'ta kalır.
abstract final class GlassColors {
  // Atmosfer: yukarıdan gelen yumuşak yeşil ışık, aşağıda koyu orman yeşili.
  static const baseTop = Color(0xFF1A2E24);
  static const baseMid = Color(0xFF14241C);
  static const baseBottom = Color(0xFF0F1A15);
  static const glow = Color(0xFF4A7560);

  /// Sol üstteki en güçlü ışık; üstündeki tarih metninin kontrastını belirler.
  static const glowPeak = 0.60;

  /// Daha derindeki ışıkların ve aralarındaki gölgenin rengi.
  static const glowDeep = Color(0xFF2A5540);
  static const shade = Color(0xFF0B1511);

  /// Fotoğraflı kartın gövdesi; fotoğraf bu renge erir.
  static const photoBody = Color(0xFF192A22);

  /// Bulanıklık olmadan kullanılan, neredeyse opak cam (düşük güç / kontrast).
  static const solid = Color(0xFF1B2B24);

  static const mint = Color(0xFF93D3A9);
  static const mintTop = Color(0xFF99D7AE);
  static const mintBottom = Color(0xFF8DCEA3);
  static const onMint = Color(0xFF0F211A);
  static const mintText = Color(0xFFA9DFBC);

  static const amber = Color(0xFFEBB67E);
  static const amberTop = Color(0xFFECBC87);
  static const amberBottom = Color(0xFFE2AC70);
  static const onAmber = Color(0xFF261A0E);

  /// Cam üstündeki ikincil metin: en açık atmosfer bölgesinde de AA kontrastı.
  static const textSoft = Color(0xFFD2D8CE);
  static const textBody = Color(0xFFE0D9CD);
  static const trackOff = Color(0xFF43574C);
  static const trackNow = Color(0xFF6D9A7F);
}

abstract final class GlassSpace {
  static const double page = EvenlySpace.page;
  static const double inset = 20; // kart içi yan boşluk
  static const double block = 14; // aynı bölümdeki kartlar arası
  static const double section = 28;

  static const double radiusHero = 28;
  static const double radiusCard = 24;
  static const double radiusTile = 20;
  static const double touch = 44; // en küçük dokunma alanı
}

/// Yazı biçimleri. google_fonts her ağırlığı ayrı aile sayar; ağırlık
/// `copyWith(fontWeight)` ile değiştirilirse sahte kalın çizilir. Bu yüzden
/// kalın metinler gerçek kesimden ([EvenlyText.bodyStrong]) türetilir.
abstract final class GlassType {
  static TextStyle get greeting => EvenlyText.title.copyWith(fontSize: 26, letterSpacing: -0.5);
  static TextStyle get hero => EvenlyText.display.copyWith(fontSize: 28);
  static TextStyle get cardTitle => EvenlyText.title.copyWith(fontSize: 20, height: 1.25);
  static TextStyle get section => EvenlyText.heading.copyWith(fontSize: 19);
  static TextStyle get body => EvenlyText.body.copyWith(color: GlassColors.textBody);
  static TextStyle get soft => EvenlyText.caption.copyWith(color: GlassColors.textSoft);
  static TextStyle strong(double size) => EvenlyText.bodyStrong.copyWith(fontSize: size);
}

/// Dar ekran ya da büyük yazı: yan yana öğeler alt alta geçmeli mi?
bool glassRoomy(BuildContext context, double width, double need) => width >= MediaQuery.textScalerOf(context).scale(need);

/// Yüzen menünün kapladığı alt boşluk (Scaffold `extendBody` ile bildirir).
/// Sekme listeleri son öğenin altında bu kadar yer bırakır.
double glassBottomInset(BuildContext context) => MediaQuery.paddingOf(context).bottom;
