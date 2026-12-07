// programs/widgetbook_workspace/lib/main.directories.dart
// dart format width=80
// ignore_for_file: depend_on_referenced_packages

import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/packages/analog_clock_widget/face_and_hand_matrix.usecase.dart'
    as analog_clock_widget_face_and_hand_matrix_usecase;
import 'package:widgetbook_workspace/packages/analog_clock_widget/injected_providers.usecase.dart'
    as analog_clock_widget_injected_providers_usecase;
import 'package:widgetbook_workspace/packages/analog_clock_widget/playground.usecase.dart'
    as analog_clock_widget_playground_usecase;
import 'package:widgetbook_workspace/packages/analog_clock_widget/sizing.usecase.dart'
    as analog_clock_widget_sizing_usecase;
import 'package:widgetbook_workspace/packages/analog_clock_widget/themed_presets.usecase.dart'
    as analog_clock_widget_themed_presets_usecase;
import 'package:widgetbook_workspace/packages/analog_clock_widget/timezones.usecase.dart'
    as analog_clock_widget_timezones_usecase;
import 'package:widgetbook_workspace/packages/analog_clock_widget/toggles.usecase.dart'
    as analog_clock_widget_toggles_usecase;
import 'package:widgetbook_workspace/packages/animated_widgets/animated_checkbox/animated_checkbox.usecase.dart'
    as animated_widgets_animated_checkbox_animated_checkbox_usecase;
import 'package:widgetbook_workspace/packages/animated_widgets/contextual_reveal/contextual_reveal.usecase.dart'
    as animated_widgets_contextual_reveal_contextual_reveal_usecase;
import 'package:widgetbook_workspace/packages/animated_widgets/length_colored_border_field/length_colored_border_field.usecase.dart'
    as animated_widgets_length_colored_border_field_length_colored_border_field_usecase;
import 'package:widgetbook_workspace/packages/animated_widgets/pill_widget/pill_widget.usecase.dart'
    as animated_widgets_pill_widget_pill_widget_usecase;
import 'package:widgetbook_workspace/packages/animated_widgets/timed_widget/timed_widget.usecase.dart'
    as animated_widgets_timed_widget_timed_widget_usecase;
import 'package:widgetbook_workspace/packages/app_navigation/dock_screen.usecase.dart'
    as app_navigation_dock_screen_usecase;
import 'package:widgetbook_workspace/packages/app_navigation/more_nav_button.usecase.dart'
    as app_navigation_more_nav_button_usecase;
import 'package:widgetbook_workspace/packages/app_navigation/nav_button.usecase.dart'
    as app_navigation_nav_button_usecase;
import 'package:widgetbook_workspace/packages/app_navigation/rail_screen.usecase.dart'
    as app_navigation_rail_screen_usecase;
import 'package:widgetbook_workspace/packages/app_preferences/abstract_preferences_interface.usecase.dart'
    as app_preferences_abstract_preferences_interface_usecase;
import 'package:widgetbook_workspace/packages/app_preferences/hive_init_mode.usecase.dart'
    as app_preferences_hive_init_mode_usecase;
import 'package:widgetbook_workspace/packages/app_preferences/hive_preferences.usecase.dart'
    as app_preferences_hive_preferences_usecase;
import 'package:widgetbook_workspace/packages/app_preferences/mock_preferences.usecase.dart'
    as app_preferences_mock_preferences_usecase;
import 'package:widgetbook_workspace/packages/border_caption/border_caption.usecase.dart'
    as border_caption_border_caption_usecase;
import 'package:widgetbook_workspace/packages/caption_switch/caption_switch.usecase.dart'
    as caption_switch_caption_switch_usecase;
import 'package:widgetbook_workspace/packages/color_grid/color_grid.usecase.dart'
    as color_grid_color_grid_usecase;
import 'package:widgetbook_workspace/packages/counter_ring/counter_ring.usecase.dart'
    as counter_ring_counter_ring_usecase;
import 'package:widgetbook_workspace/packages/counter_ring/range_progress_ring.usecase.dart'
    as counter_ring_range_progress_ring_usecase;
import 'package:widgetbook_workspace/packages/custom_errors/custom_errors.usecase.dart'
    as custom_errors_custom_errors_usecase;
import 'package:widgetbook_workspace/packages/custom_widgets/crash_screen/crash_screen.usecase.dart'
    as custom_widgets_crash_screen_crash_screen_usecase;
import 'package:widgetbook_workspace/packages/custom_widgets/default_welcome_screen/default_welcome_screen.usecase.dart'
    as custom_widgets_default_welcome_screen_default_welcome_screen_usecase;
