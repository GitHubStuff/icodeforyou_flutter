// packages/haptic_intensity/lib/haptic_intensity.dart
import 'dart:async' show unawaited;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart' show ValueChanged, VoidCallback;
import 'package:p_log/p_log.dart' show PLog;

/// The strength of haptic feedback a control gives when the user acts on it.
///
/// Each strength maps to exactly one [HapticFeedback] call, so a widget can
/// expose the feedback it gives as a single, declarative parameter instead
/// of hard-coding a platform call. The two values that are not strengths are
/// [primary], which stands for another value, and [none], which is silent:
///
/// ```dart
/// class MyButton extends StatelessWidget {
///   const MyButton({required this.onTap, this.haptic = .light, super.key});
///
///   final VoidCallback? onTap;
///   final HapticIntensity haptic;
///
///   @override
///   Widget build(BuildContext context) =>
///     IconButton(icon: const Icon(Icons.add), onPressed: haptic.wrap(onTap));
/// }
/// ```
///
/// ## Firing
///
/// [trigger] fires the feedback directly. [wrap] and [wrapValue] decorate a
/// callback so the feedback fires immediately before it runs; both pass a
/// `null` callback straight through, which keeps a disabled control disabled
/// without any extra branching at the call site.
///
/// ## The app-wide intensity
///
/// [primary] is not a strength of its own. It defers to [primaryTarget], a
/// single process-wide setting, so every control that declares `.primary`
/// follows one switch. Set it once at start-up (or from a settings screen)
/// and every `.primary` control changes with it:
///
/// ```dart
/// HapticIntensity.primaryTarget = .medium;
/// ```
///
/// ## Platform behaviour
///
/// Every call is fire-and-forget. Nothing is felt on desktop or in the iOS
/// simulator. On the web the browser's vibration API is used, so a phone
/// whose browser supports it does vibrate. iOS and Android each interpret
/// the impact strengths in their own way, so treat the levels as relative
/// intent, not a guaranteed sensation.
///
/// Use [none] to silence feedback while keeping the same wiring; it is the
/// right default for controls that fire on every pointer move, such as a
/// continuous slider.
enum HapticIntensity {
  /// A light impact, as [HapticFeedback.lightImpact].
  ///
  /// Suits frequent, low-stakes actions: stepping a value, toggling a chip.
  lightImpact,

  /// A medium impact, as [HapticFeedback.mediumImpact].
  ///
  /// Suits deliberate actions: confirming a choice, submitting a form.
  mediumImpact,

  /// A heavy impact, as [HapticFeedback.heavyImpact].
  ///
  /// Suits rare, significant actions: completing a flow, a destructive step.
  heavyImpact,

  /// A selection click, as [HapticFeedback.selectionClick].
  ///
  /// The subtle tick platforms use when the user moves through a picker or
  /// segmented control.
  selectionClick,

  /// A success notification, as [HapticFeedback.successNotification]
  successNotification,

  /// A plain vibration, as [HapticFeedback.vibrate].
  ///
  /// Longer and less refined than the impacts; reserved for alerts rather
  /// than acknowledgements.
  vibrate,

  /// A warning notifation
  warningNotification,

  /// An error notification
  errorNotification,

  /// Whatever [primaryTarget] is currently set to.
  ///
  /// Declare this on controls that should follow the app-wide setting
  /// rather than a fixed strength. [resolve] returns the concrete value it
  /// stands for at the moment of the call.
  primary,

  /// No feedback at all.
  ///
  /// [trigger] returns immediately and [wrap] and [wrapValue] still decorate
  /// their callbacks, so a caller can switch feedback off without changing
  /// how it wires the control.
  none;

  /// The value [primaryTarget] holds until something sets it.
  static const HapticIntensity initialPrimaryTarget = .lightImpact;

  static HapticIntensity _primaryTarget = initialPrimaryTarget;

  /// The concrete intensity that [primary] resolves to.
  ///
  /// Process-wide: changing it affects every control that declares
  /// [primary] from the next trigger onward. Starts as
  /// [initialPrimaryTarget].
  static HapticIntensity get primaryTarget => _primaryTarget;

