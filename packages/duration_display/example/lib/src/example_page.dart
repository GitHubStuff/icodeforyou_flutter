// packages/duration_display/example/lib/src/example_page.dart

import 'package:datetime_keeper/datetime_keeper.dart'
    show DateTimeKeeper, TimeSource;
import 'package:duration_display/duration_display.dart';
import 'package:duration_display_example/src/flag_controls.dart'
    show FlagControls;
import 'package:duration_display_example/src/live_examples.dart'
    show LiveExamples;
import 'package:duration_display_example/src/look_gallery.dart'
    show LookGallery;
import 'package:duration_display_example/src/rate_control.dart'
    show RateControl;
import 'package:material_ui/material_ui.dart';

/// The controls, with every look below them, running on one clock.
class ExamplePage extends StatefulWidget {
  /// Creates the page. Tests can pass their own [timeSource].
  const new({this.timeSource = DateTime.now, super.key});

  /// The real, local time, which also drives the clock of the looks.
  final TimeSource timeSource;

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<ExamplePage> {
  static final DateTime _start = DateTime(2024);

  late final DateTimeKeeper _clock = DateTimeKeeper(
    reference: DateTime(2026, 4, 12, 6, 30, 15),
    timeSource: widget.timeSource,
  );

  DurationFormat _format = const DurationFormat();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('duration_display')),
    body: SafeArea(
      // Unlike a ListView, this keeps the countdown going out of view.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LiveExamples(clock: widget.timeSource),
            const Divider(height: 48),
            const Text(
              'From 1 January 2024 to a clock that started at '
              '12 April 2026, 06:30:15',
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: RateControl(
                rate: _clock.rate,
                onChanged: (rate) => setState(() => _clock.rate = rate),
              ),
            ),
            const SizedBox(height: 16),
            FlagControls(
              format: _format,
              onChanged: (format) => setState(() => _format = format),
            ),
            const Divider(height: 48),
            DurationTicker.between(
              start: () => _start,
              end: _clock.now,
              builder: (context, value) =>
                  LookGallery(value: value, format: _format),
            ),
          ],
        ),
      ),
    ),
  );
}
