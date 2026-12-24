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
import 'package:widgetbook_workspace/packages/anchored/anchored.usecase.dart'
    as anchored_anchored_usecase;
import 'package:widgetbook_workspace/packages/animated_checkbox/animated_checkbox.usecase.dart'
    as animated_checkbox_animated_checkbox_usecase;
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
import 'package:widgetbook_workspace/packages/application_settings_widget/application_settings_widget.usecase.dart'
    as application_settings_widget_application_settings_widget_usecase;
import 'package:widgetbook_workspace/packages/border_caption/border_caption.usecase.dart'
    as border_caption_border_caption_usecase;
import 'package:widgetbook_workspace/packages/boundary_timer/boundary_timer.usecase.dart'
    as boundary_timer_boundary_timer_usecase;
import 'package:widgetbook_workspace/packages/caption_switch/caption_switch.usecase.dart'
    as caption_switch_caption_switch_usecase;
import 'package:widgetbook_workspace/packages/color_grid/color_grid.usecase.dart'
    as color_grid_color_grid_usecase;
import 'package:widgetbook_workspace/packages/contextual_reveal/contextual_reveal.usecase.dart'
    as contextual_reveal_contextual_reveal_usecase;
import 'package:widgetbook_workspace/packages/contextual_reveal/contextual_reveal_theme.usecase.dart'
    as contextual_reveal_contextual_reveal_theme_usecase;
import 'package:widgetbook_workspace/packages/counter_ring/counter_ring.usecase.dart'
    as counter_ring_counter_ring_usecase;
import 'package:widgetbook_workspace/packages/counter_ring/range_progress_ring.usecase.dart'
    as counter_ring_range_progress_ring_usecase;
import 'package:widgetbook_workspace/packages/crash_screen/crash_screen.usecase.dart'
    as crash_screen_crash_screen_usecase;
import 'package:widgetbook_workspace/packages/custom_errors/custom_errors.usecase.dart'
    as custom_errors_custom_errors_usecase;
import 'package:widgetbook_workspace/packages/data_grid/data_grid.usecase.dart'
    as data_grid_data_grid_usecase;
import 'package:widgetbook_workspace/packages/datetime_delta/datetime_delta.usecase.dart'
    as datetime_delta_datetime_delta_usecase;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/date_picker.usecase.dart'
    as datetime_popover_pickers_date_picker_usecase;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/fat_picker.usecase.dart'
    as datetime_popover_pickers_fat_picker_usecase;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/time_picker.usecase.dart'
    as datetime_popover_pickers_time_picker_usecase;
import 'package:widgetbook_workspace/packages/dip_scale/dip_scale.usecase.dart'
    as dip_scale_dip_scale_usecase;
import 'package:widgetbook_workspace/packages/dual_selection/dual_selection.usecase.dart'
    as dual_selection_dual_selection_usecase;
import 'package:widgetbook_workspace/packages/dual_selection/single_selection.usecase.dart'
    as dual_selection_single_selection_usecase;
import 'package:widgetbook_workspace/packages/expanding_textfield/expanding_textfield.usecase.dart'
    as expanding_textfield_expanding_textfield_usecase;
import 'package:widgetbook_workspace/packages/ext_buildcontext/ext_buildcontext.usecase.dart'
    as ext_buildcontext_ext_buildcontext_usecase;
import 'package:widgetbook_workspace/packages/ext_buildcontext/window_size_category.usecase.dart'
    as ext_buildcontext_window_size_category_usecase;
import 'package:widgetbook_workspace/packages/ext_color/color_ext.usecase.dart'
    as ext_color_color_ext_usecase;
import 'package:widgetbook_workspace/packages/ext_color/color_pair.usecase.dart'
    as ext_color_color_pair_usecase;
import 'package:widgetbook_workspace/packages/ext_datetime/datetime_unit.usecase.dart'
    as ext_datetime_datetime_unit_usecase;
import 'package:widgetbook_workspace/packages/ext_datetime/ext_datetime.usecase.dart'
    as ext_datetime_ext_datetime_usecase;
