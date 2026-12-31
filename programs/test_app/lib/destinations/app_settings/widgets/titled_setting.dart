// programs/test_app/lib/destinations/app_settings/widgets/titled_setting.dart
import 'package:gap/gap.dart' show Gap;
import 'package:material_ui/material_ui.dart';

/// A bold [title] above the [child] that changes the setting.
///
/// Gives every setting on the settings screen the same heading style
/// and spacing.
final class TitledSetting extends StatelessWidget {
  /// Creates a setting headed by [title].
  const new({required this.title, required this.child, super.key});

  static const double _titleGap = 4;

  /// The heading shown above [child].
  final String title;

  /// The control that changes the setting.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.bold);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: titleStyle),
        const Gap(_titleGap),
        child,
      ],
    );
  }
}
