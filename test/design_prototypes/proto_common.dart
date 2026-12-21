import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/ui/exercise_media.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Prototiplerin ortak küçük parçaları. Marka yazı tipi Manrope (PRODUCT.md
/// marka taahhüdü) üç alternatifte de korunur; fark ağırlık, ölçek, harf
/// aralığı ve büyük/küçük harf kullanımındadır.
TextStyle mr(double size, FontWeight w, Color color, {double? height, double? spacing, bool tabular = false}) =>
    GoogleFonts.manrope(fontSize: size, fontWeight: w, color: color, height: height, letterSpacing: spacing)
        .copyWith(fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null);

/// Görsel: mevcut görsel kaydından (odak noktası korunur), yuvarlatma isteğe bağlı.
class Photo extends StatelessWidget {
  final AssetSlot slot;
  final BorderRadius radius;
  final Color fallback;
  const Photo(this.slot, {super.key, this.radius = BorderRadius.zero, this.fallback = const Color(0xFF2A2A27)});

  @override
  Widget build(BuildContext context) => ClipRRect(borderRadius: radius, child: EvArt(slot, fallback: fallback));
}

/// Hareketin stüdyo fotoğrafı (mevcut ExerciseMedia).
class MovePhoto extends StatelessWidget {
  final Exercise exercise;
  final double size;
  final double radius;
  const MovePhoto(this.exercise, {super.key, required this.size, this.radius = 12});

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: ExerciseMedia(exercise: exercise, height: size, radius: radius, showLabel: false));
}

/// Alt menü öğeleri (mevcut menüyle aynı dört hedef, aynı adlar).
const navItems = [
  (Icons.wb_sunny_outlined, Icons.wb_sunny_rounded, 'ev.nav.today'),
  (Icons.directions_run_outlined, Icons.directions_run_rounded, 'ev.nav.body'),
  (Icons.spa_outlined, Icons.spa_rounded, 'ev.nav.mind'),
  (Icons.insights_outlined, Icons.insights_rounded, 'ev.nav.progress'),
];

String navLabel(int i) => navItems[i].$3.tr();