import 'package:widgetbook_workspace/packages/custom_widgets/expanding_textfield/expanding_textfield.usecase.dart'
    as custom_widgets_expanding_textfield_expanding_textfield_usecase;
import 'package:widgetbook_workspace/packages/custom_widgets/ice_chip/ice_chip/ice_chip.usecase.dart'
    as custom_widgets_ice_chip_ice_chip_ice_chip_usecase;
import 'package:widgetbook_workspace/packages/custom_widgets/orientation_flex/orientation_flex.usecase.dart'
    as custom_widgets_orientation_flex_orientation_flex_usecase;
import 'package:widgetbook_workspace/packages/custom_widgets/slide_index_stack/slide_index_stack.usecase.dart'
    as custom_widgets_slide_index_stack_slide_index_stack_usecase;
import 'package:widgetbook_workspace/packages/custom_widgets/solid_screen_color/solid_screen_color.usecase.dart'
    as custom_widgets_solid_screen_color_solid_screen_color_usecase;
import 'package:widgetbook_workspace/packages/custom_widgets/uniform_cluster/button_pair.usecase.dart'
    as custom_widgets_uniform_cluster_button_pair_usecase;
import 'package:widgetbook_workspace/packages/custom_widgets/uniform_cluster/uniform_cluster.usecase.dart'
    as custom_widgets_uniform_cluster_uniform_cluster_usecase;
import 'package:widgetbook_workspace/packages/custom_widgets/uninhertied_text/uninherited_text.usecase.dart'
    as custom_widgets_uninhertied_text_uninherited_text_usecase;
import 'package:widgetbook_workspace/packages/data_grid/data_grid.usecase.dart'
    as data_grid_data_grid_usecase;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/date_picker.usecase.dart'
    as datetime_popover_pickers_date_picker_usecase;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/fat_picker.usecase.dart'
    as datetime_popover_pickers_fat_picker_usecase;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/time_picker.usecase.dart'
    as datetime_popover_pickers_time_picker_usecase;
import 'package:widgetbook_workspace/packages/dual_selection/dual_selection.usecase.dart'
    as dual_selection_dual_selection_usecase;
import 'package:widgetbook_workspace/packages/dual_selection/single_selection.usecase.dart'
    as dual_selection_single_selection_usecase;
import 'package:widgetbook_workspace/packages/duration_widget/duration_widget.usecase.dart'
    as duration_widget_duration_widget_usecase;
import 'package:widgetbook_workspace/packages/duration_widget/ticking_duration_widget.usecase.dart'
    as duration_widget_ticking_duration_widget_usecase;
import 'package:widgetbook_workspace/packages/ext_buildcontext/ext_buildcontext.usecase.dart'
    as ext_buildcontext_ext_buildcontext_usecase;
import 'package:widgetbook_workspace/packages/ext_buildcontext/window_size_category.usecase.dart'
    as ext_buildcontext_window_size_category_usecase;
import 'package:widgetbook_workspace/packages/ext_datetime/boundary_timer.usecase.dart'
    as ext_datetime_boundary_timer_usecase;
import 'package:widgetbook_workspace/packages/ext_datetime/datetime_delta.usecase.dart'
    as ext_datetime_datetime_delta_usecase;
import 'package:widgetbook_workspace/packages/ext_datetime/datetime_unit.usecase.dart'
    as ext_datetime_datetime_unit_usecase;
import 'package:widgetbook_workspace/packages/ext_datetime/ext_datetime.usecase.dart'
    as ext_datetime_ext_datetime_usecase;
import 'package:widgetbook_workspace/packages/ext_int/ext_int.usecase.dart'
    as ext_int_ext_int_usecase;
import 'package:widgetbook_workspace/packages/ext_string/ext_string.usecase.dart'
    as ext_string_ext_string_usecase;
import 'package:widgetbook_workspace/packages/ext_widget/extended_stateful_widget.usecase.dart'
    as ext_widget_extended_stateful_widget_usecase;
import 'package:widgetbook_workspace/packages/extensions/color_ext/color_pair.usecase.dart'
    as extensions_color_ext_color_pair_usecase;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking/lib/src/infinite_scroll_picker.usecase.dart'
    as infinite_scroll_picking_lib_src_infinite_scroll_picker_usecase;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking_settings/settings_screen.usecase.dart'
    as infinite_scroll_picking_settings_settings_screen_usecase;
import 'package:widgetbook_workspace/packages/neon/neon_border.usecase.dart'
    as neon_neon_border_usecase;
import 'package:widgetbook_workspace/packages/neon/neon_text.usecase.dart'
    as neon_neon_text_usecase;
import 'package:widgetbook_workspace/packages/ping_pong/ping_pong.usecase.dart'
    as ping_pong_ping_pong_usecase;
