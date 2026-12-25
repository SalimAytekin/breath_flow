import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../application/coach_telemetry.dart';
import '../engine/pose_frame.dart';
import 'pose_model_store.dart';

/// Native kamera durumu mesajları (önizleme boyutu, döndürme, performans).
sealed class PoseStreamEvent {
  const PoseStreamEvent();
}

class PoseFrameEvent extends PoseStreamEvent {
  /// null → bu karede kimse bulunamadı.
  final PoseFrame? frame;
  final int timestampMs;

  /// Native'den gelen ham dizi (landmark kaydı için; z dahil).
  final Float64List? raw;
  const PoseFrameEvent(this.frame, this.timestampMs, [this.raw]);
}

/// Kamera oturumu durumu (iOS kesintileri, arka plan, çalışma hatası).
/// `interrupted`, `resumed`, `error`, `restarted`.
class CameraStateEvent extends PoseStreamEvent {
  final String state;
  final String? reason;
  const CameraStateEvent(this.state, [this.reason]);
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

  /// Native tarafın gerçekten açtığı model (eski native sürümde bilinmez).
  final PoseModel? model;
  const PoseStreamStart(this.textureId, this.front, [this.model]);
}

/// Poz algılama modeli. Sağlayıcı (provider) ile [MovementAnalyzer]
/// birbirinden bağımsızdır: her sağlayıcı aynı 33 noktalık anatomik
/// [PoseFrame] üretir, egzersiz algoritmaları değişmez.
///
/// Varsayılan ML Kit Base. Diğerleri yalnız geliştirici menüsünden seçilir.
/// MediaPipe Pose Landmarker aynı BlazePose 33 nokta düzenini verir; model
/// dosyası uygulamada değildir, seçilince bir kez indirilir ([PoseModelStore],
/// bkz. docs/coach/POSE_MODELS.md).
enum PoseModel {
  mlkitBase('mlkit', 'base', 'ML Kit Base'),
  mlkitAccurate('mlkit', 'accurate', 'ML Kit Accurate'),
  mediapipeFull('mediapipe', 'full', 'MediaPipe Full'),
  mediapipeHeavy('mediapipe', 'heavy', 'MediaPipe Heavy');

  final String provider;
  final String model;
  final String label;
  const PoseModel(this.provider, this.model, this.label);

  bool get isMediaPipe => provider == 'mediapipe';

  String get id => '$provider-$model';
  static PoseModel byId(String? id) => values.firstWhere((m) => m.id == id, orElse: () => mlkitBase);
}

/// Native kamera + poz algılayıcıya Dart tarafı arayüz (poz sağlayıcı).
/// Test edilebilmesi için soyut; gerçek uygulama [MethodChannelPoseSource].
abstract class PoseSource {
  Stream<PoseStreamEvent> get events;
  Future<PoseStreamStart> start({bool front = true, PoseModel model = PoseModel.mlkitBase});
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
  Future<PoseStreamStart> start({bool front = true, PoseModel model = PoseModel.mlkitBase}) async {
    // MediaPipe dosyası yoksa (indirilmedi, silindi) ML Kit Base açılır; hangi
    // modelin çalıştığı sonuçta bildirilir.
    final file = model.isMediaPipe ? await PoseModelStore.instance.path(model) : null;
    final r = await method.invokeMapMethod<String, dynamic>('start', {
      'lens': front ? 'front' : 'back',
      'accurate': model == PoseModel.mlkitAccurate,
      if (file != null) 'mediapipe': file,
    });
    if (r == null || r['textureId'] == null) throw PlatformException(code: 'CAMERA_START', message: 'no texture');
    final acc = r['accurate'];
    final used = r['mediapipe'] == true ? model : (acc is bool ? (acc ? PoseModel.mlkitAccurate : PoseModel.mlkitBase) : null);
    return PoseStreamStart((r['textureId'] as num).toInt(), r['front'] as bool? ?? front, used);
  }

  /// Bir dosyayı sistem paylaşım ekranıyla dışa aktarır (iOS: paylaşım
  /// sayfası). Desteklenmiyorsa false.
  static Future<bool> shareFile(String path) async {
    try {
      return await method.invokeMethod<bool>('shareFile', {'path': path}) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await method.invokeMethod('stop');
    } on MissingPluginException {
      // platform desteklemiyor
    }
  }

  static bool _decodeErrorReported = false;

  /// Kanal mesajını çözümler. Bozuk kareler sessizce atlanır (motor bunu
  /// kare kaybı olarak ele alır); sürüm uyuşmazlığı debug'da yüksek sesle bildirilir.
  @visibleForTesting
  static PoseStreamEvent? parseEvent(dynamic raw) {
    if (raw is Float64List) {
      try {
        final f = PoseFrame.decode(raw);
        final t = raw.length > 1 ? raw[1].toInt() : 0;
        return PoseFrameEvent(f, t, raw);
      } on FormatException catch (e, st) {
        debugPrint('pose frame rejected: $e');
        if (!_decodeErrorReported) {
          // Çözülemeyen kare: native/Dart sürüm uyumsuzluğu işareti. Bir kez.
          _decodeErrorReported = true;
          CoachTelemetry.error(e, st, 'pose_decode');
        }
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
        case 'camera':
          return CameraStateEvent('${raw['state']}', raw['reason'] as String?);
      }
    }
    return null;
  }
}
