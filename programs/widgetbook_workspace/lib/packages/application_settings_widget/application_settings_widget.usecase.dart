// programs/widgetbook_workspace/lib/packages/application_settings_widget/application_settings_widget.usecase.dart
import 'package:application_settings_widget/application_settings_widget.dart'
    show CupertinoSettings, MaterialSettings;
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoColors,
        CupertinoListTile,
        CupertinoListTileChevron,
        CupertinoSearchTextField;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const int _defaultCount = 20;
const double _keyboardHeight = 300;
const String _searchHint = 'Search settings';

const List<({IconData icon, String label})> _samples = [
  (icon: Icons.wifi, label: 'Wi-Fi'),
  (icon: Icons.bluetooth, label: 'Bluetooth'),
  (icon: Icons.notifications, label: 'Notifications'),
  (icon: Icons.volume_up, label: 'Sound'),
  (icon: Icons.brightness_6, label: 'Display'),
  (icon: Icons.battery_full, label: 'Battery'),
  (icon: Icons.lock, label: 'Privacy'),
  (icon: Icons.storage, label: 'Storage'),
];

/// Interactive [CupertinoSettings] with knobs for the caption, the number
/// of settings and the padding.
@widgetbook.UseCase(name: 'Interactive', type: CupertinoSettings)
Widget buildCupertinoSettingsInteractive(BuildContext context) {
  final caption = context.knobs.string(
    label: 'Caption',
    initialValue: 'Settings',
  );
  final count = _countKnob(context);
  final padding = _paddingKnobs(context);

  return _CupertinoStage(
    child: CupertinoSettings(
      searchWidget: const _CupertinoSearch(),
      captionWidget: _CupertinoCaption(caption),
      settings: _cupertinoSettings(count),
      padding: padding,
    ),
  );
}

/// [CupertinoSettings] with its search raised above a simulated keyboard.
@widgetbook.UseCase(name: 'Keyboard Open', type: CupertinoSettings)
Widget buildCupertinoSettingsKeyboardOpen(BuildContext context) {
  return _CupertinoStage(
    child: _SimulatedKeyboard(
      child: CupertinoSettings(
        searchWidget: const _CupertinoSearch(),
        captionWidget: const _CupertinoCaption('Settings'),
        settings: _cupertinoSettings(_defaultCount),
      ),
    ),
  );
}

/// Interactive [MaterialSettings] with knobs for the number of settings
/// and the padding.
@widgetbook.UseCase(name: 'Interactive', type: MaterialSettings)
Widget buildMaterialSettingsInteractive(BuildContext context) {
  final count = _countKnob(context);
  final padding = _paddingKnobs(context);

  return Material(
    child: MaterialSettings(
      searchWidget: const _MaterialSearch(),
      settings: _materialSettings(count),
      padding: padding,
    ),
  );
}

/// [MaterialSettings] whose last setting scrolls clear of a simulated
/// keyboard.
@widgetbook.UseCase(name: 'Keyboard Open', type: MaterialSettings)
Widget buildMaterialSettingsKeyboardOpen(BuildContext context) {
  return Material(
    child: _SimulatedKeyboard(
      child: MaterialSettings(
        searchWidget: const _MaterialSearch(),
        settings: _materialSettings(_defaultCount),
      ),
    ),
  );
}

int _countKnob(BuildContext context) {
  return context.knobs.int.slider(
    label: 'Number of settings',
    initialValue: _defaultCount,
    min: 0,
    max: 50,
  );
}

EdgeInsets _paddingKnobs(BuildContext context) {
  final horizontal = context.knobs.double.slider(
    label: 'Horizontal padding',
    initialValue: 16,
    min: 0,
    max: 48,
  );
  final vertical = context.knobs.double.slider(
    label: 'Vertical padding',
    initialValue: 8,
    min: 0,
    max: 48,
  );
  return EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);
}

({IconData icon, String label}) _sampleAt(int index) {
  return _samples[index % _samples.length];
}

List<Widget> _cupertinoSettings(int count) {
  return [
    for (var index = 0; index < count; index++)
      _CupertinoSetting(
        icon: _sampleAt(index).icon,
        label: _sampleAt(index).label,
      ),
  ];
}

List<Widget> _materialSettings(int count) {
  return [
    for (var index = 0; index < count; index++)
      _MaterialSetting(
        icon: _sampleAt(index).icon,
        label: _sampleAt(index).label,
      ),
  ];
}

/// Grouped backdrop matching Apple's Settings app.
///
/// Deliberately not a `Scaffold`, which would consume the keyboard inset
/// before the settings widget could react to it.
final class _CupertinoStage extends StatelessWidget {
  const _CupertinoStage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      child: child,
    );
  }
}

/// Reports an open keyboard to [child] and paints a slab in its place.
final class _SimulatedKeyboard extends StatelessWidget {
  const _SimulatedKeyboard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              viewInsets: const EdgeInsets.only(bottom: _keyboardHeight),
            ),
            child: child,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: _keyboardHeight,
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Center(child: Text('Keyboard')),
          ),
        ),
      ],
    );
  }
}

/// Opaque search field, so settings stay unreadable behind it.
final class _CupertinoSearch extends StatelessWidget {
  const _CupertinoSearch();

  @override
  Widget build(BuildContext context) {
    return CupertinoSearchTextField(
      placeholder: _searchHint,
      backgroundColor: CupertinoColors.systemGrey5.resolveFrom(context),
    );
  }
}

final class _CupertinoCaption extends StatelessWidget {
  const _CupertinoCaption(this.caption);

  final String caption;

  @override
  Widget build(BuildContext context) {
    return Text(
      caption,
      style: TextStyle(
        color: CupertinoColors.label.resolveFrom(context),
        fontSize: 34,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

final class _CupertinoSetting extends StatelessWidget {
  const _CupertinoSetting({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: CupertinoListTile(
        backgroundColor: CupertinoColors.secondarySystemGroupedBackground
            .resolveFrom(context),
        leading: Icon(icon),
        title: Text(label),
        trailing: const CupertinoListTileChevron(),
      ),
    );
  }
}

final class _MaterialSearch extends StatelessWidget {
  const _MaterialSearch();

  @override
  Widget build(BuildContext context) {
    return const SearchBar(
      hintText: _searchHint,
      leading: Icon(Icons.search),
    );
  }
}

final class _MaterialSetting extends StatelessWidget {
  const _MaterialSetting({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(leading: Icon(icon), title: Text(label)),
    );
  }
}