import 'package:widgetbook_workspace/packages/position_popover/position_popover.usecase.dart'
    as position_popover_position_popover_usecase;
import 'package:widgetbook_workspace/packages/prism_bubble_widget/animated_prism_bubble.usecase.dart'
    as prism_bubble_widget_animated_prism_bubble_usecase;
import 'package:widgetbook_workspace/packages/prism_bubble_widget/dynamic_prism_bubble.usecase.dart'
    as prism_bubble_widget_dynamic_prism_bubble_usecase;
import 'package:widgetbook_workspace/packages/prism_bubble_widget/prism_bubble_widget.usecase.dart'
    as prism_bubble_widget_prism_bubble_widget_usecase;
import 'package:widgetbook_workspace/packages/random_color_generator/random_color_generator.usecase.dart'
    as random_color_generator_random_color_generator_usecase;
import 'package:widgetbook_workspace/packages/remind_me/notification_permission_status.usecase.dart'
    as remind_me_notification_permission_status_usecase;
import 'package:widgetbook_workspace/packages/remind_me/remind_me.usecase.dart'
    as remind_me_remind_me_usecase;
import 'package:widgetbook_workspace/packages/settings_widget/settings_widget.usecase.dart'
    as settings_widget_settings_widget_usecase;
import 'package:widgetbook_workspace/packages/sincewhen_screens/sincewhen_mini/since_when_mini.usecase.dart'
    as sincewhen_screens_sincewhen_mini_since_when_mini_usecase;
import 'package:widgetbook_workspace/packages/sincewhen_screens/widgets/event_timestamp_row.usecase.dart'
    as sincewhen_screens_widgets_event_timestamp_row_usecase;
import 'package:widgetbook_workspace/packages/sincewhen_screens/widgets/since_when_mini_action_bar.usecase.dart'
    as sincewhen_screens_widgets_since_when_mini_action_bar_usecase;
import 'package:widgetbook_workspace/packages/sincewhen_screens/widgets/since_when_mini_text_column.usecase.dart'
    as sincewhen_screens_widgets_since_when_mini_text_column_usecase;
import 'package:widgetbook_workspace/packages/sincewhen_screens/widgets/sincewhen_mini_timestamp_column.usecase.dart'
    as sincewhen_screens_widgets_sincewhen_mini_timestamp_column_usecase;
import 'package:widgetbook_workspace/packages/sincewhen_screens/widgets/timestamp_row.usecase.dart'
    as sincewhen_screens_widgets_timestamp_row_usecase;
import 'package:widgetbook_workspace/packages/sincewhen_widgets/glossary_card.usecase.dart'
    as sincewhen_widgets_glossary_card_usecase;
import 'package:widgetbook_workspace/packages/sincewhen_widgets/glossary_item_create_dialog.usecase.dart'
    as sincewhen_widgets_glossary_item_create_dialog_usecase;
import 'package:widgetbook_workspace/packages/sliders/hslider_with_buttons.usecase.dart'
    as sliders_hslider_with_buttons_usecase;
import 'package:widgetbook_workspace/packages/sliders/slider_button.usecase.dart'
    as sliders_slider_button_usecase;
import 'package:widgetbook_workspace/packages/spinners/platform_spinner.usecase.dart'
    as spinners_platform_spinner_usecase;
import 'package:widgetbook_workspace/packages/spinners/spin_widget.usecase.dart'
    as spinners_spin_widget_usecase;
import 'package:widgetbook_workspace/packages/splash_framework/splash_screen.usecase.dart'
    as splash_framework_splash_screen_usecase;
import 'package:widgetbook_workspace/packages/sqlite_viewer/lib/src/widgets/sqlite_viewer_page/sqlite_viewer_page.usecase.dart'
    as sqlite_viewer_lib_src_widgets_sqlite_viewer_page_sqlite_viewer_page_usecase;
import 'package:widgetbook_workspace/packages/stacking_widgets/stacking_widgets.usecase.dart'
    as stacking_widgets_stacking_widgets_usecase;
import 'package:widgetbook_workspace/packages/three_d_sphere/three_d_sphere.usecase.dart'
    as three_d_sphere_three_d_sphere_usecase;

