import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../domain/body_models.dart';
import 'exercise_media.dart';

/// Oynatıcıdaki hareket görseli: karenin tamamı, kırpılmadan.
///
/// Fotoğrafların gri stüdyo zemini ekrana karışsın diye yalnız zemin yeşile boyanır ve
/// kenarlarda erir. Kişi ve ekipman `exercise_masks/<kare>.webp` maskesiyle ayrılır;
/// renkleri, oranları ve kare sırası aynen kalır. Maske yoksa fotoğraf olduğu gibi çizilir.
///
/// Pozlar [ExerciseMedia] ile aynı ritimde yer değiştirir; "Hareketi azalt" açıksa ya da
/// [animate] kapalıysa ilk poz durur.
class PlayerPicture extends StatefulWidget {
  final Exercise exercise;
  final bool animate;

  /// Zemin boyası: dinlenmede daha koyu.
  final Color tint;
  const PlayerPicture({super.key, required this.exercise, required this.tint, this.animate = true});

  static const aspect = 4 / 3;
  static const cycle = Duration(milliseconds: 3000);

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
    _clock = AnimationController(vsync: this);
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
    for (final path in paths) {
      final slot = EvenlyAssets.exerciseMask(path);
      final (photo, mask) = await (_load(path, px), EvenlyAssets.has(slot) ? _load(slot.path, 720) : Future<ui.Image?>.value()).wait;
      if (photo == null) {
        mask?.dispose();
        break;
      }
      final frame = await composePlayerFrame(photo, mask, widget.tint, sideFade: sideFade);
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
      _clock.duration = PlayerPicture.cycle * (_frames.length / 2);
      if (!_clock.isAnimating) _clock.repeat();
    }
  }

  /// Bir poz tam görünüyor (geçiş anı değil).
  @visibleForTesting
  bool get settled => _frames.length < 2 || (_clock.value * _frames.length) % 1 < 0.55;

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
        final size = applyBoxFit(BoxFit.contain, const Size(4, 3), box.biggest).destination;
        _prepare(size.width, size.width < MediaQuery.sizeOf(context).width * 0.97);
        return Center(
          child: Semantics(
            image: true,
            label: widget.exercise.name.of(Localizations.localeOf(context).languageCode),
            child: RepaintBoundary(child: CustomPaint(key: const ValueKey('player-picture'), size: size, painter: _FramesPainter(_frames, _clock))),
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

  canvas.saveLayer(r, Paint());
  canvas.drawImage(photo, Offset.zero, mask == null ? hq : (Paint()..colorFilter = ColorFilter.mode(tint, BlendMode.modulate)));
  fade(Alignment.topCenter, Alignment.bottomCenter, const [0, 0.13, 0.34, 0.80, 0.91, 1]);
  // Tam genişlikte zemin ekranın kenarına kadar sürer; dar kaldıysa yanlar da erir.
  if (sideFade) fade(Alignment.centerLeft, Alignment.centerRight, const [0, 0.12, 0.32, 0.68, 0.88, 1]);
  canvas.restore();

  if (mask != null) {
    canvas.saveLayer(r, Paint());
    canvas.drawImage(photo, Offset.zero, hq);
    canvas.drawImageRect(
      mask,
      Offset.zero & Size(mask.width.toDouble(), mask.height.toDouble()),
      r,
      Paint()
        ..blendMode = BlendMode.dstIn
        // Maske gri tonlu dosyadır: parlaklığı saydamlığa çevrilir.
        ..colorFilter = const ColorFilter.matrix([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0])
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
  _FramesPainter(this.frames, this.clock) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    if (frames.isEmpty) return;
    final dst = Offset.zero & size;
    void draw(ui.Image i, Paint p) =>
        canvas.drawImageRect(i, Offset.zero & Size(i.width.toDouble(), i.height.toDouble()), dst, p..filterQuality = FilterQuality.medium);
    if (frames.length < 2) return draw(frames.first, Paint());
    // ExerciseMedia ile aynı ritim: dilimin %60'ında poz bekler, kalanında geçer.
    final x = (clock.value * frames.length) % frames.length;
    final i = x.floor() % frames.length;
    final f = Curves.easeInOut.transform(((x - x.floor() - 0.6) / 0.4).clamp(0.0, 1.0));
    if (f == 0) return draw(frames[i], Paint());
    // Saydam kenarlı kareler: toplamları hep tam görünür kalsın diye toplanarak karışır.
    canvas.saveLayer(dst, Paint());
    draw(frames[i], Paint()..color = Color.fromRGBO(0, 0, 0, 1 - f));
    draw(
      frames[(i + 1) % frames.length],
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, f)
        ..blendMode = BlendMode.plus,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FramesPainter old) => old.frames != frames || old.clock != clock;
}
