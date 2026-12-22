import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Evenly tasarım sistemi: koyu orman zemini, hareket için nane yeşili,
/// nefes için amber, güvenlik için mercan; Manrope yazı tipi.
///
/// Cam yüzeylerin ayrıntısı `evenly/glass/` altındadır; ortak yapı taşları
/// (sayfa, kart, düğme, pencere) `widgets/evenly_widgets.dart` içindedir.
class EvenlyColors {
  EvenlyColors._();

  // Zemin ve yüzeyler
  static const Color background = Color(0xFF101B16);
  static const Color surface = Color(0xFF1B2A22);
  static const Color surfaceHigh = Color(0xFF25372D);
  static const Color surfaceBreath = Color(0xFF2E2A1D);
  static const Color surfaceMove = Color(0xFF1F3A2C);
  static const Color line = Color(0xFF3F5448);
  static const Color lineSoft = Color(0xFF2A3B32);

  // Vurgular
  static const Color move = Color(0xFF8FC1A1); // adaçayı yeşili
  static const Color moveStrong = Color(0xFFA9D4B7);
  static const Color onMove = Color(0xFF12201A);
  static const Color breath = Color(0xFFD9A66C); // amber
  static const Color breathSoft = Color(0xFFE8B98A);
  static const Color coach = Color(0xFFA3D6CB); // kamera koçu: naneye yakın soğuk ton

  // Metin
  static const Color text = Color(0xFFF2EBE0);
  static const Color textBody = Color(0xFFD8CFC2);
  static const Color textMuted = Color(0xFFBFC8BD);
  static const Color textFaint = Color(0xFF93A297);

  static const Color danger = Color(0xFFE59A84);
}

class EvenlySpace {
  EvenlySpace._();
  static const double page = 20;
  static const double gap = 12;
  static const double section = 28;
  static const double radiusCard = 24;
  static const double radiusTile = 18;
  static const double radiusSmall = 12;
  static const double buttonHeight = 56;
  static const double navHeight = 68;
}

class EvenlyText {
  EvenlyText._();

  static TextStyle _m(double size, FontWeight w, {Color color = EvenlyColors.text, double? height, double? spacing}) =>
      GoogleFonts.manrope(fontSize: size, fontWeight: w, color: color, height: height, letterSpacing: spacing);

  static TextStyle get display => _m(30, FontWeight.w800, height: 1.15, spacing: -0.6);
  static TextStyle get title => _m(24, FontWeight.w800, height: 1.2, spacing: -0.3);
  static TextStyle get heading => _m(18, FontWeight.w800, height: 1.3);
  static TextStyle get subheading => _m(16, FontWeight.w700, height: 1.35);
  static TextStyle get body => _m(15, FontWeight.w500, color: EvenlyColors.textBody, height: 1.45);
  static TextStyle get bodyStrong => _m(15, FontWeight.w700, height: 1.4);
  static TextStyle get caption => _m(13, FontWeight.w600, color: EvenlyColors.textMuted, height: 1.4);
  static TextStyle get small => _m(12, FontWeight.w600, color: EvenlyColors.textMuted, height: 1.35);
  static TextStyle get overline => _m(12, FontWeight.w800, color: EvenlyColors.move, spacing: 1.0);
  static TextStyle get button => _m(16, FontWeight.w800, color: EvenlyColors.onMove);
  static TextStyle get counter => _m(88, FontWeight.w800, height: 1.0, spacing: -2)
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
  static TextStyle get number => _m(22, FontWeight.w800)
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

class EvenlyTheme {
  EvenlyTheme._();

  static OutlineInputBorder _field(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c, width: w));

  /// Evenly ekranlarını saran tema. Mind ekranlarına uygulanmaz.
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: EvenlyColors.background,
      colorScheme: const ColorScheme.dark(
        primary: EvenlyColors.move,
        onPrimary: EvenlyColors.onMove,
        secondary: EvenlyColors.breath,
        surface: EvenlyColors.surface,
        onSurface: EvenlyColors.text,
        error: EvenlyColors.danger,
      ),
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
        bodyColor: EvenlyColors.text,
        displayColor: EvenlyColors.text,
      ),
      splashFactory: InkSparkle.splashFactory,
      dividerColor: EvenlyColors.lineSoft,
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: EvenlyColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: EvenlyColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28), side: const BorderSide(color: EvenlyColors.line)),
        titleTextStyle: EvenlyText.heading,
        contentTextStyle: EvenlyText.body,
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: EvenlyColors.moveStrong, textStyle: EvenlyText.bodyStrong, minimumSize: const Size(48, 48))),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? EvenlyColors.onMove : EvenlyColors.textBody),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? EvenlyColors.move : EvenlyColors.surfaceHigh),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.transparent : EvenlyColors.line),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x0FEDF5EF),
        hintStyle: EvenlyText.body.copyWith(color: EvenlyColors.textFaint),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: _field(EvenlyColors.line),
        enabledBorder: _field(EvenlyColors.line),
        focusedBorder: _field(EvenlyColors.move, 1.5),
        errorBorder: _field(EvenlyColors.danger),
        focusedErrorBorder: _field(EvenlyColors.danger, 1.5),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: EvenlyColors.surfaceHigh,
        contentTextStyle: GoogleFonts.manrope(color: EvenlyColors.text, fontWeight: FontWeight.w600),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
