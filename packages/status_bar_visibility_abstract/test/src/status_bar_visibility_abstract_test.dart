// packages/status_bar_visibility_abstract/test/src/status_bar_visibility_abstract_test.dart
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart';
import 'package:test/test.dart';

typedef _ApplyVisibility = Future<bool> Function({required bool isHidden});
typedef _Query = bool Function();

/// Declares exactly the members of the contract and nothing else.
///
/// Adding a member to the contract, or changing the signature of one, stops
/// this class from compiling or fails the signature test below.
class _StatusBarVisibilityMock implements StatusBarVisibilityAbstract {
  @override
  Future<bool> initialize({required bool isHidden}) =>
      throw UnimplementedError();

  @override
  Future<bool> setStatusBarVisibility({required bool isHidden}) =>
      throw UnimplementedError();

  @override
  bool isBarHidden() => throw UnimplementedError();

  @override
  bool isInitialized() => throw UnimplementedError();
}

void main() {
  group('StatusBarVisibilityAbstract', () {
    late StatusBarVisibilityAbstract statusBar;

    setUp(() => statusBar = _StatusBarVisibilityMock());

    test('initialize takes a required isHidden and resolves to a bool', () {
      expect(statusBar.initialize, isA<_ApplyVisibility>());
    });

    test(
      'setStatusBarVisibility takes a required isHidden and resolves to a bool',
      () {
        expect(statusBar.setStatusBarVisibility, isA<_ApplyVisibility>());
      },
    );

    test('isBarHidden takes nothing and returns a bool', () {
      expect(statusBar.isBarHidden, isA<_Query>());
    });

    test('isInitialized takes nothing and returns a bool', () {
      expect(statusBar.isInitialized, isA<_Query>());
    });
  });
}
