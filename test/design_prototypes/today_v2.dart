import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:breathe_flow/evenly/widgets/ev_coach.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/ui/body_labels.dart' show minutesLabel;
import 'package:breathe_flow/utils/locale_case.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'proto_data.dart';

/// Bugün ekranının geliştirilmiş hâli (yalnız prototip; `lib/` değişmez).
///
/// Mevcut karakter korunur: sıcak koyu zemin ve yeşil ışık, fotoğraflı tek ana
/// kart, adaçayı hap düğme, koçun balonu, Manrope. Değişen: fotoğrafın kendi
/// oranında gösterilmesi, metnin yüz ve beden üstünden inmesi, tekrarların
/// birleşmesi ve yeşilin yalnız eylem/ilerlemeye ayrılması.
abstract final class _C {
  static const card = Color(0xFF1D2822); // ana kart: surfaceMove'a yakın, fotoğrafın devamı
  static const gold = EvenlyColors.breathSoft;
}

const _page = EvenlySpace.page;

/// 12-13'lük kalın metin: ağırlık `copyWith` ile değil gerçek kesimle gelir
/// (google_fonts her ağırlığı ayrı aile sayar; aksi hâlde sahte kalın çizilir).
TextStyle _strong(double size) => EvenlyText.bodyStrong.copyWith(fontSize: size);

/// Dar ekran ya da büyük yazı: yan yana duran öğeler alt alta geçer.
bool _roomy(BuildContext context, double width, double need) => width >= MediaQuery.textScalerOf(context).scale(need);

/// Simgenin kendi iç boşluğunu atar; kenarı metinle aynı hizaya gelir.
Widget _tight(IconData icon, double size, Color color) => Align(widthFactor: 0.5, heightFactor: 1, child: Icon(icon, size: size, color: color));

class TodayV2 extends StatelessWidget {
  const TodayV2({super.key});

  @override
  Widget build(BuildContext context) {
    final m = todayModel(context);
    final j = m.journey;
    return EvBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            _Header(m),
            if (j != null) ...[
              Padding(padding: const EdgeInsets.fromLTRB(_page, 14, _page, 0), child: _Week(m)),
              Padding(padding: const EdgeInsets.fromLTRB(_page, 18, _page, 0), child: _JourneyHero(j)),
              if (m.coachText != null) Padding(padding: const EdgeInsets.fromLTRB(_page, 16, _page, 0), child: _Coach(m.coachText!, _shownGain(m))),
            ] else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(_page, 8, _page, 0),
                child: Text('ev.brand.tagline'.tr(), style: EvenlyText.body),
              ),
              const Padding(padding: EdgeInsets.fromLTRB(_page, 18, _page, 0), child: _FirstHero()),
            ],
            _Section('ev.today.quick'.tr(), m.quickReason),
            _Quick(m.quick),
            _Section('ev.today.mindFor'.tr(), 'ev.mind.suggestNow'.tr()),
            Padding(padding: const EdgeInsets.symmetric(horizontal: _page), child: _Mind(m.mind)),
          ],
        ),
      ),
    );
  }
}

/// Sütunlar yalnız mesaj bir ölçüm artışıysa ("8 tekrar → 12 tekrar") ve
/// mesajın anlattığı testin değerleriyle çizilir.
Measure? _shownGain(TodayModel m) {
  final t = m.coachText ?? '';
  if (!t.contains('→')) return null;
  return m.measures.where((x) => x.to > x.from && t.contains(x.toLabel) && t.contains('${x.from} ')).firstOrNull;
}

// ── Üst bölüm ──

class _Header extends StatelessWidget {
  final TodayModel m;
  const _Header(this.m);

  @override
  Widget build(BuildContext context) {
    final date = Text(m.date, style: EvenlyText.caption.copyWith(color: EvenlyColors.textBody));
    final greeting = Text(m.greeting, style: EvenlyText.title.copyWith(fontSize: 26, letterSpacing: -0.5));
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!m.premium) ...[const SizedBox(width: 8), const _PremiumPill()],
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: 'ev.nav.profile'.tr(),
          child: _Round(size: 44, child: const Icon(Icons.person_outline_rounded, size: 22, color: EvenlyColors.textBody), onTap: () {}),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(_page, 12, _page, 0),
      child: LayoutBuilder(
        builder:
            (context, c) =>
                _roomy(context, c.maxWidth, 330)
                    ? Row(
                      children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [date, const SizedBox(height: 2), greeting])),
                        actions,
                      ],
                    )
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(alignment: Alignment.centerRight, child: actions),
                        const SizedBox(height: 8),
                        date,
                        const SizedBox(height: 2),
                        greeting,
                      ],
                    ),
      ),
    );
  }
}

