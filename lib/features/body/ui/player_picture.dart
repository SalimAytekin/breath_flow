import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../domain/body_models.dart';
import 'exercise_media.dart';
import 'player_picture_bounds.dart';
import 'player_picture_frames.dart';
import 'player_picture_reps.dart';

/// Oynatıcıdaki hareket görseli.
///
/// Fotoğrafların gri stüdyo zemini ekrana karışsın diye yalnız zemin yeşile boyanır, ışığı
/// ekranın kenarına kadar sürer; fotoğraftaki gerçek yer gölgesi belirginleştirilir. Kişi,
/// ekipman ve minder maskeyle ayrılır ([EvenlyAssets.exerciseMask]); renkleri, oranları ve kare
/// sırası aynen kalır. Maske yoksa fotoğraf olduğu gibi çizilir.
///
/// Kişi hiçbir zaman kırpılmaz ([figureFraction]); yer darsa yalnız boş zemin kısalır.
///
/// Üretilmiş karelerde kişi kareden kareye farklı büyüklükte olabilir; her kare, hareketin
/// ortak ölçeğine göre küçültülüp temas noktası (zemin, ayaklar) yerinde kalarak çizilir
/// ([frameRect], tool/exercise_frame_scale.py). Oranlar korunur, esnetme ve kırpma yoktur.
///
/// Pozlar [ExerciseMedia] ile aynı ritimde yer değiştirir; "Hareketi azalt" açıksa ya da
/// [animate] kapalıysa ilk poz durur.
class PlayerPicture extends StatefulWidget {
  final Exercise exercise;
  final bool animate;

  /// Zemin boyası: dinlenmede daha koyu.
  final Color tint;
  /// Tekrar sayacıyla yürüyen görselin hızı; null: kendi ritmi ([cycle]).
  final PicturePace? pace;
  const PlayerPicture({super.key, required this.exercise, required this.tint, this.animate = true, this.pace});

  static const aspect = 4 / 3;

  /// Kişi, bütün pozlarıyla, fotoğrafın neresinde (0–1).
  static Rect figureFraction(String id) {
    final (l, t, r, b) = playerPictureBounds[id] ?? (0, 0, 1000, 1000);
    return Rect.fromLTRB(l / 1000, t / 1000, r / 1000, b / 1000);
  }

  /// [photo] içinde [index]. karenin çizileceği yer.
  static Rect frameRect(String id, int index, Rect photo) {
    final t = playerPictureFrames[id];
    if (t == null || index >= t.length) return photo;
    final (s, ax, gy) = t[index];
    if (s >= 1000) return photo;
    final k = s / 1000, x = ax / 1000, y = gy / 1000;
    return Rect.fromLTWH(photo.left + x * (1 - k) * photo.width, photo.top + y * (1 - k) * photo.height, photo.width * k, photo.height * k);
  }

  static bool _scaled(String id, int index) {
    final t = playerPictureFrames[id];
    return t != null && index < t.length && t[index].$1 < 1000;
  }

  static const _above = 0.012, _below = 0.035; // baş üstü ve ayak altı payı (fotoğraf genişliğine göre)

  /// En çok bu genişlikte çizilir: kişi ekrana sığdıkça biraz yakınlaşır.
  static double _maxWidth(Rect f, double width) => math.min(width * 1.12, math.max(width, width * 0.95 / f.width));

  /// Bu genişlikte tam kare için gereken yükseklik.
  static double fullHeight(String id, double width) => _maxWidth(figureFraction(id), width) / aspect;

  /// Bu genişlikte kişiyi en büyük gösteren en kısa yükseklik.
  static double figureHeight(String id, double width) {
    final f = figureFraction(id);
    return _maxWidth(f, width) * (f.height / aspect + _above + _below);
  }

  /// [box] içinde duran ilk pozun en üst noktası: üstündeki yazı kişinin başına değmesin.
  static double stillTop(String id, Size box) {
    final r = place(id, box);
    return r.top + (playerPictureFirstTop[id] ?? 0) / 1000 * r.height;
  }