final directories = <WidgetbookNode>[
  WidgetbookFolder(
    name: 'analog_clock_widget',
    children: [
      WidgetbookComponent(
        name: 'AnalogClock',
        useCases: [
          WidgetbookUseCase(
            name: 'Face × Hand matrix',
            builder: analog_clock_widget_face_and_hand_matrix_usecase
                .faceAndHandMatrixAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'Injected providers (frozen time)',
            builder: analog_clock_widget_injected_providers_usecase
                .injectedProvidersAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'Playground',
            builder: analog_clock_widget_playground_usecase
                .playgroundAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'Sizing (radius ladder)',
            builder:
                analog_clock_widget_sizing_usecase.sizingAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'Themed presets',
            builder: analog_clock_widget_themed_presets_usecase
                .themedPresetsAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'Toggles (numbers × second hand)',
            builder:
                analog_clock_widget_toggles_usecase.togglesAnalogClockUseCase,
          ),
          WidgetbookUseCase(
            name: 'World clocks (timezones)',
            builder: analog_clock_widget_timezones_usecase
                .timezonesAnalogClockUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'animated_widgets',
    children: [
      WidgetbookComponent(
        name: 'AnimatedCheckbox',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder:
                animated_widgets_animated_checkbox_animated_checkbox_usecase
                    .animatedCheckboxUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ContextualReveal',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder:
                animated_widgets_contextual_reveal_contextual_reveal_usecase
                    .contextualRevealUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'LengthColoredBorderField',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder:
                animated_widgets_length_colored_border_field_length_colored_border_field_usecase
                    .lengthColoredBorderFieldUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'PillWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: animated_widgets_pill_widget_pill_widget_usecase
                .buildPillWidgetUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'TimedWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: animated_widgets_timed_widget_timed_widget_usecase
                .buildTimedWidgetUseCase,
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
            builder:
                app_navigation_dock_screen_usecase.buildDockScreenInteractive,
          ),
          WidgetbookUseCase(
            name: 'Narrow',
            builder: app_navigation_dock_screen_usecase.buildDockScreenNarrow,
          ),
          WidgetbookUseCase(
            name: 'Overflow Selected',
            builder: app_navigation_dock_screen_usecase
                .buildDockScreenOverflowSelected,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'MoreNavButton<NavButtonProperties>',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: app_navigation_more_nav_button_usecase
                .buildMoreNavButtonInteractive,
          ),
          WidgetbookUseCase(
            name: 'State Gallery',
            builder: app_navigation_more_nav_button_usecase
                .buildMoreNavButtonStateGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'NavButton<NavButtonProperties>',
        useCases: [
          WidgetbookUseCase(
            name: 'Content Gallery',
            builder:
                app_navigation_nav_button_usecase.buildNavButtonContentGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                app_navigation_nav_button_usecase.buildNavButtonInteractive,
          ),
          WidgetbookUseCase(
            name: 'State Gallery',
            builder:
                app_navigation_nav_button_usecase.buildNavButtonStateGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'RailScreen<NavButtonProperties>',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                app_navigation_rail_screen_usecase.buildRailScreenInteractive,
          ),
          WidgetbookUseCase(
            name: 'Overflow Selected',
            builder: app_navigation_rail_screen_usecase
                .buildRailScreenOverflowSelected,
          ),
          WidgetbookUseCase(
            name: 'Short',
            builder: app_navigation_rail_screen_usecase.buildRailScreenShort,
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
            builder: app_preferences_abstract_preferences_interface_usecase
                .abstractPreferencesContractAbsent,
          ),
          WidgetbookUseCase(
            name: 'Contract — structural ops',
            builder: app_preferences_abstract_preferences_interface_usecase
                .abstractPreferencesContractStructural,
          ),
          WidgetbookUseCase(
            name: 'Contract — type filtering',
            builder: app_preferences_abstract_preferences_interface_usecase
                .abstractPreferencesContractTyping,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'HiveInitModeShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Overview',
            builder:
                app_preferences_hive_init_mode_usecase.hiveInitModeOverview,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'HivePreferencesShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Playground',
            builder: app_preferences_hive_preferences_usecase
                .hivePreferencesPlayground,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'MockPreferencesShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Playground',
            builder: app_preferences_mock_preferences_usecase
                .mockPreferencesPlayground,
          ),
          WidgetbookUseCase(
            name: 'Test helpers',
            builder: app_preferences_mock_preferences_usecase
                .mockPreferencesTestHelpers,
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
            builder: border_caption_border_caption_usecase
                .alignmentGalleryBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Both borders',
            builder: border_caption_border_caption_usecase
                .bothBordersBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: border_caption_border_caption_usecase
                .interactiveBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Interactive child',
            builder: border_caption_border_caption_usecase
                .interactiveChildBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Long label',
            builder: border_caption_border_caption_usecase
                .longLabelBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'On a Card',
            builder: border_caption_border_caption_usecase
                .onACardBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Outlined form section',
            builder: border_caption_border_caption_usecase
                .outlinedFormSectionBorderCaptionUseCase,
          ),
          WidgetbookUseCase(
            name: 'Outlined interactive',
            builder: border_caption_border_caption_usecase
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
            builder: caption_switch_caption_switch_usecase
                .customCaptionWidgetCaptionSwitchUseCase,
          ),
          WidgetbookUseCase(
            name: 'Disabled',
            builder: caption_switch_caption_switch_usecase
                .disabledCaptionSwitchUseCase,
          ),
          WidgetbookUseCase(
            name: 'Interactive (text)',
            builder: caption_switch_caption_switch_usecase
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
            builder: color_grid_color_grid_usecase.buildColorGridUseCase,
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
            builder: counter_ring_counter_ring_usecase
                .buildCounterRingInteractiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder: counter_ring_counter_ring_usecase
                .buildCounterRingPresetGalleryUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'RangeProgressRing',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: counter_ring_range_progress_ring_usecase
                .buildRangeProgressRingInteractiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder: counter_ring_range_progress_ring_usecase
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
            builder: custom_errors_custom_errors_usecase
                .alreadyInitializedErrorUseCase,
          ),
          WidgetbookUseCase(
            name: 'NotInitializedError',
            builder:
                custom_errors_custom_errors_usecase.notInitializedErrorUseCase,
          ),
          WidgetbookUseCase(
            name: 'PluginError',
            builder: custom_errors_custom_errors_usecase.pluginErrorUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'custom_widgets',
    children: [
      WidgetbookComponent(
        name: 'ButtonPair',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: custom_widgets_uniform_cluster_button_pair_usecase
                .buttonPairUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'CrashScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: custom_widgets_crash_screen_crash_screen_usecase
                .buildCrashScreenUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DefaultWelcomeScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder:
                custom_widgets_default_welcome_screen_default_welcome_screen_usecase
                    .buildDefaultWelcomeScreenUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ExpandingTextField',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder:
                custom_widgets_expanding_textfield_expanding_textfield_usecase
                    .expandingTextFieldUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'IceChip',
        useCases: [
          WidgetbookUseCase(
            name: 'Default (widget child)',
            builder: custom_widgets_ice_chip_ice_chip_ice_chip_usecase
                .buildIceChipDefaultUseCase,
          ),
          WidgetbookUseCase(
            name: 'Text',
            builder: custom_widgets_ice_chip_ice_chip_ice_chip_usecase
                .buildIceChipTextUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'OrientationFlex',
        useCases: [
          WidgetbookUseCase(
            name: 'Login / Register',
            builder: custom_widgets_orientation_flex_orientation_flex_usecase
                .buildOrientationFlexUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SlideIndexedStack',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: custom_widgets_slide_index_stack_slide_index_stack_usecase
                .buildSlideIndexedStackUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SolidScreenColor',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder:
                custom_widgets_solid_screen_color_solid_screen_color_usecase
                    .buildSolidScreenColorUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'UniformCluster',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: custom_widgets_uniform_cluster_uniform_cluster_usecase
                .uniformClusterUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'UninheritedText',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: custom_widgets_uninhertied_text_uninherited_text_usecase
                .buildUninheritedTextUseCase,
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
            builder: data_grid_data_grid_usecase.buildDataGridUseCase,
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
            builder: datetime_popover_pickers_date_picker_usecase
                .buildDatePickerInteractive,
          ),
          WidgetbookUseCase(
            name: 'Leap Day',
            builder: datetime_popover_pickers_date_picker_usecase
                .buildDatePickerLeapDay,
          ),
          WidgetbookUseCase(
            name: 'Narrow Year Range',
            builder: datetime_popover_pickers_date_picker_usecase
                .buildDatePickerNarrowYearRange,
          ),
          WidgetbookUseCase(
            name: 'Size Gallery',
            builder: datetime_popover_pickers_date_picker_usecase
                .buildDatePickerSizeGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'FatPicker',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: datetime_popover_pickers_fat_picker_usecase
                .buildFatPickerInteractive,
          ),
          WidgetbookUseCase(
            name: 'Seconds Gallery',
            builder: datetime_popover_pickers_fat_picker_usecase
                .buildFatPickerSecondsGallery,
          ),
          WidgetbookUseCase(
            name: 'Size Gallery',
            builder: datetime_popover_pickers_fat_picker_usecase
                .buildFatPickerSizeGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'TimePicker',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: datetime_popover_pickers_time_picker_usecase
                .buildTimePickerInteractive,
          ),
          WidgetbookUseCase(
            name: 'Midnight And Noon',
            builder: datetime_popover_pickers_time_picker_usecase
                .buildTimePickerMidnightAndNoon,
          ),
          WidgetbookUseCase(
            name: 'Seconds Gallery',
            builder: datetime_popover_pickers_time_picker_usecase
                .buildTimePickerSecondsGallery,
          ),
          WidgetbookUseCase(
            name: 'Size Gallery',
            builder: datetime_popover_pickers_time_picker_usecase
                .buildTimePickerSizeGallery,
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
            builder: dual_selection_dual_selection_usecase
                .buildDualSelectionInteractiveUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SingleSelection',
        useCases: [
          WidgetbookUseCase(
            name: 'Bounded Scrollable Body',
            builder: dual_selection_single_selection_usecase
                .buildSingleSelectionScrollableBodyUseCase,
          ),
          WidgetbookUseCase(
            name: 'Defaults',
            builder: dual_selection_single_selection_usecase
                .buildSingleSelectionDefaultsUseCase,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: dual_selection_single_selection_usecase
                .buildSingleSelectionInteractiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Square Corners, No Border',
            builder: dual_selection_single_selection_usecase
                .buildSingleSelectionSquareNoBorderUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'duration_widget',
    children: [
      WidgetbookComponent(
        name: 'DurationWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Adaptive Gallery',
            builder: duration_widget_duration_widget_usecase
                .buildDurationWidgetAdaptiveGallery,
          ),
          WidgetbookUseCase(
            name: 'Always Show Days Gallery',
            builder: duration_widget_duration_widget_usecase
                .buildDurationWidgetAlwaysShowDaysGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: duration_widget_duration_widget_usecase
                .buildDurationWidgetInteractive,
          ),
          WidgetbookUseCase(
            name: 'Narrow',
            builder: duration_widget_duration_widget_usecase
                .buildDurationWidgetNarrow,
          ),
          WidgetbookUseCase(
            name: 'Past And Future',
            builder: duration_widget_duration_widget_usecase
                .buildDurationWidgetPastAndFuture,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'TickingDurationWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Form Gallery',
            builder: duration_widget_ticking_duration_widget_usecase
                .buildTickingDurationWidgetFormGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: duration_widget_ticking_duration_widget_usecase
                .buildTickingDurationWidgetInteractive,
          ),
          WidgetbookUseCase(
            name: 'Interval Gallery',
            builder: duration_widget_ticking_duration_widget_usecase
                .buildTickingDurationWidgetIntervalGallery,
          ),
          WidgetbookUseCase(
            name: 'Through Zero',
            builder: duration_widget_ticking_duration_widget_usecase
                .buildTickingDurationWidgetThroughZero,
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
            builder: ext_buildcontext_ext_buildcontext_usecase.keyboardUseCase,
          ),
          WidgetbookUseCase(
            name: 'orientation',
            builder:
                ext_buildcontext_ext_buildcontext_usecase.orientationUseCase,
          ),
          WidgetbookUseCase(
            name: 'widgetBounds / widgetGlobalOffset',
            builder: ext_buildcontext_ext_buildcontext_usecase.geometryUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'WindowSizeCategory',
        useCases: [
          WidgetbookUseCase(
            name: 'Breakpoint Gallery',
            builder: ext_buildcontext_window_size_category_usecase
                .buildWindowSizeCategoryBreakpointGallery,
          ),
          WidgetbookUseCase(
            name: 'Current Window',
            builder: ext_buildcontext_window_size_category_usecase
                .buildWindowSizeCategoryCurrentWindow,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ext_buildcontext_window_size_category_usecase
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
        name: 'BoundaryTimer',
        useCases: [
          WidgetbookUseCase(
            name: 'Fails On Third Tick',
            builder: ext_datetime_boundary_timer_usecase
                .buildBoundaryTimerFailsOnThirdTick,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ext_datetime_boundary_timer_usecase
                .buildBoundaryTimerInteractive,
          ),
          WidgetbookUseCase(
            name: 'Stops After Five',
            builder: ext_datetime_boundary_timer_usecase
                .buildBoundaryTimerStopsAfterFive,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DateTimeDelta',
        useCases: [
          WidgetbookUseCase(
            name: 'Calendar Gallery',
            builder: ext_datetime_datetime_delta_usecase
                .buildDateTimeDeltaCalendarGallery,
          ),
          WidgetbookUseCase(
            name: 'Direction Gallery',
            builder: ext_datetime_datetime_delta_usecase
                .buildDateTimeDeltaDirectionGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ext_datetime_datetime_delta_usecase
                .buildDateTimeDeltaInteractive,
          ),
          WidgetbookUseCase(
            name: 'Window Gallery',
            builder: ext_datetime_datetime_delta_usecase
                .buildDateTimeDeltaWindowGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DateTimeUnit',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                ext_datetime_datetime_unit_usecase.buildDateTimeUnitInteractive,
          ),
          WidgetbookUseCase(
            name: 'Sublist Gallery',
            builder: ext_datetime_datetime_unit_usecase
                .buildDateTimeUnitSublistGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ExtDateTimeShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'isLeapYear',
            builder: ext_datetime_ext_datetime_usecase.isLeapYearUseCase,
          ),
          WidgetbookUseCase(
            name: 'isWithin',
            builder: ext_datetime_ext_datetime_usecase.isWithinUseCase,
          ),
          WidgetbookUseCase(
            name: 'next',
            builder: ext_datetime_ext_datetime_usecase.nextUseCase,
          ),
          WidgetbookUseCase(
            name: 'toDisplay / timeStamp',
            builder: ext_datetime_ext_datetime_usecase.toDisplayUseCase,
          ),
          WidgetbookUseCase(
            name: 'truncate',
            builder: ext_datetime_ext_datetime_usecase.truncateUseCase,
          ),
          WidgetbookUseCase(
            name: 'unique',
            builder: ext_datetime_ext_datetime_usecase.uniqueUseCase,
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
            builder: ext_int_ext_int_usecase.toColorUseCase,
          ),
          WidgetbookUseCase(
            name: 'toSpeech / toSimpleSpeech',
            builder: ext_int_ext_int_usecase.toSpeechUseCase,
          ),
          WidgetbookUseCase(
            name: 'toUtc',
            builder: ext_int_ext_int_usecase.toUtcUseCase,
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
            builder: ext_string_ext_string_usecase
                .buildMicrosecondsInteractiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder: ext_string_ext_string_usecase
                .buildMicrosecondsPresetGalleryUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'PixelSizeShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                ext_string_ext_string_usecase.buildPixelSizeInteractiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder: ext_string_ext_string_usecase
                .buildPixelSizePresetGalleryUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'ext_widget',
    children: [
      WidgetbookComponent(
        name: 'ExtendedStatefulWidget<StatefulWidget>',
        useCases: [
          WidgetbookUseCase(
            name: 'Hook Event Log',
            builder: ext_widget_extended_stateful_widget_usecase
                .buildExtendedStatefulWidgetHookEventLogUseCase,
          ),
          WidgetbookUseCase(
            name: 'Initial Values',
            builder: ext_widget_extended_stateful_widget_usecase
                .buildExtendedStatefulWidgetInitialValuesUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'extensions',
    children: [
      WidgetbookComponent(
        name: 'ColorPair',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                extensions_color_ext_color_pair_usecase.colorPairInteractive,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder: extensions_color_ext_color_pair_usecase.colorPairGallery,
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
            builder:
                infinite_scroll_picking_lib_src_infinite_scroll_picker_usecase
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
            builder: infinite_scroll_picking_settings_settings_screen_usecase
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
            builder: neon_neon_border_usecase.buildNeonBorderColourGallery,
          ),
          WidgetbookUseCase(
            name: 'Extension',
            builder: neon_neon_border_usecase.buildNeonBorderExtension,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: neon_neon_border_usecase.buildNeonBorderInteractive,
          ),
          WidgetbookUseCase(
            name: 'Radius Gallery',
            builder: neon_neon_border_usecase.buildNeonBorderRadiusGallery,
          ),
          WidgetbookUseCase(
            name: 'Width Gallery',
            builder: neon_neon_border_usecase.buildNeonBorderWidthGallery,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'NeonText',
        useCases: [
          WidgetbookUseCase(
            name: 'Colour Gallery',
            builder: neon_neon_text_usecase.buildNeonTextColourGallery,
          ),
          WidgetbookUseCase(
            name: 'Distance Gallery',
            builder: neon_neon_text_usecase.buildNeonTextDistanceGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: neon_neon_text_usecase.buildNeonTextInteractive,
          ),
          WidgetbookUseCase(
            name: 'Overflow Gallery',
            builder: neon_neon_text_usecase.buildNeonTextOverflowGallery,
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
            builder: ping_pong_ping_pong_usecase.interactivePingPong,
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
            builder: position_popover_position_popover_usecase
                .buildPositionPopoverAlignmentGalleryUseCase,
          ),
          WidgetbookUseCase(
            name: 'Date Field',
            builder: position_popover_position_popover_usecase
                .buildPositionPopoverDateFieldUseCase,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: position_popover_position_popover_usecase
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
            builder: prism_bubble_widget_animated_prism_bubble_usecase
                .buildAnimatedPrismBubbleUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DynamicPrismBubble',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: prism_bubble_widget_dynamic_prism_bubble_usecase
                .buildDynamicPrismBubbleUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'PrismBubbleWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Custom (Knobs)',
            builder: prism_bubble_widget_prism_bubble_widget_usecase
                .buildCustomPrismBubbleUseCase,
          ),
          WidgetbookUseCase(
            name: 'Factory Dark',
            builder: prism_bubble_widget_prism_bubble_widget_usecase
                .buildDarkFactoryPrismBubbleUseCase,
          ),
          WidgetbookUseCase(
            name: 'Factory Light',
            builder: prism_bubble_widget_prism_bubble_widget_usecase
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
            builder: random_color_generator_random_color_generator_usecase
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
            builder: remind_me_notification_permission_status_usecase
                .notificationPermissionStatusOverview,
          ),
          WidgetbookUseCase(
            name: 'State picker',
            builder: remind_me_notification_permission_status_usecase
                .notificationPermissionStatusPicker,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'RemindMeShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'API reference',
            builder: remind_me_remind_me_usecase.remindMeApiReference,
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
            builder:
                settings_widget_settings_widget_usecase.settingsWidgetUseCase,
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
            builder: sincewhen_screens_widgets_event_timestamp_row_usecase
                .buildEventTimestampRowEmptyUseCase,
          ),
          WidgetbookUseCase(
            name: 'With value',
            builder: sincewhen_screens_widgets_event_timestamp_row_usecase
                .buildEventTimestampRowWithValueUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SinceWhenMini',
        useCases: [
          WidgetbookUseCase(
            name: 'Create flow',
            builder: sincewhen_screens_sincewhen_mini_since_when_mini_usecase
                .buildSinceWhenMiniCreateFlowUseCase,
          ),
          WidgetbookUseCase(
            name: 'Edit flow',
            builder: sincewhen_screens_sincewhen_mini_since_when_mini_usecase
                .buildSinceWhenMiniEditFlowUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SinceWhenMiniActionBar',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                sincewhen_screens_widgets_since_when_mini_action_bar_usecase
                    .buildSinceWhenMiniActionBarUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SinceWhenMiniTextColumn',
        useCases: [
          WidgetbookUseCase(
            name: 'Empty',
            builder:
                sincewhen_screens_widgets_since_when_mini_text_column_usecase
                    .buildSinceWhenMiniTextColumnEmptyUseCase,
          ),
          WidgetbookUseCase(
            name: 'Pre-filled',
            builder:
                sincewhen_screens_widgets_since_when_mini_text_column_usecase
                    .buildSinceWhenMiniTextColumnPreFilledUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SinceWhenMiniTimestampColumn',
        useCases: [
          WidgetbookUseCase(
            name: 'Create mode',
            builder:
                sincewhen_screens_widgets_sincewhen_mini_timestamp_column_usecase
                    .buildSinceWhenMiniTimestampColumnCreateUseCase,
          ),
          WidgetbookUseCase(
            name: 'Edit mode',
            builder:
                sincewhen_screens_widgets_sincewhen_mini_timestamp_column_usecase
                    .buildSinceWhenMiniTimestampColumnEditUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'TimestampRow',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: sincewhen_screens_widgets_timestamp_row_usecase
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
            builder:
                sincewhen_widgets_glossary_card_usecase.defaultGlossaryCard,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'GlossaryItemCreateDialog',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: sincewhen_widgets_glossary_item_create_dialog_usecase
                .glossaryItemCreateDialogDefaultUseCase,
          ),
          WidgetbookUseCase(
            name: 'Inline Presentation',
            builder: sincewhen_widgets_glossary_item_create_dialog_usecase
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
            builder: sliders_hslider_with_buttons_usecase
                .buildHSliderWithButtonsGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: sliders_hslider_with_buttons_usecase
                .buildHSliderWithButtonsInteractive,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SliderButton',
        useCases: [
          WidgetbookUseCase(
            name: 'Gallery',
            builder: sliders_slider_button_usecase.buildSliderButtonGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: sliders_slider_button_usecase.buildSliderButtonInteractive,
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
            builder:
                spinners_platform_spinner_usecase.buildPlatformSpinnerGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: spinners_platform_spinner_usecase
                .buildPlatformSpinnerInteractive,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'SpinWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Controlled',
            builder: spinners_spin_widget_usecase.buildSpinWidgetControlled,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: spinners_spin_widget_usecase.buildSpinWidgetInteractive,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'splash_framework',
    children: [
      WidgetbookComponent(
        name: 'SplashScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder:
                splash_framework_splash_screen_usecase.buildSplashScreenUseCase,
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
            builder:
                sqlite_viewer_lib_src_widgets_sqlite_viewer_page_sqlite_viewer_page_usecase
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
            builder: stacking_widgets_stacking_widgets_usecase
                .buildStackingWidgetsUseCase,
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
            builder:
                three_d_sphere_three_d_sphere_usecase.buildThreeDSphereUseCase,
          ),
        ],
      ),
    ],
  ),
];
