import 'dart:async';

import 'package:breathe_flow/evenly/access/body_v2_access.dart';

/// Testler mağaza sürümünün gördüğü ekranları denetler; yeni Body'yi sınayan test kendisi açar.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  BodyV2Access.debugOverride = false;
  await testMain();
}
