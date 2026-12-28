import 'dart:async';

import 'package:breathe_flow/evenly/access/body_v2_access.dart';

/// Testler mağaza sürümünün gördüğünü denetler; yeni Body'yi ve ortak yükü sınayan test kendisi açar.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  BodyV2Access.debugOverride = false;
  SharedLoad.debugOverride = false;
  await testMain();
}
