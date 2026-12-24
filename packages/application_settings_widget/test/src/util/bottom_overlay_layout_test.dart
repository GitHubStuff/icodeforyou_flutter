// packages/application_settings_widget/test/src/util/bottom_overlay_layout_test.dart
import 'package:application_settings_widget/src/util/bottom_overlay_layout.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const Key _bodyKey = ValueKey<String>('body');
const Key _overlayKey = ValueKey<String>('overlay');

final Finder _body = find.byKey(_bodyKey);
final Finder _overlay = find.byKey(_overlayKey);

Widget _bodyOf(BuildContext context, double overlayHeight) {
  return const SizedBox.expand(key: _bodyKey);
}

/// An overlay that resizes itself, without its parent being rebuilt.
Widget _resizingOverlay(ValueNotifier<double> height) {
  return ValueListenableBuilder<double>(
    valueListenable: height,
    builder: (_, value, _) => SizedBox(key: _overlayKey, height: value),
  );
}

void main() {
  group('BottomOverlayLayout', () {
    testWidgets('fills the available space with the body', (tester) async {
      await tester.pumpWidget(
        const BottomOverlayLayout(
          overlay: SizedBox(key: _overlayKey, height: 40),
          bodyBuilder: _bodyOf,
        ),
      );

      expect(
        tester.getRect(_body),
        tester.getRect(find.byType(BottomOverlayLayout)),
      );
    });

    testWidgets('floats a full-width overlay on the bottom edge', (
      tester,
    ) async {
      await tester.pumpWidget(
        const BottomOverlayLayout(
          overlay: SizedBox(key: _overlayKey, height: 40),
          bodyBuilder: _bodyOf,
        ),
      );

      final screen = tester.getRect(find.byType(BottomOverlayLayout));
      expect(
        tester.getRect(_overlay),
        Rect.fromLTRB(
          screen.left,
          screen.bottom - 40,
          screen.right,
          screen.bottom,
        ),
      );
    });

    testWidgets('gives the body the overlay height on the first frame', (
      tester,
    ) async {
      final heights = <double>[];

      await tester.pumpWidget(
        BottomOverlayLayout(
          overlay: const SizedBox(height: 40),
          bodyBuilder: (_, overlayHeight) {
            heights.add(overlayHeight);
            return const SizedBox.expand();
          },
        ),
      );

      expect(heights, [40]);
    });

    testWidgets('rebuilds the body when the overlay resizes itself', (
      tester,
    ) async {
      final height = ValueNotifier<double>(40);
      addTearDown(height.dispose);
      final heights = <double>[];
      await tester.pumpWidget(
        BottomOverlayLayout(
          overlay: _resizingOverlay(height),
          bodyBuilder: (_, overlayHeight) {
            heights.add(overlayHeight);
            return const SizedBox.expand();
          },
        ),
      );

      height.value = 72;
      await tester.pump();

      expect(heights, [40, 72]);
    });

    testWidgets('follows an overlay replaced by its parent', (tester) async {
      for (final height in <double>[40, 72]) {
        await tester.pumpWidget(
          BottomOverlayLayout(
            overlay: SizedBox(key: _overlayKey, height: height),
            bodyBuilder: _bodyOf,
          ),
        );

        expect(tester.getSize(_overlay).height, height);
      }
    });

    testWidgets('puts the overlay in front of the body', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(
        BottomOverlayLayout(
          overlay: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps.add('overlay'),
            child: const SizedBox(key: _overlayKey, height: 40),
          ),
          bodyBuilder: (_, _) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps.add('body'),
            child: const SizedBox.expand(),
          ),
        ),
      );

      await tester.tapAt(tester.getCenter(_overlay));
      await tester.tapAt(tester.getTopLeft(_overlay) - const Offset(-10, 10));

      expect(taps, ['overlay', 'body']);
    });

    testWidgets('gives equal body constraints for equal overlay heights', (
      tester,
    ) async {
      final height = ValueNotifier<double>(40);
      addTearDown(height.dispose);
      final captured = <BoxConstraints>[];
      await tester.pumpWidget(
        BottomOverlayLayout(
          overlay: _resizingOverlay(height),
          bodyBuilder: (_, _) => LayoutBuilder(
            builder: (_, constraints) {
              captured.add(constraints);
              return const SizedBox.expand();
            },
          ),
        ),
      );

      height.value = 72;
      await tester.pump();
      height.value = 40;
      await tester.pump();

      expect(captured, hasLength(3));
      final [first, resized, restored] = captured;
      expect(restored, first);
      expect(restored.hashCode, first.hashCode);
      expect(resized, isNot(first));
    });
  });
}
