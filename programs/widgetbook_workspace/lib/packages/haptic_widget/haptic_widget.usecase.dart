// programs/widgetbook_workspace/lib/packages/haptic_widget/haptic_widget.usecase.dart
import 'dart:async' show unawaited;

import 'package:async_storage/async_storage.dart' show AsyncStorageAbstract;
import 'package:flutter_bloc/flutter_bloc.dart' show BlocBuilder, BlocProvider;
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:haptic_widget/haptic_widget.dart'
    show HapticCubit, HapticLabel, HapticWidget;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Interactive [HapticWidget] with knobs for the nine labels and the
/// intensity selected when the use case opens.
@widgetbook.UseCase(name: 'Interactive', type: HapticWidget)
Widget buildHapticWidgetInteractive(BuildContext context) {
  final initial = context.knobs.object.dropdown<_Choice>(
    label: 'Initial intensity',
    options: _Choice.values,
    initialOption: _Choice.light,
    labelBuilder: (choice) => choice.caption,
  );

  return _Stage(
    child: _Provided(
      initial: initial.intensity,
      child: _picker(
        (choice) => Text(
          context.knobs.string(
            label: '${choice.caption} label',
            initialValue: choice.caption,
          ),
        ),
      ),
    ),
  );
}

/// Four label styles sharing one [HapticCubit], so a choice made in any
/// of them moves the selection in all of them.
@widgetbook.UseCase(name: 'Label Gallery', type: HapticWidget)
Widget buildHapticWidgetLabelGallery(BuildContext context) {
  final descriptionStyle = Theme.of(context).textTheme.bodySmall;

  return _Stage(
    child: _Provided(
      initial: HapticIntensity.mediumImpact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          _picker((choice) => Text(choice.caption)),
          const HapticWidget(
            light: HapticLabel.light('Light'),
            medium: HapticLabel.medium('Medium'),
            heavy: HapticLabel.heavy('Heavy'),
            selection: HapticLabel.selection('Tick'),
            vibrate: HapticLabel.vibrate('Buzz'),
            success: HapticLabel.success('Success'),
            warning: HapticLabel.warning('Warning'),
            error: HapticLabel.error('Error'),
            none: HapticLabel.none('Off'),
          ),
          _picker(
            (choice) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(choice.caption),
                Text(choice.description, style: descriptionStyle),
              ],
            ),
          ),
          _picker(
            (choice) => Text(
              '${choice.caption}: a deliberately long label that has to '
              'wrap onto several lines beside its radio button',
            ),
          ),
        ],
      ),
    ),
  );
}

/// [HapticWidget] whose choice outlives its [HapticCubit].
///
/// The relaunch button resets [HapticIntensity.primaryTarget] and
/// replaces the cubit, as restarting an app does, and the new cubit
/// restores the choice with [HapticCubit.load].
@widgetbook.UseCase(name: 'Persistence', type: HapticWidget)
Widget buildHapticWidgetPersistence(BuildContext context) {
  return const _Stage(child: _RelaunchDemo());
}

/// [HapticWidget] above a button that plays [HapticIntensity.primary],
/// which follows the choice from its next tap.
@widgetbook.UseCase(name: 'Primary Target', type: HapticWidget)
Widget buildHapticWidgetPrimaryTarget(BuildContext context) {
  return _Stage(
    child: _Provided(
      initial: .lightImpact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          _picker((choice) => Text(choice.caption)),
          const _PrimaryButton(),
        ],
      ),
    ),
  );
}

/// Builds a [HapticWidget] whose labels all come from [labelFor].
HapticWidget _picker(Widget Function(_Choice choice) labelFor) {
  return HapticWidget(
    light: labelFor(_Choice.light),
    medium: labelFor(_Choice.medium),
    heavy: labelFor(_Choice.heavy),
    selection: labelFor(_Choice.selection),
    vibrate: labelFor(_Choice.vibrate),
    success: labelFor(_Choice.success),
    warning: labelFor(_Choice.warning),
    error: labelFor(_Choice.error),
    none: labelFor(_Choice.none),
  );
}

