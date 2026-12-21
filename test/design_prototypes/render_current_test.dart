import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'proto_harness.dart';

/// Mevcut tasarım: gerçek TodayTab ve BodyTab, gerçek alt menüyle.
Widget currentShell(int tab, Widget child) => EvenlyShellScope(
      currentTab: tab,
      goTab: (_) {},
      openProfile: () {},
      child: Scaffold(
        backgroundColor: EvenlyColors.background,
        body: child,
        bottomNavigationBar: EvenlyNavBar(currentIndex: tab, onTap: (_) {}),
      ),
    );

void main() {
  setUpAll(protoSetUpAll);

  for (final state in ProtoState.values) {
    testWidgets('current today ${state.file}', (t) async {
      await captureBoth(t, () => currentShell(EvenlyTabs.today, const TodayTab()), state, 'current_today_${state.file}');
    });
    testWidgets('current body ${state.file}', (t) async {
      await captureBoth(t, () => currentShell(EvenlyTabs.body, const BodyTab()), state, 'current_body_${state.file}');
    });
  }
}
