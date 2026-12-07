// packages/splash_framework/test/src/cubit/splash_cubit_test.dart
import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:splash_framework/src/cubit/splash_cubit.dart';
import 'package:splash_framework/src/cubit/splash_state.dart';

void main() {
  group('SplashCubit', () {
    test('initial state is SplashRunning', () async {
      final cubit = SplashCubit(duration: Duration.zero, tasks: []);
      expect(cubit.state, isA<SplashRunning>());
      await cubit.close();
    });

    blocTest<SplashCubit, SplashState>(
      'emits [SplashComplete] when tasks finish BEFORE the minimum duration',
      build: () => SplashCubit(
        duration: const Duration(milliseconds: 50),
        tasks: [
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
          Future<void>.value,
        ],
      ),
      act: (cubit) => cubit.start(),
      expect: () => [
        isA<SplashComplete>(),
      ],
    );

    blocTest<SplashCubit, SplashState>(
      'emits [SplashWaiting, SplashComplete] when tasks finish AFTER the minimum duration',
      build: () => SplashCubit(
        duration: const Duration(milliseconds: 10),
        tasks: [
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        ],
      ),
      act: (cubit) => cubit.start(),
      expect: () => [
        isA<SplashWaiting>(),
        isA<SplashComplete>(),
      ],
    );

    blocTest<SplashCubit, SplashState>(
      'emits [SplashWaiting, SplashError] and rethrows (in debug) when a task throws AFTER the minimum duration',
      build: () => SplashCubit(
        duration: const Duration(milliseconds: 10),
        tasks: [
          () async {
            // Fails after the minimum duration, so SplashWaiting comes first.
            await Future<void>.delayed(const Duration(milliseconds: 20));
            throw Exception('Test Error');
          },
        ],
      ),
      act: (cubit) async {
        // Absorb the debug-mode rethrow so it doesn't crash blocTest
        try {
          await cubit.start();
          fail('Should have rethrown the exception');
        } catch (e) {
          expect(e, isException);
        }
      },
      expect: () => [
        isA<
          SplashWaiting
        >(), // Emitted because task delay (20ms) > duration (10ms)
        isA<SplashError>().having((e) => e.error, 'error', isException),
      ],
    );

    blocTest<SplashCubit, SplashState>(
      'does not emit [SplashWaiting] or [SplashComplete] if closed BEFORE duration elapses',
      build: () => SplashCubit(
        duration: const Duration(milliseconds: 50),
        tasks: [
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        ],
      ),
      act: (cubit) {
        final future = cubit.start();
        unawaited(cubit.close());
        return future;
      },
      expect: () => <SplashState>[],
    );

    blocTest<SplashCubit, SplashState>(
      'emits [SplashWaiting] but not [SplashComplete] if closed while waiting for slow tasks',
      build: () => SplashCubit(
        duration: const Duration(milliseconds: 20),
        tasks: [
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        ],
      ),
      act: (cubit) async {
        final future = cubit.start();
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await cubit.close();
        await future;
      },
      expect: () => [
        isA<SplashWaiting>(),
      ],
    );

    blocTest<SplashCubit, SplashState>(
      'does not emit [SplashError] but still rethrows if closed BEFORE a task throws',
      build: () => SplashCubit(
        duration: const Duration(milliseconds: 10),
        tasks: [
          () async {
            await Future<void>.delayed(const Duration(milliseconds: 20));
            throw Exception('Late Error');
          },
        ],
      ),
      act: (cubit) async {
        final future = cubit.start();
        unawaited(cubit.close());

        try {
          await future;
          fail('Should have rethrown the exception');
        } catch (e) {
          expect(e, isException);
        }
      },
      expect: () => <SplashState>[],
    );

    blocTest<SplashCubit, SplashState>(
      'emits [SplashError] without [SplashWaiting] when a task throws BEFORE the minimum duration',
      build: () => SplashCubit(
        duration: const Duration(milliseconds: 50),
        tasks: [
          () async => throw Exception('Early Error'),
        ],
      ),
      act: (cubit) async {
        try {
          await cubit.start();
          fail('Should have rethrown the exception');
        } catch (e) {
          expect(e, isException);
        }
      },
      expect: () => [
        isA<SplashError>().having((e) => e.error, 'error', isException),
      ],
    );

    blocTest<SplashCubit, SplashState>(
      'emits [SplashError] when a task throws synchronously',
      build: () => SplashCubit(
        duration: const Duration(milliseconds: 50),
        tasks: [
          Future<void>.value,
          () => throw StateError('Sync Error'),
        ],
      ),
      act: (cubit) async {
        try {
          await cubit.start();
          fail('Should have rethrown the error');
        } catch (e) {
          expect(e, isStateError);
        }
      },
      expect: () => [
        isA<SplashError>().having((e) => e.error, 'error', isStateError),
      ],
    );

    blocTest<SplashCubit, SplashState>(
      'does not emit [SplashError] but still rethrows if closed BEFORE an early task failure',
      build: () => SplashCubit(
        duration: const Duration(milliseconds: 50),
        tasks: [
          () async {
            await Future<void>.delayed(const Duration(milliseconds: 10));
            throw Exception('Early Error');
          },
        ],
      ),
      act: (cubit) async {
        final future = cubit.start();
        unawaited(cubit.close());

        try {
          await future;
          fail('Should have rethrown the exception');
        } catch (e) {
          expect(e, isException);
        }
      },
      expect: () => <SplashState>[],
    );

    // Regression: a task that failed before the minimum duration used to
    // surface as an unhandled zone error, and SplashError was held back
    // until the duration had elapsed.
    //
    // These run under testWidgets for its fake clock, so "before the
    // duration elapses" is exact. testWidgets also fails a test on any
    // unhandled error and on any timer left pending at the end.
    group('timing', () {
      const minimum = Duration(seconds: 5);

      /// Starts [cubit], recording every state it emits and the error
      /// `start` rethrows in debug builds.
      ({List<SplashState> states, List<Object> rethrown}) startRecording(
        SplashCubit cubit,
      ) {
        final states = <SplashState>[];
        final rethrown = <Object>[];
        final subscription = cubit.stream.listen(states.add);
        addTearDown(subscription.cancel);
        addTearDown(cubit.close);

        unawaited(cubit.start().catchError(rethrown.add));

        return (states: states, rethrown: rethrown);
      }

      testWidgets(
        'emits [SplashError] at once when a task fails BEFORE the minimum duration',
        (tester) async {
          final cubit = SplashCubit(
            duration: minimum,
            tasks: [() async => throw Exception('Early Error')],
          );
          final recorded = startRecording(cubit);

          // No time passes: only microtasks run.
          await tester.pump();

          expect(recorded.states, [
            isA<SplashError>().having((e) => e.error, 'error', isException),
          ]);
          expect(recorded.rethrown, [isException]);

          // Nothing further happens when the duration does elapse.
          await tester.pump(minimum);
          expect(recorded.states, hasLength(1));
        },
      );

      testWidgets(
        'does not wait for slower tasks once one has failed',
        (tester) async {
          const slow = Duration(minutes: 1);
          final cubit = SplashCubit(
            duration: minimum,
            tasks: [
              () => Future<void>.delayed(slow),
              () async => throw Exception('Early Error'),
            ],
          );
          final recorded = startRecording(cubit);

          await tester.pump();

          expect(recorded.states, [isA<SplashError>()]);

          // Let the slow task finish; it changes nothing.
          await tester.pump(slow);
          expect(recorded.states, hasLength(1));
        },
      );

      testWidgets(
        'ignores a second failure after the first has been reported',
        (tester) async {
          const later = Duration(seconds: 1);
          final cubit = SplashCubit(
            duration: minimum,
            tasks: [
              () async => throw Exception('First Error'),
              () async {
                await Future<void>.delayed(later);
                throw StateError('Second Error');
              },
            ],
          );
          final recorded = startRecording(cubit);

          await tester.pump();
          await tester.pump(later);

          expect(recorded.states, [
            isA<SplashError>().having((e) => e.error, 'error', isException),
          ]);
          expect(recorded.rethrown, [isException]);
        },
      );

      testWidgets(
        'holds [SplashComplete] until the minimum duration when tasks succeed early',
        (tester) async {
          const justShort = Duration(milliseconds: 1);
          final cubit = SplashCubit(
            duration: minimum,
            tasks: [Future<void>.value],
          );
          final recorded = startRecording(cubit);

          await tester.pump(minimum - justShort);
          expect(recorded.states, isEmpty);

          await tester.pump(justShort);
          expect(recorded.states, [isA<SplashComplete>()]);
          expect(recorded.rethrown, isEmpty);
        },
      );
    });
  });
}
