// programs/since_when_dev/lib/splash/default_splash_art.dart

import 'package:flutter/widgets.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show AnimationRange, SequencedGrow, SequencedOpacity, SequencedRotation;
import 'package:since_when_dev/gen/assets.gen.dart' show Assets;

/// A splash presentation widget that animates the primary brand icon through
/// orchestrated opacity, rotation, and scale sequences.
///
/// Combines [SequencedOpacity], [SequencedRotation], and [SequencedGrow] to
/// choreograph a composite entrance animation for [Assets.iconer].
///
/// See also:
///
///  * [SequencedOpacity], which animates the widget's alpha channel.
///  * [SequencedRotation], which animates the widget's rotational angle.
///  * [SequencedGrow], which animates the widget's scale factor.
class DefaultSplashArt extends StatelessWidget {
  /// Creates a [DefaultSplashArt] animation widget.
  const DefaultSplashArt({super.key});

  /// Name for navigation route
  static const String route = '/default_splash_art';

  static const double _iconDimension = 240;

  static const List<AnimationRange> _fadeRanges = [
    AnimationRange(
      begin: 0.3,
      end: 0.5,
      duration: Duration(milliseconds: 950),
    ),
    AnimationRange(
      begin: 0.5,
      end: 1,
      duration: Duration(milliseconds: 100),
    ),
  ];

  static const List<AnimationRange> _growRanges = [
    AnimationRange(
      begin: 0,
      end: 1.5,
      duration: Duration(milliseconds: 950),
    ),
    AnimationRange(
      begin: 1.5,
      end: 1,
      duration: Duration(milliseconds: 100),
    ),
  ];

  static const List<AnimationRange> _rotateRanges = [
    AnimationRange(
      begin: 0.3,
      end: 0.85,
      duration: Duration(milliseconds: 850),
    ),
    AnimationRange(
      begin: 0.85,
      end: 1,
      duration: Duration(milliseconds: 200),
    ),
  ];

  @override
  Widget build(BuildContext context) => SequencedOpacity(
    ranges: _fadeRanges,
    child: SequencedRotation(
      ranges: _rotateRanges,
      child: SequencedGrow(
        ranges: _growRanges,
        child: Center(
          child: SizedBox.square(
            dimension: _iconDimension,
            child: ClipOval(
              child: Assets.iconer.image(fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    ),
  );
}
