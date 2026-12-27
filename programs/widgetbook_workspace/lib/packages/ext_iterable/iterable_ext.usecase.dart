// programs/widgetbook_workspace/lib/packages/ext_iterable/iterable_ext.usecase.dart
import 'package:ext_iterable/ext_iterable.dart' show IterableExt;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;

/// A graph node: its [id] and the ids it depends on.
typedef _Node = ({String id, List<String> needs});

/// Knob option for a node that depends on nothing.
const String _nothing = 'nothing';

/// Builds a four node graph from one dependency knob per node. Point a node
/// back at an earlier one to close a cycle, or at `missing` to name a node
/// that does not exist.
@UseCase(name: 'checkForCycles', type: IterableExtShowcase)
Widget checkForCyclesUseCase(BuildContext context) {
  String needs(String id, {required String initially}) =>
      context.knobs.object.dropdown<String>(
        label: '$id needs',
        options: const [_nothing, 'a', 'b', 'c', 'd', 'missing'],
        initialOption: initially,
        labelBuilder: (option) => option,
      );

  final dependencies = {
    'a': needs('a', initially: 'b'),
    'b': needs('b', initially: 'c'),
    'c': needs('c', initially: 'd'),
    'd': needs('d', initially: _nothing),
  };

  return IterableExtShowcase(
    children: [
      _GraphCard(
        title: 'Your graph',
        nodes: [
          for (final MapEntry(key: id, value: need) in dependencies.entries)
            (id: id, needs: [if (need != _nothing) need]),
        ],
      ),
    ],
  );
}

/// Graphs that pass, including a diamond, where one node is reached by two
/// paths without forming a cycle.
@UseCase(name: 'checkForCycles acyclic', type: IterableExtShowcase)
Widget checkForCyclesAcyclicUseCase(BuildContext context) {
  return const IterableExtShowcase(
    children: [
      _GraphCard(title: 'Empty', nodes: []),
      _GraphCard(
        title: 'Chain',
        nodes: [
          (id: 'a', needs: ['b']),
          (id: 'b', needs: ['c']),
          (id: 'c', needs: []),
        ],
      ),
      _GraphCard(
        title: 'Diamond',
        nodes: [
          (id: 'a', needs: ['b', 'c']),
          (id: 'b', needs: ['d']),
          (id: 'c', needs: ['d']),
          (id: 'd', needs: []),
        ],
      ),
      _GraphCard(
        title: 'Two separate graphs',
        nodes: [
          (id: 'a', needs: ['b']),
          (id: 'b', needs: []),
          (id: 'x', needs: ['y']),
          (id: 'y', needs: []),
        ],
      ),
    ],
  );
}

/// Graphs that throw. The message lists the cycle alone, without the nodes
/// that lead into it.
@UseCase(name: 'checkForCycles cyclic', type: IterableExtShowcase)
Widget checkForCyclesCyclicUseCase(BuildContext context) {
  return const IterableExtShowcase(
    children: [
      _GraphCard(
        title: 'Depends on itself',
        nodes: [
          (id: 'a', needs: ['a']),
        ],
      ),
      _GraphCard(
        title: 'Through every node',
        nodes: [
          (id: 'a', needs: ['b']),
          (id: 'b', needs: ['c']),
          (id: 'c', needs: ['a']),
        ],
      ),
      _GraphCard(
        title: 'Entered from outside the cycle',
        nodes: [
          (id: 'a', needs: ['b']),
          (id: 'b', needs: ['c']),
          (id: 'c', needs: ['b']),
        ],
      ),
      _GraphCard(
        title: 'In the second of two separate graphs',
        nodes: [
          (id: 'a', needs: []),
          (id: 'x', needs: ['y']),
          (id: 'y', needs: ['x']),
        ],
      ),
    ],
  );
}

/// Dependencies on identifiers that no element has.
@UseCase(name: 'checkForCycles unknown', type: IterableExtShowcase)
Widget checkForCyclesUnknownUseCase(BuildContext context) {
  return const IterableExtShowcase(
    children: [
      _GraphCard(
        title: 'Missing direct dependency',
        nodes: [
          (id: 'a', needs: ['missing']),
        ],
      ),
      _GraphCard(
        title: 'Missing deeper in the graph',
        nodes: [
          (id: 'a', needs: ['b']),
          (id: 'b', needs: ['missing']),
        ],
      ),
    ],
  );
}

/// Elements that share an identifier. Only the later one is checked.
@UseCase(name: 'checkForCycles duplicates', type: IterableExtShowcase)
Widget checkForCyclesDuplicatesUseCase(BuildContext context) {
  return const IterableExtShowcase(
    children: [
      _GraphCard(
        title: 'Later element hides a missing dependency',
        nodes: [
          (id: 'a', needs: ['missing']),
          (id: 'a', needs: []),
        ],
      ),
      _GraphCard(
        title: 'Later element introduces a cycle',
        nodes: [
          (id: 'a', needs: []),
          (id: 'a', needs: ['a']),
        ],
      ),
    ],
  );
}

/// Anchor widget for the [IterableExt] use cases. An extension is not a
/// [Type], so it cannot be the `type` of a use case itself.
class IterableExtShowcase extends StatelessWidget {
  /// Creates a showcase that stacks [children] vertically.
  const IterableExtShowcase({required this.children, super.key});

  /// The graphs to display.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Runs the check on [nodes] and returns the error message, or null when the
/// graph is valid.
String? _errorIn(List<_Node> nodes) {
  try {
    nodes.checkForCycles(
      idOf: (node) => node.id,
      dependenciesOf: (node) => node.needs,
    );
    return null;
    // Throwing a StateError is how checkForCycles reports its result.
    // ignore: avoid_catching_errors
  } on StateError catch (error) {
    return error.message;
  }
}

/// Lists the [nodes] of a graph above the outcome of checking it.
final class _GraphCard extends StatelessWidget {
  const _GraphCard({required this.title, required this.nodes});

  final String title;

  final List<_Node> nodes;

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            for (final node in nodes) Text(_describe(node)),
            _Outcome(error: _errorIn(nodes)),
          ],
        ),
      ),
    );
  }

  String _describe(_Node node) => node.needs.isEmpty
      ? '${node.id} needs $_nothing'
      : '${node.id} needs ${node.needs.join(', ')}';
}

/// Shows [error] as a failure, or a pass when it is null.
final class _Outcome extends StatelessWidget {
  const _Outcome({required this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final message = error;
    final color = message == null ? colorScheme.primary : colorScheme.error;
    return Row(
      spacing: 8,
      children: [
        Icon(
          message == null ? Icons.check_circle : Icons.error,
          color: color,
        ),
        Expanded(
          child: Text(
            message ?? 'Returns normally',
            style: TextStyle(color: color),
          ),
        ),
      ],
    );
  }
}
