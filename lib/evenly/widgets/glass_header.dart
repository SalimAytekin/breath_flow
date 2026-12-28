import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../glass/evenly_glass.dart';
import '../premium/premium_button.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Cam sekmelerin üst başlığı: küçük üst satır, büyük başlık, arama, Premium ve profil.
class GlassHeader extends StatelessWidget {
  /// Yoksa başlık tek kısa satırdır.
  final String? overline;
  final String title;
  final VoidCallback? onProfile, onSearch;
  const GlassHeader({super.key, this.overline, required this.title, this.onProfile, this.onSearch});

  @override
  Widget build(BuildContext context) {
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [if (overline != null) ...[Text(overline!, style: GlassType.soft), const SizedBox(height: 2)], Text(title, style: GlassType.greeting)],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onSearch != null) ...[GlassIconButton(icon: Icons.search_rounded, label: 'ev.lib.search'.tr(), onTap: onSearch!), const SizedBox(width: 8)],
        const EvPremiumButton(glass: true),
        if (onProfile != null) ...[
          const SizedBox(width: 8),
          GlassIconButton(icon: Icons.person_outline_rounded, label: 'ev.nav.profile'.tr(), onTap: onProfile!),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(GlassSpace.page, 12, GlassSpace.page, 0),
      child: LayoutBuilder(
        builder:
            (context, c) =>
                glassRoomy(context, c.maxWidth, overline == null ? 280 : 330)
                    ? Row(children: [Expanded(child: titles), actions])
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Align(alignment: Alignment.centerRight, child: actions), const SizedBox(height: 8), titles],
                    ),
      ),
    );
  }
}

/// Bölüm başlığı; sağda isteğe bağlı metin bağlantısı.
class GlassSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;
  const GlassSection(this.title, {super.key, this.subtitle, this.action, this.onAction});

  /// Bağlantının dokunma alanı başlıktan yüksektir; satır aralığı açılmasın.
  static const _slack = 9.0;

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(header: true, child: WordText(title, style: GlassType.section));
    final sub = subtitle == null ? null : Text(subtitle!, style: GlassType.soft);
    final link = action == null ? null : GlassLink(action!, onTap: onAction!);
    return LayoutBuilder(
      builder: (context, c) {
        // Dar ekran ya da büyük yazı: bağlantı başlığı sıkıştırmasın, alta geçsin.
        final beside = link != null && glassRoomy(context, c.maxWidth, 330);
        final k = beside ? _slack : 0.0;
        return Padding(
          padding: EdgeInsets.fromLTRB(GlassSpace.page, GlassSpace.section - k, GlassSpace.page, 12 - k),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (beside) Row(children: [Expanded(child: heading), link]) else heading,
              if (sub != null) Transform.translate(offset: Offset(0, -k), child: sub),
              if (link != null && !beside) Transform.translate(offset: const Offset(-10, 0), child: link),
            ],
          ),
        );
      },
    );
  }
}
