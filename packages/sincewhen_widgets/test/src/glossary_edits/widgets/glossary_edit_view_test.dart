// packages/sincewhen_widgets/test/src/glossary_edits/widgets/glossary_edit_view_test.dart

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:color_grid/color_grid.dart' show ColorGrid;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sincewhen_widgets/sincewhen_widgets.dart'
    show
        GlossaryEditColorList,
        GlossaryEditColorRequest,
        GlossaryEditCubit,
        GlossaryEditInitial,
        GlossaryEditPopover,
        GlossaryEditState,
        GlossaryEditView,
        GlossaryItemCreateDialog;

class _MockGlossaryEditCubit extends MockCubit<GlossaryEditState>
    implements GlossaryEditCubit {}

void main() {
  const colorArgb = 0xFF112233;
  const timestamp = 1700000000000000;

  late GlossaryEditCubit mockCubit;

  setUp(() {
    mockCubit = _MockGlossaryEditCubit();
  });

  Widget buildSubject() {
    return MaterialApp(
      home: BlocProvider<GlossaryEditCubit>.value(
        value: mockCubit,
        child: const GlossaryEditView(),
      ),
    );
  }

  group('GlossaryEditView', () {
    testWidgets(
      'runs its constructor at runtime when given a non-const key',
      (tester) async {
        when(() => mockCubit.state).thenReturn(const GlossaryEditInitial());

        // A const instance is canonicalized at compile time, so the
        // constructor never executes and is never recorded by coverage.
        // UniqueKey cannot be const, which forces a runtime invocation.
        final key = UniqueKey();

        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider<GlossaryEditCubit>.value(
              value: mockCubit,
              child: GlossaryEditView(key: key),
            ),
          ),
        );

        expect(find.byKey(key), findsOneWidget);
        expect(
          tester.widget<GlossaryEditView>(find.byKey(key)).key,
          key,
        );
      },
    );

    testWidgets(
      'renders Load Color Grid button when state is GlossaryEditInitial and '
      'triggers requestRandomColors on press',
      (tester) async {
        when(() => mockCubit.state).thenReturn(const GlossaryEditInitial());
        when(
          () => mockCubit.requestRandomColors(count: any(named: 'count')),
        ).thenAnswer((_) async {});

        await tester.pumpWidget(buildSubject());

        final buttonFinder = find.widgetWithText(
          ElevatedButton,
          'Load Color Grid',
        );
        expect(buttonFinder, findsOneWidget);

        await tester.tap(buttonFinder);
        await tester.pump();

        verify(() => mockCubit.requestRandomColors(count: 15)).called(1);
      },
    );

    testWidgets(
      'renders CircularProgressIndicator when state is '
      'GlossaryEditColorRequest',
      (tester) async {
        when(
          () => mockCubit.state,
        ).thenReturn(const GlossaryEditColorRequest());

        await tester.pumpWidget(buildSubject());

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'renders ColorGrid when state is GlossaryEditColorList and handles '
      'refresh and color tap callbacks',
      (tester) async {
        final colors = List.generate(
          15,
          (index) => Color(0xFF000000 + index * 0x10),
        );
        when(
          () => mockCubit.state,
        ).thenReturn(GlossaryEditColorList(colors));
        when(
          () => mockCubit.requestRandomColors(count: any(named: 'count')),
        ).thenAnswer((_) async {});

        await tester.pumpWidget(buildSubject());

        final colorGridFinder = find.byType(ColorGrid);
        expect(colorGridFinder, findsOneWidget);

        final colorGridWidget = tester.widget<ColorGrid>(colorGridFinder);
        expect(colorGridWidget.colors.length, 15);
        expect(
          colorGridWidget.colors.first,
          colors.first.toARGB32(),
        );

        // Exercise onColorTapped callback
        colorGridWidget.onColorTapped(0, colors.first.toARGB32());

        // Exercise onRefreshRequested callback
        colorGridWidget.onRefreshRequested();
        verify(() => mockCubit.requestRandomColors(count: 15)).called(1);
      },
    );

    testWidgets(
      'renders an empty fallback and shows no dialog when the initial '
      'state is GlossaryEditPopover',
      (tester) async {
        when(
          () => mockCubit.state,
        ).thenReturn(const GlossaryEditPopover(colorArgb, timestamp));

        await tester.pumpWidget(buildSubject());

        expect(find.byType(ElevatedButton), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byType(ColorGrid), findsNothing);
        expect(find.byType(GlossaryItemCreateDialog), findsNothing);
      },
    );

    testWidgets(
      'shows GlossaryItemCreateDialog when GlossaryEditPopover is emitted, '
      'keeps the underlying view, and calls editComplete with null on Cancel',
      (tester) async {
        final controller = StreamController<GlossaryEditState>();
        addTearDown(controller.close);

        whenListen(
          mockCubit,
          controller.stream,
          initialState: const GlossaryEditInitial(),
        );
        when(
          () => mockCubit.editComplete(
            glossaryItem: any(named: 'glossaryItem'),
          ),
        ).thenAnswer((_) async {});

        await tester.pumpWidget(buildSubject());

        controller.add(const GlossaryEditPopover(colorArgb, timestamp));
        await tester.pumpAndSettle();

        // The listener opened the dialog with the state's values.
        final dialogFinder = find.byType(GlossaryItemCreateDialog);
        expect(dialogFinder, findsOneWidget);

        final dialog = tester.widget<GlossaryItemCreateDialog>(dialogFinder);
        expect(dialog.colorArgb, colorArgb);
        expect(dialog.createdTimestamp, timestamp);

        // buildWhen blocked the rebuild, so the initial view is still there.
        expect(
          find.widgetWithText(ElevatedButton, 'Load Color Grid'),
          findsOneWidget,
        );

        final cancelFinder = find.widgetWithText(OutlinedButton, 'Cancel');
        await tester.ensureVisible(cancelFinder);
        await tester.tap(cancelFinder);
        await tester.pumpAndSettle();

        expect(dialogFinder, findsNothing);

        final captured = verify(
          () => mockCubit.editComplete(
            glossaryItem: captureAny(named: 'glossaryItem'),
          ),
        ).captured;
        expect(captured.single, isNull);
      },
    );
  });
}