import 'package:widgetbook_workspace/packages/ext_duration/duration_ext.usecase.dart'
    as ext_duration_duration_ext_usecase;
import 'package:widgetbook_workspace/packages/ext_int/ext_int.usecase.dart'
    as ext_int_ext_int_usecase;
import 'package:widgetbook_workspace/packages/ext_iterable/iterable_ext.usecase.dart'
    as ext_iterable_iterable_ext_usecase;
import 'package:widgetbook_workspace/packages/ext_string/ext_string.usecase.dart'
    as ext_string_ext_string_usecase;
import 'package:widgetbook_workspace/packages/ext_widget/ext_widget.usecase.dart'
    as ext_widget_ext_widget_usecase;
import 'package:widgetbook_workspace/packages/extended_stateful_widget/extended_stateful_widget.usecase.dart'
    as extended_stateful_widget_extended_stateful_widget_usecase;
import 'package:widgetbook_workspace/packages/haptic_intensity/haptic_intensity.usecase.dart'
    as haptic_intensity_haptic_intensity_usecase;
import 'package:widgetbook_workspace/packages/ice_chip/ice_chip.usecase.dart'
    as ice_chip_ice_chip_usecase;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking/lib/src/infinite_scroll_picker.usecase.dart'
    as infinite_scroll_picking_lib_src_infinite_scroll_picker_usecase;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking_settings/settings_screen.usecase.dart'
    as infinite_scroll_picking_settings_settings_screen_usecase;
import 'package:widgetbook_workspace/packages/json_converts/duration_json_converter.usecase.dart'
    as json_converts_duration_json_converter_usecase;
import 'package:widgetbook_workspace/packages/json_converts/nullable_color_converter.usecase.dart'
    as json_converts_nullable_color_converter_usecase;
import 'package:widgetbook_workspace/packages/launch_splash_screen/launch_splash_screen.usecase.dart'
    as launch_splash_screen_launch_splash_screen_usecase;
import 'package:widgetbook_workspace/packages/length_colored_border_field/length_colored_border_field.usecase.dart'
    as length_colored_border_field_length_colored_border_field_usecase;
import 'package:widgetbook_workspace/packages/neon/neon_border.usecase.dart'
    as neon_neon_border_usecase;
import 'package:widgetbook_workspace/packages/neon/neon_text.usecase.dart'
    as neon_neon_text_usecase;
import 'package:widgetbook_workspace/packages/orientation_flex/aspect_shape.usecase.dart'
    as orientation_flex_aspect_shape_usecase;
import 'package:widgetbook_workspace/packages/orientation_flex/orientation_flex.usecase.dart'
    as orientation_flex_orientation_flex_usecase;
import 'package:widgetbook_workspace/packages/ping_pong/ping_pong.usecase.dart'
    as ping_pong_ping_pong_usecase;
import 'package:widgetbook_workspace/packages/place_holder_widget/place_holder_screen.usecase.dart'
    as place_holder_widget_place_holder_screen_usecase;
import 'package:widgetbook_workspace/packages/place_holder_widget/place_holder_widget.usecase.dart'
    as place_holder_widget_place_holder_widget_usecase;
import 'package:widgetbook_workspace/packages/platform_tools/os_platform.usecase.dart'
    as platform_tools_os_platform_usecase;
import 'package:widgetbook_workspace/packages/platform_tools/unsupported_platform_exception.usecase.dart'
    as platform_tools_unsupported_platform_exception_usecase;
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
import 'package:widgetbook_workspace/packages/search_widget/search_widget.usecase.dart'
    as search_widget_search_widget_usecase;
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
    as sincewhen_screens_sincewhen_mini_timestamp_column_usecase;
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
import 'package:widgetbook_workspace/packages/splash_widget/splash_widget.usecase.dart'
    as splash_widget_splash_widget_usecase;
import 'package:widgetbook_workspace/packages/sqlite_viewer/lib/src/widgets/sqlite_viewer_page/sqlite_viewer_page.usecase.dart'
    as sqlite_viewer_sqlite_viewer_page_usecase;
