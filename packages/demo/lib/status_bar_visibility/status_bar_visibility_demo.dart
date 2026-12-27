// packages/demo/lib/status_bar_visibility/status_bar_visibility_demo.dart

import 'package:material_ui/material_ui.dart';
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;

/// A minimal "dumb" widget for exercising a [StatusBarVisibilityAbstract]
/// implementation by hand.
///
/// Exercises every member of the contract:
/// - [StatusBarVisibilityAbstract.initialize]
/// - [StatusBarVisibilityAbstract.setStatusBarVisibility]
/// - [StatusBarVisibilityAbstract.isInitialized]
/// - [StatusBarVisibilityAbstract.isBarHidden]
///
/// Shows the raw query results and a derived status as read-only text, and
/// offers three actions: initialize, show, and hide. Each button is enabled
/// only while the contract allows its call: Initialize until the controller
/// is initialized, Show and Hide from then on, and none of them while a call
/// is in flight.
///
/// Must be placed under a [Scaffold] so that feedback can be shown via
/// [SnackBar].
class StatusBarVisibilityDemo extends StatefulWidget {
  /// Creates a [StatusBarVisibilityDemo] driving [controller].
  const StatusBarVisibilityDemo({required this.controller, super.key});

  /// The platform implementation under test.
  final StatusBarVisibilityAbstract controller;

  @override
  State<StatusBarVisibilityDemo> createState() =>
      _StatusBarVisibilityDemoState();
}

class _StatusBarVisibilityDemoState extends State<StatusBarVisibilityDemo> {
  /// Initial state passed to [StatusBarVisibilityAbstract.initialize].
  /// Change by hand to exercise the other branch.
  static const bool _withBarHidden = false;

  static const _notInitialized = 'Not Initialized';
  static const _notSupported = 'Not Supported';
  static const _hidden = 'Status Bar Hidden';
  static const _visible = 'Status Bar Visible';
  static const _unavailable = 'n/a';
  static const _notSupportedMessage =
      'Status bar visibility is not supported on this platform';

  /// `null` until a contract call has reported. A `false` return from
  /// either async contract method means the platform is not supported.
  bool? _isSupported;

  /// Whether a contract call is waiting on the platform.
  bool _isBusy = false;

  StatusBarVisibilityAbstract get _controller => widget.controller;

  bool get _canInitialize => !_isBusy && !_controller.isInitialized();

  bool get _canSetVisibility => !_isBusy && _controller.isInitialized();

  String get _status {
    if (_isSupported == false) return _notSupported;
    if (!_controller.isInitialized()) return _notInitialized;
    return _controller.isBarHidden() ? _hidden : _visible;
  }

  /// The raw [StatusBarVisibilityAbstract.isBarHidden] result.
  ///
  /// The query throws until the controller is initialized, so it is only
  /// made from then on.
  String get _isBarHiddenReadout => _controller.isInitialized()
      ? '${_controller.isBarHidden()}'
      : _unavailable;

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Runs one async contract [call], keeping the buttons disabled while it
  /// is in flight and recording whether the platform supported it.
  Future<void> _run(Future<bool> Function() call) async {
    setState(() => _isBusy = true);
    try {
      final isSupported = await call();
      if (!mounted) return;
      setState(() => _isSupported = isSupported);
      if (!isSupported) _toast(_notSupportedMessage);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _onInitialize() =>
      _run(() => _controller.initialize(isHidden: _withBarHidden));

  Future<void> _onSetVisibility({required bool isHidden}) =>
      _run(() => _controller.setStatusBarVisibility(isHidden: isHidden));

  Widget _row(BuildContext context, String label, String value) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('$label: ', style: style),
        Text(value, style: style?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_status, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        _row(context, 'isInitialized()', '${_controller.isInitialized()}'),
        _row(context, 'isBarHidden()', _isBarHiddenReadout),
        _row(context, 'withBarHidden', '$_withBarHidden'),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _canInitialize ? _onInitialize : null,
          child: const Text('Initialize Status Bar Visibility'),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _canSetVisibility
              ? () => _onSetVisibility(isHidden: false)
              : null,
          child: const Text('Show Status Bar'),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _canSetVisibility
              ? () => _onSetVisibility(isHidden: true)
              : null,
          child: const Text('Hide Status Bar'),
        ),
      ],
    );
  }
}
