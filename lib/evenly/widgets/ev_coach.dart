import 'package:flutter/material.dart';

import '../assets/evenly_assets.dart';

/// Koç karakterinin yuvarlak avatarı. Görsel henüz eklenmediyse [fallback]
/// çizilir; böylece karakter gelene kadar ekranlar bugünkü gibi kalır.
class EvCoachAvatar extends StatelessWidget {
  final double size;
  final CoachPose pose;
  final Widget fallback;
  final Color? ring;

  const EvCoachAvatar({super.key, required this.size, required this.fallback, this.pose = CoachPose.avatar, this.ring});

  static bool available([CoachPose pose = CoachPose.avatar]) => EvenlyAssets.has(EvenlyAssets.coach(pose));

  @override
  Widget build(BuildContext context) {
    if (!available(pose)) return fallback;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: ring == null ? null : Border.all(color: ring!, width: 2),
      ),
      child: ClipOval(
        child: Image.asset(
          EvenlyAssets.coach(pose).path,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) => fallback,
        ),
      ),
    );
  }
}
