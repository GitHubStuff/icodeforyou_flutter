// packages/sincewhen_widgets/test/src/glossary_edits/cubit/glossary_edit_cubit_test.dart
import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sincewhen_models/sincewhen_models.dart';
import 'package:sincewhen_widgets/src/glossary_edits/cubit/glossary_edit_cubit.dart';
import 'package:sincewhen_widgets/src/glossary_edits/cubit/glossary_edit_state.dart';

class MockGlossaryRepository extends Mock implements GlossaryRepository {}

void main() {
  late MockGlossaryRepository mockGlossaryRepo;
  late DateTime testDateTime;

  const testGlossaryItem = GlossaryItem(
    id: 1,
    createdTimestamp: 1620000000000,
    tag: 'test-tag',
    colorArgb: 0xFF42A5F5,
    descr: 'Test description',
  );

  setUpAll(() {
    registerFallbackValue(testGlossaryItem);
  });

  setUp(() {
    mockGlossaryRepo = MockGlossaryRepository();
    testDateTime = DateTime.fromMicrosecondsSinceEpoch(1620000000000);
  });

  group('GlossaryEditCubit', () {
    test('initial state is GlossaryEditInitial', () {
      final cubit = GlossaryEditCubit(
        glossaryRepo: mockGlossaryRepo,
        uniqueTime: () => testDateTime,
      );
      expect(cubit.state, equals(const GlossaryEditInitial()));
      unawaited(cubit.close());
    });

    test('uses default RandomColorGenerator when colorGenerator is null', () {
      final cubit = GlossaryEditCubit(
        glossaryRepo: mockGlossaryRepo,
        uniqueTime: () => testDateTime,
      );
      expect(cubit.state, const GlossaryEditInitial());
      unawaited(cubit.close());
    });

    group('requestRandomColors', () {
      const existingColorArgb = 0xFF111111;
      const existingColor = Color(existingColorArgb);
      const duplicateColor = Color(0xFF222222);
      const uniqueColor1 = Color(0xFF333333);
      const uniqueColor2 = Color(0xFF444444);

      blocTest<GlossaryEditCubit, GlossaryEditState>(
        'emits [GlossaryEditColorRequest, GlossaryEditColorList] and skips '
        'colors in colorSet or already in colorList',
        setUp: () {
          when(
            () => mockGlossaryRepo.allColorArgbValues(),
          ).thenAnswer((_) async => {existingColorArgb});
        },
        build: () {
          final generatedSequence = <Color>[
            existingColor,
            duplicateColor,
            duplicateColor,
            uniqueColor1,
            uniqueColor2,
          ];
          var index = 0;

          return GlossaryEditCubit(
            glossaryRepo: mockGlossaryRepo,
            uniqueTime: () => testDateTime,
            colorGenerator: () => generatedSequence[index++],
          );
        },
        act: (cubit) => cubit.requestRandomColors(count: 2),
        expect: () => [
          const GlossaryEditColorRequest(),
          const GlossaryEditColorList([duplicateColor, uniqueColor1]),
        ],
        verify: (_) {
          verify(() => mockGlossaryRepo.allColorArgbValues()).called(1);
        },
      );
    });

    group('requestNewId', () {
      blocTest<GlossaryEditCubit, GlossaryEditState>(
        'emits GlossaryEditPopover with given color and microseconds timestamp',
        build: () => GlossaryEditCubit(
          glossaryRepo: mockGlossaryRepo,
          uniqueTime: () => testDateTime,
        ),
        act: (cubit) => cubit.requestNewId(usingColor: 0xFFAABBCC),
        expect: () => [
          GlossaryEditPopover(0xFFAABBCC, testDateTime.microsecondsSinceEpoch),
        ],
      );
    });

    group('editComplete', () {
      blocTest<GlossaryEditCubit, GlossaryEditState>(
        'inserts the item and emits [GlossaryEditSaving, '
        'GlossaryEditInitial] when the item is not null',
        setUp: () {
          when(
            () => mockGlossaryRepo.insertItem(any()),
          ).thenAnswer((_) async => testGlossaryItem);
        },
        build: () => GlossaryEditCubit(
          glossaryRepo: mockGlossaryRepo,
          uniqueTime: () => testDateTime,
        ),
        act: (cubit) => cubit.editComplete(glossaryItem: testGlossaryItem),
        expect: () => [
          const GlossaryEditSaving(),
          const GlossaryEditInitial(),
        ],
        verify: (_) {
          verify(() => mockGlossaryRepo.insertItem(testGlossaryItem)).called(1);
        },
      );

      // Regression: a UNIQUE violation used to escape `editComplete`, leave
      // the cubit in GlossaryEditPopover and drop the item. `blocTest` fails
      // on any error thrown by `act` unless `errors` is given, so this also
      // proves the future completes normally.
      blocTest<GlossaryEditCubit, GlossaryEditState>(
        'leaves GlossaryEditPopover and emits GlossaryEditSaveFailure with '
        'the rejected item when the repository throws',
        setUp: () {
          when(
            () => mockGlossaryRepo.insertItem(any()),
          ).thenThrow(Exception('UNIQUE constraint failed'));
        },
        build: () => GlossaryEditCubit(
          glossaryRepo: mockGlossaryRepo,
          uniqueTime: () => testDateTime,
        ),
        seed: () => const GlossaryEditPopover(0xFF42A5F5, 1620000000000),
        act: (cubit) => cubit.editComplete(glossaryItem: testGlossaryItem),
        expect: () => [
          const GlossaryEditSaving(),
          const GlossaryEditSaveFailure(testGlossaryItem),
        ],
        verify: (_) {
          verify(() => mockGlossaryRepo.insertItem(testGlossaryItem)).called(1);
        },
      );

      blocTest<GlossaryEditCubit, GlossaryEditState>(
        'emits GlossaryEditSaveFailure when the repository future fails',
        setUp: () {
          when(
            () => mockGlossaryRepo.insertItem(any()),
          ).thenAnswer((_) async => throw Exception('UNIQUE'));
        },
        build: () => GlossaryEditCubit(
          glossaryRepo: mockGlossaryRepo,
          uniqueTime: () => testDateTime,
        ),
        act: (cubit) => cubit.editComplete(glossaryItem: testGlossaryItem),
        expect: () => [
          const GlossaryEditSaving(),
          const GlossaryEditSaveFailure(testGlossaryItem),
        ],
      );

      blocTest<GlossaryEditCubit, GlossaryEditState>(
        'emits a new GlossaryEditSaveFailure when the same item is rejected '
        'again',
        setUp: () {
          when(
            () => mockGlossaryRepo.insertItem(any()),
          ).thenThrow(Exception('UNIQUE constraint failed'));
        },
        build: () => GlossaryEditCubit(
          glossaryRepo: mockGlossaryRepo,
          uniqueTime: () => testDateTime,
        ),
        act: (cubit) async {
          await cubit.editComplete(glossaryItem: testGlossaryItem);
          await cubit.editComplete(glossaryItem: testGlossaryItem);
        },
        expect: () => [
          const GlossaryEditSaving(),
          const GlossaryEditSaveFailure(testGlossaryItem),
          const GlossaryEditSaving(),
          const GlossaryEditSaveFailure(testGlossaryItem),
        ],
        verify: (_) {
          verify(() => mockGlossaryRepo.insertItem(testGlossaryItem)).called(2);
        },
      );

      blocTest<GlossaryEditCubit, GlossaryEditState>(
        'stores a corrected item after a rejection',
        setUp: () {
          final correctedItem = testGlossaryItem.copyWith(tag: 'other-tag');
          when(
            () => mockGlossaryRepo.insertItem(testGlossaryItem),
          ).thenThrow(Exception('UNIQUE constraint failed'));
          when(
            () => mockGlossaryRepo.insertItem(correctedItem),
          ).thenAnswer((_) async => correctedItem);
        },
        build: () => GlossaryEditCubit(
          glossaryRepo: mockGlossaryRepo,
          uniqueTime: () => testDateTime,
        ),
        act: (cubit) async {
          await cubit.editComplete(glossaryItem: testGlossaryItem);
          await cubit.editComplete(
            glossaryItem: testGlossaryItem.copyWith(tag: 'other-tag'),
          );
        },
        expect: () => [
          const GlossaryEditSaving(),
          const GlossaryEditSaveFailure(testGlossaryItem),
          const GlossaryEditSaving(),
          const GlossaryEditInitial(),
        ],
      );

      blocTest<GlossaryEditCubit, GlossaryEditState>(
        'cancelling after a rejection returns to GlossaryEditInitial',
        setUp: () {
          when(
            () => mockGlossaryRepo.insertItem(any()),
          ).thenThrow(Exception('UNIQUE constraint failed'));
        },
        build: () => GlossaryEditCubit(
          glossaryRepo: mockGlossaryRepo,
          uniqueTime: () => testDateTime,
        ),
        act: (cubit) async {
          await cubit.editComplete(glossaryItem: testGlossaryItem);
          await cubit.editComplete();
        },
        expect: () => [
          const GlossaryEditSaving(),
          const GlossaryEditSaveFailure(testGlossaryItem),
          const GlossaryEditInitial(),
        ],
      );

      blocTest<GlossaryEditCubit, GlossaryEditState>(
        'does not swallow an Error, which is a bug rather than a rejection',
        setUp: () {
          when(
            () => mockGlossaryRepo.insertItem(any()),
          ).thenThrow(StateError('programming error'));
        },
        build: () => GlossaryEditCubit(
          glossaryRepo: mockGlossaryRepo,
          uniqueTime: () => testDateTime,
        ),
        act: (cubit) => cubit.editComplete(glossaryItem: testGlossaryItem),
        expect: () => [const GlossaryEditSaving()],
        errors: () => [isA<StateError>()],
      );

      blocTest<GlossaryEditCubit, GlossaryEditState>(
        'emits GlossaryEditInitial without calling repo when item is null',
        build: () => GlossaryEditCubit(
          glossaryRepo: mockGlossaryRepo,
          uniqueTime: () => testDateTime,
        ),
        act: (cubit) => cubit.editComplete(glossaryItem: null),
        expect: () => [
          const GlossaryEditInitial(),
        ],
        verify: (_) {
          verifyNever(() => mockGlossaryRepo.insertItem(any()));
        },
      );
    });
  });
}