  /// Sets the intensity that [primary] resolves to.
  ///
  /// Throws an [ArgumentError] for [primary] itself, which would otherwise
  /// make [trigger] recurse without end. [none] is accepted and silences
  /// every [primary] control at once.
  static set primaryTarget(HapticIntensity value) {
    if (value == HapticIntensity.primary) {
      throw ArgumentError.value(
        value,
        'value',
        'primaryTarget must be a concrete intensity, not primary',
      );
    }
    _primaryTarget = value;
  }

  /// Restores [primaryTarget] to [initialPrimaryTarget].
  ///
  /// Intended for test tear-down, so one test's setting cannot leak into
  /// the next.
  static void resetPrimaryTarget() => _primaryTarget = initialPrimaryTarget;

  /// The concrete intensity this value fires as.
  ///
  /// Every value resolves to itself except [primary], which resolves to
  /// [primaryTarget]. The result is never [primary].
  HapticIntensity resolve() => this == .primary ? _primaryTarget : this;

  /// Fires the feedback for this intensity.
  ///
  /// Returns at once; the platform call is not awaited. [none] does nothing,
  /// and [primary] fires whatever [primaryTarget] is set to.
  ///
  /// [primary] delegates to [primaryTarget], which its setter guarantees is
  /// never [primary] itself, so the delegation always ends after one step.
  void trigger() {
    PLog.d('Haptic intesity: $this');
    switch (this) {
      case .lightImpact:
        unawaited(HapticFeedback.lightImpact());
      case .mediumImpact:
        unawaited(HapticFeedback.mediumImpact());
      case .heavyImpact:
        unawaited(HapticFeedback.heavyImpact());
      case .selectionClick:
        unawaited(HapticFeedback.selectionClick());
      case .vibrate:
        unawaited(HapticFeedback.vibrate());
      case .primary:
        _primaryTarget.trigger();
      case .none:
        return;
      case HapticIntensity.successNotification:
        unawaited(HapticFeedback.successNotification());
      case HapticIntensity.warningNotification:
        unawaited(HapticFeedback.warningNotification());
      case HapticIntensity.errorNotification:
        unawaited(HapticFeedback.errorNotification());
    }
  }

  /// Decorates [callback] so this feedback fires immediately before it.
  ///
  /// Returns `null` when [callback] is `null`, so a control that treats a
  /// `null` callback as "disabled" (every Material button, for instance)
  /// stays disabled and gives no feedback:
  ///
  /// ```dart
  /// IconButton(
  ///   icon: const Icon(Icons.add),
  ///   onPressed: .light.wrap(onTap),
  /// )
  /// ```
  ///
  /// The feedback fires on every invocation of the returned closure. When
  /// this is [none] the closure is still created and [callback] still
  /// runs; only the platform call is skipped. [primary] is resolved at
  /// each invocation, not when the closure is created, so a later change to
  /// [primaryTarget] is picked up by already-built widgets.
  ///
  /// See also:
  ///
  /// * [wrapValue], the same decoration for callbacks that take a value.
  VoidCallback? wrap(VoidCallback? callback) {
    if (callback == null) return null;

    return () {
      trigger();
      callback();
    };
  }

  /// Decorates [callback] so this feedback fires immediately before it,
  /// for callbacks that receive a value.
  ///
  /// The counterpart of [wrap] for [ValueChanged] signatures such as
  /// `Switch.onChanged`, `Slider.onChanged` or
  /// `SegmentedButton.onSelectionChanged`. [T] is inferred from the
  /// callback, so no type argument is needed at the call site:
  ///
  /// ```dart
  /// Switch(
  ///   value: isOn,
  ///   onChanged: HapticIntensity.selection.wrapValue(onToggled),
  /// )
  /// ```
  ///
  /// Returns `null` when [callback] is `null`, preserving the control's
  /// disabled state exactly as [wrap] does.
  ValueChanged<T>? wrapValue<T>(ValueChanged<T>? callback) {
    if (callback == null) return null;

    return (value) {
      trigger();
      callback(value);
    };
  }
}