class _PremiumPill extends StatelessWidget {
  const _PremiumPill();
  @override
  Widget build(BuildContext context) => Material(
    color: EvenlyColors.surface,
    shape: StadiumBorder(side: BorderSide(color: _C.gold.withValues(alpha: 0.38))),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: () => ProtoActions.premium(context),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.fromLTRB(12, 0, 15, 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.workspace_premium_rounded, size: 18, color: _C.gold),
            const SizedBox(width: 6),
            Text('ev.pay.topButton'.tr(), style: EvenlyText.bodyStrong.copyWith(fontSize: 14, color: _C.gold)),
          ],
        ),
      ),
    ),
  );
}

class _Round extends StatelessWidget {
  final double size;
  final Widget child;
  final VoidCallback onTap;
  const _Round({required this.size, required this.child, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: EvenlyColors.surface,
    shape: const CircleBorder(side: BorderSide(color: EvenlyColors.line)),
    child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: SizedBox.square(dimension: size, child: child)),
  );
}

/// Hafta: tek satır. Dolu = yapıldı, halka = bugün, ince halka = planlı gün, yalın = boş gün.
class _Week extends StatelessWidget {
  final TodayModel m;
  const _Week(this.m);

  @override
  Widget build(BuildContext context) {
    final planned = context.watch<BodyProfile>().weekdays;
    final goal = 'ev.today.weekGoal'.tr(args: ['${m.weekCount}', '${m.weekGoal}']);
    final cut = goal.startsWith(RegExp(r'\d')) ? 0 : goal.indexOf(RegExp(r' \d'));
    return Semantics(
      label: goal,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, c) {
          final days = [
            for (var i = 0; i < 7; i++) ...[if (i > 0) const SizedBox(width: 4), _day(i, planned.contains(i + 1))],
          ];
          // Sayı ile birimi aynı satırda kalsın ("Bu hafta / 1 / 3 antrenman").
          Widget text(bool beside) => Text.rich(
            TextSpan(
              children: [
                if (cut > 0) TextSpan(text: '${goal.substring(0, cut)}${beside ? '\n' : ' '}'),
                TextSpan(text: cut > 0 ? goal.substring(cut + 1) : goal, style: _strong(12)),
              ],
            ),
            textAlign: beside ? TextAlign.right : TextAlign.left,
            style: EvenlyText.small.copyWith(color: EvenlyColors.textBody),
          );
          return _roomy(context, c.maxWidth - 260, 104)
              ? Row(children: [...days, const SizedBox(width: 12), Expanded(child: text(true))])
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: days), const SizedBox(height: 8), text(false)]);
        },
      ),
    );
  }

  Widget _day(int i, bool planned) {
    final done = m.weekDays[i], today = i == m.todayIndex;
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? EvenlyColors.move : null,
        border:
            done
                ? null
                : today
                ? Border.all(color: EvenlyColors.move, width: 2)
                : planned
                ? Border.all(color: EvenlyColors.move.withValues(alpha: 0.4), width: 1.5)
                : null,
      ),
      child: Text(
        m.dayLetters[i],
        textScaler: TextScaler.noScaling,
        style: (done || today ? _strong(12) : EvenlyText.small).copyWith(
          height: 1,
          color: done ? EvenlyColors.onMove : (today ? EvenlyColors.text : EvenlyColors.textBody),
        ),
      ),
    );
  }
}

// ── Ana kart ──

class _HeroShell extends StatelessWidget {
  final AssetSlot slot;
  final Alignment align;

