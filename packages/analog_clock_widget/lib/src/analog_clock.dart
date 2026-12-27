// packages/analog_clock_widget/lib/src/analog_clock.dart

import 'dart:async';
import 'dart:math';

import 'package:analog_clock_widget/src/clock_style.dart' show ClockStyle;
import 'package:ext_widget/ext_widget.dart' show ExtWidget;
import 'package:extended_stateful_widget/extended_stateful_widget.dart' show ExtendedStatefulWidget;
import 'package:material_ui/material_ui.dart';

part 'clock_constants.dart';
part 'clock_models.dart';
part 'clock_painter.dart';
part 'clock_services.dart';
part 'clock_state.dart';

/// Default radius of an [AnalogClock] in logical pixels.
const double defaultRadius = 30;

/// Visual preset controlling tick marks and numeral rendering on a clock face.
enum ClockFaceStyle {
  /// Traditional face with all 60 ticks and longer hour marks.
  classic,

  /// Contemporary face with light-weight numerals and modern tick marks.
  modern,

  /// Minimalist face with sparse ticks and no hour numerals.
  minimal,
}

/// Visual preset controlling the shape and thickness of clock hands.
enum HandStyle {
  /// Simple, uniform-width straight clock hands.
  traditional,

  /// Styled contemporary hands with modern proportions.
  modern,

  /// Slim, streamlined hands with a subtle center dot.
  sleek,
}

/// Abstraction for supplying the current [DateTime] to an [AnalogClock].
///
/// Inject a custom implementation in tests to control clock time
/// deterministically.
abstract class TimeProvider {
  /// Returns the current [DateTime].
  DateTime get now;
}

/// Callback that resolves a [ColorScheme] from the ambient [BuildContext].
typedef ThemeProvider = ColorScheme Function(BuildContext context);

/// Default [TimeProvider] backed by [DateTime.now].
@immutable
class SystemTimeProvider implements TimeProvider {
  /// Creates a [SystemTimeProvider].
  const SystemTimeProvider();

  @override
  DateTime get now => DateTime.now();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;
}

/// Default [ThemeProvider] that reads [ThemeData.colorScheme] from [context].
ColorScheme flutterThemeProvider(BuildContext context) =>
    Theme.of(context).colorScheme;

/// A customizable analog clock widget that displays the current time
/// with moving hands.
///
/// The [AnalogClock] widget displays a traditional analog clock face with
/// hour, minute, and optionally second hands that update in real-time.
/// The clock can be customized with colors, size, timezone offset, and
/// visual features.
///
/// ## Basic Usage
///
/// ```dart
/// // Simple clock with default settings
/// AnalogClock()
///
/// // Customized clock with style object
/// AnalogClock(
///   radius: 100,
///   style: ClockStyle(
///     faceColor: Colors.white,
///     hourHandColor: Colors.black,
///     showNumbers: true,
///     faceStyle: ClockFaceStyle.modern,
///   ),
/// )
/// ```
///
/// ## Timezone Support
///
/// The clock can display time for different timezones using
/// [utcMinuteOffset]:
///
/// ```dart
/// // New York time (UTC-5)
/// AnalogClock(utcMinuteOffset: -300)
///
/// // Tokyo time (UTC+9)
/// AnalogClock(utcMinuteOffset: 540)
/// ```
class AnalogClock extends StatefulWidget {
  /// Creates an analog clock widget.
  ///
  /// The [radius] must be at least 30 pixels. The [style] parameter
  /// controls all visual aspects of the clock. For testing,
  /// [timeProvider] and [themeProvider] can be injected.
  ///
  /// Throws [ArgumentError] if [radius] is less than the minimum
  /// required size.
  AnalogClock({
    super.key,
    this.radius = defaultRadius,
    this.utcMinuteOffset,
    this.style = ClockStyle.defaultStyle,
    TimeProvider? timeProvider,
    ThemeProvider? themeProvider,
  }) : timeProvider = timeProvider ?? const SystemTimeProvider(),
       themeProvider = themeProvider ?? flutterThemeProvider {
    if (radius < _ClockConstants.minimumRadius) {
      throw ArgumentError(
        'radius must be >= ${_ClockConstants.minimumRadius}px. vs: ${radius}px',
      );
    }
  }

  /// The radius of the clock in pixels.
  ///
  /// Must be at least 30 pixels. Defaults to [defaultRadius].
  final double radius;

  /// The timezone offset from UTC in minutes.
  ///
  /// Positive values are east of UTC, negative values are west.
  /// If null, uses the system's local timezone.
  final int? utcMinuteOffset;

  /// The visual style configuration for the clock.
  ///
  /// Controls colors, visibility of elements, and visual styles.
  /// Defaults to [ClockStyle.defaultStyle].
  final ClockStyle style;

  /// Provider for current time. Mainly used for testing.
  final TimeProvider timeProvider;

  /// Provider for theme colors. Mainly used for testing.
  final ThemeProvider themeProvider;

  @override
  State<AnalogClock> createState() => _AnalogClockState();
}
