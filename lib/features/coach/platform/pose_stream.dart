import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../engine/pose_frame.dart';

/// Native kamera durumu mesajları (önizleme boyutu, döndürme, performans).
sealed class PoseStreamEvent {
  const PoseStreamEvent();
}

class PoseFrameEvent extends PoseStreamEvent {
  /// null → bu karede kimse bulunamadı.
  final PoseFrame? frame;
  final int timestampMs;
  const PoseFrameEvent(this.frame, this.timestampMs);
}

class PreviewInfoEvent extends PoseStreamEvent {
  final int width;
  final int height;
  final int rotation;
  const PreviewInfoEvent(this.width, this.height, this.rotation);
}

class TransformEvent extends PoseStreamEvent {
  final int rotation;
  const TransformEvent(this.rotation);
}

/// Cihazda ölçülen ham performans (yalnızca geliştirici bilgisi;
/// doğrulanmış bir FPS iddiası değildir).
class StatsEvent extends PoseStreamEvent {
  final double fps;
  final double inferenceMs;
  const StatsEvent(this.fps, this.inferenceMs);
}

class PoseStreamStart {
  final int textureId;
  final bool front;
  const PoseStreamStart(this.textureId, this.front);
}

/// Native kamera + poz algılayıcıya Dart tarafı arayüz. Test edilebilmesi için
/// soyut; gerçek uygulama [MethodChannelPoseSource].
abstract class PoseSource {
  Stream<PoseStreamEvent> get events;
  Future<PoseStreamStart> start({bool front = true, bool accurate = false});
  Future<void> stop();
}

/// Native kanal sözleşmesi, Kotlin `EvenlyPoseCamera` ile birebir aynı.
class MethodChannelPoseSource implements PoseSource {
  static const method = MethodChannel('com.breathflow.app/evenly_pose');
  static const frames = EventChannel('com.breathflow.app/evenly_pose_frames');

  Stream<PoseStreamEvent>? _events;

  @override
  Stream<PoseStreamEvent> get events => _events ??= frames.receiveBroadcastStream().map(parseEvent).where((e) => e != null).cast<PoseStreamEvent>();

  @override
  Future<PoseStreamStart> start({bool front = true, bool accurate = false}) async {
    final r = await method.invokeMapMethod<String, dynamic>('start', {'lens': front ? 'front' : 'back', 'accurate': accurate});
    if (r == null || r['textureId'] == null) throw PlatformException(code: 'CAMERA_START', message: 'no texture');
    return PoseStreamStart((r['textureId'] as num).toInt(), r['front'] as bool? ?? front);
  }

  @override
  Future<void> stop() async {
    try {
      await method.invokeMethod('stop');
    } on MissingPluginException {
      // platform desteklemiyor
    }
  }

  /// Kanal mesajını çözümler. Bozuk kareler sessizce atlanır (motor bunu
  /// kare kaybı olarak ele alır); sürüm uyuşmazlığı debug'da yüksek sesle bildirilir.
  @visibleForTesting
  static PoseStreamEvent? parseEvent(dynamic raw) {
    if (raw is Float64List) {
      try {
        final f = PoseFrame.decode(raw);
        final t = raw.length > 1 ? raw[1].toInt() : 0;
        return PoseFrameEvent(f, t);
      } on FormatException catch (e) {
        debugPrint('pose frame rejected: $e');
        return null;
      }
    }
    if (raw is Map) {
      num n(String k) => (raw[k] as num?) ?? 0;
      switch (raw['type']) {
        case 'preview':
          return PreviewInfoEvent(n('width').toInt(), n('height').toInt(), n('rotation').toInt());
        case 'transform':
          return TransformEvent(n('rotation').toInt());
        case 'stats':
          return StatsEvent(n('fps').toDouble(), n('inferenceMs').toDouble());
      }
    }
    return null;
  }
}
