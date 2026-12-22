// programs/widgetbook_workspace/lib/main.directories.dart
// dart format width=80
// ignore_for_file: depend_on_referenced_packages

import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/packages/analog_clock_widget/face_and_hand_matrix.usecase.dart'
    as analog_clock_widget_face_and_hand_matrix;
import 'package:widgetbook_workspace/packages/analog_clock_widget/injected_providers.usecase.dart'
    as analog_clock_widget_injected_providers;
import 'package:widgetbook_workspace/packages/analog_clock_widget/playground.usecase.dart'
    as analog_clock_widget_playground;
import 'package:widgetbook_workspace/packages/analog_clock_widget/sizing.usecase.dart'
    as analog_clock_widget_sizing;
import 'package:widgetbook_workspace/packages/analog_clock_widget/themed_presets.usecase.dart'
    as analog_clock_widget_themed_presets;
import 'package:widgetbook_workspace/packages/analog_clock_widget/timezones.usecase.dart'
    as analog_clock_widget_timezones;
import 'package:widgetbook_workspace/packages/analog_clock_widget/toggles.usecase.dart'
    as analog_clock_widget_toggles;
import 'package:widgetbook_workspace/packages/app_navigation/dock_screen.usecase.dart'
    as app_navigation_dock_screen;
import 'package:widgetbook_workspace/packages/app_navigation/more_nav_button.usecase.dart'
    as app_navigation_more_nav_button;
import 'package:widgetbook_workspace/packages/app_navigation/nav_button.usecase.dart'
    as app_navigation_nav_button;
import 'package:widgetbook_workspace/packages/app_navigation/rail_screen.usecase.dart'
    as app_navigation_rail_screen;
import 'package:widgetbook_workspace/packages/app_preferences/abstract_preferences_interface.usecase.dart'
    as app_preferences_abstract_preferences_interface;
import 'package:widgetbook_workspace/packages/app_preferences/hive_init_mode.usecase.dart'
    as app_preferences_hive_init_mode;
import 'package:widgetbook_workspace/packages/app_preferences/hive_preferences.usecase.dart'
    as app_preferences_hive_preferences;
import 'package:widgetbook_workspace/packages/app_preferences/mock_preferences.usecase.dart'
    as app_preferences_mock_preferences;
import 'package:widgetbook_workspace/packages/border_caption/border_caption.usecase.dart'
    as border_caption_border_caption;
import 'package:widgetbook_workspace/packages/caption_switch/caption_switch.usecase.dart'
    as caption_switch_caption_switch;
import 'package:widgetbook_workspace/packages/color_grid/color_grid.usecase.dart'
    as color_grid_color_grid;
import 'package:widgetbook_workspace/packages/counter_ring/counter_ring.usecase.dart'
    as counter_ring_counter_ring;
import 'package:widgetbook_workspace/packages/counter_ring/range_progress_ring.usecase.dart'
    as counter_ring_range_progress_ring;
import 'package:widgetbook_workspace/packages/custom_errors/custom_errors.usecase.dart'
    as custom_errors_custom_errors;
import 'package:widgetbook_workspace/packages/data_grid/data_grid.usecase.dart'
    as data_grid_data_grid;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/date_picker.usecase.dart'
    as datetime_popover_pickers_date_picker;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/fat_picker.usecase.dart'
    as datetime_popover_pickers_fat_picker;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/time_picker.usecase.dart'
    as datetime_popover_pickers_time_picker;
import 'package:widgetbook_workspace/packages/dual_selection/dual_selection.usecase.dart'
    as dual_selection_dual_selection;
import 'package:widgetbook_workspace/packages/dual_selection/single_selection.usecase.dart'
    as dual_selection_single_selection;
import 'package:widgetbook_workspace/packages/ext_buildcontext/ext_buildcontext.usecase.dart'
    as ext_buildcontext_ext_buildcontext;
import 'package:widgetbook_workspace/packages/ext_buildcontext/window_size_category.usecase.dart'
    as ext_buildcontext_window_size_category;
import 'package:widgetbook_workspace/packages/ext_datetime/datetime_unit.usecase.dart'
    as ext_datetime_datetime_unit;
import 'package:widgetbook_workspace/packages/ext_datetime/ext_datetime.usecase.dart'
    as ext_datetime_ext_datetime;
