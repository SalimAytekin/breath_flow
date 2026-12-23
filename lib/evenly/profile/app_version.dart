import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../constants/app_strings.dart';

/// Kurulu uygulamanın gerçek sürümü ("Versiyon x.y.z"). Okunamazsa boş kalır.
abstract final class AppVersion {
  static final _version = ValueNotifier<String?>(null);
  static bool _asked = false;

  static Future<void> _load() async {
    if (_asked) return;
    _asked = true;
    try {
      final v = (await PackageInfo.fromPlatform()).version;
      if (v.isNotEmpty) _version.value = v;
    } catch (_) {
      _asked = false; // sonraki açılışta yeniden denenir
    }
  }

  static Widget builder(Widget Function(String? text) build) {
    _load();
    return ValueListenableBuilder<String?>(valueListenable: _version, builder: (_, v, __) => build(v == null ? null : AppStrings.version(v)));
  }
}
