import 'package:flutter/material.dart';

import '../../core/storage/local_owner.dart';

/// Cihazdaki veri başka birine geçince (çıkış, hesap değişimi, hesap silme) açık
/// kalan ekranları kapatır: önceki kişinin antrenmanı ya da sonucu sonraki
/// kişinin önünde kalmaz ve onun geçmişine yazılmaz.
class OwnerChangeGuard extends StatefulWidget {
  final Widget child;

  /// true ise ekranlar kapatılmaz (akış kendisi kapatıyor).
  final bool Function()? skip;
  const OwnerChangeGuard({super.key, required this.child, this.skip});

  @override
  State<OwnerChangeGuard> createState() => _OwnerChangeGuardState();
}

class _OwnerChangeGuardState extends State<OwnerChangeGuard> {
  @override
  void initState() {
    super.initState();
    LocalOwner.epoch.addListener(_changed);
  }

  @override
  void dispose() {
    LocalOwner.epoch.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (widget.skip?.call() ?? false) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
