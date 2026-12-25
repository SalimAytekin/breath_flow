import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../features/body/application/body_state.dart';
import '../../assets/evenly_assets.dart';
import '../../glass/evenly_glass.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/ev_sheet.dart';
import '../../widgets/evenly_widgets.dart';
import '../../widgets/glass_header.dart';
import '../move_progress.dart' show ProgressRow, evDay;
import '../weight_card.dart' show WeightCard;
import 'photo_camera.dart';
import 'photo_capture_screen.dart';
import 'progress_photos.dart';

String poseName(PhotoPose p) => 'ev.photo.${p.name}'.tr();

/// Fotoğrafın çekildiği güne en yakın tartı; bir haftadan uzaksa söylenmez.
double? weightAround(BodyProfile profile, DateTime at) {
  WeightEntry? best;
  for (final e in profile.weightLog) {
    final d = e.at.difference(at).abs();
    if (d <= const Duration(days: 7) && (best == null || d < best.at.difference(at).abs())) best = e;
  }
  return best?.kg;
}

String? _kg(BuildContext context, ProgressPhoto p) {
  final kg = weightAround(context.read<BodyProfile>(), p.at);
  return kg == null ? null : '${evNumber(kg, context.locale.toString())} kg';
}

String _date(BuildContext context, ProgressPhoto p) => evDay(p.at, context.locale.toString());

String _label(BuildContext context, ProgressPhoto p) => [poseName(p.pose), _date(context, p), if (_kg(context, p) case final kg?) kg].join(', ');

/// İki fotoğraf arası: "87 gün arayla · −3,2 kg" (iki günde de tartı varsa).
String _between(BuildContext context, ProgressPhoto a, ProgressPhoto b) {
  final profile = context.read<BodyProfile>();
  final from = weightAround(profile, a.at), to = weightAround(profile, b.at);
  final days = (DateUtils.dateOnly(b.at).difference(DateUtils.dateOnly(a.at)).inHours / 24).round().abs();
  return [
    if (days > 0) countText('ev.photo.gap', days),
    if (from != null && to != null && (to - from).abs() >= 0.05) '${WeightCard.signed(to - from, context.locale.toString())} kg',
  ].join(' · ');
}

/// İlerleme sekmesindeki satır: son çekimin günü; bir ay geçtiyse hatırlatır.
class PhotosRow extends StatefulWidget {
  const PhotosRow({super.key});

  @override
  State<PhotosRow> createState() => _PhotosRowState();
}

class _PhotosRowState extends State<PhotosRow> {
  @override
  void initState() {
    super.initState();
    ProgressPhotos.instance.load();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: ProgressPhotos.instance,
    builder: (context, _) {
      final last = ProgressPhotos.instance.mine.firstOrNull;
      final due = last != null && DateTime.now().difference(last.at) >= ProgressPhotos.every;
      return ProgressRow(
        'ev.photo.title'.tr(),
        value: last == null ? null : (due ? 'ev.photo.due'.tr() : _date(context, last)),
        hot: due,
        onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const PhotosScreen())),
      );
    },
  );
}

/// Fotoğraf varsa [PhotosRow], henüz yoksa [empty].
class PhotosOrInvite extends StatefulWidget {
  final Widget empty;
  const PhotosOrInvite({super.key, required this.empty});

  @override
  State<PhotosOrInvite> createState() => _PhotosOrInviteState();
}

class _PhotosOrInviteState extends State<PhotosOrInvite> {
  @override
  void initState() {
    super.initState();
    ProgressPhotos.instance.load();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: ProgressPhotos.instance,
    builder: (context, _) => ProgressPhotos.instance.mine.isEmpty ? widget.empty : const GlassGroup(dividerInset: 18, children: [PhotosRow()]),
  );
}

/// Gelişim fotoğrafları: seçilen duruşun ilk ve son hali yan yana, altında hepsi.
class PhotosScreen extends StatefulWidget {
  final PhotoCamera camera;
  const PhotosScreen({super.key, this.camera = const PhotoCamera()});

