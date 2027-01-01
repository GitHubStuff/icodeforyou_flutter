// programs/widgetbook_workspace/lib/packages/sincewhen_drift_framework/drift_classes.usecase.dart

/// Anchor widgets for the classes of `sincewhen_drift_framework`.
///
/// Naming the classes themselves would import Drift, which does not compile
/// for the web.
library;

import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sincewhen_drift_framework/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/sincewhen_drift_framework/drift_reports.dart'
    show DriftFacts, DriftReports;
import 'package:widgetbook_workspace/packages/sincewhen_drift_framework/drift_reports_web.dart'
    if (dart.library.io) 'drift_reports_native.dart'
    show createDriftReports;

/// What a repository of records answers, call by call.
@widgetbook.UseCase(name: 'In Memory', type: DriftSinceWhenRepositoryShowcase)
Widget buildDriftSinceWhenRepositoryInMemory(BuildContext context) =>
    const DriftSinceWhenRepositoryShowcase();

/// Anchor widget for the `DriftSinceWhenRepository` use case.
class DriftSinceWhenRepositoryShowcase extends StatelessWidget {
  /// Creates the showcase.
  const new({super.key});

  @override
  Widget build(BuildContext context) => _ReportView(
    title: 'DriftSinceWhenRepository',
    report: (reports) => reports.sinceWhenRepository(),
  );
}

/// What a repository of tags answers, call by call.
@widgetbook.UseCase(name: 'In Memory', type: DriftTagRepositoryShowcase)
Widget buildDriftTagRepositoryInMemory(BuildContext context) =>
    const DriftTagRepositoryShowcase();

/// Anchor widget for the `DriftTagRepository` use case.
class DriftTagRepositoryShowcase extends StatelessWidget {
  /// Creates the showcase.
  const new({super.key});

  @override
  Widget build(BuildContext context) => _ReportView(
    title: 'DriftTagRepository',
    report: (reports) => reports.tagRepository(),
  );
}

/// The columns of the glossary table.
@widgetbook.UseCase(name: 'In Memory', type: GlossaryItemsShowcase)
Widget buildGlossaryItemsInMemory(BuildContext context) =>
    const GlossaryItemsShowcase();

/// Anchor widget for the `GlossaryItems` use case.
class GlossaryItemsShowcase extends StatelessWidget {
  /// Creates the showcase.
  const new({super.key});

  @override
  Widget build(BuildContext context) => _ReportView(
    title: 'GlossaryItems',
    report: (reports) => reports.glossaryTable(),
  );
}

/// The glossary read and written without a repository, through the DAO
/// and its interface `GlossaryItemsDaoAbstract`.
@widgetbook.UseCase(name: 'In Memory', type: GlossaryItemsDaoShowcase)
Widget buildGlossaryItemsDaoInMemory(BuildContext context) =>
    const GlossaryItemsDaoShowcase();

/// Anchor widget for the `GlossaryItemsDao` use case.
class GlossaryItemsDaoShowcase extends StatelessWidget {
  /// Creates the showcase.
  const new({super.key});

  @override
  Widget build(BuildContext context) => _ReportView(
    title: 'GlossaryItemsDao',
    report: (reports) => reports.glossaryDao(),
  );
}

/// Colors that no entry of the glossary uses yet.
@widgetbook.UseCase(name: 'In Memory', type: ColorCollectorShowcase)
Widget buildColorCollectorInMemory(BuildContext context) =>
    const ColorCollectorShowcase();

/// Anchor widget for the `ColorCollector` use case.
class ColorCollectorShowcase extends StatelessWidget {
  /// Creates the showcase.
  const new({super.key});

  @override
  Widget build(BuildContext context) => _ReportView(
    title: 'ColorCollector',
    report: (reports) => reports.colorCollector(),
  );
}

/// What the startup registers in a service locator.
@widgetbook.UseCase(name: 'In Memory', type: SinceWhenStartupShowcase)
Widget buildSinceWhenStartupInMemory(BuildContext context) =>
    const SinceWhenStartupShowcase();

/// Anchor widget for the `SinceWhenStartup` use case.
class SinceWhenStartupShowcase extends StatelessWidget {
  /// Creates the showcase.
  const new({super.key});

  @override
  Widget build(BuildContext context) => _ReportView(
    title: 'SinceWhenStartup',
    report: (reports) => reports.startup(),
  );
}

/// Every `SinceWhenConfiguration` and where it keeps the database:
/// `SinceWhenInMemoryConfiguration`, `SinceWhenDocumentsConfiguration` and
/// `SinceWhenAppFolderConfiguration`.
@widgetbook.UseCase(name: 'In Memory', type: SinceWhenConfigurationShowcase)
Widget buildSinceWhenConfigurationInMemory(BuildContext context) =>
    const SinceWhenConfigurationShowcase();

/// Anchor widget for the `SinceWhenConfiguration` use case.
class SinceWhenConfigurationShowcase extends StatelessWidget {
  /// Creates the showcase.
  const new({super.key});

  @override
  Widget build(BuildContext context) => _ReportView(
    title: 'SinceWhenConfiguration',
    report: (reports) => reports.configurations(),
  );
}

/// The database, as `SinceWhenDatabaseOpening` opens it in memory.
@widgetbook.UseCase(name: 'In Memory', type: SinceWhenDatabaseShowcase)
Widget buildSinceWhenDatabaseInMemory(BuildContext context) =>
    const SinceWhenDatabaseShowcase();

/// Anchor widget for the `SinceWhenDatabase` use case.
class SinceWhenDatabaseShowcase extends StatelessWidget {
  /// Creates the showcase.
  const new({super.key});

  @override
  Widget build(BuildContext context) => _ReportView(
    title: 'SinceWhenDatabase',
    report: (reports) => reports.database(),
  );
}

/// Runs one of the [DriftReports] and shows what it found.
class _ReportView extends StatefulWidget {
  const new({required this.title, required this.report});

  final String title;
  final Future<DriftFacts> Function(DriftReports reports) report;

  @override
  State<_ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<_ReportView> {
  final DriftReports? _reports = createDriftReports();

  late Future<DriftFacts> _facts = _run();

  Future<DriftFacts> _run() async {
    final reports = _reports;
    return reports == null
        ? const {'on the web': 'not available'}
        : await widget.report(reports);
  }

  void _runAgain() => setState(() {
    _facts = _run();
  });

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      FutureBuilder<DriftFacts>(
        future: _facts,
        builder: (context, snapshot) => FactCard(
          title: widget.title,
          facts: {
            ...?snapshot.data,
            if (snapshot.hasError) 'error': snapshot.error,
          },
        ),
      ),
      FilledButton(onPressed: _runAgain, child: const Text('Run again')),
    ],
  );
}
