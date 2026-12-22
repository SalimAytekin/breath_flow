import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/mind/breath_visual.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:breathe_flow/models/breathing_exercise.dart';
import 'package:flutter/material.dart';

/// Kamerasız oynatıcı ve dinlenme için üç yerleşim önerisi. Yalnız test altında:
/// üretim oynatıcısına dokunmaz, sayılar örnektir.
enum PlayerVariant { a, b, c }

enum PlayerCase { squat, plank, rest, breath }

/// Önerideki sözcükler. Çoğu uygulamadaki metindir; büyük birimler yeni.
class PlayerWords {
  final String reps, seconds, rest, next, set, pause, skip, done, start, plus, inhale, left, tempo, tap;
  final Map<PlayerCase, String> name, cue;
  const PlayerWords({
    required this.reps,
    required this.seconds,
    required this.rest,
    required this.next,
    required this.set,
    required this.pause,
    required this.skip,
    required this.done,
    required this.start,
    required this.plus,
    required this.inhale,
    required this.left,
    required this.tempo,
    required this.tap,
    required this.name,
    required this.cue,
  });

  static const all = {
    'tr': PlayerWords(
      reps: 'tekrar',
      seconds: 'saniye',
      rest: 'Dinlen',
      next: 'Sıradaki',
      set: 'Set',
      pause: 'Duraklat',
      skip: 'Atla',
      done: 'Bitti',
      start: 'Şimdi başla',
      plus: '+15 sn',
      inhale: 'Nefes al',
      left: '44 saniye kaldı',
      tempo: 'Tempo sayacı · 3 sn/tekrar · kamera saymıyor',
      tap: 'Duraklatmak için ekrana dokun',
      name: {PlayerCase.squat: 'Squat', PlayerCase.plank: 'Plank', PlayerCase.rest: 'Köprü', PlayerCase.breath: 'Kutu nefesi'},
      cue: {
        PlayerCase.squat: 'Dizler ayak uçlarıyla aynı yöne',
        PlayerCase.plank: 'Kalçayı sık, beli düşürme',
        PlayerCase.rest: '12 tekrar · Set 1 / 3',
        PlayerCase.breath: 'Dört, dört, dört, dört',
      },
    ),
    'en': PlayerWords(
      reps: 'reps',
      seconds: 'seconds',
      rest: 'Rest',
      next: 'Up next',
      set: 'Set',
      pause: 'Pause',
      skip: 'Skip',
      done: 'Done',
      start: 'Start now',
      plus: '+15 sec',
      inhale: 'Breathe in',
      left: '44 seconds left',
      tempo: 'Tempo counter · 3 s/rep · not camera-counted',
      tap: 'Tap anywhere to pause',
      name: {PlayerCase.squat: 'Squat', PlayerCase.plank: 'Plank', PlayerCase.rest: 'Glute bridge', PlayerCase.breath: 'Box breathing'},
      cue: {
        PlayerCase.squat: 'Knees follow your toes',
        PlayerCase.plank: "Squeeze glutes, don't sag",
        PlayerCase.rest: '12 reps · Set 1 / 3',
        PlayerCase.breath: 'Four, four, four, four',
      },
    ),
    // Uzunluk denemesi: gerçek çeviri değil, en uzun olası adlar.
    'de': PlayerWords(
      reps: 'Wiederholungen',
      seconds: 'Sekunden',
      rest: 'Pause',
      next: 'Als Nächstes',
      set: 'Satz',
      pause: 'Anhalten',
      skip: 'Überspringen',
      done: 'Fertig',
      start: 'Jetzt starten',
      plus: '+15 Sek.',
      inhale: 'Einatmen',
      left: 'noch 44 Sekunden',
      tempo: 'Tempozähler · 3 Sek./Wdh. · nicht per Kamera gezählt',
      tap: 'Zum Anhalten auf den Bildschirm tippen',
      name: {
        PlayerCase.squat: 'Kniebeuge mit Unterstützung',
        PlayerCase.plank: 'Unterarmstütz an der Wand',
        PlayerCase.rest: 'Einbeinige Gesäßbrücke',
        PlayerCase.breath: 'Zwerchfellatmung',
      },
      cue: {
        PlayerCase.squat: 'Knie zeigen in Richtung der Zehen',
        PlayerCase.plank: 'Gesäß anspannen, nicht durchhängen',
        PlayerCase.rest: '12 Wiederholungen · Satz 1 / 3',
        PlayerCase.breath: 'Vier, vier, vier, vier',
      },
    ),
    'es': PlayerWords(
      reps: 'repeticiones',
      seconds: 'segundos',
      rest: 'Descansa',
      next: 'A continuación',
      set: 'Serie',
      pause: 'Pausar',
      skip: 'Saltar',
      done: 'Hecho',
      start: 'Empezar ahora',
      plus: '+15 s',
      inhale: 'Inhala',
      left: 'quedan 44 segundos',
      tempo: 'Contador de ritmo · 3 s/rep. · sin cámara',
      tap: 'Toca la pantalla para pausar',
      name: {
        PlayerCase.squat: 'Media sentadilla con apoyo',
        PlayerCase.plank: 'Plancha en la pared',
        PlayerCase.rest: 'Puente de glúteos a una pierna',
        PlayerCase.breath: 'Respiración cuadrada',
      },
      cue: {
        PlayerCase.squat: 'Rodillas en la dirección de los pies',
        PlayerCase.plank: 'Aprieta glúteos, no hundas la espalda',
        PlayerCase.rest: '12 repeticiones · Serie 1 / 3',
        PlayerCase.breath: 'Cuatro, cuatro, cuatro, cuatro',
      },
    ),
  };
}

