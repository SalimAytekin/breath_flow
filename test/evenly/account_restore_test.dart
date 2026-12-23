// Giriş sonrası ekran: misafir kaydı sorulur, bağlantı hatasında veri durur;
// dört dilde küçük ekranda ve büyük yazıda düğmeler ekranda kalır.
import 'package:breathe_flow/evenly/account/account_restore_screen.dart';
import 'package:breathe_flow/evenly/sync/account_sync.dart';
import 'package:breathe_flow/evenly/sync/evenly_cloud_backup.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud_store.dart';
import 'ux_harness.dart';

class _Sync extends AccountSync {
  final calls = <String>[];
  _Sync(AccountPhase p)
    : super(
        backup: EvenlyCloudBackup(
          cloud: () => FakeCloudStore(),
          progress: BodyProgress(persist: false),
          profile: BodyProfile(),
          coach: CoachHistory(persist: false),
        ),
      ) {
    phase = p;
  }
  @override
  Future<void> answerGuest({required bool keep}) async => calls.add('keep=$keep');
  @override
  Future<void> answerHealth({required bool keep}) async => calls.add('health=$keep');
  @override
  Future<void> retry() async => calls.add('retry');
}

void main() {
  setUpAll(uxSetUpAll);

  for (final l in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
    testWidgets('${l.languageCode}: soru ve hata ekranı 320 genişlikte eksiksiz', (t) async {
      for (final p in [AccountPhase.askGuest, AccountPhase.askHealth, AccountPhase.failed, AccountPhase.restoring]) {
        final s = _Sync(p);
        var out = 0;
        await pumpUx(
          t,
          MediaQuery(
            data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(1.5)),
            child: AccountRestoreScreen(account: s, onSignOut: () => out++),
          ),
          locale: l,
          size: const Size(320, 640),
        );
        expect(t.takeException(), isNull);
        for (final b in find.byType(EvButton).evaluate().toList()) {
          expect(t.getBottomLeft(find.byWidget(b.widget)).dy, lessThanOrEqualTo(640));
        }
        if (p == AccountPhase.askGuest) {
          await t.tap(find.text('ev.restore.keep'.tr()));
          await t.tap(find.text('ev.restore.drop'.tr()));
          await t.tap(find.text('ev.restore.signOut'.tr()));
          expect((s.calls.join(','), out), ('keep=true,keep=false', 1));
        }
        if (p == AccountPhase.askHealth) {
          await t.tap(find.text('ev.restore.healthKeep'.tr()));
          await t.tap(find.text('ev.restore.healthDrop'.tr()));
          expect((s.calls.join(','), out), ('health=true,health=false', 0));
        }
        if (p == AccountPhase.failed) {
          await t.tap(find.text('ev.restore.retry'.tr()));
          expect(s.calls, ['retry']);
        }
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
