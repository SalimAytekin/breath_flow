import 'package:flutter/material.dart';

/// 🌙 Warm Night Comfort - Professional Color System
/// Sıcak, samimi ve rahatlatıcı renk paleti
class AppColors {
  // 🌌 BACKGROUND SYSTEM
  static const Color primaryBackground = Color(0xFF1C1917);    // Sıcak koyu gri-kahve
  static const Color secondaryBackground = Color(0xFF231F1C);  // Hafif daha açık sıcak
  static const Color cardBackground = Color(0xFF2A2523);       // Sıcak kart arkaplanı
  static const Color surfaceElevated = Color(0xFF332D2A);      // Yükseltilmiş yüzeyler
  
  // 🎨 CONTENT COLORS
  static const Color textPrimary = Color(0xFFE8D5B5);         // Warm cream - sıcak altın krem
  static const Color textSecondary = Color(0xFFD9C4A0);       // Sıcak açık bej
  static const Color textTertiary = Color(0xFF9A8568);        // Sıcak koyu bej
  static const Color textDisabled = Color(0xFF5C5550);        // Devre dışı metin
  
  // ✨ ACCENT SYSTEM
  static const Color primaryAccent = Color(0xFFC4956A);       // Soft amber - ana vurgu
  static const Color secondaryAccent = Color(0xFFA8B5A0);     // Sage green - ikincil vurgu
  static const Color success = Color(0xFF7DB87D);             // Soft yeşil - başarı
  static const Color warning = Color(0xFFD4A574);             // Warm amber - uyarı
  static const Color error = Color(0xFFD98B8B);               // Soft kırmızı - hata
  static const Color brandOrange = Color(0xFFFF8A00);         // Brand orange
  
  // 🌸 MOOD COLORS - Problem-bazlı
  static const Color relaxation = Color(0xFFD4A574);          // Warm amber (Gerginim)
  static const Color focus = Color(0xFFB8A0D4);               // Soft mor (Düşüncelerim durmuyor)
  static const Color sleep = Color(0xFF8BA5C4);               // Soft indigo (Uyuyamıyorum)
  static const Color energy = Color(0xFFA8B5A0);              // Sage green (Tükendim)
  
  // 🔮 GLASSMORPHISM EFFECTS
  static const Color glassLight = Color(0x0DE8D5B5);          // rgba(232, 213, 181, 0.05)
  static const Color glassMedium = Color(0x14E8D5B5);         // rgba(232, 213, 181, 0.08)
  static const Color glassStrong = Color(0x1FE8D5B5);         // rgba(232, 213, 181, 0.12)
  static const Color glassBorder = Color(0x26E8D5B5);         // rgba(232, 213, 181, 0.15)
  
  // AppBar Rengi
  static const Color premiumBlack = Color(0xFF1C1917);
  
  // 🌫️ SHADOW COLORS
  static const Color shadowLight = Color(0x4D000000);         // rgba(0, 0, 0, 0.3)
  static const Color shadowMedium = Color(0x66000000);        // rgba(0, 0, 0, 0.4)
  static const Color shadowDark = Color(0x80000000);          // rgba(0, 0, 0, 0.5)
  