import 'package:widgetbook_workspace/packages/stacking_widgets/stacking_widgets.usecase.dart'
    as stacking_widgets_stacking_widgets_usecase;
import 'package:widgetbook_workspace/packages/theme_mode_widget/theme_mode_widget.usecase.dart'
    as theme_mode_widget_theme_mode_widget_usecase;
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
    name: 'anchored',
    children: [
      WidgetbookComponent(
        name: 'Anchored',
        useCases: [
          WidgetbookUseCase(
            name: 'Alignment Gallery',
            builder: anchored_anchored_usecase.buildAnchoredAlignmentGallery,
          ),
          WidgetbookUseCase(
            name: 'Badge',
            builder: anchored_anchored_usecase.buildAnchoredBadge,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: anchored_anchored_usecase.buildAnchoredInteractive,
          ),
          WidgetbookUseCase(
            name: 'Offset Gallery',
            builder: anchored_anchored_usecase.buildAnchoredOffsetGallery,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'animated_checkbox',
    children: [
      WidgetbookComponent(
        name: 'AnimatedCheckbox',
        useCases: [
          WidgetbookUseCase(
            name: 'Curve Gallery',
            builder: animated_checkbox_animated_checkbox_usecase
                .buildAnimatedCheckboxCurveGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: animated_checkbox_animated_checkbox_usecase
                .buildAnimatedCheckboxInteractive,
          ),
          WidgetbookUseCase(
            name: 'Loop',
            builder: animated_checkbox_animated_checkbox_usecase
                .buildAnimatedCheckboxLoop,
          ),
          WidgetbookUseCase(
            name: 'Shape Gallery',
            builder: animated_checkbox_animated_checkbox_usecase
                .buildAnimatedCheckboxShapeGallery,
          ),
          WidgetbookUseCase(
            name: 'Size Gallery',
            builder: animated_checkbox_animated_checkbox_usecase
                .buildAnimatedCheckboxSizeGallery,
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
    name: 'application_settings_widget',
    children: [
      WidgetbookComponent(
        name: 'CupertinoSettings',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                application_settings_widget_application_settings_widget_usecase
                    .buildCupertinoSettingsInteractive,
          ),
          WidgetbookUseCase(
            name: 'Keyboard Open',
            builder:
                application_settings_widget_application_settings_widget_usecase
                    .buildCupertinoSettingsKeyboardOpen,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'MaterialSettings',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                application_settings_widget_application_settings_widget_usecase
                    .buildMaterialSettingsInteractive,
          ),
          WidgetbookUseCase(
            name: 'Keyboard Open',
            builder:
                application_settings_widget_application_settings_widget_usecase
                    .buildMaterialSettingsKeyboardOpen,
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
    name: 'boundary_timer',
    children: [
      WidgetbookComponent(
        name: 'BoundaryTimer',
        useCases: [
          WidgetbookUseCase(
            name: 'Error',
            builder:
                boundary_timer_boundary_timer_usecase.buildBoundaryTimerError,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: boundary_timer_boundary_timer_usecase
                .buildBoundaryTimerInteractive,
          ),
          WidgetbookUseCase(
            name: 'Overrun',
            builder:
                boundary_timer_boundary_timer_usecase.buildBoundaryTimerOverrun,
          ),
          WidgetbookUseCase(
            name: 'Self-stopping',
            builder: boundary_timer_boundary_timer_usecase
                .buildBoundaryTimerSelfStopping,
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
    name: 'contextual_reveal',
    children: [
      WidgetbookComponent(
        name: 'ContextualReveal',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: contextual_reveal_contextual_reveal_usecase
                .buildContextualRevealInteractive,
          ),
          WidgetbookUseCase(
            name: 'Placement Gallery',
            builder: contextual_reveal_contextual_reveal_usecase
                .buildContextualRevealPlacementGallery,
          ),
          WidgetbookUseCase(
            name: 'Presentation Gallery',
            builder: contextual_reveal_contextual_reveal_usecase
                .buildContextualRevealPresentationGallery,
          ),
          WidgetbookUseCase(
            name: 'Shared Content',
            builder: contextual_reveal_contextual_reveal_usecase
                .buildContextualRevealSharedContent,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ContextualRevealTheme',
        useCases: [
          WidgetbookUseCase(
            name: 'Defaults Gallery',
            builder: contextual_reveal_contextual_reveal_theme_usecase
                .buildContextualRevealThemeDefaultsGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: contextual_reveal_contextual_reveal_theme_usecase
                .buildContextualRevealThemeInteractive,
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
    name: 'crash_screen',
    children: [
      WidgetbookComponent(
        name: 'CrashScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'Error Only',
            builder:
                crash_screen_crash_screen_usecase.buildCrashScreenErrorOnly,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                crash_screen_crash_screen_usecase.buildCrashScreenInteractive,
          ),
          WidgetbookUseCase(
            name: 'Long Stack Trace',
            builder: crash_screen_crash_screen_usecase
                .buildCrashScreenLongStackTrace,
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
    name: 'datetime_delta',
    children: [
      WidgetbookComponent(
        name: 'DateTimeDelta',
        useCases: [
          WidgetbookUseCase(
            name: 'Calendar Gallery',
            builder: datetime_delta_datetime_delta_usecase
                .buildDateTimeDeltaCalendarGallery,
          ),
          WidgetbookUseCase(
            name: 'Direction Gallery',
            builder: datetime_delta_datetime_delta_usecase
                .buildDateTimeDeltaDirectionGallery,
          ),
          WidgetbookUseCase(
            name: 'First Unit Gallery',
            builder: datetime_delta_datetime_delta_usecase
                .buildDateTimeDeltaFirstUnitGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: datetime_delta_datetime_delta_usecase
                .buildDateTimeDeltaInteractive,
          ),
          WidgetbookUseCase(
            name: 'Live',
            builder:
                datetime_delta_datetime_delta_usecase.buildDateTimeDeltaLive,
          ),
          WidgetbookUseCase(
            name: 'Precision Gallery',
            builder: datetime_delta_datetime_delta_usecase
                .buildDateTimeDeltaPrecisionGallery,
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
    name: 'dip_scale',
    children: [
      WidgetbookComponent(
        name: 'DipScale',
        useCases: [
          WidgetbookUseCase(
            name: 'Density Table',
            builder: dip_scale_dip_scale_usecase.buildDipScaleDensityTable,
          ),
          WidgetbookUseCase(
            name: 'Gap Gallery',
            builder: dip_scale_dip_scale_usecase.buildDipScaleGapGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: dip_scale_dip_scale_usecase.buildDipScaleInteractive,
          ),
          WidgetbookUseCase(
            name: 'Padding Gallery',
            builder: dip_scale_dip_scale_usecase.buildDipScalePaddingGallery,
          ),
          WidgetbookUseCase(
            name: 'Scale Gallery',
            builder: dip_scale_dip_scale_usecase.buildDipScaleScaleGallery,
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
    name: 'expanding_textfield',
    children: [
      WidgetbookComponent(
        name: 'ExpandingTextField',
        useCases: [
          WidgetbookUseCase(
            name: 'Border Colors',
            builder: expanding_textfield_expanding_textfield_usecase
                .buildExpandingTextFieldBorderColors,
          ),
          WidgetbookUseCase(
            name: 'Focus',
            builder: expanding_textfield_expanding_textfield_usecase
                .buildExpandingTextFieldFocus,
          ),
          WidgetbookUseCase(
            name: 'Growth',
            builder: expanding_textfield_expanding_textfield_usecase
                .buildExpandingTextFieldGrowth,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: expanding_textfield_expanding_textfield_usecase
                .buildExpandingTextFieldInteractive,
          ),
          WidgetbookUseCase(
            name: 'Label And Hint',
            builder: expanding_textfield_expanding_textfield_usecase
                .buildExpandingTextFieldLabelAndHint,
          ),
          WidgetbookUseCase(
            name: 'Line Limits',
            builder: expanding_textfield_expanding_textfield_usecase
                .buildExpandingTextFieldLineLimits,
          ),
          WidgetbookUseCase(
            name: 'On Changed',
            builder: expanding_textfield_expanding_textfield_usecase
                .buildExpandingTextFieldOnChanged,
          ),
          WidgetbookUseCase(
            name: 'Text Styles',
            builder: expanding_textfield_expanding_textfield_usecase
                .buildExpandingTextFieldTextStyles,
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
    name: 'ext_color',
    children: [
      WidgetbookComponent(
        name: 'ColorExtShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'contrastingColor',
            builder: ext_color_color_ext_usecase.contrastingColorUseCase,
          ),
          WidgetbookUseCase(
            name: 'equals',
            builder: ext_color_color_ext_usecase.equalsUseCase,
          ),
          WidgetbookUseCase(
            name: 'toInt',
            builder: ext_color_color_ext_usecase.toIntUseCase,
          ),
          WidgetbookUseCase(
            name: 'toNeonAccent',
            builder: ext_color_color_ext_usecase.toNeonAccentUseCase,
          ),
          WidgetbookUseCase(
            name: 'toNeonCore',
            builder: ext_color_color_ext_usecase.toNeonCoreUseCase,
          ),
          WidgetbookUseCase(
            name: 'withAlphaValue',
            builder: ext_color_color_ext_usecase.withAlphaValueUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ColorPair',
        useCases: [
          WidgetbookUseCase(
            name: 'Both Themes',
            builder: ext_color_color_pair_usecase.buildColorPairBothThemes,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ext_color_color_pair_usecase.buildColorPairInteractive,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder: ext_color_color_pair_usecase.buildColorPairPresetGallery,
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
    name: 'ext_duration',
    children: [
      WidgetbookComponent(
        name: 'DurationExtShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'animate',
            builder: ext_duration_duration_ext_usecase.animateUseCase,
          ),
          WidgetbookUseCase(
            name: 'animate transitions',
            builder:
                ext_duration_duration_ext_usecase.animateTransitionsUseCase,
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
    name: 'ext_iterable',
    children: [
      WidgetbookComponent(
        name: 'IterableExtShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'checkForCycles',
            builder: ext_iterable_iterable_ext_usecase.checkForCyclesUseCase,
          ),
          WidgetbookUseCase(
            name: 'checkForCycles acyclic',
            builder:
                ext_iterable_iterable_ext_usecase.checkForCyclesAcyclicUseCase,
          ),
          WidgetbookUseCase(
            name: 'checkForCycles cyclic',
            builder:
                ext_iterable_iterable_ext_usecase.checkForCyclesCyclicUseCase,
          ),
          WidgetbookUseCase(
            name: 'checkForCycles duplicates',
            builder: ext_iterable_iterable_ext_usecase
                .checkForCyclesDuplicatesUseCase,
          ),
          WidgetbookUseCase(
            name: 'checkForCycles unknown',
            builder:
                ext_iterable_iterable_ext_usecase.checkForCyclesUnknownUseCase,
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
        name: 'ExtWidgetShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'chaining',
            builder: ext_widget_ext_widget_usecase.chainingUseCase,
          ),
          WidgetbookUseCase(
            name: 'hide',
            builder: ext_widget_ext_widget_usecase.hideUseCase,
          ),
          WidgetbookUseCase(
            name: 'remove',
            builder: ext_widget_ext_widget_usecase.removeUseCase,
          ),
          WidgetbookUseCase(
            name: 'removeAnimated',
            builder: ext_widget_ext_widget_usecase.removeAnimatedUseCase,
          ),
          WidgetbookUseCase(
            name: 'squareFit',
            builder: ext_widget_ext_widget_usecase.squareFitUseCase,
          ),
          WidgetbookUseCase(
            name: 'withBackground',
            builder: ext_widget_ext_widget_usecase.withBackgroundUseCase,
          ),
          WidgetbookUseCase(
            name: 'withBorder',
            builder: ext_widget_ext_widget_usecase.withBorderUseCase,
          ),
          WidgetbookUseCase(
            name: 'withOpacity',
            builder: ext_widget_ext_widget_usecase.withOpacityUseCase,
          ),
          WidgetbookUseCase(
            name: 'withPadding',
            builder: ext_widget_ext_widget_usecase.withPaddingUseCase,
          ),
          WidgetbookUseCase(
            name: 'withPaddingAll',
            builder: ext_widget_ext_widget_usecase.withPaddingAllUseCase,
          ),
          WidgetbookUseCase(
            name: 'withSymmetricPadding',
            builder: ext_widget_ext_widget_usecase.withSymmetricPaddingUseCase,
          ),
          WidgetbookUseCase(
            name: 'withWrap',
            builder: ext_widget_ext_widget_usecase.withWrapUseCase,
          ),
          WidgetbookUseCase(
            name: 'withWrapAll',
            builder: ext_widget_ext_widget_usecase.withWrapAllUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'extended_stateful_widget',
    children: [
      WidgetbookComponent(
        name: 'ExtendedStatefulWidgetShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: extended_stateful_widget_extended_stateful_widget_usecase
                .interactiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'afterFirstLayout',
            builder: extended_stateful_widget_extended_stateful_widget_usecase
                .afterFirstLayoutUseCase,
          ),
          WidgetbookUseCase(
            name: 'didChangeAppLifecycleState',
            builder: extended_stateful_widget_extended_stateful_widget_usecase
                .didChangeAppLifecycleStateUseCase,
          ),
          WidgetbookUseCase(
            name: 'didChangeMetrics',
            builder: extended_stateful_widget_extended_stateful_widget_usecase
                .didChangeMetricsUseCase,
          ),
          WidgetbookUseCase(
            name: 'didChangePlatformBrightness',
            builder: extended_stateful_widget_extended_stateful_widget_usecase
                .didChangePlatformBrightnessUseCase,
          ),
          WidgetbookUseCase(
            name: 'didChangeTextScaleFactor',
            builder: extended_stateful_widget_extended_stateful_widget_usecase
                .didChangeTextScaleFactorUseCase,
          ),
          WidgetbookUseCase(
            name: 'reportTextScaleFactor',
            builder: extended_stateful_widget_extended_stateful_widget_usecase
                .reportTextScaleFactorUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'haptic_intensity',
    children: [
      WidgetbookComponent(
        name: 'HapticIntensityShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                haptic_intensity_haptic_intensity_usecase.interactiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'primaryTarget',
            builder:
                haptic_intensity_haptic_intensity_usecase.primaryTargetUseCase,
          ),
          WidgetbookUseCase(
            name: 'resolve',
            builder: haptic_intensity_haptic_intensity_usecase.resolveUseCase,
          ),
          WidgetbookUseCase(
            name: 'trigger',
            builder: haptic_intensity_haptic_intensity_usecase.triggerUseCase,
          ),
          WidgetbookUseCase(
            name: 'wrap',
            builder: haptic_intensity_haptic_intensity_usecase.wrapUseCase,
          ),
          WidgetbookUseCase(
            name: 'wrapValue',
            builder: haptic_intensity_haptic_intensity_usecase.wrapValueUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'ice_chip',
    children: [
      WidgetbookComponent(
        name: 'IceChip',
        useCases: [
          WidgetbookUseCase(
            name: 'Background colors',
            builder: ice_chip_ice_chip_usecase.buildIceChipBackgroundColors,
          ),
          WidgetbookUseCase(
            name: 'Border',
            builder: ice_chip_ice_chip_usecase.buildIceChipBorder,
          ),
          WidgetbookUseCase(
            name: 'Custom child',
            builder: ice_chip_ice_chip_usecase.buildIceChipCustomChild,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ice_chip_ice_chip_usecase.buildIceChipInteractive,
          ),
          WidgetbookUseCase(
            name: 'Light and dark theme',
            builder: ice_chip_ice_chip_usecase.buildIceChipLightAndDarkTheme,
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
    name: 'json_converts',
    children: [
      WidgetbookComponent(
        name: 'DurationJsonConverterShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: json_converts_duration_json_converter_usecase
                .interactiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'fromJson',
            builder:
                json_converts_duration_json_converter_usecase.fromJsonUseCase,
          ),
          WidgetbookUseCase(
            name: 'toJson',
            builder:
                json_converts_duration_json_converter_usecase.toJsonUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'NullableColorConverterShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: json_converts_nullable_color_converter_usecase
                .interactiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Precision',
            builder:
                json_converts_nullable_color_converter_usecase.precisionUseCase,
          ),
          WidgetbookUseCase(
            name: 'fromJson',
            builder:
                json_converts_nullable_color_converter_usecase.fromJsonUseCase,
          ),
          WidgetbookUseCase(
            name: 'toJson',
            builder:
                json_converts_nullable_color_converter_usecase.toJsonUseCase,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'launch_splash_screen',
    children: [
      WidgetbookComponent(
        name: 'LaunchSplashScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'Failing task',
            builder: launch_splash_screen_launch_splash_screen_usecase
                .buildLaunchSplashScreenFailingTask,
          ),
          WidgetbookUseCase(
            name: 'Fast task',
            builder: launch_splash_screen_launch_splash_screen_usecase
                .buildLaunchSplashScreenFastTask,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: launch_splash_screen_launch_splash_screen_usecase
                .buildLaunchSplashScreenInteractive,
          ),
          WidgetbookUseCase(
            name: 'Slow task',
            builder: launch_splash_screen_launch_splash_screen_usecase
                .buildLaunchSplashScreenSlowTask,
          ),
          WidgetbookUseCase(
            name: 'Timeout',
            builder: launch_splash_screen_launch_splash_screen_usecase
                .buildLaunchSplashScreenTimeout,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'length_colored_border_field',
    children: [
      WidgetbookComponent(
        name: 'LengthColoredBorderField',
        useCases: [
          WidgetbookUseCase(
            name: 'Caller controller',
            builder:
                length_colored_border_field_length_colored_border_field_usecase
                    .buildLengthColoredBorderFieldCallerController,
          ),
          WidgetbookUseCase(
            name: 'Color ramp',
            builder:
                length_colored_border_field_length_colored_border_field_usecase
                    .buildLengthColoredBorderFieldColorRamp,
          ),
          WidgetbookUseCase(
            name: 'Emoji',
            builder:
                length_colored_border_field_length_colored_border_field_usecase
                    .buildLengthColoredBorderFieldEmoji,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                length_colored_border_field_length_colored_border_field_usecase
                    .buildLengthColoredBorderFieldInteractive,
          ),
          WidgetbookUseCase(
            name: 'Without limit',
            builder:
                length_colored_border_field_length_colored_border_field_usecase
                    .buildLengthColoredBorderFieldWithoutLimit,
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
    name: 'orientation_flex',
    children: [
      WidgetbookComponent(
        name: 'AspectShapeShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: orientation_flex_aspect_shape_usecase.interactiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'fromSize',
            builder: orientation_flex_aspect_shape_usecase.fromSizeUseCase,
          ),
          WidgetbookUseCase(
            name: 'squareTolerance',
            builder:
                orientation_flex_aspect_shape_usecase.squareToleranceUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'OrientationFlex',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: orientation_flex_orientation_flex_usecase
                .buildOrientationFlexInteractive,
          ),
          WidgetbookUseCase(
            name: 'Live viewport',
            builder: orientation_flex_orientation_flex_usecase
                .buildOrientationFlexLiveViewport,
          ),
          WidgetbookUseCase(
            name: 'Square tolerance',
            builder: orientation_flex_orientation_flex_usecase
                .buildOrientationFlexSquareTolerance,
          ),
          WidgetbookUseCase(
            name: 'Swapped directions',
            builder: orientation_flex_orientation_flex_usecase
                .buildOrientationFlexSwappedDirections,
          ),
          WidgetbookUseCase(
            name: 'Viewport shapes',
            builder: orientation_flex_orientation_flex_usecase
                .buildOrientationFlexViewportShapes,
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
    name: 'place_holder_widget',
    children: [
      WidgetbookComponent(
        name: 'PlaceholderScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: place_holder_widget_place_holder_screen_usecase
                .buildPlaceholderScreenDefault,
          ),
          WidgetbookUseCase(
            name: 'Header and body',
            builder: place_holder_widget_place_holder_screen_usecase
                .buildPlaceholderScreenHeaderAndBody,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: place_holder_widget_place_holder_screen_usecase
                .buildPlaceholderScreenInteractive,
          ),
          WidgetbookUseCase(
            name: 'withString',
            builder: place_holder_widget_place_holder_screen_usecase
                .buildPlaceholderScreenWithString,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'PlaceholderWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Custom body',
            builder: place_holder_widget_place_holder_widget_usecase
                .buildPlaceholderWidgetCustomBody,
          ),
          WidgetbookUseCase(
            name: 'Default',
            builder: place_holder_widget_place_holder_widget_usecase
                .buildPlaceholderWidgetDefault,
          ),
          WidgetbookUseCase(
            name: 'Header',
            builder: place_holder_widget_place_holder_widget_usecase
                .buildPlaceholderWidgetHeader,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: place_holder_widget_place_holder_widget_usecase
                .buildPlaceholderWidgetInteractive,
          ),
          WidgetbookUseCase(
            name: 'Small spaces',
            builder: place_holder_widget_place_holder_widget_usecase
                .buildPlaceholderWidgetSmallSpaces,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'platform_tools',
    children: [
      WidgetbookComponent(
        name: 'OSPlatformShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'current',
            builder: platform_tools_os_platform_usecase.currentUseCase,
          ),
          WidgetbookUseCase(
            name: 'isMobile',
            builder: platform_tools_os_platform_usecase.isMobileUseCase,
          ),
          WidgetbookUseCase(
            name: 'override',
            builder: platform_tools_os_platform_usecase.overrideUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'UnsupportedPlatformExceptionShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'equality',
            builder: platform_tools_unsupported_platform_exception_usecase
                .equalityUseCase,
          ),
          WidgetbookUseCase(
            name: 'platform',
            builder: platform_tools_unsupported_platform_exception_usecase
                .platformUseCase,
          ),
          WidgetbookUseCase(
            name: 'toString',
            builder: platform_tools_unsupported_platform_exception_usecase
                .toStringUseCase,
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
    name: 'search_widget',
    children: [
      WidgetbookComponent(
        name: 'SearchWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Dictation Gallery',
            builder: search_widget_search_widget_usecase
                .buildSearchWidgetDictationGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: search_widget_search_widget_usecase
                .buildSearchWidgetInteractive,
          ),
          WidgetbookUseCase(
            name: 'Width Gallery',
            builder: search_widget_search_widget_usecase
                .buildSearchWidgetWidthGallery,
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
            builder: sincewhen_screens_sincewhen_mini_timestamp_column_usecase
                .buildSinceWhenMiniTimestampColumnCreateUseCase,
          ),
          WidgetbookUseCase(
            name: 'Edit mode',
            builder: sincewhen_screens_sincewhen_mini_timestamp_column_usecase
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
    name: 'splash_widget',
    children: [
      WidgetbookComponent(
        name: 'SplashWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: splash_widget_splash_widget_usecase
                .buildSplashWidgetInteractive,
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
            builder: sqlite_viewer_sqlite_viewer_page_usecase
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
    name: 'theme_mode_widget',
    children: [
      WidgetbookComponent(
        name: 'ThemeModeWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Gallery',
            builder: theme_mode_widget_theme_mode_widget_usecase
                .buildThemeModeWidgetGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: theme_mode_widget_theme_mode_widget_usecase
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
            builder:
                three_d_sphere_three_d_sphere_usecase.buildThreeDSphereUseCase,
          ),
        ],
      ),
    ],
  ),
];
