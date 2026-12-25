import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Gelişim fotoğrafının kamerası. Koç kamerasından ayrıdır: poz algılama yok.
/// Native: EvenlyPhotoCamera.kt / EvenlyPhotoCamera.swift.
class PhotoCamera {
  const PhotoCamera();

  static const _channel = MethodChannel('com.breathflow.app/evenly_photo');
  static const _viewType = 'com.breathflow.app/evenly_photo_preview';

  static bool get supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Açılan kameranın ön kamera olup olmadığı; açılamazsa null.
  Future<bool?> start({required bool front}) async {
    try {
      final r = await _channel.invokeMapMethod<String, dynamic>('start', {'lens': front ? 'front' : 'back'});
      return r?['front'] as bool? ?? front;
    } catch (e) {
      if (kDebugMode) debugPrint('PhotoCamera start: $e');
      return null;
    }
  }

  /// Dik, aynasız, 3:4 JPEG'i [path]'e yazar.
  Future<bool> capture(String path) async {
    try {
      return await _channel.invokeMethod<bool>('capture', {'path': path}).timeout(const Duration(seconds: 10)) ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('PhotoCamera capture: $e');
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _channel.invokeMethod('stop');
    } catch (_) {}
  }

  /// Canlı görüntü; ön kamerada ayna gibidir. [onReady]: görünüm hazır, kamera açılabilir.
  Widget preview(BuildContext context, VoidCallback onReady) =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? UiKitView(viewType: _viewType, layoutDirection: Directionality.of(context), creationParamsCodec: const StandardMessageCodec(), onPlatformViewCreated: (_) => onReady())
          : AndroidView(viewType: _viewType, layoutDirection: Directionality.of(context), creationParamsCodec: const StandardMessageCodec(), onPlatformViewCreated: (_) => onReady());
}