  /// Görselin kart genişliğine göre yüksekliği ve metnin başladığı yer.
  final double photoAspect;
  final double textFrom; // görsel yüksekliğinin oranı
  final double fadeFrom;
  final VoidCallback onTap;
  final Widget child;
  const _HeroShell({
    required this.slot,
    required this.align,
    required this.photoAspect,
    required this.textFrom,
    required this.fadeFrom,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final h = (c.maxWidth / photoAspect).roundToDouble();
      final radius = BorderRadius.circular(28);
      return Material(
        color: _C.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: radius),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: h,
                child: ExcludeSemantics(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Çarpma geçişi: fotoğraf kendi rengini koruyarak koyulaşır (gri duman yok).
                      ShaderMask(
                        blendMode: BlendMode.multiply,
                        shaderCallback:
                            (r) => LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [fadeFrom, (1 + fadeFrom) / 2, 1],
                              colors: const [Colors.white, Color(0xFF7C9486), Color(0xFF2F4238)],
                            ).createShader(r),
                        child: SizedAssetImage(slot.path, alignment: align),
                      ),
                      // Yumuşak başlayan geçiş; -1: alt kenarda dikiş çizgisi kalmasın.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: h * (1 + fadeFrom) / 2,
                        bottom: -1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0, 0.25, 0.5, 0.75, 0.97],
                              colors: [
                                for (final a in const [0.0, 0.16, 0.5, 0.84, 1.0]) _C.card.withValues(alpha: a),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(padding: EdgeInsets.fromLTRB(20, h * textFrom, 20, 0), child: child),
            ],
          ),
        ),
      );
    },
  );
}

class _JourneyHero extends StatelessWidget {
  final JourneyNext j;
  const _JourneyHero(this.j);

  @override
  Widget build(BuildContext context) {
    // "Üst vücut (göğüs, sırt ve kollar)" → başlık + açıklama; parantez yoksa yalnız başlık.
    final p = RegExp(r'^(.*?)\s*\((.*)\)$').firstMatch(j.title);
    final title = p?.group(1) ?? j.title;
    final detail = p?.group(2);
    return _HeroShell(
      slot: j.slot,
      align: const Alignment(1, 0),
      photoAspect: 1.72,
      textFrom: 1.0,
      fadeFrom: 0.56,
      onTap: () => ProtoActions.journey(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: EvenlyText.display.copyWith(fontSize: 28)),
          if (detail != null) ...[
            const SizedBox(height: 2),
            Text('${detail.characters.first.upperIn(context)}${detail.characters.skip(1)}', style: EvenlyText.body),
          ],
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(children: [TextSpan(text: minutesLabel(j.minutes), style: _strong(13)), TextSpan(text: ' · ${j.counts}')]),
            style: EvenlyText.caption,
          ),
          const SizedBox(height: 16),
          EvButton('ev.common.previewStart'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => ProtoActions.journey(context)),
          const SizedBox(height: 16),
          _JourneyFoot(j),
        ],
      ),
    );
  }
}

/// Yolculuğun yeri: fazlara bölünmüş şerit + adıyla harita bağlantısı.
class _JourneyFoot extends StatelessWidget {
  final JourneyNext j;
  const _JourneyFoot(this.j);