  @override
  State<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends State<PhotosScreen> {
  PhotoPose? _pose;
  ProgressPhotos get _store => ProgressPhotos.instance;

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  /// Seçim yapılmadıysa: karşılaştırması olan ilk duruş, yoksa son çekilen.
  PhotoPose _current(List<ProgressPhoto> mine) =>
      _pose ?? PhotoPose.values.where((p) => mine.where((e) => e.pose == p).length > 1).firstOrNull ?? mine.firstOrNull?.pose ?? PhotoPose.front;

  Future<void> _take(PhotoPose pose) async {
    final last = await openPhotoCapture(context, pose: pose, camera: widget.camera);
    if (last != null && mounted) setState(() => _pose = last);
  }

  Future<void> _deleteAll(int count) async {
    final ok = await showEvConfirm(
      context,
      title: 'ev.photo.deleteAllTitle'.tr(),
      body: countText('ev.photo.deleteAllBody', count),
      action: 'ev.photo.deleteAll'.tr(),
      danger: true,
    );
    if (ok == true) await _store.removeMine();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<BodyProfile>(); // kilo eklenince fotoğraf altındaki kilo da değişir
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final mine = _store.mine, pose = _current(mine);
        final last = mine.where((p) => p.pose == pose).firstOrNull;
        // Bir ay dolmadan çekilebilir ama öne çıkarılmaz: sık bakmak moral bozar.
        final early = last != null && DateTime.now().difference(last.at) < ProgressPhotos.every;
        return EvPage(
          title: 'ev.photo.title'.tr(),
          bottom: GlassButton(
            (mine.isEmpty ? 'ev.photo.takeFirst' : 'ev.photo.take').tr(),
            icon: Icons.photo_camera_rounded,
            kind: early ? GlassButtonKind.quiet : GlassButtonKind.primary,
            onPressed: () => _take(pose),
          ),
          child: ListView(padding: const EdgeInsets.only(top: 8, bottom: 32), children: mine.isEmpty ? _empty(context) : _photos(context, mine, pose)),
        );
      },
    );
  }

  static Widget _page(Widget child, {double top = 0}) => Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);

  List<Widget> _empty(BuildContext context) => [
    _page(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final p in PhotoPose.values) ...[
            if (p != PhotoPose.front) const SizedBox(width: 10),
            Expanded(
              child: Column(
                children: [PosePicture(p), const SizedBox(height: 8), Text(poseName(p), style: GlassType.strong(14), textAlign: TextAlign.center)],
              ),
            ),
          ],
        ],
      ),
    ),
    _page(Text('ev.photo.emptyTitle'.tr(), style: GlassType.hero), top: 24),
    _page(Text('ev.photo.emptyBody'.tr(), style: GlassType.body), top: 8),
    _page(const _Privacy(), top: 22),
  ];

  List<Widget> _photos(BuildContext context, List<ProgressPhoto> mine, PhotoPose pose) {
    final list = mine.where((p) => p.pose == pose).toList(), last = list.firstOrNull;
    return [
      GlassChoiceRail<PhotoPose>(items: [for (final p in PhotoPose.values) (p, poseName(p), null)], selected: pose, onChanged: (p) => setState(() => _pose = p)),
      if (last == null)
        _page(_Beside(picture: PosePicture(pose), children: [Text('ev.photo.noneInPose'.tr(), style: GlassType.body)]), top: 18)
      else if (list.length == 1)
        _page(
          _Beside(
            picture: _Tile(last, dated: false),
            children: [
              Text(_date(context, last), style: GlassType.cardTitle),
              if (_kg(context, last) case final kg?) Text(kg, style: GlassType.strong(15)),
              const SizedBox(height: 10),
              Text('ev.photo.one'.tr(), style: GlassType.body),
            ],
          ),
          top: 18,
        )
      else
        _page(_Pair(before: list.last, after: last), top: 18),
      if (last != null) _page(_NextTime(last.at), top: 14),
      if (list.length > 1) ...[GlassSection('ev.photo.all'.tr()), _page(PhotoGrid(photos: list, tile: _Tile.new))],
      _page(const _Privacy(), top: 24),
      _page(EvTextButton('ev.photo.deleteAll'.tr(), color: EvenlyColors.danger, onPressed: () => _deleteAll(mine.length)), top: 6),
    ];
  }
}

