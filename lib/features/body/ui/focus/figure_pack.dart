import 'dart:async';
import 'dart:convert';
import 'dart:io' show zlib;
import 'dart:typed_data' show Uint32List;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../evenly/assets/evenly_assets.dart';
import '../../domain/body_models.dart' show FigureKind;
import 'figure_zone.dart';

/// Bir açının bölge haritası: her nokta hangi bölgeye düşüyor.
class RegionMap {
  final int width, height;

  /// 0 boş, 1–12 [FigurePart] sırası + 1, 13 bölgesi olmayan vücut (baş, el, ayak).
  /// Kıyafetin üstündeki noktada [cloth] de eklidir.
  final Uint8List ids;
  RegionMap(this.width, this.height, this.ids);

  static const body = 13, cloth = 16;

  FigurePart? partOf(int id) => switch (id & ~cloth) {
    final n when n >= 1 && n <= FigurePart.values.length => FigurePart.values[n - 1],
    _ => null,
  };

  /// Bu açıda görünür bir kısmı kıyafetin altında kalan parçalar; kenardan taşan birkaç nokta sayılmaz.
  late final Set<FigurePart> clothed = _clothed();

  Set<FigurePart> _clothed() {
    final n = Uint32List(2 * cloth);
    for (final id in ids) {
      n[id]++;
    }
    return {
      for (final r in FigurePart.values)
        if (n[r.index + 1 + cloth] * 25 > n[r.index + 1]) r,
    };
  }

  /// [x], [y] figür karesinde 0–1. Boşluğa düşen dokunuş en yakındaki bölgeyi bulur.
  FigurePart? hit(double x, double y, {double reach = 0.05}) {
    final cx = (x * width).floor(), cy = (y * height).floor(), r = (reach * width).ceil();
    FigurePart? best;
    var near = r * r + 1;
    for (var dy = -r; dy <= r; dy++) {
      final row = cy + dy;
      if (row < 0 || row >= height) continue;
      for (var dx = -r; dx <= r; dx++) {
        final col = cx + dx, d = dx * dx + dy * dy;
        if (col < 0 || col >= width || d >= near) continue;
        if (partOf(ids[row * width + col]) case final part?) {
          best = part;
          near = d;
        }
      }
    }
    return best;
  }

  /// Bölgenin etikete bakan yarısındaki ortası (0–1) ve vücudun ne kadarını kapladığı.
  ({double x, double y, double share})? spot(FigureZone zone, {required bool left}) {
    if (_body == 0) return null;
    final all = _Sum.of(_all, zone);
    if (all.n == 0) return null;
    // Bölge yalnız karşı yarıdaysa (yandan görünüş) tamamının ortası alınır.
    final half = _Sum.of(left ? _left : _right, zone), s = half.n * 4 >= all.n ? half : all;
    return (x: (s.x / s.n + 0.5) / width, y: (s.y / s.n + 0.5) / height, share: all.n / _body);
  }

  late final _all = List.generate(body + 1, (_) => _Sum()), _left = List.generate(body + 1, (_) => _Sum()), _right = List.generate(body + 1, (_) => _Sum());
  late final int _body = _measure();

  int _measure() {
    var n = 0, sum = 0;
    for (var i = 0; i < ids.length; i++) {
      if (ids[i] == 0) continue;
      n++;
      sum += i % width;
    }
    final mid = n == 0 ? width / 2 : sum / n;
    for (var y = 0, i = 0; y < height; y++) {
      for (var x = 0; x < width; x++, i++) {
        final id = ids[i] & ~cloth;
        if (id == 0 || id == body) continue;
        _all[id].add(x, y);
        (x <= mid ? _left : _right)[id].add(x, y);
      }
    }
    return n;
  }
}

class _Sum {
  int n = 0, x = 0, y = 0;
  _Sum();

  factory _Sum.of(List<_Sum> by, FigureZone zone) {
    final s = _Sum();
    for (final p in zone.parts) {
      final o = by[p.index + 1];
      s
        ..n += o.n
        ..x += o.x
        ..y += o.y;
    }
    return s;
  }

  void add(int px, int py) {
    n++;
    x += px;
    y += py;
  }
}

/// Dönen figürün resimleri tek dosyada: 5 derecede bir kare, 30 derecede bir net kare ve her
/// karenin bölge haritası. Hepsi birden açılmaz; bakılan açının çevresi açılır, uzaktakiler bırakılır.
/// Dosyayı `docs/design/odak/figur/paketle.py` üretir.
class FigurePack {
  final int step;
  final List<Uint8List> _frames, _sharp, _maps;
  final int _mapW, _mapH;
  FigurePack._(this.step, this._frames, this._sharp, this._maps, this._mapW, this._mapH);

