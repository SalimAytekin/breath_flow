import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../domain/body_models.dart';
import 'body_labels.dart';

/// Hareket görseli. Nihai görsel yöntemi (video / 3D / 2D / lisanslı kütüphane)
/// henüz seçilmedi; [Exercise.media] doluysa o asset gösterilir, değilse
/// kategori rengiyle çizilen GEÇİCİ bir yer tutucu gösterilir. Görsel sistemi
/// seçildiğinde yalnızca bu widget değişir.
class ExerciseMedia extends StatelessWidget {
  final Exercise exercise;
  final double height;
  final double radius;
  final bool showLabel;
  const ExerciseMedia({super.key, required this.exercise, this.height = 200, this.radius = 20, this.showLabel = true});

  @override
  Widget build(BuildContext context) {
    final c = exercise.category.color;
    final slot = EvenlyAssets.exercise(exercise.id);
    final media = exercise.media ?? (EvenlyAssets.has(slot) ? slot.path : null);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: media != null
            ? Image.asset(media, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder(c))
            : _placeholder(c),
      ),
    );
  }

  Widget _placeholder(Color c) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(EvenlyColors.surface, c, 0.22)!, EvenlyColors.surface],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -height * 0.15,
            bottom: -height * 0.2,
            child: Icon(exercise.category.icon, size: height * 0.9, color: c.withValues(alpha: 0.10)),
          ),
          Center(child: Icon(exercise.category.icon, size: height * 0.28, color: c.withValues(alpha: 0.85))),
          if (showLabel && height >= 120)
            Positioned(
              left: 12,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(6)),
                child: Text('ev.media.placeholder'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.textMuted, fontSize: 11)),
              ),
            ),
        ],
      ),
    );
  }
}