/// Uygulamanın kendi fotoğraflarından o duruşu gösteren örnek.
class PosePicture extends StatelessWidget {
  final PhotoPose pose;
  final double radius;
  const PosePicture(this.pose, {super.key, this.radius = 18});

  /// Hareket, kaçıncı kare ve kişinin yatay yeri (3:4 kırpma ortalansın diye).
  static const _from = {PhotoPose.front: ('step_jack', 1, -0.12), PhotoPose.side: ('squat', 1, 0.0), PhotoPose.back: ('scapular_retraction', 0, 0.02)};

  @override
  Widget build(BuildContext context) {
    final (id, frame, x) = _from[pose]!;
    final path = EvenlyAssets.exerciseFrames(id).elementAtOrNull(frame);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: path == null
              ? const ColoredBox(color: GlassColors.photoBody)
              // Gri stüdyo, ekranın yeşiline yaklaşsın diye hafifçe koyulur.
              : Image.asset(path, fit: BoxFit.cover, alignment: Alignment(x, 0), color: const Color(0x33142A1F), colorBlendMode: BlendMode.srcATop),
        ),
      ),
    );
  }
}

/// 3:4 fotoğraf. Dosya okunamazsa boş yüzey kalır, ekran bozulmaz.
class PhotoImage extends StatelessWidget {
  final ProgressPhoto photo;

  /// Ekrandaki genişliği (dp); dosya bellekte gerektiği kadar açılır.
  final double width;
  const PhotoImage(this.photo, {super.key, required this.width});

  @override
  Widget build(BuildContext context) {
    final file = ProgressPhotos.instance.fileOf(photo);
    const blank = ColoredBox(color: GlassColors.photoBody);
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: file == null
          ? blank
          : Image.file(
              file,
              fit: BoxFit.cover,
              cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round().clamp(1, 1200),
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => blank,
            ),
    );
  }
}

/// Dokununca büyüyen tek fotoğraf; [dated] ise altında günü yazar.
class _Tile extends StatelessWidget {
  final ProgressPhoto photo;
  final bool dated;
  const _Tile(this.photo, {this.dated = true});

  @override
  Widget build(BuildContext context) {
    void open() => Navigator.of(context).push(EvPageRoute(builder: (_) => PhotoViewScreen(photo)));
    return Semantics(
      button: true,
      label: _label(context, photo),
      excludeSemantics: true,
      onTap: open,
      child: EvPressable(
        child: GestureDetector(
          onTap: open,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(builder: (context, c) => ClipRRect(borderRadius: BorderRadius.circular(16), child: PhotoImage(photo, width: c.maxWidth))),
              if (dated) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_date(context, photo), style: GlassType.soft, textAlign: TextAlign.center)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Solda dar bir fotoğraf, sağda yazı; dar yerde yazı alta iner.
class _Beside extends StatelessWidget {
  final Widget picture;
  final List<Widget> children;
  const _Beside({required this.picture, required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
      final image = SizedBox(width: c.maxWidth * 0.46, child: picture);
      return glassRoomy(context, c.maxWidth, 300)
          ? Row(children: [image, const SizedBox(width: 18), Expanded(child: text)])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [image, const SizedBox(height: 14), text]);
    },
  );
}

/// İlk ve son hali yan yana; dokununca kaydırarak karşılaştırma açılır.
class _Pair extends StatelessWidget {
  final ProgressPhoto before, after;
  const _Pair({required this.before, required this.after});

  @override
  Widget build(BuildContext context) {
    void open() => Navigator.of(context).push(EvPageRoute(builder: (_) => PhotoCompareScreen(pose: after.pose)));
    Widget side(ProgressPhoto p) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(builder: (context, c) => ClipRRect(borderRadius: BorderRadius.circular(16), child: PhotoImage(p, width: c.maxWidth))),
        const SizedBox(height: 8),
        Text(_date(context, p), style: GlassType.strong(15), textAlign: TextAlign.center),
        if (_kg(context, p) case final kg?) Text(kg, style: GlassType.soft, textAlign: TextAlign.center),
      ],
    );
    final between = _between(context, before, after);
    return Semantics(
      button: true,
      label: [_label(context, before), _label(context, after), if (between.isNotEmpty) between, 'ev.photo.compare'.tr()].join('. '),
      excludeSemantics: true,
      onTap: open,
      child: GlassPanel(
        padding: const EdgeInsets.all(12),
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: side(before)), const SizedBox(width: 10), Expanded(child: side(after))]),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 12, 2, 4),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [
                  if (between.isNotEmpty) Text(between, style: GlassType.strong(15)),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Text('ev.photo.compare'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.mintText))),
                      const Icon(Icons.chevron_right_rounded, size: 20, color: GlassColors.mintText),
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