  /// [box] içinde fotoğrafın yeri. Kişi hep kutunun içindedir; taşan yalnız boş zemindir.
  static Rect place(String id, Size box) {
    final f = figureFraction(id);
    final w = math.min(_maxWidth(f, box.width), box.height / (f.height / aspect + _above + _below));
    final h = w / aspect;
    double x = (box.width - w) / 2, y;
    if (w > box.width) {
      // Yakınlaşınca kişi ortalanır ama zemin kenarda bitmez.
      x = (box.width / 2 - f.center.dx * w).clamp(box.width - w, 0.0);
    } else if (w < box.width * 0.97) {
      // Dar ekranda yanlarda zaten zemin sürer: kişi tam ortada durur.
      x = box.width / 2 - f.center.dx * w;
    }
    if (h <= box.height) {
      y = (box.height - h) / 2;
    } else {
      final top = f.top * h - _above * w, bottom = (1 - f.bottom) * h - _below * w;
      final spare = top + bottom;
      y = -(h - box.height) * (spare <= 0 ? 0.5 : (top / spare).clamp(0.0, 1.0));
    }
    return Rect.fromLTWH(x, y, w, h);
  }

  static const cycle = Duration(milliseconds: 3000);

  /// Pozlar arası geçiş: iki bedenin üst üste göründüğü an kısa kalsın.
  static const poseFade = Duration(milliseconds: 170);

  /// Bir pozun diliminde ([local] 0–1) sonraki pozun görünürlüğü. Geçiş kısadır ama ortası
  /// [ExerciseMedia]'dakiyle aynı andadır (0,8): hareketin temposu değişmez.
  static double poseMix(double local) {
    final part = poseFade.inMicroseconds / (cycle.inMicroseconds / 2);
    return Curves.easeInOut.transform(((local - 0.8) / part + 0.5).clamp(0.0, 1.0));
  }

  @override
  State<PlayerPicture> createState() => PlayerPictureState();
}

