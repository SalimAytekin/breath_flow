import 'package:breathe_flow/evenly/access/body_v2_access.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mağaza sürümünün koşulu: `flutter test --dart-define=dart.vm.product=true test/evenly/release_access_test.dart`
void main() {
  const store = bool.fromEnvironment('dart.vm.product') || bool.fromEnvironment('dart.vm.profile');

  test('yeni Body, ortak yük, odak bölgesi ve dönen vücut her derlemede açık (K-67)', () {
    expect((BodyV2Access.on, SharedLoad.on, FocusAccess.on), (true, true, true));
  });

  test('kurulan seans mağaza sürümünde öbür antrenmanlar gibi hak harcar', () {
    expect(BodyV2Access.spends(made: true), store);
    expect(BodyV2Access.spends(made: false), isTrue);
  });
}