class _NextTime extends StatelessWidget {
  final DateTime last;
  const _NextTime(this.last);

  @override
  Widget build(BuildContext context) {
    final next = last.add(ProgressPhotos.every), due = !next.isAfter(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          due ? 'ev.photo.nextNow'.tr() : 'ev.photo.next'.tr(args: [evDay(next, context.locale.toString())]),
          style: GlassType.strong(15).copyWith(color: due ? GlassColors.amber : null),
        ),
        const SizedBox(height: 2),
        Text('ev.photo.nextNote'.tr(), style: GlassType.soft),
      ],
    );
  }
}

/// Fotoğrafların nerede durduğu ve nasıl kaybolacağı; her zaman görünür.
class _Privacy extends StatelessWidget {
  const _Privacy();

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ev.photo.privacyTitle'.tr(), style: GlassType.strong(16)),
        const SizedBox(height: 4),
        Text('ev.photo.privacyBody'.tr(), style: GlassType.soft.copyWith(height: 1.45)),
      ],
    ),
  );
}

/// Üç sütunlu fotoğraf ızgarası (büyük yazıda iki).
class PhotoGrid extends StatelessWidget {
  final List<ProgressPhoto> photos;
  final Widget Function(ProgressPhoto) tile;
  const PhotoGrid({super.key, required this.photos, required this.tile});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = glassRoomy(context, c.maxWidth, 270) ? 3 : 2;
      return Wrap(
        spacing: 10,
        runSpacing: 14,
        children: [for (final p in photos) SizedBox(key: ValueKey(p.id), width: (c.maxWidth - 10 * (cols - 1)) / cols, child: tile(p))],
      );
    },
  );
}

/// Tek fotoğraf: yakınlaştırma ve silme.
class PhotoViewScreen extends StatelessWidget {
  final ProgressPhoto photo;
  const PhotoViewScreen(this.photo, {super.key});

  Future<void> _delete(BuildContext context) async {
    final ok = await showEvConfirm(context, title: 'ev.photo.deleteTitle'.tr(), body: 'ev.photo.deleteBody'.tr(), action: 'ev.photo.delete'.tr(), danger: true);
    if (ok != true || !context.mounted) return;
    Navigator.of(context).pop();
    await ProgressPhotos.instance.remove(photo);
  }