/// Demo label content for each intensity that [HapticWidget] offers.
enum _Choice {
  light(intensity: .lightImpact, caption: 'Light', description: 'A gentle tap'),
  medium(
    intensity: HapticIntensity.mediumImpact,
    caption: 'Medium',
    description: 'A firmer tap',
  ),
  heavy(
    intensity: HapticIntensity.heavyImpact,
    caption: 'Heavy',
    description: 'A strong thud',
  ),
  selection(
    intensity: HapticIntensity.selectionClick,
    caption: 'Tick',
    description: 'A short click',
  ),
  vibrate(
    intensity: HapticIntensity.vibrate,
    caption: 'Buzz',
    description: 'A full vibration',
  ),
  success(
    intensity: HapticIntensity.successNotification,
    caption: 'Success',
    description: 'Something worked',
  ),
  warning(
    intensity: HapticIntensity.warningNotification,
    caption: 'Warning',
    description: 'Something needs attention',
  ),
  error(
    intensity: HapticIntensity.errorNotification,
    caption: 'Error',
    description: 'Something failed',
  ),
  none(
    intensity: HapticIntensity.none,
    caption: 'Off',
    description: 'No haptics',
  );

  new({
    required this.intensity,
    required this.caption,
    required this.description,
  });

  final HapticIntensity intensity;

  final String caption;

  final String description;
}

/// Scrolling backdrop that supplies the `Material` ancestor and a
/// bounded width.
final class _Stage extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Gives [child] a [HapticCubit] backed by in-memory storage and
/// started at [initial].
///
/// A different [initial] replaces the cubit. [HapticCubit] seeds itself
/// from [HapticIntensity.primaryTarget], so that is set first.
final class _Provided extends StatelessWidget {
  const new({required this.initial, required this.child});

  final HapticIntensity initial;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HapticCubit>(
      key: ValueKey(initial),
      create: (_) {
        HapticIntensity.primaryTarget = initial;
        return HapticCubit(storage: _MemoryStorage());
      },
      child: child,
    );
  }
}

/// Plays [HapticIntensity.primary] and names the intensity it currently
/// stands for.
///
/// Its tap sound is off while that is [HapticIntensity.none].
final class _PrimaryButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HapticCubit, HapticIntensity>(
      builder: (context, intensity) => FilledButton(
        style: FilledButton.styleFrom(enableFeedback: intensity != .none),
        onPressed: () => HapticIntensity.primary.trigger(),
        child: Text('Play primary (${intensity.name})'),
      ),
    );
  }
}

/// A picker whose cubit is replaced on every simulated app launch while
/// its storage is kept.
final class _RelaunchDemo extends StatefulWidget {
  const new();

  @override
  State<_RelaunchDemo> createState() => _RelaunchDemoState();
}

final class _RelaunchDemoState extends State<_RelaunchDemo> {
  final _MemoryStorage _storage = _MemoryStorage();

  int _launch = 1;

  HapticCubit _launchCubit(BuildContext context) {
    HapticIntensity.resetPrimaryTarget();
    final cubit = HapticCubit(storage: _storage);
    unawaited(cubit.load());
    return cubit;
  }

  void _relaunch() => setState(() => _launch++);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Text('Launch $_launch'),
        BlocProvider<HapticCubit>(
          key: ValueKey(_launch),
          create: _launchCubit,
          child: _picker((choice) => Text(choice.caption)),
        ),
        OutlinedButton(
          onPressed: _relaunch,
          child: const Text('Simulate relaunch'),
        ),
      ],
    );
  }
}

/// In-memory [AsyncStorageAbstract], so use cases never touch the
/// device's preferences.
final class _MemoryStorage implements AsyncStorageAbstract {
  final Map<String, String> _values = {};

  @override
  Future<String?> getString(String key) async => _values[key];

  @override
  Future<void> setString(String key, {required String value}) async {
    _values[key] = value;
  }

  @override
  Future<void> clear(String key) async {
    _values.remove(key);
  }
}
