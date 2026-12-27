// packages/sincewhen_screens/test/src/glossary_edits/widgets/glossary_edit_view_test.dart

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:color_grid/color_grid.dart' show ColorGrid;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sincewhen_models/sincewhen_models.dart' show GlossaryItem;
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
  const colorArgb = 0xFF42A5F5;
  const timestamp = 1620000000000;
  const loadButtonLabel = 'Load Color Grid';

  const createdItem = GlossaryItem(
    id: 0,
    createdTimestamp: timestamp,
    tag: 'TAG',
    colorArgb: colorArgb,
    descr: 'A description',
  );

  late GlossaryEditCubit mockCubit;

  setUp(() {
    mockCubit = _MockGlossaryEditCubit();
    when(
      () => mockCubit.requestRandomColors(count: any(named: 'count')),
    ).thenAnswer((_) async {});
    when(
      () => mockCubit.editComplete(glossaryItem: any(named: 'glossaryItem')),
    ).thenAnswer((_) async {});
  });

  Widget buildSubject() {
    return MaterialApp(
      home: BlocProvider<GlossaryEditCubit>.value(
        value: mockCubit,
        child: const GlossaryEditView(),
      ),
    );
  }

  /// Starts the cubit in [initialState] and returns a controller whose
  /// events become the cubit's subsequent emissions.
  StreamController<GlossaryEditState> stubStates(
    GlossaryEditState initialState,
  ) {
    final controller = StreamController<GlossaryEditState>();
    addTearDown(controller.close);
    whenListen(mockCubit, controller.stream, initialState: initialState);
    return controller;
  }

  /// The item handed to `editComplete`, or `null` when it was dismissed.
  GlossaryItem? completedItem() {
    return verify(
          () => mockCubit.editComplete(
            glossaryItem: captureAny(named: 'glossaryItem'),
          ),
        ).captured.single
        as GlossaryItem?;
  }

  group('GlossaryEditView', () {
    testWidgets('renders the app bar title', (tester) async {
      when(() => mockCubit.state).thenReturn(const GlossaryEditInitial());

      await tester.pumpWidget(buildSubject());

      expect(find.widgetWithText(AppBar, 'Edit Glossary'), findsOneWidget);
    });

    group('building', () {
      testWidgets(
        'renders Load Color Grid button when state is GlossaryEditInitial '
        'and triggers requestRandomColors on press',
        (tester) async {
          when(() => mockCubit.state).thenReturn(const GlossaryEditInitial());

          await tester.pumpWidget(buildSubject());

          final buttonFinder = find.widgetWithText(
            ElevatedButton,
            loadButtonLabel,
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

          await tester.pumpWidget(buildSubject());

          final colorGridFinder = find.byType(ColorGrid);
          expect(colorGridFinder, findsOneWidget);

          final colorGridWidget = tester.widget<ColorGrid>(colorGridFinder);
          expect(
            colorGridWidget.colors,
            colors.map((color) => color.toARGB32()).toList(),
          );

          colorGridWidget.onColorTapped(0, colors.first.toARGB32());
          verify(
            () => mockCubit.requestNewId(usingColor: colors.first.toARGB32()),
          ).called(1);

          colorGridWidget.onRefreshRequested();
          verify(() => mockCubit.requestRandomColors(count: 15)).called(1);
        },
      );

      testWidgets(
        'renders an empty box when the first state is GlossaryEditPopover',
        (tester) async {
          when(
            () => mockCubit.state,
          ).thenReturn(const GlossaryEditPopover(colorArgb, timestamp));

          await tester.pumpWidget(buildSubject());
          await tester.pumpAndSettle();

          final consumerFinder = find.byType(
            BlocConsumer<GlossaryEditCubit, GlossaryEditState>,
          );
          final emptyBoxFinder = find.descendant(
            of: consumerFinder,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is SizedBox && widget.width == 0 && widget.height == 0,
            ),
          );

          expect(emptyBoxFinder, findsOneWidget);
          expect(find.text(loadButtonLabel), findsNothing);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(find.byType(ColorGrid), findsNothing);
          // The listener reacts to emissions, never to the starting state.
          expect(find.byType(GlossaryItemCreateDialog), findsNothing);
        },
      );

      testWidgets(
        'rebuilds when a state other than GlossaryEditPopover is emitted',
        (tester) async {
          final states = stubStates(const GlossaryEditInitial());

          await tester.pumpWidget(buildSubject());
          expect(find.text(loadButtonLabel), findsOneWidget);

          states.add(const GlossaryEditColorRequest());
          await tester.pump();
          await tester.pump();

          expect(find.text(loadButtonLabel), findsNothing);
          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          expect(find.byType(GlossaryItemCreateDialog), findsNothing);
        },
      );

      testWidgets(
        'keeps the current presentation when GlossaryEditPopover is emitted',
        (tester) async {
          final states = stubStates(const GlossaryEditInitial());

          await tester.pumpWidget(buildSubject());

          states.add(const GlossaryEditPopover(colorArgb, timestamp));
          await tester.pumpAndSettle();

          expect(
            find.widgetWithText(
              ElevatedButton,
              loadButtonLabel,
              skipOffstage: false,
            ),
            findsOneWidget,
          );
        },
      );
    });

    group('popover request', () {
      testWidgets(
        'shows the create dialog with the emitted color and timestamp',
        (tester) async {
          final states = stubStates(const GlossaryEditInitial());

          await tester.pumpWidget(buildSubject());
          expect(find.byType(GlossaryItemCreateDialog), findsNothing);

          states.add(const GlossaryEditPopover(colorArgb, timestamp));
          await tester.pumpAndSettle();

          final dialog = tester.widget<GlossaryItemCreateDialog>(
            find.byType(GlossaryItemCreateDialog),
          );
          expect(dialog.colorArgb, colorArgb);
          expect(dialog.createdTimestamp, timestamp);
          verifyNever(
            () => mockCubit.editComplete(
              glossaryItem: any(named: 'glossaryItem'),
            ),
          );
        },
      );

      testWidgets(
        'completes the edit with the item the dialog returns',
        (tester) async {
          final states = stubStates(const GlossaryEditInitial());

          await tester.pumpWidget(buildSubject());
          states.add(const GlossaryEditPopover(colorArgb, timestamp));
          await tester.pumpAndSettle();

          tester.state<NavigatorState>(find.byType(Navigator)).pop(createdItem);
          await tester.pumpAndSettle();

          expect(find.byType(GlossaryItemCreateDialog), findsNothing);
          expect(completedItem(), same(createdItem));
        },
      );

      testWidgets(
        'completes the edit with no item when the dialog is dismissed',
        (tester) async {
          final states = stubStates(const GlossaryEditInitial());

          await tester.pumpWidget(buildSubject());
          states.add(const GlossaryEditPopover(colorArgb, timestamp));
          await tester.pumpAndSettle();

          tester.state<NavigatorState>(find.byType(Navigator)).pop();
          await tester.pumpAndSettle();

          expect(find.byType(GlossaryItemCreateDialog), findsNothing);
          expect(completedItem(), isNull);
        },
      );
    });
  });
}