class PlayerProposal extends StatelessWidget {
  final PlayerVariant variant;
  final PlayerCase at;
  final PlayerWords w;
  final void Function(String)? onTap;
  const PlayerProposal(this.variant, this.at, {super.key, required this.w, this.onTap});

  bool get rest => at == PlayerCase.rest;
  bool get breath => at == PlayerCase.breath;
  bool get reps => at == PlayerCase.squat;
  String get number => switch (at) {
    PlayerCase.squat => '8',
    PlayerCase.plank => '18',
    PlayerCase.rest => '32',
    PlayerCase.breath => '3',
  };
  String get unit => reps ? w.reps : w.seconds;
  double get progress => switch (at) {
    PlayerCase.squat => 8 / 12,
    PlayerCase.plank => 12 / 30,
    PlayerCase.rest => 8 / 40,
    PlayerCase.breath => 16 / 60,
  };

  /// Uzaktan ayrılan üç durum: yeşil çalış, krem dinlen, amber nefes.
  Color get accent => rest ? EvenlyColors.text : (breath ? GlassColors.amber : GlassColors.mintText);
  String get breathLine => '${w.name[at]} · ${w.left}';
  String get skipLabel => rest ? w.start : (reps ? w.done : w.skip);
  String get setLine => rest || breath ? '' : '${w.set} 2 / 3';

  @override
  Widget build(BuildContext context) => Theme(
    data: EvenlyTheme.dark,
    child: Scaffold(
      backgroundColor: GlassColors.baseBottom,
      // Hareket ekranında zemin düz: dekoratif ışık yok.
      body: switch (variant) {
        PlayerVariant.a => _A(this),
        PlayerVariant.b => _B(this),
        PlayerVariant.c => _C(this),
      },
    ),
  );
}

// ── Ortak parçalar ──

/// 2 metreden okunan sayı: verilen alanı doldurur, yazı ölçeğinden etkilenmez.
class _Number extends StatelessWidget {
  final String text;
  final Color color;
  final Alignment align;
  final String? total;
  const _Number(this.text, this.color, {this.align = Alignment.centerLeft, this.total});
  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: FittedBox(
      alignment: align,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(text, style: EvenlyText.counter.copyWith(fontSize: 200, height: 0.86, letterSpacing: -8, color: color)),
          if (total != null) Text('  / $total', style: EvenlyText.counter.copyWith(fontSize: 76, height: 0.86, letterSpacing: -2, color: color.withValues(alpha: 0.72))),
        ],
      ),
    ),
  );
}

