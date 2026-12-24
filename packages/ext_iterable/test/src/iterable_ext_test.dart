// packages/ext_iterable/test/src/iterable_ext_test.dart
import 'package:ext_iterable/ext_iterable.dart';
import 'package:test/test.dart';

/// A graph node: its [id] and the ids it depends on.
typedef _Node = ({String id, List<String> needs});

_Node _node(String id, [List<String> needs = const <String>[]]) =>
    (id: id, needs: needs);

void _check(Iterable<_Node> nodes) => nodes.checkForCycles(
  idOf: (node) => node.id,
  dependenciesOf: (node) => node.needs,
);

Matcher _throwsStateError(String message) => throwsA(
  isA<StateError>().having((error) => error.message, 'message', message),
);

void main() {
  group('IterableExt.checkForCycles', () {
    group('returns normally', () {
      test('for an empty iterable', () {
        expect(() => _check(const <_Node>[]), returnsNormally);
      });

      test('for a single node with no dependencies', () {
        expect(() => _check([_node('a')]), returnsNormally);
      });

      test('for a linear chain', () {
        expect(
          () => _check([
            _node('a', ['b']),
            _node('b', ['c']),
            _node('c'),
          ]),
          returnsNormally,
        );
      });

      test('for a diamond, where a node is reached by two paths', () {
        // d is visited through b, then met again through c: the
        // already-visited short-circuit must not report a cycle.
        expect(
          () => _check([
            _node('a', ['b', 'c']),
            _node('b', ['d']),
            _node('c', ['d']),
            _node('d'),
          ]),
          returnsNormally,
        );
      });

      test('for disconnected acyclic graphs', () {
        expect(
          () => _check([
            _node('a', ['b']),
            _node('b'),
            _node('x', ['y']),
            _node('y'),
          ]),
          returnsNormally,
        );
      });

      test('for a non-List iterable', () {
        final nodes = <_Node>{
          _node('a', ['b']),
          _node('b'),
        };

        expect(() => _check(nodes), returnsNormally);
      });

      // Regression: a null element was reported as an unknown dependency.
      test('for a nullable iterable that contains null', () {
        const items = <String?>['a', null];

        expect(
          () => items.checkForCycles(
            idOf: (item) => item ?? 'root',
            dependenciesOf: (item) => [if (item != null) 'root'],
          ),
          returnsNormally,
        );
      });
    });

    group('throws on a cycle', () {
      test('when a node depends on itself', () {
        expect(
          () => _check([
            _node('a', ['a']),
          ]),
          _throwsStateError('Circular dependency detected: a -> a'),
        );
      });

      test('listing the full path of a cycle through every node', () {
        expect(
          () => _check([
            _node('a', ['b']),
            _node('b', ['c']),
            _node('c', ['a']),
          ]),
          _throwsStateError('Circular dependency detected: a -> b -> c -> a'),
        );
      });

      test('listing only the cycle, not the path that leads into it', () {
        // a leads into the b <-> c cycle but is not part of it.
        expect(
          () => _check([
            _node('a', ['b']),
            _node('b', ['c']),
            _node('c', ['b']),
          ]),
          _throwsStateError('Circular dependency detected: b -> c -> b'),
        );
      });

      test('when the cycle is in a later, disconnected graph', () {
        expect(
          () => _check([
            _node('a', ['b']),
            _node('b'),
            _node('x', ['y']),
            _node('y', ['x']),
          ]),
          _throwsStateError('Circular dependency detected: x -> y -> x'),
        );
      });
    });

    group('throws on an unknown dependency', () {
      test('naming the missing identifier', () {
        expect(
          () => _check([
            _node('a', ['missing']),
          ]),
          _throwsStateError(
            'Unknown dependency "missing" during cycle check.',
          ),
        );
      });

      test('when the missing identifier is deeper in the graph', () {
        expect(
          () => _check([
            _node('a', ['b']),
            _node('b', ['missing']),
          ]),
          _throwsStateError(
            'Unknown dependency "missing" during cycle check.',
          ),
        );
      });
    });

    group('duplicate identifiers', () {
      test('the later element wins the lookup', () {
        // The first 'a' depends on a missing id. The second 'a' replaces
        // it in the lookup, so that dependency is never followed.
        expect(
          () => _check([
            _node('a', ['missing']),
            _node('a'),
          ]),
          returnsNormally,
        );
      });

      test('the later element is the one whose dependencies are walked', () {
        expect(
          () => _check([
            _node('a'),
            _node('a', ['a']),
          ]),
          _throwsStateError('Circular dependency detected: a -> a'),
        );
      });
    });
  });
}