class PlayerPictureState extends State<PlayerPicture> with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  List<ui.Image> _frames = const [];
  String? _want;
  bool _allReady = false;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController.unbounded(vsync: this);
  }

  bool get _hasPhoto => EvenlyAssets.has(EvenlyAssets.exercise(widget.exercise.id)) && widget.exercise.media == null;

  Future<ui.Image?> _load(String path, int width) {
    final done = Completer<ui.Image?>();
    final stream = ResizeImage(AssetImage(path), width: width).resolve(createLocalImageConfiguration(context));
    late final ImageStreamListener l;
    l = ImageStreamListener(
      (i, _) {
        if (!done.isCompleted) done.complete(i.image.clone());
        i.dispose();
        stream.removeListener(l);
      },
      onError: (_, __) {
        if (!done.isCompleted) done.complete(null);
        stream.removeListener(l);
      },
    );
    stream.addListener(l);
    return done.future;
  }

  Future<void> _prepare(double width, bool sideFade) async {
    final px = (width * MediaQuery.devicePixelRatioOf(context)).round().clamp(1, 1440);
    final key = '${widget.exercise.id} $px $sideFade ${widget.tint}';
    if (key == _want) return;
    _want = key;
    _allReady = false;
    final paths = EvenlyAssets.exerciseFrames(widget.exercise.id);
    for (final (index, path) in paths.indexed) {
      final slot = EvenlyAssets.exerciseMask(path);
      final (photo, mask) = await (_load(path, px), EvenlyAssets.has(slot) ? _load(slot.path, 720) : Future<ui.Image?>.value()).wait;
      if (photo == null) {
        mask?.dispose();
        break;
      }
      // Küçültülen karenin yan kenarları da erir: zeminde dikey çizgi kalmasın.
      final frame = await composePlayerFrame(photo, mask, widget.tint, sideFade: sideFade || PlayerPicture._scaled(widget.exercise.id, index));
      photo.dispose();
      mask?.dispose();
      if (!mounted || _want != key) return frame.dispose();
      // İlk poz hazır olunca hemen görünür; hareket bütün pozlar gelince başlar.
      final old = path == paths.first ? _frames : const <ui.Image>[];
      setState(() => _frames = [if (path != paths.first) ..._frames, frame]);
      for (final i in old) {
        i.dispose();
      }
    }
    // Kare yüklenemeyip döngü yarıda kesildiyse de ekran kapanmış ya da hareket değişmiş olabilir.
    if (!mounted || _want != key) return;
    _allReady = true;
    _sync();
  }

  void _sync() {
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (still) {
      _clock
        ..stop()
        ..value = 0;
    } else if (!widget.animate) {
      _clock.stop();
    } else if (_allReady && _frames.length > 1) {
      if (widget.pace case final p?) return _follow(p);
      _paced = null;
      if (!_clock.isAnimating || !_free) {
        _free = true;
        _clock
          ..value = _clock.value % 1
          ..repeat(min: 0, max: 1, period: PlayerPicture.cycle * (_frames.length / 2));
      }
    }
  }

  PicturePace? _paced;
  bool _free = false;

  /// Her saniyede sayacın iki saniye sonraki yerine doğru yürür: sayaçla görsel hiç
  /// ayrışmaz, duraklatmadan sonra da görsel sıçramadan yetişir.
  void _follow(PicturePace p) {
    if (_paced == p && _clock.isAnimating) return;
    final start = pictureStartsSecond.contains(widget.exercise.id) ? 1 / _frames.length : 0.0;
    final now = start + p.elapsed / p.seconds;
    // Yeni set ya da sayaç başka yerde: oradan başla.
    if (_free || _paced == null || (_clock.value - now).abs() > 1 / p.seconds) _clock.value = now;
    _free = false;
    _paced = p;
    _clock.animateTo(start + (p.elapsed + 2) / p.seconds, duration: const Duration(seconds: 2));
  }

  /// Bir poz tam görünüyor (geçiş anı değil).
  @visibleForTesting
  double get turn => _clock.value;

  @visibleForTesting
  bool get settled => _frames.length < 2 || (_clock.value * _frames.length) % 1 < 0.7;

  @visibleForTesting
  bool get ready => !_hasPhoto || _allReady;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PlayerPicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise.id != widget.exercise.id) {
      // Yanlış hareket bir an bile görünmesin.
      for (final i in _frames) {
        i.dispose();
      }
      _frames = const [];
      _allReady = false;
      _paced = null;
      _free = false;
      _clock
        ..stop()
        ..value = 0;
    }
    _sync();
  }

  @override
  void dispose() {
    _clock.dispose();
    for (final i in _frames) {
      i.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasPhoto) return ExerciseMedia(exercise: widget.exercise, radius: 24, animate: widget.animate);
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final photo = PlayerPicture.place(widget.exercise.id, size);
        _prepare(photo.width, photo.width < size.width * 0.97);
        return Semantics(
          image: true,
          label: widget.exercise.name.of(Localizations.localeOf(context).languageCode),
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _StudioPainter(photo, widget.tint),
              child: CustomPaint(key: const ValueKey('player-picture'), size: size, painter: _FramesPainter(_frames, _clock, photo, widget.exercise.id)),
            ),
          ),
        );
      },
    );
  }
}