  int get count => _frames.length;
  int get sharpStep => 360 ~/ _sharp.length;

  static final _open = <FigureKind, FigurePack>{};

  /// Daha önce açıldıysa hemen verir; dosya iki kez okunmaz.
  static FigurePack? ready(FigureKind kind) => _open[kind];
  static Future<FigurePack> of(FigureKind kind) async =>
      _open[kind] ??= await load(switch (kind) { FigureKind.woman => EvenlyAssets.focusWoman, FigureKind.man => EvenlyAssets.focusMan });

  static Future<FigurePack> load(String asset, {AssetBundle? bundle}) async => parse(await (bundle ?? rootBundle).load(asset));

  @visibleForTesting
  static FigurePack parse(ByteData data) {
    final size = data.getUint32(0, Endian.little);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final head = jsonDecode(utf8.decode(Uint8List.sublistView(bytes, 4, 4 + size))) as Map<String, dynamic>;
    var at = 4 + size;
    List<Uint8List> read(String key) => [
      for (final n in (head[key] as List).cast<int>()) Uint8List.sublistView(bytes, at, at += n),
    ];
    final frames = read('frames'), sharp = read('sharp'), maps = read('maps');
    return FigurePack._(head['step'] as int, frames, sharp, maps, head['mapWidth'] as int, head['mapHeight'] as int);
  }

  /// En yakın karenin sırası; [degrees] herhangi bir sayı olabilir.
  int indexOf(double degrees) => (degrees / step).round() % count;

  final _mapCache = <int, RegionMap>{};
  RegionMap mapAt(int index) => _mapCache[index] ??= RegionMap(_mapW, _mapH, Uint8List.fromList(zlib.decode(_maps[index])));

  Future<ui.Image> decodeFrame(int index) => _decode(_frames[index]);
  Future<ui.Image> decodeSharp(int index) => _decode(_sharp[index]);

  static Future<ui.Image> _decode(Uint8List b) async {
    final c = await ui.instantiateImageCodec(b);
    final f = await c.getNextFrame();
    c.dispose();
    return f.image;
  }

  /// Aydınlanan parçaların beyaz, gerisinin saydam olduğu küçük resim. [on]: parça → ışığı (0–1);
  /// [cloth] ile yalnız kıyafetin üstü.
  Future<ui.Image> mask(int index, Map<FigurePart, double> on, {bool cloth = false}) {
    final m = mapAt(index), px = Uint32List(m.ids.length);
    final color = Uint32List(2 * RegionMap.cloth);
    for (final MapEntry(key: p, value: v) in on.entries) {
      // Dört kanal da aynı: beyaz, ışığı kadar saydam.
      final c = (v.clamp(0.0, 1.0) * 255).round() * 0x01010101;
      color[p.index + 1 + RegionMap.cloth] = c;
      if (!cloth) color[p.index + 1] = c;
    }
    for (var i = 0; i < px.length; i++) {
      px[i] = color[m.ids[i]];
    }
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(px.buffer.asUint8List(), m.width, m.height, ui.PixelFormat.rgba8888, done.complete);
    return done.future;
  }
}

/// Açılan resimleri tutan küçük depo: en uzun süredir bakılmayan bırakılır.
class ImageStore<K> {
  final int keep;
  final Future<ui.Image> Function(K) open;
  final VoidCallback onReady;
  ImageStore({required this.keep, required this.open, required this.onReady});

  final _ready = <K, ui.Image>{};
  final _busy = <K>{};
  bool _closed = false;

  /// Hazırsa resmi verir; değilse açmaya başlar.
  ui.Image? operator [](K key) {
    final img = _ready.remove(key);
    if (img != null) return _ready[key] = img;
    _open(key);
    return null;
  }

  ui.Image? peek(K key) => _ready[key];

  Future<void> _open(K key) async {
    if (_closed || !_busy.add(key)) return;
    try {
      final img = await open(key);
      if (_closed) return img.dispose();
      _ready[key] = img;
      while (_ready.length > keep) {
        _ready.remove(_ready.keys.first)!.dispose();
      }
      onReady();
    } catch (e) {
      if (kDebugMode) debugPrint('figure: $e');
    } finally {
      _busy.remove(key);
    }
  }

  void close() {
    _closed = true;
    for (final i in _ready.values) {
      i.dispose();
    }
    _ready.clear();
  }
}