/// Tek satırda kalır; sığmazsa küçülür (birim ve hareket adı uzaktan okunur).
class _Line extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final Alignment align;
  const _Line(this.text, this.size, {this.color = EvenlyColors.text, this.align = Alignment.centerLeft});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    // Zaten büyük olan satırlar yazı ölçeğiyle sınırsız büyümez: yer sayıya kalır.
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: size >= 26 ? 1.0 : 1.5,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: align,
        child: Text(text, maxLines: 1, style: EvenlyText.title.copyWith(fontSize: size, height: 1.2, color: color)),
      ),
    ),
  );
}

/// Karenin tamamı, kırpılmadan. Nefes egzersizinde uygulamadaki nefes görseli.
class _Picture extends StatelessWidget {
  final PlayerProposal p;
  const _Picture(this.p);
  static const ids = {PlayerCase.squat: 'squat', PlayerCase.plank: 'plank', PlayerCase.rest: 'glute_bridge'};
  @override
  Widget build(BuildContext context) =>
      p.breath
          ? LayoutBuilder(
            builder:
                (_, box) => Center(
                  child: BreathOrb(size: box.biggest.shortestSide, phase: BreathingStepType.inhale, phaseSeconds: 1, phaseKey: 1, running: true, label: '', value: ''),
                ),
          )
          : Image.asset(EvenlyAssets.exercise(ids[p.at]!).path, key: const ValueKey('picture'), fit: BoxFit.contain);
}

class _Top extends StatelessWidget {
  final PlayerProposal p;
  final Color color, off;
  const _Top(this.p, {this.color = EvenlyColors.text, this.off = GlassColors.trackOff});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Row(
      children: [
        const SizedBox(width: GlassSpace.page),
        for (var i = 0; i < 6; i++)
          Expanded(
            child: Container(
              height: 5,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(color: i < 2 ? color : (i == 2 ? color.withValues(alpha: 0.6) : off), borderRadius: BorderRadius.circular(3)),
            ),
          ),
        const SizedBox(width: 6),
        for (final (icon, id) in const [(Icons.volume_up_rounded, 'voice'), (Icons.videocam_off_rounded, 'camera')])
          IconButton(onPressed: () => p.onTap?.call(id), icon: Icon(icon, color: color, size: 23)),
        const SizedBox(width: 6),
      ],
    ),
  );
}

class _Bar extends StatelessWidget {
  final double value;
  final Color color, off;
  final double height;
  const _Bar(this.value, this.color, {this.off = GlassColors.trackOff, this.height = 12});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Stack(
      fit: StackFit.expand,
      children: [ColoredBox(color: off), FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: value, child: ColoredBox(color: color))],
    ),
  );
}

/// İkincil eylem: çerçevesiz metin. "Atla", "Bitti", "Şimdi başla", "+15 sn".
class _Quiet extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _Quiet(this.label, this.onTap);
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(minimumSize: const Size(64, 56), padding: const EdgeInsets.symmetric(horizontal: 10), foregroundColor: GlassColors.textSoft),
    child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: GlassType.strong(16).copyWith(color: GlassColors.textSoft))),
  );
}

class _PausePill extends StatelessWidget {
  final PlayerProposal p;
  const _PausePill(this.p);
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF2B4438),
    shape: const StadiumBorder(),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => p.onTap?.call('pause'),
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [const Icon(Icons.pause_rounded, size: 32, color: EvenlyColors.text), const SizedBox(width: 8), Text(p.w.pause, style: EvenlyText.heading)],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Yakından okunan bilgi. Tempo sayacı kamerayla sayım sanılmasın diye bugünkü
/// açıklama hep durur; ipucu yer varsa eklenir (sesli rehber zaten yönlendirir).
List<Widget> _notes(PlayerProposal p, {required bool compact, Alignment align = Alignment.centerLeft}) => [
  if (p.breath) _Line(p.breathLine, 17, color: GlassColors.textSoft, align: align),
  if (!p.breath && !(p.reps && compact)) _Line(p.w.cue[p.at]!, 17, color: GlassColors.textSoft, align: align),
  if (p.reps) _Line(p.w.tempo, 13, color: GlassColors.textSoft, align: align),
];

