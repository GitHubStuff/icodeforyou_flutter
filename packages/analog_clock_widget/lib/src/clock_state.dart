// packages/analog_clock_widget/lib/src/clock_state.dart

part of 'analog_clock.dart';

/// Private state management for the [AnalogClock] widget.
///
/// Owns the time service and derives the clock's configuration from the
/// widget and the ambient theme.
///
/// The configuration is rebuilt on every [build] rather than cached. The
/// framework already calls [build] exactly when the configuration can
/// have changed: when the widget is replaced, and when an inherited
/// widget read by [AnalogClock.themeProvider] (by default the [Theme])
/// changes. A separate cache would need its own invalidation for each of
/// those, and a missed one leaves the clock showing stale colours.
///
/// Rebuilding it is cheap: it is three small value objects, and the
/// once-a-second tick rebuilds only the `StreamBuilder` below this state,
/// not this state itself.
class _AnalogClockState extends ExtendedStatefulWidget<AnalogClock> {
  late _TimeService _timeService;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  /// Initializes the time service with current timezone offset.
  void _initializeServices() {
    final offset =
        widget.utcMinuteOffset ?? DateTime.now().timeZoneOffset.inMinutes;
    _timeService = _UtcTimeService(
      offsetMinutes: offset,
      timeProvider: widget.timeProvider,
    );
  }

  /// Builds the clock configuration for the current widget and theme.
  ///
  /// Reading the theme through [context] registers this state as a
  /// dependent of it, so a theme change triggers a rebuild and a fresh
  /// configuration. Configurations compare by value, so an unchanged one
  /// does not make the painter repaint.
  _ClockConfiguration _configurationFor(BuildContext context) {
    final style = widget.style;
    return _ClockConfiguration(
      dimensions: _ClockDimensions.fromRadius(widget.radius),
      colors: _ClockColors.fromTheme(
        colorScheme: widget.themeProvider(context),
        style: style,
      ),
      style: style,
    );
  }

  @override
  void didUpdateWidget(AnalogClock oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Check if we need to recreate the time service
    final oldOffset =
        oldWidget.utcMinuteOffset ?? DateTime.now().timeZoneOffset.inMinutes;
    final newOffset =
        widget.utcMinuteOffset ?? DateTime.now().timeZoneOffset.inMinutes;

    if (oldOffset != newOffset ||
        oldWidget.timeProvider != widget.timeProvider) {
      _timeService.dispose();
      _initializeServices();
    }
  }

  @override
  void dispose() {
    _timeService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ClockWidget(
      configuration: _configurationFor(context),
      timeService: _timeService,
    );
  }
}
