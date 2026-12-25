import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';

import '../../../core/storage/device_only_store.dart';
import 'pose_stream.dart';

/// İndirilen bir poz modelinin kaynağı. Sürüm sabittir; dosya indirildikten
/// sonra boyutu ve SHA-256 özeti denetlenir.
class PoseModelFile {
  final String url;
  final int bytes;
  final String sha256;
  const PoseModelFile(this.url, this.bytes, this.sha256);
}

class PoseModelDownloadException implements Exception {
  final String message;
  const PoseModelDownloadException(this.message);
  @override
  String toString() => message;
}

/// MediaPipe model dosyaları (yalnız geliştirici menüsü): uygulamayla gelmez,
/// seçilince Google'ın model deposundan bir kez indirilir ve yedeğe girmeyen
/// cihaz klasöründe durur. İndirme isteği kullanıcı bilgisi içermez.
class PoseModelStore {
  PoseModelStore({Future<Directory?> Function()? baseDir, HttpClient Function()? client, Map<PoseModel, PoseModelFile>? files})
      : _baseDir = baseDir ?? DeviceOnlyStore.dir,
        _client = client ?? HttpClient.new,
        files = files ?? _official;

  /// Testlerde sahte depo konabilir.
  static PoseModelStore instance = PoseModelStore();

  static const _root = 'https://storage.googleapis.com/mediapipe-models/pose_landmarker';
  static const _official = {
    PoseModel.mediapipeFull: PoseModelFile(
      '$_root/pose_landmarker_full/float16/1/pose_landmarker_full.task',
      9398198,
      '5134a3aad27a58b93da0088d431f366da362b44e3ccfbe3462b3827a839011b1',
    ),
    PoseModel.mediapipeHeavy: PoseModelFile(
      '$_root/pose_landmarker_heavy/float16/1/pose_landmarker_heavy.task',
      30664242,
      '64437af838a65d18e5ba7a0d39b465540069bc8aae8308de3e318aad31fcbc7b',
    ),
  };

  final Future<Directory?> Function() _baseDir;
  final HttpClient Function() _client;
  final Map<PoseModel, PoseModelFile> files;

  /// Veri gelmeden bu kadar beklenir, sonra indirme bırakılır.
  static const stallTimeout = Duration(seconds: 30);

  Future<File?> _file(PoseModel m) async {
    final base = await _baseDir();
    return base == null ? null : File('${base.path}/pose_models/${m.id}.task');
  }

  /// İndirilmiş modelin yolu; dosya yoksa ya da yarımsa null.
  Future<String?> path(PoseModel m) async {
    final spec = files[m];
    if (spec == null) return null;
    final f = await _file(m);
    if (f == null || !f.existsSync() || f.lengthSync() != spec.bytes) return null;
    return f.path;
  }

  /// Modeli indirir ve yolunu döndürür (zaten varsa hemen). [onProgress] 0..1.
  Future<String> download(PoseModel m, {void Function(double)? onProgress}) async {
    final ready = await path(m);
    if (ready != null) return ready;
    final spec = files[m];
    final target = await _file(m);
    if (spec == null || target == null) throw const PoseModelDownloadException('Bu cihazda model saklanamıyor.');
    await target.parent.create(recursive: true);
    final part = File('${target.path}.part');
    final client = _client()..connectionTimeout = const Duration(seconds: 20);
    IOSink? out;
    try {
      final res = await (await client.getUrl(Uri.parse(spec.url))).close().timeout(stallTimeout);
      if (res.statusCode != HttpStatus.ok) throw PoseModelDownloadException('Sunucu ${res.statusCode} döndürdü.');
      out = part.openWrite();
      var got = 0;
      await for (final chunk in res.timeout(stallTimeout)) {
        out.add(chunk);
        got += chunk.length;
        if (got > spec.bytes) throw const PoseModelDownloadException('Dosya beklenenden büyük.');
        onProgress?.call(got / spec.bytes);
      }
      await out.close();
      out = null;
      final digest = await sha256.bind(part.openRead()).first;
      if (got != spec.bytes || '$digest' != spec.sha256) throw const PoseModelDownloadException('Dosya eksik ya da bozuk indi.');
      await part.rename(target.path);
      return target.path;
    } on PoseModelDownloadException {
      rethrow;
    } catch (_) {
      throw const PoseModelDownloadException('İnternet bağlantısı kurulamadı ya da koptu.');
    } finally {
      try {
        await out?.close();
      } catch (_) {}
      client.close(force: true);
      if (part.existsSync()) {
        try {
          part.deleteSync();
        } catch (_) {}
      }
    }
  }
}