// ── A · Sahne: önce hareket ──
class _A extends StatelessWidget {
  final PlayerProposal p;
  const _A(this.p);
  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (_, box) {
        final wide = box.maxWidth * 3 / 4;
        final compact = box.maxHeight < 680;
        final cap = box.maxHeight * (compact ? 0.36 : 0.42);
        final pic = wide < cap ? wide : cap;
        return Column(
          children: [
            _Top(p),
            SizedBox(height: pic, width: double.infinity, child: _Picture(p)),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(GlassSpace.page, compact ? 8 : 14, GlassSpace.page, compact ? 8 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.rest)
                      _Line('${p.w.next}: ${p.w.name[p.at]}', compact ? 26 : 32)
                    else
                      Row(
                        children: [
                          Expanded(child: _Line(p.breath ? p.w.inhale : p.w.name[p.at]!, compact ? 32 : 40, color: p.breath ? p.accent : EvenlyColors.text)),
                          if (p.setLine.isNotEmpty) ...[
                            const SizedBox(width: 12),
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: box.maxWidth * 0.3),
                              child: FittedBox(fit: BoxFit.scaleDown, child: Text(p.setLine, style: GlassType.strong(20).copyWith(color: GlassColors.textSoft))),
                            ),
                          ],
                        ],
                      ),
                    const SizedBox(height: 2),
                    ..._notes(p, compact: compact),
                    SizedBox(height: compact ? 6 : 14),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(flex: 7, child: _Number(p.number, p.accent, align: Alignment.centerLeft)),
                          const SizedBox(width: 14),
                          Expanded(
                            flex: 4,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [if (p.reps) _Line('/ 12', 44, color: GlassColors.textSoft), if (p.rest) _Line(p.w.rest, 34, color: p.accent), _Line(p.unit, 38)],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _Bar(p.progress, p.accent),
            Padding(
              padding: const EdgeInsets.fromLTRB(GlassSpace.page, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(flex: 5, child: _PausePill(p)),
                  if (p.rest) Expanded(flex: 3, child: _Quiet(p.w.plus, () => p.onTap?.call('plus'))),
                  Expanded(flex: 4, child: _Quiet(p.skipLabel, () => p.onTap?.call('skip'))),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

// ── B · Renk alanı: önce durum ve sayı ──
class _B extends StatelessWidget {
  final PlayerProposal p;
  const _B(this.p);
  @override
  Widget build(BuildContext context) {
    // Uzaktan renk yeter: mint çalış, koyu dinlen, amber nefes.
    final field = p.rest ? const Color(0xFF243C31) : (p.breath ? GlassColors.amber : GlassColors.mint);
    final ink = p.rest ? EvenlyColors.text : (p.breath ? GlassColors.onAmber : GlassColors.onMint);
    final top = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (_, box) {
        final wide = box.maxWidth * 3 / 4;
        final compact = box.maxHeight < 720;
        final cap = box.maxHeight * (compact ? 0.29 : 0.36);
        final pic = wide < cap ? wide : cap;
        return Column(
          children: [
            Expanded(
              child: ColoredBox(
                color: field,
                child: Column(
                  children: [
                    SizedBox(height: top),
                    _Top(p, color: ink, off: ink.withValues(alpha: 0.24)),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(GlassSpace.page, compact ? 0 : 4, GlassSpace.page, compact ? 4 : 14),
                        child: Column(
                          children: [
                            _Line(
                              p.rest ? p.w.rest : (p.breath ? p.w.inhale : '${p.w.name[p.at]}${compact ? ' · ${p.setLine}' : ''}'),
                              compact ? 28 : (p.breath || p.rest ? 40 : 32),
                              color: ink,
                              align: Alignment.center,
                            ),
                            if (p.setLine.isNotEmpty && !compact) _Line(p.setLine, 20, color: ink, align: Alignment.center),
                            SizedBox(height: compact ? 2 : 10),
                            Expanded(child: SizedBox(width: double.infinity, child: _Number(p.number, ink, align: Alignment.center, total: p.reps ? '12' : null))),
                            SizedBox(height: compact ? 2 : 10),
                            _Line(p.unit, compact ? 30 : 36, color: ink, align: Alignment.center),
                          ],
                        ),
                      ),
                    ),
                    _Bar(p.progress, ink, off: ink.withValues(alpha: 0.22), height: 14),
                  ],
                ),
              ),
            ),
            SizedBox(height: pic, width: double.infinity, child: _Picture(p)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  if (p.rest) _Line('${p.w.next}: ${p.w.name[p.at]}', 22, align: Alignment.center),
                  if (!(p.rest && compact)) ..._notes(p, compact: compact, align: Alignment.center),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                child: Row(
                  children: [
                    Expanded(child: p.rest ? _Quiet(p.w.plus, () => p.onTap?.call('plus')) : const SizedBox()),
                    Semantics(
                      button: true,
                      label: p.w.pause,
                      child: Material(
                        color: const Color(0xFF2B4438),
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => p.onTap?.call('pause'),
                          child: SizedBox(
                            width: compact ? 64 : 76,
                            height: compact ? 64 : 76,
                            child: const Icon(Icons.pause_rounded, size: 40, color: EvenlyColors.text),
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: _Quiet(p.skipLabel, () => p.onTap?.call('skip'))),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── C · Ölçek: yandan görünen basamaklar, ekranın tamamı duraklatır ──
class _C extends StatelessWidget {
  final PlayerProposal p;
  const _C(this.p);

  /// Tekrarda her basamak bir tekrar; sürede her basamak beş saniye.
  (int, int) get steps => switch (p.at) {
    PlayerCase.squat => (8, 12),
    PlayerCase.plank => (2, 6),
    PlayerCase.rest => (1, 8),
    PlayerCase.breath => (3, 12),
  };

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (_, box) {
        final gauge = box.maxWidth * 0.13;
        final w = box.maxWidth - gauge - GlassSpace.page - 12;
        final compact = box.maxHeight < 680;
        final cap = box.maxHeight * (compact ? 0.29 : 0.34);
        final pic = w * 3 / 4 < cap ? w * 3 / 4 : cap;
        final (on, all) = steps;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => p.onTap?.call('pause'),
          child: Column(
            children: [
              _Top(p),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(width: GlassSpace.page),
                    SizedBox(
                      width: gauge,
                      child: Column(
                        children: [
                          for (var i = all - 1; i >= 0; i--)
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 2),
                                decoration: BoxDecoration(color: i < on ? p.accent : GlassColors.trackOff.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(5)),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: GlassSpace.page, left: 6),
                            child: Column(
                              children: [
                                _Line(
                                  p.rest ? p.w.rest : (p.breath ? p.w.inhale : p.w.name[p.at]!),
                                  !compact && (p.rest || p.breath) ? 40 : 32,
                                  color: p.rest || p.breath ? p.accent : EvenlyColors.text,
                                ),
                                if (p.setLine.isNotEmpty) _Line(p.setLine, 20, color: GlassColors.textSoft),
                              ],
                            ),
                          ),
                          SizedBox(height: compact ? 4 : 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 6, right: GlassSpace.page),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(child: _Number(p.number, EvenlyColors.text, total: p.reps ? '12' : null)),
                                  SizedBox(height: compact ? 2 : 14),
                                  _Line(p.unit, compact ? 30 : 38, color: p.accent),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: compact ? 4 : 14),
                          SizedBox(height: pic, width: w, child: _Picture(p)),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.only(left: 6, right: GlassSpace.page),
                            child: Column(children: [if (p.rest) _Line('${p.w.next}: ${p.w.name[p.at]}', 22), if (!(p.rest && compact)) ..._notes(p, compact: compact)]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(GlassSpace.page, 8, 12, 8),
                child: Row(
                  children: [
                    const Icon(Icons.pause_circle_filled_rounded, size: 44, color: EvenlyColors.text),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child:
                          p.rest || compact
                              ? _Line(p.w.pause, 17)
                              : MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: Text(p.w.tap, maxLines: 3, style: GlassType.strong(14))),
                    ),
                    if (p.rest) Expanded(flex: 2, child: _Quiet(p.w.plus, () => p.onTap?.call('plus'))),
                    Expanded(flex: p.rest ? 3 : 2, child: _Quiet(p.skipLabel, () => p.onTap?.call('skip'))),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