import 'package:widgetbook_workspace/packages/ext_int/ext_int.usecase.dart'
    as ext_int_ext_int;
import 'package:widgetbook_workspace/packages/ext_string/ext_string.usecase.dart'
    as ext_string_ext_string;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking/lib/src/infinite_scroll_picker.usecase.dart'
    as infinite_scroll_picking_infinite_scroll_picker;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking_settings/settings_screen.usecase.dart'
    as infinite_scroll_picking_settings_settings_screen;
import 'package:widgetbook_workspace/packages/neon/neon_border.usecase.dart'
    as neon_neon_border;
import 'package:widgetbook_workspace/packages/neon/neon_text.usecase.dart'
    as neon_neon_text;
import 'package:widgetbook_workspace/packages/ping_pong/ping_pong.usecase.dart'
    as ping_pong_ping_pong;
import 'package:widgetbook_workspace/packages/position_popover/position_popover.usecase.dart'
    as position_popover_position_popover;
import 'package:widgetbook_workspace/packages/prism_bubble_widget/animated_prism_bubble.usecase.dart'
    as prism_bubble_widget_animated_prism_bubble;
import 'package:widgetbook_workspace/packages/prism_bubble_widget/dynamic_prism_bubble.usecase.dart'
    as prism_bubble_widget_dynamic_prism_bubble;
import 'package:widgetbook_workspace/packages/prism_bubble_widget/prism_bubble_widget.usecase.dart'
    as prism_bubble_widget_prism_bubble_widget;
import 'package:widgetbook_workspace/packages/random_color_generator/random_color_generator.usecase.dart'
    as random_color_generator_random_color_generator;
import 'package:widgetbook_workspace/packages/remind_me/notification_permission_status.usecase.dart'
    as remind_me_notification_permission_status;
import 'package:widgetbook_workspace/packages/remind_me/remind_me.usecase.dart'
    as remind_me_remind_me;
import 'package:widgetbook_workspace/packages/settings_widget/settings_widget.usecase.dart'
    as settings_widget_settings_widget;
import 'package:widgetbook_workspace/packages/sincewhen_screens/sincewhen_mini/since_when_mini.usecase.dart'
    as sincewhen_screens_sincewhen_mini_since_when_mini;
import 'package:widgetbook_workspace/packages/sincewhen_screens/widgets/event_timestamp_row.usecase.dart'
    as sincewhen_screens_widgets_event_timestamp_row;
import 'package:widgetbook_workspace/packages/sincewhen_screens/widgets/since_when_mini_action_bar.usecase.dart'
    as sincewhen_screens_widgets_since_when_mini_action_bar;
import 'package:widgetbook_workspace/packages/sincewhen_screens/widgets/since_when_mini_text_column.usecase.dart'
    as sincewhen_screens_widgets_since_when_mini_text_column;
import 'package:widgetbook_workspace/packages/sincewhen_screens/widgets/sincewhen_mini_timestamp_column.usecase.dart'
    as sincewhen_screens_widgets_sincewhen_mini_timestamp_column;
import 'package:widgetbook_workspace/packages/sincewhen_screens/widgets/timestamp_row.usecase.dart'
    as sincewhen_screens_widgets_timestamp_row;
import 'package:widgetbook_workspace/packages/sincewhen_widgets/glossary_card.usecase.dart'
    as sincewhen_widgets_glossary_card;
import 'package:widgetbook_workspace/packages/sincewhen_widgets/glossary_item_create_dialog.usecase.dart'
    as sincewhen_widgets_glossary_item_create_dialog;
import 'package:widgetbook_workspace/packages/sliders/hslider_with_buttons.usecase.dart'
    as sliders_hslider_with_buttons;
import 'package:widgetbook_workspace/packages/sliders/slider_button.usecase.dart'
    as sliders_slider_button;
import 'package:widgetbook_workspace/packages/spinners/platform_spinner.usecase.dart'
    as spinners_platform_spinner;
import 'package:widgetbook_workspace/packages/spinners/spin_widget.usecase.dart'
    as spinners_spin_widget;
