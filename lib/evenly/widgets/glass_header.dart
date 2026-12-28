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

  /// Tarih ve başlık [width] genişliğe sığıyor mu (en çok [lines] satır başlık).
  bool _fits(BuildContext context, double width, {int lines = 1}) {
    if (width <= 0) return false;
    bool ok(String text, TextStyle style, int max) {
      final p = TextPainter(
        text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: width);
      final fits = p.computeLineMetrics().length <= max && p.minIntrinsicWidth <= width;
      p.dispose();
      return fits;
    }

    return ok(title, GlassType.greeting, lines) && (overline == null || ok(overline!, GlassType.soft, lines));
  }

  @override
  Widget build(BuildContext context) {
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [if (overline != null) ...[Text(overline!, style: GlassType.soft), const SizedBox(height: 2)], Text(title, style: GlassType.greeting)],
    );
    Widget actions({bool compact = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onSearch != null) ...[GlassIconButton(icon: Icons.search_rounded, label: 'ev.lib.search'.tr(), onTap: onSearch!), const SizedBox(width: 8)],
        EvPremiumButton(glass: true, compact: compact),
        if (onProfile != null) ...[
          const SizedBox(width: 8),
          GlassIconButton(icon: Icons.person_outline_rounded, label: 'ev.nav.profile'.tr(), onTap: onProfile!),
        ],
      ],
    );
    final others = [onProfile, onSearch].nonNulls.length * (GlassSpace.touch + 8);
    return Padding(
      padding: const EdgeInsets.fromLTRB(GlassSpace.page, 12, GlassSpace.page, 0),
      child: LayoutBuilder(
        builder: (context, c) {
          // Başlık düğmelerle aynı satırda durur. Yer daralınca önce Premium yalnız
          // simgeye iner, sonra başlık iki satıra bölünür; alta inmesi son çaredir.
          final full = c.maxWidth - others - EvPremiumButton.width(context) - 8;
          final small = c.maxWidth - others - EvPremiumButton.width(context, compact: true) - 8;
          Widget beside({bool compact = false}) =>
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: titles), const SizedBox(width: 8), actions(compact: compact)]);
          if (_fits(context, full)) return beside();
          if (_fits(context, small)) return beside(compact: true);
          if (_fits(context, small, lines: 2)) return beside(compact: true);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Align(alignment: Alignment.centerRight, child: actions()), const SizedBox(height: 8), titles],
          );
        },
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
