import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_mode_provider.dart';

/// Uygulamanın global arka plan widget'ı.
///
/// Aktif moda göre arka plan tonunu değiştirir:
/// - [AppMode.mind] → Sıcak altın-kahve zemin, amber ambient ışık
/// - [AppMode.body] → Koyu nötr zemin, çok hafif teal ambient ışık
///
/// Public API değişmedi: `GlobalBackground(child: ...)` ile kullanılmaya
/// devam eder. mode parametresi opsiyonel — verilmezse provider'dan alır.
class GlobalBackground extends StatelessWidget {
  final Widget child;

  /// Opsiyonel: Dışarıdan mod zorlanabilir.
  /// Verilmezse [AppModeProvider]'dan otomatik okunur.
  /// Mevcut tüm çağrılar parametre vermediğinden backward compatible.
  final AppMode? mode;

  const GlobalBackground({
    super.key,
    required this.child,
    this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final AppMode activeMode = mode ??
        Provider.of<AppModeProvider>(context).currentMode;

    final bool isBody = activeMode == AppMode.body;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: child,
      ),
      child: _BackgroundLayer(
        key: ValueKey(isBody),
        isBody: isBody,
        child: child,
      ),
    );
  }
}

/// İç katman — mod başına bir kez build edilir.
/// [AnimatedSwitcher] sayesinde mod değişiminde hafif fade geçişi yaşanır.
class _BackgroundLayer extends StatelessWidget {
  final bool isBody;
  final Widget child;

  const _BackgroundLayer({
    super.key,
    required this.isBody,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── 1. BASE GRADIENT ──────────────────────────────────────────────────
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.3, 0.6, 1.0],
              colors: isBody
                  ? _BodyBg.baseColors   // #131318 bazlı, nötr koyu
                  : _MindBg.baseColors,  // Mevcut warm altın-kahve
            ),
          ),
        ),

        // ── 2. AMBIENT ORBS ───────────────────────────────────────────────────
        // Mind: sıcak amber orb'lar (mevcut konumlar korundu)
        // Body: çok hafif teal orb'lar, daha sokulgan ve daha az baskın
        if (!isBody) ...[
          // Mind — Mevcut amber orb'lar (değişmedi)
          Positioned(
            top: -60,
            left: -80,
            child: _buildOrb(350, _MindBg.orbColor1, 0.12),
          ),
          Positioned(
            top: 200,
            right: -120,
            child: _buildOrb(280, _MindBg.orbColor2, 0.08),
          ),
          Positioned(
            bottom: -80,
            right: -80,
            child: _buildOrb(250, _MindBg.orbColor3, 0.06),
          ),
        ] else ...[
          // Body — Teal ambient orb'lar. Daha küçük opacity, daha köşe tabanlı.
          // Mind kadar baskın değil — Body temiz ve yapısal görünmeli.
          Positioned(
            top: -80,
            left: -100,
            child: _buildOrb(320, _BodyBg.orbColor1, 0.07),
          ),
          Positioned(
            bottom: -60,
            right: -60,
            child: _buildOrb(260, _BodyBg.orbColor2, 0.05),
          ),
        ],

        // ── 3. SHIMMER OVERLAY ────────────────────────────────────────────────
        // Mind: sol-üsten sağ-alta, warm amber shimmer
        // Body: sol-üsten sağ-alta, çok hafif teal shimmer
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0.0, 0.3, 0.7, 1.0],
              colors: isBody
                  ? _BodyBg.shimmerColors
                  : _MindBg.shimmerColors,
            ),
          ),
        ),

        // ── 4. DEPTH OVERLAY ──────────────────────────────────────────────────
        // Her iki modda da aynı: hafif üst-alt siyah derinlik
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.02),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.03),
              ],
            ),
          ),
        ),

        // ── 5. CONTENT ────────────────────────────────────────────────────────
        child,
      ],
    );
  }

  Widget _buildOrb(double size, Color color, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: opacity * 0.3),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 🌙 MIND BACKGROUND TOKENS
// Hardcoded inline değerler buraya taşındı — dosya içi sabitleme.
// Mevcut görünümden bilerek sapılmadı; sadece isimlendirme yapıldı.
// ─────────────────────────────────────────────────────────────────────────────

abstract class _MindBg {
  // Base gradient renkleri — eskiyle birebir aynı
  static const List<Color> baseColors = [
    Color(0xFF2C1E10), // Koyu altın-kahve üst
    Color(0xFF3A2815), // Sıcak amber-kahve
    Color(0xFF2E1F10), // Orta altın-kahve
    Color(0xFF1E1408), // Koyu alt
  ];

  // Orb renkleri
  static const Color orbColor1 = Color(0xFFD4A050);
  static const Color orbColor2 = Color(0xFFC48A40);
  static const Color orbColor3 = Color(0xFFB87830);

  // Shimmer overlay — eskiyle birebir aynı
  static final List<Color> shimmerColors = [
    const Color(0xFFD4A050).withValues(alpha: 0.04),
    Colors.transparent,
    const Color(0xFFC48A40).withValues(alpha: 0.03),
    Colors.transparent,
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// 🏋️ BODY BACKGROUND TOKENS
// BodyColors foundation'a dayalı. Çok hafif — dikkat dağıtıcı değil.
// ─────────────────────────────────────────────────────────────────────────────

abstract class _BodyBg {
  // Base gradient — BodyColors.background (#131318) tabanlı
  // Yukarıdan aşağı çok hafif açılma: tüm ekran siyah görünmesin
  static const List<Color> baseColors = [
    Color(0xFF161620), // Üst: hafif mor-gri undertone
    Color(0xFF131318), // BodyColors.background
    Color(0xFF111116), // Orta: biraz daha derin
    Color(0xFF0E0E12), // Alt: en derin
  ];

  // Orb renkleri — teal ama çok hafif
  // Body temiz ve yapısal görünmeli; orb'lar sadece ipucu seviyesinde
  static const Color orbColor1 = Color(0xFF00C9A7); // BodyColors.accentPrimary
  static const Color orbColor2 = Color(0xFF009E84); // BodyColors.accentPrimaryDark

  // Shimmer overlay — teal'dan çok hafif bir ipucu
  static final List<Color> shimmerColors = [
    const Color(0xFF00C9A7).withValues(alpha: 0.025), // sol üst — teal ipucu
    Colors.transparent,
    const Color(0xFFC4956A).withValues(alpha: 0.015), // sağ alt — amber undertone (Mind köprüsü)
    Colors.transparent,
  ];
}