  // 🌈 GRADIENT SYSTEM
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFC4956A),  // primaryAccent
      Color(0xFFD4A574),  // warm amber
    ],
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF1C1917),  // primaryBackground
      Color(0xFF231F1C),  // secondaryBackground
    ],
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2A2523),  // cardBackground
      Color(0xFF332D2A),  // surfaceElevated
    ],
  );
  
  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x0DF5F0EB),  // glassLight
      Color(0x1FF5F0EB),  // glassStrong
    ],
  );
  
  // 🎭 MOOD GRADIENTS - Problem-bazlı
  static const LinearGradient relaxationGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD4A574),  // warm amber
      Color(0xFFC4956A),  // deeper amber
      Color(0xFFB8845E),  // deep warm
    ],
    stops: [0.0, 0.5, 1.0],
  );
  
  static const LinearGradient focusGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFB8A0D4),  // soft purple
      Color(0xFFA08BC4),  // deeper purple
    ],
  );
  
  static const LinearGradient sleepGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF8BA5C4),  // soft indigo
      Color(0xFF7B95B4),  // deeper indigo
    ],
  );
  
  static const LinearGradient energyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFA8B5A0),  // sage green
      Color(0xFF98A590),  // deeper sage
    ],
  );
  
  // 🎯 UTILITY COLORS
  static const Color divider = Color(0xFF3D3633);             // Sıcak bölücü çizgiler
  static const Color border = Color(0xFF4A4340);              // Sıcak kenarlıklar
  static const Color overlay = Color(0x80000000);             // Modal overlay
  static const Color shimmer = Color(0x1AE8D5B5);            // Loading shimmer
  
  // 📱 NAVIGATION COLORS
  static const Color navBackground = Color(0xFF231F1C);       // Navigation bar
  static const Color navSelected = Color(0xFFC4956A);         // Seçili nav item
  static const Color navUnselected = Color(0xFF8A817A);       // Seçili olmayan nav item
  
  // 🔔 STATUS COLORS
  static const Color online = Color(0xFF7DB87D);              // Online status
  static const Color offline = Color(0xFF8A817A);             // Offline status
  static const Color premium = Color(0xFFD4A574);             // Premium badge
  
  // 🌟 SPECIAL EFFECTS
  static const Color glow = Color(0x4DC4956A);               // Warm glow effect
  static const Color highlight = Color(0x1FC4956A);          // Warm highlight effect
  static const Color ripple = Color(0x1AE8D5B5);             // Ripple effect
  
  // 🔄 BACKWARD COMPATIBILITY (Eski isimlerin yeni karşılıkları)
  static const Color primary = primaryAccent;                 // Eski: primary → Yeni: primaryAccent
  static const Color primaryLight = secondaryAccent;          // Eski: primaryLight → Yeni: secondaryAccent
  static const Color info = focus;                           // Eski: info → Yeni: focus
  static const Color surface = surfaceElevated;              // Eski: surface → Yeni: surfaceElevated
  static const Color cardStroke = border;                    // Eski: cardStroke → Yeni: border
  static const Color surfaceVariant = cardBackground;        // Eski: surfaceVariant → Yeni: cardBackground
  static const Color background = primaryBackground;         // Eski: background → Yeni: primaryBackground

  // Yeni Akıllı Öneri Kartı Gradyeni
  static const LinearGradient recommendationGradient = LinearGradient(
    colors: [Color(0xFFC4956A), Color(0xFFB8A0D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.1, 0.9],
  );

  // 🆕 PROBLEM-BAZLI KART GRADYANLARI
  static const LinearGradient anxiousCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD4A574),  // warm amber
      Color(0xFFC4956A),  // deeper
    ],
  );
  
  static const LinearGradient overthinkingCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFB8A0D4),  // soft purple
      Color(0xFFA08BC4),  // deeper purple
    ],
  );
  
  static const LinearGradient sleeplessCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF8BA5C4),  // soft indigo
      Color(0xFF7B95B4),  // deeper indigo
    ],
  );
  
  static const LinearGradient burnoutCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFA8B5A0),  // sage green
      Color(0xFF98A590),  // deeper sage
    ],
  );

  // 🆕 ŞU AN YARDIM ET BANNER GRADYANI
  static const LinearGradient helpNowGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF3D3229),  // warm dark
      Color(0xFF2A2523),  // card bg
    ],
  );
}

