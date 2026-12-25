import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/storage/local_owner.dart';
import '../../../features/body/application/evenly_voice.dart';
import '../../../features/coach/ui/coach_stage.dart' show coachDark;
import '../../../features/coach/ui/live_coach_screen.dart' show ensureCameraPermission;
import '../../glass/evenly_glass.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import 'photo_camera.dart';
import 'photos_screen.dart' show PhotoImage, PosePicture, poseName;
import 'progress_photos.dart';

/// Kamera iznini ister ve çekimi açar. Son saklanan duruş döner; hiç
/// saklanmadıysa null.
Future<PhotoPose?> openPhotoCapture(BuildContext context, {required PhotoPose pose, PhotoCamera camera = const PhotoCamera()}) async {
  if (!await ensureCameraPermission(context, body: 'ev.photo.permission', skip: 'ev.common.later') || !context.mounted) return null;
  return Navigator.of(context).push<PhotoPose>(EvPageRoute(fullscreenDialog: true, builder: (_) => PhotoCaptureScreen(pose: pose, camera: camera)));
}

/// Gelişim fotoğrafı çekimi. Kişi telefondan birkaç adım uzakta durur: geri
/// sayım büyük yazılır ve sesli söylenir. Aynı duruşun son fotoğrafı görüntünün
/// üstünde soluk durur; kişi onunla üst üste gelince iki fotoğraf karşılaştırılabilir.
class PhotoCaptureScreen extends StatefulWidget {
  final PhotoPose pose;
  final PhotoCamera camera;
  const PhotoCaptureScreen({super.key, required this.pose, this.camera = const PhotoCamera()});

  @override
  State<PhotoCaptureScreen> createState() => _PhotoCaptureScreenState();
}

class _PhotoCaptureScreenState extends State<PhotoCaptureScreen> with WidgetsBindingObserver {
  static const _waits = [10, 5];

  final _voice = EvenlyVoice();

  /// Ekran açıldığında telefondaki kişi; hesap değişirse fotoğraf saklanmaz.
  final int _epoch = LocalOwner.epoch.value;
  late PhotoPose _pose = widget.pose;
  final _saved = <PhotoPose>{};
  bool _front = true, _ready = false, _failed = false, _busy = false, _ghost = true, _voiced = false;
  int _wait = _waits.first;

  /// Geri sayımda kalan saniye.
  int? _left;
  Timer? _timer;

  /// Çekilmiş, henüz saklanmamış fotoğraf.
  File? _shot;

  /// Son işlemin sonucu; çekim ipucunun yerine yazılır.
  String? _note;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WakelockPlus.enable().catchError((_) {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_voiced) return;
    _voiced = true;
    _voice.init(evLang(context));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    // Arama ya da arka plan: kimse poz vermiyorken çekilmesin.
    if (s != AppLifecycleState.resumed) _cancel();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _voice.stop();
    widget.camera.stop();
    WakelockPlus.disable().catchError((_) {});
    if (_shot case final f?) ProgressPhotos.instance.discard(f);
    super.dispose();
  }

  ProgressPhoto? get _last => ProgressPhotos.instance.of(_pose).firstOrNull;

  Future<void> _start() async {
    setState(() {
      _ready = false;
      _failed = false;
    });
    final front = await widget.camera.start(front: _front);
    if (!mounted) return;
    setState(() {
      _failed = front == null;
      _ready = front != null;
      _front = front ?? _front;
    });
  }

  void _flip() {
    _cancel();
    _front = !_front;
    _start();
  }