/// Kareyi bir kez hazırlar: boyalı ve kenarları eriyen zemin, üstünde dokunulmamış kişi.
Future<ui.Image> composePlayerFrame(ui.Image photo, ui.Image? mask, Color tint, {bool sideFade = false}) {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  final r = Offset.zero & Size(photo.width.toDouble(), photo.height.toDouble());
  final hq = Paint()..filterQuality = FilterQuality.medium;

  void fade(Alignment from, Alignment to, List<double> stops) {
    canvas.drawRect(
      r,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = LinearGradient(
          begin: from,
          end: to,
          stops: stops,
          colors: const [Color(0x00000000), Color(0x8C000000), Color(0xFF000000), Color(0xFF000000), Color(0x8C000000), Color(0x00000000)],
        ).createShader(r),
    );
  }

  // Dosyanın üst yarısı maske, alt yarısı gölge haritasıdır.
  final half = mask == null ? Rect.zero : Offset.zero & Size(mask.width.toDouble(), mask.height / 2);
  canvas.saveLayer(r, Paint());
  canvas.drawImage(photo, Offset.zero, mask == null ? hq : (Paint()..colorFilter = ColorFilter.mode(tint, BlendMode.modulate)));
  if (mask != null) {
    canvas.drawImageRect(
      mask,
      half.shift(Offset(0, half.height)),
      r,
      Paint()
        ..blendMode = BlendMode.multiply
        ..filterQuality = FilterQuality.medium,
    );
  }
  fade(Alignment.topCenter, Alignment.bottomCenter, const [0, 0.10, 0.30, 0.90, 0.96, 1]);
  // Tam genişlikte zemin ekranın kenarına kadar sürer; dar kaldıysa yanlar da erir.
  if (sideFade) fade(Alignment.centerLeft, Alignment.centerRight, const [0, 0.10, 0.28, 0.72, 0.90, 1]);
  canvas.restore();

  if (mask != null) {
    // Önce maske, sonra fotoğraf yalnız onun içine. Tersi (maskeyi renk süzgeciyle birlikte
    // dstIn çizmek) iPhone'un çizim motorunda (Impeller) karışımı yok sayar ve kişi siyah çıkar.
    canvas.saveLayer(r, Paint());
    canvas.drawImageRect(
      mask,
      half.deflate(0.5),
      r,
      Paint()
        // Maske gri tonlu dosyadır: parlaklığı saydamlığa çevrilir.
        ..colorFilter = const ColorFilter.matrix([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0])
        ..filterQuality = FilterQuality.medium,
    );
    canvas.drawImage(
      photo,
      Offset.zero,
      Paint()
        ..blendMode = BlendMode.srcIn
        ..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
  }
  final pic = rec.endRecording();
  return pic.toImage(photo.width, photo.height).whenComplete(pic.dispose);
}

class _FramesPainter extends CustomPainter {
  final List<ui.Image> frames;
  final Animation<double> clock;
  final Rect photo;
  final String id;
  _FramesPainter(this.frames, this.clock, this.photo, this.id) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    if (frames.isEmpty) return;
    final dst = photo;
    void draw(int k, Paint p) {
      final i = frames[k];
      canvas.drawImageRect(
        i,
        Offset.zero & Size(i.width.toDouble(), i.height.toDouble()),
        PlayerPicture.frameRect(id, k, dst),
        p..filterQuality = FilterQuality.medium,
      );
    }

    if (frames.length < 2) return draw(0, Paint());
    final x = (clock.value * frames.length) % frames.length;
    final i = x.floor() % frames.length;
    final f = PlayerPicture.poseMix(x - x.floor());
    if (f == 0 || f == 1) return draw((i + f.toInt()) % frames.length, Paint());
    // Saydam kenarlı kareler: toplamları hep tam görünür kalsın diye toplanarak karışır.
    canvas.saveLayer(dst, Paint());
    draw(i, Paint()..color = Color.fromRGBO(0, 0, 0, 1 - f));
    draw(
      (i + 1) % frames.length,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, f)
        ..blendMode = BlendMode.plus,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FramesPainter old) => old.frames != frames || old.clock != clock || old.photo != photo || old.id != id;
}

/// Fotoğrafın eriyen kenarlarının arkasında aynı stüdyo sürer: duvar yukarıda söner,
/// aydınlık zemin ayakların altından aşağı doğru yumuşakça kararır.
class _StudioPainter extends CustomPainter {
  final Rect photo;
  final Color tint;
  const _StudioPainter(this.photo, this.tint);

  @override
  void paint(Canvas canvas, Size size) {
    Color lit(double grey) => Color.from(alpha: 1, red: tint.r * grey, green: tint.g * grey, blue: tint.b * grey);
    final wall = lit(0.51), floor = lit(0.575);
    final top = math.min(photo.top, 0.0) - 90, bottom = math.min(photo.bottom, size.height + 24) + 96;
    final r = Rect.fromLTRB(0, top, size.width, bottom);
    double at(double y) => ((y - top) / r.height).clamp(0.0, 1.0);
    final a = at(photo.top + photo.height * 0.30), b = at(photo.top + photo.height * 0.72), c = at(math.min(photo.bottom, size.height) - 2);
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, a * 0.5, a, math.max(a, b), math.max(b, c), c + (1 - c) * 0.45, 1],
          colors: [wall.withValues(alpha: 0), wall.withValues(alpha: 0.5), wall, wall, floor, floor.withValues(alpha: 0.42), floor.withValues(alpha: 0)],
        ).createShader(r),
    );
  }

  @override
  bool shouldRepaint(_StudioPainter old) => old.photo != photo || old.tint != tint;
}