  @override
  Widget build(BuildContext context) {
    // Her hafta bir parça; fazlar arası boşluk daha geniş, bulunulan hafta açık tonlu.
    final at = j.fraction * j.totalWeeks;
    final bars = <Widget>[
      for (var w = 0; w < j.totalWeeks; w++) ...[
        if (w > 0) SizedBox(width: j.phases[w] == j.phases[w - 1] ? 3 : 9),
        Expanded(
          child: LinearProgressIndicator(
            value: (at - w).clamp(0, 1).toDouble(),
            minHeight: 5,
            borderRadius: BorderRadius.circular(2.5),
            color: EvenlyColors.move,
            backgroundColor: w == j.week - 1 ? const Color(0xFF6F8F7C) : const Color(0xFF34413A),
          ),
        ),
      ],
    ];
    return InkWell(
      onTap: () => ProtoActions.journeyMap(context),
      child: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 18),
        child: Column(
          children: [
            Row(children: bars),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 6,
                children: [
                  Text(
                    '${'ev.journey.weekProgress'.tr(args: ['${j.week}', '${j.totalWeeks}'])} · ${j.phase}',
                    style: EvenlyText.caption.copyWith(color: EvenlyColors.textBody),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('ev.journey.map'.tr(), style: EvenlyText.caption.copyWith(color: EvenlyColors.moveStrong)),
                      const SizedBox(width: 6),
                      _tight(Icons.chevron_right_rounded, 18, EvenlyColors.moveStrong),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FirstHero extends StatelessWidget {
  const _FirstHero();

  @override
  Widget build(BuildContext context) => _HeroShell(
    slot: EvenlyAssets.todayHero,
    align: Alignment.topCenter,
    photoAspect: 0.98,
    textFrom: 0.86,
    fadeFrom: 0.64,
    onTap: () => ProtoActions.onboarding(context),
    child: Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('ev.onb.meetTitle'.tr(), style: EvenlyText.display.copyWith(fontSize: 28)),
          const SizedBox(height: 6),
          Text('ev.today.meetBody'.tr(), style: EvenlyText.body),
          const SizedBox(height: 18),
          EvButton('ev.onb.start'.tr(), icon: Icons.arrow_forward_rounded, onPressed: () => ProtoActions.onboarding(context)),
        ],
      ),
    ),
  );
}

// ── Koç ──

/// Koç mesajı; ilk cümle (ölçüm) güçlü, devamı sakin.
class _Coach extends StatelessWidget {
  final String text;
  final Measure? gain;
  const _Coach(this.text, this.gain);

  @override
  Widget build(BuildContext context) {
    // Cümle sonu: nokta + boşluk + büyük harf ("8 Wdh. → 12" kısaltması bölünmez).
    final end = RegExp(r'\.\s+(?=\p{Lu})', unicode: true).firstMatch(text);
    final head = end == null ? text : text.substring(0, end.start);
    final rest = end == null ? null : text.substring(end.end);
    return Semantics(
      label: '${'ev.coachMsg.label'.tr()}: $text',
      excludeSemantics: true,
      child: Row(
        children: [
          const EvCoachAvatar(size: 48, ring: Color(0x668FC1A1), fallback: SizedBox.square(dimension: 48)),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 11, 16, 12),
              decoration: const BoxDecoration(
                color: EvenlyColors.surface,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(4),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(head, style: EvenlyText.bodyStrong),
                        if (rest != null) Text(rest, style: EvenlyText.caption.copyWith(color: EvenlyColors.textBody)),
                      ],
                    ),
                  ),
                  if (gain != null) ...[const SizedBox(width: 12), _GainBars(gain!)],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// İlk ve son ölçüm, gerçek oranlarıyla iki sütun.
class _GainBars extends StatelessWidget {
  final Measure m;
  const _GainBars(this.m);
  @override
  Widget build(BuildContext context) {
    Widget bar(double h, Color c) => Container(width: 10, height: h, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)));
    return SizedBox(
      height: 36,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [bar(36 * m.from / m.to, const Color(0xFF55625A)), const SizedBox(width: 4), bar(36, EvenlyColors.move)],
      ),
    );
  }
}

// ── Alt bölümler ──

class _Section extends StatelessWidget {
  final String title;
  final String sub;
  const _Section(this.title, this.sub);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(_page, 28, _page, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(title, style: EvenlyText.heading), Text(sub, style: EvenlyText.caption)],
    ),
  );
}

class _Quick extends StatelessWidget {
  final List<QuickItem> items;
  const _Quick(this.items);

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: _page),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, q) in items.indexed) ...[
          if (i > 0) const SizedBox(width: 12),
          Semantics(
            button: true,
            label: '${q.name}. ${minutesLabel(q.minutes)}',
            excludeSemantics: true,
            child: EvPressable(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ProtoActions.quick(context, q.program),
                child: SizedBox(
                  width: 168,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 116, width: double.infinity, child: EvArt(q.slot, radius: BorderRadius.circular(18))),
                      const SizedBox(height: 9),
                      WordText(q.name, style: EvenlyText.bodyStrong.copyWith(height: 1.25), maxLines: 2, overflow: TextOverflow.ellipsis),
                      Row(
                        children: [
                          _tight(Icons.play_arrow_rounded, 18, EvenlyColors.move),
                          const SizedBox(width: 6),
                          Text(minutesLabel(q.minutes), style: EvenlyText.caption),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _Mind extends StatelessWidget {
  final MindPick p;
  const _Mind(this.p);

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) => _card(context, _roomy(context, c.maxWidth, 330)));

  Widget _card(BuildContext context, bool roomy) => Material(
    color: EvenlyColors.surface,
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => ProtoActions.mind(context, p.need),
      child: Stack(
        children: [
          const Positioned.fill(child: ExcludeSemantics(child: SizedAssetImage('assets/evenly/cards/mind_card.webp', alignment: Alignment(0, 0.7)))),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xE6101418), const Color(0x99101418), Color(roomy ? 0x00101418 : 0x80101418)],
                  stops: const [0, 0.5, 0.8],
                ),
              ),
            ),
          ),
          Container(
            constraints: const BoxConstraints(minHeight: 136),
            alignment: Alignment.bottomLeft,
            padding: EdgeInsets.fromLTRB(16, 16, roomy ? 120 : 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: p.tint, shape: BoxShape.circle),
                  child: const Icon(Icons.play_arrow_rounded, size: 26, color: Color(0xFF12151C)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title, style: EvenlyText.subheading.copyWith(height: 1.25)),
                      Text(p.detail, style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