  void _count() {
    setState(() {
      _note = null;
      _left = _wait;
    });
    _voice.say('ev.photo.ready'.tr(args: ['$_wait']));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = _left! - 1;
      if (left > 0) {
        setState(() => _left = left);
        if (left <= 3) _voice.say('$left');
      } else {
        _cancel();
        _capture();
      }
    });
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
    if (_left != null && mounted) setState(() => _left = null);
  }

  Future<void> _capture() async {
    if (_busy || _shot != null) return;
    setState(() => _busy = true);
    final file = await ProgressPhotos.instance.draft();
    final ok = file != null && await widget.camera.capture(file.path);
    if (!mounted) {
      if (file != null) ProgressPhotos.instance.discard(file);
      return;
    }
    setState(() {
      _busy = false;
      _shot = ok ? file : null;
      _note = ok ? null : 'ev.photo.failed'.tr();
    });
    _voice.say((ok ? 'ev.photo.taken' : 'ev.photo.failed').tr());
  }

  void _again() {
    final f = _shot;
    setState(() => _shot = null);
    if (f != null) ProgressPhotos.instance.discard(f);
  }

  Future<void> _keep() async {
    final f = _shot;
    if (f == null || _busy || _epoch != LocalOwner.epoch.value) return;
    setState(() => _busy = true);
    final ok = await ProgressPhotos.instance.keep(f, _pose);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _busy = false;
        _note = 'ev.photo.saveFailed'.tr();
      });
      return;
    }
    _shot = null;
    _saved.add(_pose);
    final kept = _pose, i = PhotoPose.values.indexOf(_pose);
    final next = [...PhotoPose.values.skip(i + 1), ...PhotoPose.values.take(i)].where((p) => !_saved.contains(p)).firstOrNull;
    if (next == null) return Navigator.of(context).pop(kept);
    setState(() {
      _busy = false;
      _pose = next;
      _note = 'ev.photo.savedNext'.tr(args: [poseName(next)]);
    });
  }

  void _close() => Navigator.of(context).pop(_saved.isEmpty ? null : _saved.first);

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _saved.isEmpty,
    onPopInvokedWithResult: (did, _) {
      if (!did) _close();
    },
    child: Theme(
      data: EvenlyTheme.dark,
      child: Scaffold(
        backgroundColor: coachDark,
        body: SafeArea(
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Column(
              children: [
                _bar(),
                Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Center(child: AspectRatio(aspectRatio: 3 / 4, child: _view())))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Builder(
                    // İki satırlık yer hep ayrılır: yazı değişince görüntü yerinden oynamaz.
                    builder: (context) => ConstrainedBox(
                      constraints: BoxConstraints(minHeight: MediaQuery.textScalerOf(context).scale(15) * 1.35 * 2),
                      child: Center(
                        heightFactor: 1,
                        child: Semantics(liveRegion: true, child: Text(_hint, style: GlassType.strong(15).copyWith(height: 1.35), textAlign: TextAlign.center)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Visibility(visible: _shot == null, maintainSize: true, maintainState: true, maintainAnimation: true, child: _controls()),
                    if (_shot != null) _review(),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  String get _hint {
    if (_note != null) return _note!;
    if (_shot != null) return 'ev.photo.check'.tr();
    if (_failed) return 'ev.live.cameraError'.tr();
    if (_last == null) return 'ev.photo.tipFirst'.tr();
    return (_ghost ? 'ev.photo.tipAgain' : 'ev.photo.tipSame').tr();
  }

  Widget _bar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Row(
      children: [
        if (_saved.isEmpty)
          IconButton(tooltip: 'ev.common.close'.tr(), onPressed: _close, icon: const Icon(Icons.close_rounded, size: 26, color: EvenlyColors.text))
        else
          EvTextButton('ev.photo.done'.tr(), onPressed: _close),
        const Spacer(),
        if (_shot == null)
          IconButton(tooltip: 'ev.live.switchCamera'.tr(), onPressed: _busy ? null : _flip, icon: const Icon(Icons.cameraswitch_rounded, size: 26, color: EvenlyColors.text)),
      ],
    ),
  );

  Widget _view() {
    final last = _last, left = _left;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(child: widget.camera.preview(context, _start)),
            if (_failed)
              ColoredBox(
                color: const Color(0xFF14211A),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text('ev.live.cameraErrorHint'.tr(), style: GlassType.strong(16).copyWith(height: 1.35), textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        EvButton('ev.live.retry'.tr(), icon: Icons.refresh_rounded, kind: EvButtonKind.secondary, expand: false, onPressed: _start),
                      ],
                    ),
                  ),
                ),
              )
            else if (_shot case final f?)
              Image.file(f, fit: BoxFit.cover, semanticLabel: poseName(_pose), errorBuilder: (_, _, _) => const ColoredBox(color: GlassColors.photoBody))
            else ...[
              if (!_ready) const ColoredBox(color: Colors.black),
              if (last != null && _ghost)
                IgnorePointer(
                  child: Opacity(
                    opacity: 0.4,
                    // Ön kamera görüntüsü ayna gibidir; kayıt aynasız olduğu için çevrilir.
                    child: Transform.flip(flipX: _front, child: PhotoImage(last, width: c.maxWidth)),
                  ),
                ),
              if (last == null && left == null) ...[
                const IgnorePointer(child: CustomPaint(painter: _FrameLines())),
                Positioned(left: 12, bottom: 12, width: c.maxWidth * 0.24, child: PosePicture(_pose, radius: 12)),
              ],
              if (left != null)
                Center(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      '$left',
                      textScaler: TextScaler.noScaling,
                      style: EvenlyText.display.copyWith(fontSize: c.maxHeight * 0.42, height: 1, color: Colors.white, shadows: const [Shadow(color: Color(0x99000000), blurRadius: 24)]),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _review() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassButton('ev.photo.keep'.tr(), icon: Icons.check_rounded, onPressed: _busy ? null : _keep),
        const SizedBox(height: 8),
        GlassButton('ev.photo.again'.tr(), icon: Icons.refresh_rounded, kind: GlassButtonKind.quiet, onPressed: _busy ? null : _again),
      ],
    ),
  );

  Widget _controls() {
    final counting = _left != null;
    return Column(
      children: [
        IgnorePointer(
          ignoring: counting || _busy,
          child: Opacity(
            opacity: counting ? 0.35 : 1,
            child: GlassChoiceRail<PhotoPose>(
              items: [for (final p in PhotoPose.values) (p, poseName(p), _saved.contains(p) ? Icons.check_rounded : null)],
              selected: _pose,
              onChanged: (p) => setState(() {
                _pose = p;
                _note = null;
              }),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Center(
                child: _Side(
                  icon: Icons.timer_outlined,
                  text: 'ev.unit.sec'.tr(args: ['$_wait']),
                  label: '${'ev.photo.timer'.tr()}: ${'ev.unit.sec'.tr(args: ['$_wait'])}',
                  onTap: counting ? null : () => setState(() => _wait = _waits[(_waits.indexOf(_wait) + 1) % _waits.length]),
                ),
              ),
            ),
            _Shutter(counting: counting, onTap: !_ready || _busy ? null : (counting ? _cancel : _count)),
            Expanded(
              child: Center(
                child: _last == null
                    ? const SizedBox.shrink()
                    : _Side(
                        icon: _ghost ? Icons.layers_rounded : Icons.layers_clear_rounded,
                        text: 'ev.photo.ghost'.tr(),
                        label: (_ghost ? 'ev.photo.ghostHide' : 'ev.photo.ghostShow').tr(),
                        onTap: () => setState(() => _ghost = !_ghost),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Deklanşör; sayarken durdurma düğmesi olur.
class _Shutter extends StatelessWidget {
  final bool counting;
  final VoidCallback? onTap;
  const _Shutter({required this.counting, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: (counting ? 'ev.photo.stop' : 'ev.photo.shutter').tr(),
    excludeSemantics: true,
    onTap: onTap,
    child: EvPressable(
      enabled: onTap != null,
      scale: 0.92,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: Container(
            width: 74,
            height: 74,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
            child: AnimatedContainer(
              duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 180),
              width: counting ? 28 : 58,
              height: counting ? 28 : 58,
              decoration: BoxDecoration(color: counting ? GlassColors.amber : Colors.white, borderRadius: BorderRadius.circular(counting ? 8 : 29)),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Deklanşörün yanındaki küçük ayar.
class _Side extends StatelessWidget {
  final IconData icon;
  final String text;
  final String label;
  final VoidCallback? onTap;
  const _Side({required this.icon, required this.text, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: GlassTouch(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(icon, size: 24, color: EvenlyColors.text), const SizedBox(height: 2), Text(text, style: GlassType.soft.copyWith(color: EvenlyColors.text), textAlign: TextAlign.center)],
        ),
      ),
    ),
  );
}

/// İlk çekimde baş ve ayakların geleceği yer: her fotoğrafta aynı uzaklık.
class _FrameLines extends CustomPainter {
  const _FrameLines();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final y in [size.height * 0.08, size.height * 0.94]) {
      for (var x = size.width * 0.3; x < size.width * 0.7; x += 14) {
        canvas.drawLine(Offset(x, y), Offset(x + 7, y), p);
      }
    }
  }

  @override
  bool shouldRepaint(_FrameLines old) => false;
}