/// 🔄 BACKWARD COMPATIBILITY CLASS
/// Eski DarkAppColors sınıfının yeni karşılığı
class DarkAppColors {
  static const Color primary = AppColors.primaryAccent;
  static const Color primaryLight = AppColors.secondaryAccent;
  static const Color background = AppColors.primaryBackground;
  static const Color surface = AppColors.surfaceElevated;
  static const Color surfaceVariant = AppColors.cardBackground;
  static const Color textPrimary = AppColors.textPrimary;
  static const Color textSecondary = AppColors.textSecondary;
  static const Color info = AppColors.focus;
  static const Color cardStroke = AppColors.border;
  
  static const LinearGradient primaryGradient = AppColors.primaryGradient;
}

/// 🎨 Light Theme Colors
/// Professional light theme matching Deep Night Serenity aesthetic
class LightAppColors {
  // Background System - Light
  static const Color primaryBackground = Color(0xFFFBFBFD);
  static const Color secondaryBackground = Color(0xFFF8F9FA);
  static const Color tertiaryBackground = Color(0xFFF1F3F4);
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  
  // Content Colors - Light
  static const Color textPrimary = Color(0xFF1A1D29);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textDisabled = Color(0xFFD1D5DB);
  
  // Accent System - Light (keeping same vibrant colors)
  static const Color primaryAccent = Color(0xFF7C3AED);
  static const Color secondaryAccent = Color(0xFF06B6D4);
  static const Color focus = Color(0xFF0EA5E9);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  
  // Mood Colors - Light (adjusted for light theme)
  static const Color relaxation = Color(0xFFB794F6);
  static const Color energy = Color(0xFFED8936);
  static const Color sleep = Color(0xFF667EEA);
  
  // Glassmorphism - Light
  static const Color glassLight = Color(0xFFF9FAFB);
  static const Color glassMedium = Color(0xFFE5E7EB);
  static const Color glassDark = Color(0xFFD1D5DB);
  static const Color glassBorder = Color(0xFF4A4A52);

  // Utility Colors - Light
  static const Color border = Color(0xFFE5E7EB);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color cardStroke = Color(0xFFE5E7EB);
  static const Color surface = Color(0xFFF9FAFB);
  static const Color overlay = Color(0x80FFFFFF);
  static const Color ripple = Color(0x1A7C3AED);
  static const Color highlight = Color(0x0D7C3AED);
  
  // Shadow Colors - Light
  static const Color shadowLight = Color(0x0A000000);
  static const Color shadowMedium = Color(0x14000000);
  static const Color shadowDark = Color(0x1F000000);
  