import 'package:widgetbook_workspace/packages/sqlite_viewer/lib/src/widgets/sqlite_viewer_page/sqlite_viewer_page.usecase.dart'
    as sqlite_viewer_widgets_sqlite_viewer_page_sqlite_viewer_page;
import 'package:widgetbook_workspace/packages/stacking_widgets/stacking_widgets.usecase.dart'
    as stacking_widgets_stacking_widgets;
import 'package:widgetbook_workspace/packages/theme_mode_widget/theme_mode_widget.usecase.dart'
    as theme_mode_widget_theme_mode_widget;
import 'package:widgetbook_workspace/packages/three_d_sphere/three_d_sphere.usecase.dart'
    as three_d_sphere_three_d_sphere;

final directories = <WidgetbookNode>[
  WidgetbookFolder(
    name: 'analog_clock_widget',
    children: [
      WidgetbookComponent(
        name: 'AnalogClock',
        useCases: [
          WidgetbookUseCase(
            name: 'Face × Hand matrix',
            builder: analog_clock_widget_face_and_hand_matrix
                .faceAndHandMatrixAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'Injected providers (frozen time)',
            builder: analog_clock_widget_injected_providers
                .injectedProvidersAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'Playground',
            builder:
                analog_clock_widget_playground.playgroundAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'Sizing (radius ladder)',
            builder: analog_clock_widget_sizing.sizingAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'Themed presets',
            builder: analog_clock_widget_themed_presets
                .themedPresetsAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'Toggles (numbers × second hand)',
            builder: analog_clock_widget_toggles.togglesAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'World clocks (timezones)',
            builder: analog_clock_widget_timezones.timezonesAnalogClockUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'app_navigation',
    children: [
      WidgetbookComponent(
        name: 'DockScreen<NavButtonProperties>',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: app_navigation_dock_screen.buildDockScreenInteractive,
          ),
          WidgetbookUseCase(
            name: 'Narrow',
            builder: app_navigation_dock_screen.buildDockScreenNarrow,
          ),
          WidgetbookUseCase(
            name: 'Overflow Selected',
            builder: app_navigation_dock_screen.buildDockScreenOverflowSelected,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'MoreNavButton<NavButtonProperties>',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                app_navigation_more_nav_button.buildMoreNavButtonInteractive,
          ),
          WidgetbookUseCase(
            name: 'State Gallery',
            builder:
                app_navigation_more_nav_button.buildMoreNavButtonStateGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'NavButton<NavButtonProperties>',
        useCases: [
          WidgetbookUseCase(
            name: 'Content Gallery',
            builder: app_navigation_nav_button.buildNavButtonContentGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: app_navigation_nav_button.buildNavButtonInteractive,
          ),
          WidgetbookUseCase(
            name: 'State Gallery',
            builder: app_navigation_nav_button.buildNavButtonStateGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'RailScreen<NavButtonProperties>',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: app_navigation_rail_screen.buildRailScreenInteractive,
          ),
          WidgetbookUseCase(
            name: 'Overflow Selected',
            builder: app_navigation_rail_screen.buildRailScreenOverflowSelected,
          ),
          WidgetbookUseCase(
            name: 'Short',
            builder: app_navigation_rail_screen.buildRailScreenShort,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'app_preferences',
    children: [
      WidgetbookComponent(
        name: 'AbstractPreferencesInterfaceShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Contract — absent keys',
            builder: app_preferences_abstract_preferences_interface
                .abstractPreferencesContractAbsent,
          ),
          WidgetbookUseCase(
            name: 'Contract — structural ops',
            builder: app_preferences_abstract_preferences_interface
                .abstractPreferencesContractStructural,
          ),
          WidgetbookUseCase(
            name: 'Contract — type filtering',
            builder: app_preferences_abstract_preferences_interface
                .abstractPreferencesContractTyping,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'HiveInitModeShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Overview',
            builder: app_preferences_hive_init_mode.hiveInitModeOverview,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'HivePreferencesShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Playground',
            builder: app_preferences_hive_preferences.hivePreferencesPlayground,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'MockPreferencesShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Playground',
            builder: app_preferences_mock_preferences.mockPreferencesPlayground,
          ),
          WidgetbookUseCase(
            name: 'Test helpers',
            builder:
                app_preferences_mock_preferences.mockPreferencesTestHelpers,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'border_caption',
    children: [
      WidgetbookComponent(
        name: 'BorderCaption',
        useCases: [
          WidgetbookUseCase(
            name: 'Alignment gallery',
            builder: border_caption_border_caption
                .alignmentGalleryBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Both borders',
            builder:
                border_caption_border_caption.bothBordersBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                border_caption_border_caption.interactiveBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Interactive child',
            builder: border_caption_border_caption
                .interactiveChildBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Long label',
            builder:
                border_caption_border_caption.longLabelBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'On a Card',
            builder: border_caption_border_caption.onACardBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Outlined form section',
            builder: border_caption_border_caption
                .outlinedFormSectionBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Outlined interactive',
            builder: border_caption_border_caption
                .outlinedInteractiveBorderCaptionUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'caption_switch',
    children: [
      WidgetbookComponent(
        name: 'CaptionSwitch',
        useCases: [
          WidgetbookUseCase(
            name: 'Custom caption widget',
            builder: caption_switch_caption_switch
                .customCaptionWidgetCaptionSwitchUseCase,
          ),
          WidgetbookUseCase(
            name: 'Disabled',
            builder: caption_switch_caption_switch.disabledCaptionSwitchUseCase,
          ),
          WidgetbookUseCase(
            name: 'Interactive (text)',
            builder: caption_switch_caption_switch
                .interactiveTextCaptionSwitchUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'color_grid',
    children: [
      WidgetbookComponent(
        name: 'ColorGrid',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: color_grid_color_grid.buildColorGridUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'counter_ring',
    children: [
      WidgetbookComponent(
        name: 'CounterRing',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                counter_ring_counter_ring.buildCounterRingInteractiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder:
                counter_ring_counter_ring.buildCounterRingPresetGalleryUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'RangeProgressRing',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: counter_ring_range_progress_ring
                .buildRangeProgressRingInteractiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder: counter_ring_range_progress_ring
                .buildRangeProgressRingPresetGalleryUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'custom_errors',
    children: [
      WidgetbookComponent(
        name: 'CustomErrorsShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'AlreadyInitializedError',
            builder: custom_errors_custom_errors.alreadyInitializedErrorUseCase,
          ),
          WidgetbookUseCase(
            name: 'NotInitializedError',
            builder: custom_errors_custom_errors.notInitializedErrorUseCase,
          ),
          WidgetbookUseCase(
            name: 'PluginError',
            builder: custom_errors_custom_errors.pluginErrorUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'data_grid',
    children: [
      WidgetbookComponent(
        name: 'DataGrid',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: data_grid_data_grid.buildDataGridUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'datetime_popover_pickers',
    children: [
      WidgetbookComponent(
        name: 'DatePicker',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                datetime_popover_pickers_date_picker.buildDatePickerInteractive,
          ),
          WidgetbookUseCase(
            name: 'Leap Day',
            builder:
                datetime_popover_pickers_date_picker.buildDatePickerLeapDay,
          ),
          WidgetbookUseCase(
            name: 'Narrow Year Range',
            builder: datetime_popover_pickers_date_picker
                .buildDatePickerNarrowYearRange,
          ),
          WidgetbookUseCase(
            name: 'Size Gallery',
            builder:
                datetime_popover_pickers_date_picker.buildDatePickerSizeGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'FatPicker',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                datetime_popover_pickers_fat_picker.buildFatPickerInteractive,
          ),
          WidgetbookUseCase(
            name: 'Seconds Gallery',
            builder: datetime_popover_pickers_fat_picker
                .buildFatPickerSecondsGallery,
          ),
          WidgetbookUseCase(
            name: 'Size Gallery',
            builder:
                datetime_popover_pickers_fat_picker.buildFatPickerSizeGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'TimePicker',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                datetime_popover_pickers_time_picker.buildTimePickerInteractive,
          ),
          WidgetbookUseCase(
            name: 'Midnight And Noon',
            builder: datetime_popover_pickers_time_picker
                .buildTimePickerMidnightAndNoon,
          ),
          WidgetbookUseCase(
            name: 'Seconds Gallery',
            builder: datetime_popover_pickers_time_picker
                .buildTimePickerSecondsGallery,
          ),
          WidgetbookUseCase(
            name: 'Size Gallery',
            builder:
                datetime_popover_pickers_time_picker.buildTimePickerSizeGallery,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'dual_selection',
    children: [
      WidgetbookComponent(
        name: 'DualSelection',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: dual_selection_dual_selection
                .buildDualSelectionInteractiveUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SingleSelection',
        useCases: [
          WidgetbookUseCase(
            name: 'Bounded Scrollable Body',
            builder: dual_selection_single_selection
                .buildSingleSelectionScrollableBodyUseCase,
          ),
          WidgetbookUseCase(
            name: 'Defaults',
            builder: dual_selection_single_selection
                .buildSingleSelectionDefaultsUseCase,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: dual_selection_single_selection
                .buildSingleSelectionInteractiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Square Corners, No Border',
            builder: dual_selection_single_selection
                .buildSingleSelectionSquareNoBorderUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'ext_buildcontext',
    children: [
      WidgetbookComponent(
        name: 'ExtBuildContextShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'isKeyboardOpen / hideKeyboard',
            builder: ext_buildcontext_ext_buildcontext.keyboardUseCase,
          ),
          WidgetbookUseCase(
            name: 'orientation',
            builder: ext_buildcontext_ext_buildcontext.orientationUseCase,
          ),
          WidgetbookUseCase(
            name: 'widgetBounds / widgetGlobalOffset',
            builder: ext_buildcontext_ext_buildcontext.geometryUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'WindowSizeCategory',
        useCases: [
          WidgetbookUseCase(
            name: 'Breakpoint Gallery',
            builder: ext_buildcontext_window_size_category
                .buildWindowSizeCategoryBreakpointGallery,
          ),
          WidgetbookUseCase(
            name: 'Current Window',
            builder: ext_buildcontext_window_size_category
                .buildWindowSizeCategoryCurrentWindow,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ext_buildcontext_window_size_category
                .buildWindowSizeCategoryInteractive,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'ext_datetime',
    children: [
      WidgetbookComponent(
        name: 'DateTimeUnit',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ext_datetime_datetime_unit.buildDateTimeUnitInteractive,
          ),
          WidgetbookUseCase(
            name: 'Sublist Gallery',
            builder: ext_datetime_datetime_unit.buildDateTimeUnitSublistGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ExtDateTimeShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'isLeapYear',
            builder: ext_datetime_ext_datetime.isLeapYearUseCase,
          ),
          WidgetbookUseCase(
            name: 'isWithin',
            builder: ext_datetime_ext_datetime.isWithinUseCase,
          ),
          WidgetbookUseCase(
            name: 'next',
            builder: ext_datetime_ext_datetime.nextUseCase,
          ),
          WidgetbookUseCase(
            name: 'toDisplay / timeStamp',
            builder: ext_datetime_ext_datetime.toDisplayUseCase,
          ),
          WidgetbookUseCase(
            name: 'truncate',
            builder: ext_datetime_ext_datetime.truncateUseCase,
          ),
          WidgetbookUseCase(
            name: 'unique',
            builder: ext_datetime_ext_datetime.uniqueUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'ext_int',
    children: [
      WidgetbookComponent(
        name: 'ExtIntShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'toColor',
            builder: ext_int_ext_int.toColorUseCase,
          ),
          WidgetbookUseCase(
            name: 'toSpeech / toSimpleSpeech',
            builder: ext_int_ext_int.toSpeechUseCase,
          ),
          WidgetbookUseCase(
            name: 'toUtc',
            builder: ext_int_ext_int.toUtcUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'ext_string',
    children: [
      WidgetbookComponent(
        name: 'MicrosecondsShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ext_string_ext_string.buildMicrosecondsInteractiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder:
                ext_string_ext_string.buildMicrosecondsPresetGalleryUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'PixelSizeShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ext_string_ext_string.buildPixelSizeInteractiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder: ext_string_ext_string.buildPixelSizePresetGalleryUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'infinite_scroll_picking',
    children: [
      WidgetbookComponent(
        name: 'InfiniteScrollPicker<dynamic, dynamic>',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: infinite_scroll_picking_infinite_scroll_picker
                .infiniteScrollPickerUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'infinite_scroll_picking_settings',
    children: [
      WidgetbookComponent(
        name: 'SettingsScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: infinite_scroll_picking_settings_settings_screen
                .settingsScreenUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'neon',
    children: [
      WidgetbookComponent(
        name: 'NeonBorder',
        useCases: [
          WidgetbookUseCase(
            name: 'Colour Gallery',
            builder: neon_neon_border.buildNeonBorderColourGallery,
          ),
          WidgetbookUseCase(
            name: 'Extension',
            builder: neon_neon_border.buildNeonBorderExtension,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: neon_neon_border.buildNeonBorderInteractive,
          ),
          WidgetbookUseCase(
            name: 'Radius Gallery',
            builder: neon_neon_border.buildNeonBorderRadiusGallery,
          ),
          WidgetbookUseCase(
            name: 'Width Gallery',
            builder: neon_neon_border.buildNeonBorderWidthGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'NeonText',
        useCases: [
          WidgetbookUseCase(
            name: 'Colour Gallery',
            builder: neon_neon_text.buildNeonTextColourGallery,
          ),
          WidgetbookUseCase(
            name: 'Distance Gallery',
            builder: neon_neon_text.buildNeonTextDistanceGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: neon_neon_text.buildNeonTextInteractive,
          ),
          WidgetbookUseCase(
            name: 'Overflow Gallery',
            builder: neon_neon_text.buildNeonTextOverflowGallery,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'ping_pong',
    children: [
      WidgetbookComponent(
        name: 'PingPong',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ping_pong_ping_pong.interactivePingPong,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'position_popover',
    children: [
      WidgetbookComponent(
        name: 'PositionPopover',
        useCases: [
          WidgetbookUseCase(
            name: 'Alignment Gallery',
            builder: position_popover_position_popover
                .buildPositionPopoverAlignmentGalleryUseCase,
          ),
          WidgetbookUseCase(
            name: 'Date Field',
            builder: position_popover_position_popover
                .buildPositionPopoverDateFieldUseCase,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: position_popover_position_popover
                .buildPositionPopoverInteractiveUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'prism_bubble_widget',
    children: [
      WidgetbookComponent(
        name: 'AnimatedPrismBubble',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: prism_bubble_widget_animated_prism_bubble
                .buildAnimatedPrismBubbleUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DynamicPrismBubble',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: prism_bubble_widget_dynamic_prism_bubble
                .buildDynamicPrismBubbleUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'PrismBubbleWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Custom (Knobs)',
            builder: prism_bubble_widget_prism_bubble_widget
                .buildCustomPrismBubbleUseCase,
          ),
          WidgetbookUseCase(
            name: 'Factory Dark',
            builder: prism_bubble_widget_prism_bubble_widget
                .buildDarkFactoryPrismBubbleUseCase,
          ),
          WidgetbookUseCase(
            name: 'Factory Light',
            builder: prism_bubble_widget_prism_bubble_widget
                .buildLightFactoryPrismBubbleUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'random_color_generator',
    children: [
      WidgetbookComponent(
        name: 'RandomColorGeneratorShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Palette',
            builder: random_color_generator_random_color_generator
                .randomColorGeneratorUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'remind_me',
    children: [
      WidgetbookComponent(
        name: 'NotificationPermissionStatusShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'All states overview',
            builder: remind_me_notification_permission_status
                .notificationPermissionStatusOverview,
          ),
          WidgetbookUseCase(
            name: 'State picker',
            builder: remind_me_notification_permission_status
                .notificationPermissionStatusPicker,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'RemindMeShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'API reference',
            builder: remind_me_remind_me.remindMeApiReference,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'settings_widget',
    children: [
      WidgetbookComponent(
        name: 'SettingsWidgetShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: settings_widget_settings_widget.settingsWidgetUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'sincewhen_screens',
    children: [
      WidgetbookComponent(
        name: 'EventTimestampRow',
        useCases: [
          WidgetbookUseCase(
            name: 'Empty',
            builder: sincewhen_screens_widgets_event_timestamp_row
                .buildEventTimestampRowEmptyUseCase,
          ),
          WidgetbookUseCase(
            name: 'With value',
            builder: sincewhen_screens_widgets_event_timestamp_row
                .buildEventTimestampRowWithValueUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SinceWhenMini',
        useCases: [
          WidgetbookUseCase(
            name: 'Create flow',
            builder: sincewhen_screens_sincewhen_mini_since_when_mini
                .buildSinceWhenMiniCreateFlowUseCase,
          ),
          WidgetbookUseCase(
            name: 'Edit flow',
            builder: sincewhen_screens_sincewhen_mini_since_when_mini
                .buildSinceWhenMiniEditFlowUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SinceWhenMiniActionBar',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: sincewhen_screens_widgets_since_when_mini_action_bar
                .buildSinceWhenMiniActionBarUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SinceWhenMiniTextColumn',
        useCases: [
          WidgetbookUseCase(
            name: 'Empty',
            builder: sincewhen_screens_widgets_since_when_mini_text_column
                .buildSinceWhenMiniTextColumnEmptyUseCase,
          ),
          WidgetbookUseCase(
            name: 'Pre-filled',
            builder: sincewhen_screens_widgets_since_when_mini_text_column
                .buildSinceWhenMiniTextColumnPreFilledUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SinceWhenMiniTimestampColumn',
        useCases: [
          WidgetbookUseCase(
            name: 'Create mode',
            builder: sincewhen_screens_widgets_sincewhen_mini_timestamp_column
                .buildSinceWhenMiniTimestampColumnCreateUseCase,
          ),
          WidgetbookUseCase(
            name: 'Edit mode',
            builder: sincewhen_screens_widgets_sincewhen_mini_timestamp_column
                .buildSinceWhenMiniTimestampColumnEditUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'TimestampRow',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: sincewhen_screens_widgets_timestamp_row
                .buildTimestampRowUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'sincewhen_widgets',
    children: [
      WidgetbookComponent(
        name: 'GlossaryCard',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: sincewhen_widgets_glossary_card.defaultGlossaryCard,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'GlossaryItemCreateDialog',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: sincewhen_widgets_glossary_item_create_dialog
                .glossaryItemCreateDialogDefaultUseCase,
          ),
          WidgetbookUseCase(
            name: 'Inline Presentation',
            builder: sincewhen_widgets_glossary_item_create_dialog
                .glossaryItemCreateDialogInlineUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'sliders',
    children: [
      WidgetbookComponent(
        name: 'HSliderWithButtons',
        useCases: [
          WidgetbookUseCase(
            name: 'Gallery',
            builder:
                sliders_hslider_with_buttons.buildHSliderWithButtonsGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                sliders_hslider_with_buttons.buildHSliderWithButtonsInteractive,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SliderButton',
        useCases: [
          WidgetbookUseCase(
            name: 'Gallery',
            builder: sliders_slider_button.buildSliderButtonGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: sliders_slider_button.buildSliderButtonInteractive,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'spinners',
    children: [
      WidgetbookComponent(
        name: 'PlatformSpinner',
        useCases: [
          WidgetbookUseCase(
            name: 'Gallery',
            builder: spinners_platform_spinner.buildPlatformSpinnerGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: spinners_platform_spinner.buildPlatformSpinnerInteractive,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SpinWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Controlled',
            builder: spinners_spin_widget.buildSpinWidgetControlled,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: spinners_spin_widget.buildSpinWidgetInteractive,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'sqlite_viewer',
    children: [
      WidgetbookComponent(
        name: 'SqliteViewerPage',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: sqlite_viewer_widgets_sqlite_viewer_page_sqlite_viewer_page
                .sqliteViewerPageUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'stacking_widgets',
    children: [
      WidgetbookComponent(
        name: 'StackingWidgets',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder:
                stacking_widgets_stacking_widgets.buildStackingWidgetsUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'theme_mode_widget',
    children: [
      WidgetbookComponent(
        name: 'ThemeModeWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Gallery',
            builder:
                theme_mode_widget_theme_mode_widget.buildThemeModeWidgetGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: theme_mode_widget_theme_mode_widget
                .buildThemeModeWidgetInteractive,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'three_d_sphere',
    children: [
      WidgetbookComponent(
        name: 'ThreeDSphere',
        useCases: [
          WidgetbookUseCase(
            name: 'Parametric',
            builder: three_d_sphere_three_d_sphere.buildThreeDSphereUseCase,
          ),
        ],
      ),
    ],
  ),
];