  @override
  Widget build(BuildContext context) => EvPage(
    title: _date(context, photo),
    actions: [
      IconButton(tooltip: 'ev.photo.delete'.tr(), onPressed: () => _delete(context), icon: const Icon(Icons.delete_outline_rounded, color: EvenlyColors.text)),
    ],
    child: Padding(
      padding: EdgeInsets.fromLTRB(GlassSpace.page, 8, GlassSpace.page, 20 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: InteractiveViewer(
                  maxScale: 4,
                  child: LayoutBuilder(
                    // Yakınlaştırınca bulanıklaşmasın diye iki kat ayrıntıyla açılır.
                    builder: (context, c) => Semantics(image: true, label: _label(context, photo), child: PhotoImage(photo, width: c.maxWidth * 2)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ExcludeSemantics(child: Text([poseName(photo.pose), if (_kg(context, photo) case final kg?) kg].join(' · '), style: GlassType.strong(16))),
        ],
      ),
    ),
  );
}

/// Aynı duruşun iki fotoğrafı üst üste; çizgi sağa sola kaydırılır.
class PhotoCompareScreen extends StatefulWidget {
  final PhotoPose pose;
  const PhotoCompareScreen({super.key, required this.pose});

  @override
  State<PhotoCompareScreen> createState() => _PhotoCompareScreenState();
}

class _PhotoCompareScreenState extends State<PhotoCompareScreen> {
  late final List<ProgressPhoto> _list = ProgressPhotos.instance.of(widget.pose);
  late ProgressPhoto _left = _list.last, _right = _list.first;
  double _split = 0.5;

  Future<void> _pick(bool left) async {
    final other = left ? _right : _left, now = left ? _left : _right;
    final p = await showEvSheet<ProgressPhoto>(
      context,
      title: (left ? 'ev.photo.pickLeft' : 'ev.photo.pickRight').tr(),
      builder: (c) => SingleChildScrollView(
        child: PhotoGrid(
          photos: _list.where((e) => e.id != other.id).toList(),
          tile: (e) => Semantics(
            button: true,
            selected: e.id == now.id,
            label: _label(context, e),
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () => Navigator.of(c).pop(e),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: e.id == now.id ? Border.all(color: GlassColors.mint, width: 3) : null),
                    child: ClipRRect(borderRadius: BorderRadius.circular(14), child: PhotoImage(e, width: 140)),
                  ),
                  const SizedBox(height: 6),
                  Text(_date(context, e), style: GlassType.soft, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (p != null && mounted) setState(() => left ? _left = p : _right = p);
  }

  @override
  Widget build(BuildContext context) {
    final between = _between(context, _left, _right);
    return EvPage(
      title: '${'ev.photo.compare'.tr()} · ${poseName(widget.pose)}',
      child: Padding(
        padding: EdgeInsets.fromLTRB(GlassSpace.page, 4, GlassSpace.page, 16 + MediaQuery.paddingOf(context).bottom),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(child: AspectRatio(aspectRatio: 3 / 4, child: _slider())),
            if (between.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 14), child: Text(between, style: GlassType.strong(17), textAlign: TextAlign.center)),
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [Expanded(child: _pickButton(true)), const SizedBox(width: 10), Expanded(child: _pickButton(false))],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pickButton(bool left) {
    final p = left ? _left : _right, kg = _kg(context, p);
    return Semantics(
      button: true,
      label: '${(left ? 'ev.photo.pickLeft' : 'ev.photo.pickRight').tr()}: ${_label(context, p)}',
      excludeSemantics: true,
      onTap: () => _pick(left),
      child: GlassPanel(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        radius: 18,
        shadow: false,
        onTap: () => _pick(left),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(_date(context, p), style: GlassType.strong(15)), if (kg != null) Text(kg, style: GlassType.soft)],
              ),
            ),
            const Icon(Icons.unfold_more_rounded, size: 20, color: GlassColors.textSoft),
          ],
        ),
      ),
    );
  }

  Widget _slider() => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth, x = w * _split;
      void to(double dx) => setState(() => _split = (dx / w).clamp(0.0, 1.0));
      void step(double by) => setState(() => _split = (_split + by).clamp(0.0, 1.0));
      return Semantics(
        slider: true,
        label: '${_label(context, _left)}. ${_label(context, _right)}. ${'ev.photo.slideHint'.tr()}',
        value: '${(_split * 100).round()}%',
        increasedValue: '${((_split + 0.1).clamp(0, 1) * 100).round()}%',
        decreasedValue: '${((_split - 0.1).clamp(0, 1) * 100).round()}%',
        onIncrease: () => step(0.1),
        onDecrease: () => step(-0.1),
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => to(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => to(d.localPosition.dx),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                PhotoImage(_right, width: w),
                ClipRect(clipper: _LeftPart(_split), child: PhotoImage(_left, width: w)),
                Positioned(left: x - 1, top: 0, bottom: 0, width: 2, child: const ColoredBox(color: Color(0xF2FFFFFF))),
                Positioned(
                  left: x - 22,
                  bottom: 24,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xF2FFFFFF), boxShadow: [BoxShadow(color: Color(0x59000000), blurRadius: 10)]),
                    child: const Icon(Icons.code_rounded, color: GlassColors.onMint, size: 24),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _LeftPart extends CustomClipper<Rect> {
  final double part;
  const _LeftPart(this.part);
  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * part, size.height);
  @override
  bool shouldReclip(_LeftPart old) => old.part != part;
}