  // Gradient System - Light
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF9333EA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [Color(0xFF06B6D4), Color(0xFF0EA5E9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF9FAFB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient relaxationGradient = LinearGradient(
    colors: [Color(0xFFB794F6), Color(0xFFD6BCFA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient energyGradient = LinearGradient(
    colors: [Color(0xFFED8936), Color(0xFFF6AD55)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient sleepGradient = LinearGradient(
    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient focusGradient = LinearGradient(
    colors: [Color(0xFF0EA5E9), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF34D399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// 🎨 Adaptive Colors Helper
class AdaptiveColors {
  /// Get background color based on theme
  static Color getBackground(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? LightAppColors.primaryBackground
        : AppColors.primaryBackground;
  }
  
  /// Get text color based on theme
  static Color getTextPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? LightAppColors.textPrimary
        : AppColors.textPrimary;
  }
  
  /// Get text secondary color based on theme
  static Color getTextSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? LightAppColors.textSecondary
        : AppColors.textSecondary;
  }
  
  /// Get card background based on theme
  static Color getCardBackground(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? LightAppColors.cardBackground
        : AppColors.cardBackground;
  }
  
  /// Get surface color based on theme
  static Color getSurface(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? LightAppColors.surface
        : AppColors.surface;
  }
  
  /// Get border color based on theme
  static Color getBorder(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? LightAppColors.border
        : AppColors.border;
  }
  
  /// Get primary gradient based on theme
  static LinearGradient getPrimaryGradient(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? LightAppColors.primaryGradient
        : AppColors.primaryGradient;
  }
  
  /// Get relaxation gradient based on theme
  static LinearGradient getRelaxationGradient(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? LightAppColors.relaxationGradient
        : AppColors.relaxationGradient;
  }
  
  /// Get shadow color based on theme
  static Color getShadow(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? LightAppColors.shadowMedium
        : AppColors.shadowMedium;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 🏋️ BODY MODE COLOR SYSTEM
// BreathFlow — Beden Modu Renk Paleti
//
// Tasarım ilkesi:
//   • Ana vurgu: Teal (#00C9A7) — enerjik, sağlık hissi, premium
//   • Yardımcı sıcak: Amber (#C4956A) — Mind ile akrabalık köprüsü
//   • Zemin: Neredeyse siyah ama soğuk değil (#131318)
//   • Tüm değerler AppColors ile bilinçli uyumluluk gözetilerek seçildi
// ─────────────────────────────────────────────────────────────────────────────

/// 🏋️ Body Mode Colors
/// Tüm Body ekranları bu class'tan renk alır.
/// Mind tarafının AppColors'ı ile birebir örtüşmez ama yabancı da değil.
class BodyColors {
  BodyColors._();

  // ─── BACKGROUND SYSTEM ─────────────────────────────────────────────────────

  /// Ana zemin — neredeyse siyah, hafif mor-gri undertone.
  /// AppColors.primaryBackground (#1C1917) ile kardeş ama farklı.
  static const Color background = Color(0xFF131318);

  /// Kart yüzeyi — zemine göre +1 elevation. Hafif mor-gri.
  static const Color surface = Color(0xFF1C1C24);

  /// Yükseltilmiş yüzey — ikinci kart katmanı, modal, bottom sheet.
  static const Color surfaceHigh = Color(0xFF252532);

  /// Çok hafif ayrım için kullanılabilecek üçüncü zemin katmanı.
  static const Color surfaceOverlay = Color(0xFF2E2E3E);

  // ─── ACCENT SYSTEM ─────────────────────────────────────────────────────────

  /// Ana vurgu — Teal. CTA butonlar, aktif border, progress.
  static const Color accentPrimary = Color(0xFF00C9A7);

  /// Teal'ın açık tonu — disabled state, subtle highlight.
  static const Color accentPrimaryLight = Color(0xFF4DDEC8);

  /// Teal'ın koyu tonu — pressed state, gölge rengi.
  static const Color accentPrimaryDark = Color(0xFF009E84);

  /// Yardımcı sıcak amber — Mind ile köprü. Postür kategorisi,
  /// seconday action, warm detaylar.
  /// NOT: AppColors.primaryAccent ile birebir aynı — bilinçli karar.
  static const Color accentWarm = Color(0xFFC4956A);

  /// Akşam/rahatlama kategorisi rengi — Mind'daki sleep tonu ile örtüşür.
  /// Body ↔ Mind geçiş noktalarında kullanılır (örn. Akşam Esneme programı).
  static const Color accentEvening = Color(0xFF8BA5C4);

  // ─── CATEGORY COLORS ───────────────────────────────────────────────────────
  // Her Body kategorisi belirli bir renk ile renk-kodlanmıştır.
  // Kart border, ikon, badge bu renkten alır.

  /// Güçlenme & Fitness — ana teal.
  static const Color categoryStrength = Color(0xFF00C9A7);

  /// Mobilite & Esneklik — yumuşak sage-teal.
  static const Color categoryMobility = Color(0xFF7EB8A4);

  /// Postür & Duruş — warm amber (Mind köprüsü).
  static const Color categoryPosture = Color(0xFFC4956A);

  /// Form Kontrol & AI — soft lavender.
  static const Color categoryFormControl = Color(0xFF9B8EC4);

  /// Sabah Rutini — warm gold.
  static const Color categoryMorning = Color(0xFFE8B86D);

  /// Akşam & Rahatlama — soft indigo (Mind sleep tonu).
  static const Color categoryEvening = Color(0xFF8BA5C4);

  /// Core & Karın — warm coral.
  static const Color categoryCore = Color(0xFFD4826A);

  // ─── TEXT COLORS ───────────────────────────────────────────────────────────

  /// Ana metin — neredeyse beyaz, hafif sıcak undertone.
  /// Saf #FFFFFF değil — soğuk hissettirmesin.
  static const Color textPrimary = Color(0xFFF2F2F7);

  /// İkincil metin — orta gri, nötr.
  static const Color textSecondary = Color(0xFF9999AA);

  /// Üçüncül metin — soluk, hint ve disabled.
  static const Color textMuted = Color(0xFF55556A);

  /// Vurgulu metin — teal accent rengi ile.
  static const Color textAccent = Color(0xFF00C9A7);

  // ─── UI ELEMENTS ───────────────────────────────────────────────────────────

  /// Kart border — teal'ın çok düşük opacity'li hali.
  static const Color cardBorder = Color(0x2000C9A7); // teal @ 12%

  /// Aktif/seçili border — daha belirgin.
  static const Color activeBorder = Color(0x6600C9A7); // teal @ 40%

  /// Pasif kenarlık — içerik ayrımı için.
  static const Color mutedBorder = Color(0xFF2E2E3E);

  /// Genel ayırıcı çizgi rengi — liste elemanları veya kart içi bölümler arası.
  static const Color divider = Color(0xFF2E2E3E);

  /// Glassmorphism highlight — kart üst kenarı için ince ışık çizgisi.
  static const Color glassHighlight = Color(0x14F2F2F7); // white @ 8%

  /// Glassmorphism border — cam efekti kenarı.
  static const Color glassBorder = Color(0x1AF2F2F7); // white @ 10%

  // ─── STATUS COLORS ─────────────────────────────────────────────────────────
  // Mind tarafındakilerle aynı semantic anlam, Body paletiyle uyumlu tonlar.

  static const Color success = Color(0xFF4DDEC8);  // teal-green
  static const Color warning = Color(0xFFE8B86D);  // warm gold
  static const Color error   = Color(0xFFE07A6A);  // soft coral-red

  // ─── SHADOW COLORS ─────────────────────────────────────────────────────────

  /// Teal glow — aktif kart ve buton gölgesi.
  static const Color accentShadow = Color(0x4000C9A7); // teal @ 25%

  /// Genel gölge.
  static const Color shadowDark = Color(0x80000000);  // black @ 50%
}

/// 🎨 Body Mode Gradients
/// Tüm Body gradyan tanımları merkezi olarak burada.
class BodyGradients {
  BodyGradients._();

  /// Ana CTA gradient — teal koyu → teal açık.
  static const LinearGradient primaryButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF009E84), Color(0xFF00C9A7)],
  );

  /// Teal ambient gradient — arka plan için çok hafif ambient.
  static const LinearGradient backgroundAmbient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF131318), Color(0xFF161B22)],
  );

  /// Güçlenme kategori kartı.
  static const LinearGradient strength = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF006B5A), Color(0xFF00C9A7)],
  );

  /// Mobilite kategori kartı.
  static const LinearGradient mobility = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A6B5E), Color(0xFF7EB8A4)],
  );

  /// Postür kategori kartı — amber warm (Mind köprüsü).
  static const LinearGradient posture = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7A4E30), Color(0xFFC4956A)],
  );

  /// Form kontrol / AI kategori kartı — lavender.
  static const LinearGradient formControl = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4A4080), Color(0xFF9B8EC4)],
  );

  /// Sabah rutini — warm gold.
  static const LinearGradient morning = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B6B2A), Color(0xFFE8B86D)],
  );

  /// Akşam & rahatlama — soft indigo (Mind sleep ile köprü).
  static const LinearGradient evening = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A5070), Color(0xFF8BA5C4)],
  );

  /// Core kategori kartı.
  static const LinearGradient core = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7A3A2A), Color(0xFFD4826A)],
  );
}