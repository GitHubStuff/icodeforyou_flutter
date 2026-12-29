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
import 'package:widgetbook_workspace/packages/anchored/anchored.usecase.dart'
    as anchored_anchored;
import 'package:widgetbook_workspace/packages/animated_checkbox/animated_checkbox.usecase.dart'
    as animated_checkbox_animated_checkbox;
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
import 'package:widgetbook_workspace/packages/application_settings_widget/application_settings_widget.usecase.dart'
    as application_settings_widget_application_settings_widget;
import 'package:widgetbook_workspace/packages/border_caption/border_caption.usecase.dart'
    as border_caption_border_caption;
import 'package:widgetbook_workspace/packages/boundary_timer/boundary_timer.usecase.dart'
    as boundary_timer_boundary_timer;
import 'package:widgetbook_workspace/packages/caption_switch/caption_switch.usecase.dart'
    as caption_switch_caption_switch;
import 'package:widgetbook_workspace/packages/color_grid/color_grid.usecase.dart'
    as color_grid_color_grid;
import 'package:widgetbook_workspace/packages/contextual_reveal/contextual_reveal.usecase.dart'
    as contextual_reveal_contextual_reveal;
import 'package:widgetbook_workspace/packages/contextual_reveal/contextual_reveal_theme.usecase.dart'
    as contextual_reveal_contextual_reveal_theme;
import 'package:widgetbook_workspace/packages/counter_ring/counter_ring.usecase.dart'
    as counter_ring_counter_ring;
import 'package:widgetbook_workspace/packages/counter_ring/range_progress_ring.usecase.dart'
    as counter_ring_range_progress_ring;
import 'package:widgetbook_workspace/packages/crash_screen/crash_screen.usecase.dart'
    as crash_screen_crash_screen;
import 'package:widgetbook_workspace/packages/custom_errors/custom_errors.usecase.dart'
    as custom_errors_custom_errors;
import 'package:widgetbook_workspace/packages/data_grid/data_grid.usecase.dart'
    as data_grid_data_grid;
import 'package:widgetbook_workspace/packages/datetime_delta/datetime_delta.usecase.dart'
    as datetime_delta_datetime_delta;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/date_picker.usecase.dart'
    as datetime_popover_pickers_date_picker;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/fat_picker.usecase.dart'
    as datetime_popover_pickers_fat_picker;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/time_picker.usecase.dart'
    as datetime_popover_pickers_time_picker;
import 'package:widgetbook_workspace/packages/dip_scale/dip_scale.usecase.dart'
    as dip_scale_dip_scale;
import 'package:widgetbook_workspace/packages/dual_selection/dual_selection.usecase.dart'
    as dual_selection_dual_selection;
import 'package:widgetbook_workspace/packages/dual_selection/single_selection.usecase.dart'
    as dual_selection_single_selection;
import 'package:widgetbook_workspace/packages/duration_display/duration_board.usecase.dart'
    as duration_display_duration_board;
import 'package:widgetbook_workspace/packages/duration_display/duration_full.usecase.dart'
    as duration_display_duration_full;
import 'package:widgetbook_workspace/packages/duration_display/duration_headline.usecase.dart'
    as duration_display_duration_headline;
import 'package:widgetbook_workspace/packages/duration_display/duration_rings.usecase.dart'
    as duration_display_duration_rings;
import 'package:widgetbook_workspace/packages/duration_display/duration_sentence.usecase.dart'
    as duration_display_duration_sentence;
import 'package:widgetbook_workspace/packages/duration_display/duration_thumbnail.usecase.dart'
    as duration_display_duration_thumbnail;
import 'package:widgetbook_workspace/packages/expanding_textfield/expanding_textfield.usecase.dart'
    as expanding_textfield_expanding_textfield;
import 'package:widgetbook_workspace/packages/ext_buildcontext/ext_buildcontext.usecase.dart'
    as ext_buildcontext_ext_buildcontext;
import 'package:widgetbook_workspace/packages/ext_buildcontext/window_size_category.usecase.dart'
    as ext_buildcontext_window_size_category;
import 'package:widgetbook_workspace/packages/ext_color/color_ext.usecase.dart'
    as ext_color_color_ext;
import 'package:widgetbook_workspace/packages/ext_color/color_pair.usecase.dart'
    as ext_color_color_pair;
import 'package:widgetbook_workspace/packages/ext_datetime/datetime_unit.usecase.dart'
    as ext_datetime_datetime_unit;
import 'package:widgetbook_workspace/packages/ext_datetime/ext_datetime.usecase.dart'
    as ext_datetime_ext_datetime;
import 'package:widgetbook_workspace/packages/ext_duration/duration_ext.usecase.dart'
    as ext_duration_duration_ext;
import 'package:widgetbook_workspace/packages/ext_int/ext_int.usecase.dart'
    as ext_int_ext_int;
import 'package:widgetbook_workspace/packages/ext_iterable/iterable_ext.usecase.dart'
    as ext_iterable_iterable_ext;
import 'package:widgetbook_workspace/packages/ext_string/ext_string.usecase.dart'
    as ext_string_ext_string;
import 'package:widgetbook_workspace/packages/ext_widget/ext_widget.usecase.dart'
    as ext_widget_ext_widget;
import 'package:widgetbook_workspace/packages/extended_stateful_widget/extended_stateful_widget.usecase.dart'
    as extended_stateful_widget_extended_stateful_widget;
import 'package:widgetbook_workspace/packages/haptic_intensity/haptic_intensity.usecase.dart'
    as haptic_intensity_haptic_intensity;
import 'package:widgetbook_workspace/packages/ice_chip/ice_chip.usecase.dart'
    as ice_chip_ice_chip;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking/lib/src/infinite_scroll_picker.usecase.dart'
    as infinite_scroll_picking_infinite_scroll_picker;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking_settings/settings_screen.usecase.dart'
    as infinite_scroll_picking_settings_settings_screen;
import 'package:widgetbook_workspace/packages/json_converts/duration_json_converter.usecase.dart'
    as json_converts_duration_json_converter;
import 'package:widgetbook_workspace/packages/json_converts/nullable_color_converter.usecase.dart'
    as json_converts_nullable_color_converter;
import 'package:widgetbook_workspace/packages/launch_splash_screen/launch_splash_screen.usecase.dart'
    as launch_splash_screen_launch_splash_screen;
import 'package:widgetbook_workspace/packages/length_colored_border_field/length_colored_border_field.usecase.dart'
    as length_colored_border_field_length_colored_border_field;
import 'package:widgetbook_workspace/packages/message_ball/message_ball.usecase.dart'
    as message_ball_message_ball;
import 'package:widgetbook_workspace/packages/neon/neon_border.usecase.dart'
    as neon_neon_border;
import 'package:widgetbook_workspace/packages/neon/neon_text.usecase.dart'
    as neon_neon_text;
import 'package:widgetbook_workspace/packages/orientation_flex/aspect_shape.usecase.dart'
    as orientation_flex_aspect_shape;
import 'package:widgetbook_workspace/packages/orientation_flex/orientation_flex.usecase.dart'
    as orientation_flex_orientation_flex;
import 'package:widgetbook_workspace/packages/ping_pong/ping_pong.usecase.dart'
    as ping_pong_ping_pong;
import 'package:widgetbook_workspace/packages/place_holder_widget/place_holder_screen.usecase.dart'
    as place_holder_widget_place_holder_screen;
import 'package:widgetbook_workspace/packages/place_holder_widget/place_holder_widget.usecase.dart'
    as place_holder_widget_place_holder_widget;
import 'package:widgetbook_workspace/packages/platform_tools/os_platform.usecase.dart'
    as platform_tools_os_platform;
import 'package:widgetbook_workspace/packages/platform_tools/unsupported_platform_exception.usecase.dart'
    as platform_tools_unsupported_platform_exception;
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
import 'package:widgetbook_workspace/packages/search_widget/search_widget.usecase.dart'
    as search_widget_search_widget;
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
import 'package:widgetbook_workspace/packages/splash_widget/splash_widget.usecase.dart'
    as splash_widget_splash_widget;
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
    name: 'anchored',
    children: [
      WidgetbookComponent(
        name: 'Anchored',
        useCases: [
          WidgetbookUseCase(
            name: 'Alignment Gallery',
            builder: anchored_anchored.buildAnchoredAlignmentGallery,
          ),
          WidgetbookUseCase(
            name: 'Badge',
            builder: anchored_anchored.buildAnchoredBadge,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: anchored_anchored.buildAnchoredInteractive,
          ),
          WidgetbookUseCase(
            name: 'Offset Gallery',
            builder: anchored_anchored.buildAnchoredOffsetGallery,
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
            builder: animated_checkbox_animated_checkbox
                .buildAnimatedCheckboxCurveGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: animated_checkbox_animated_checkbox
                .buildAnimatedCheckboxInteractive,
          ),
          WidgetbookUseCase(
            name: 'Loop',
            builder:
                animated_checkbox_animated_checkbox.buildAnimatedCheckboxLoop,
          ),
          WidgetbookUseCase(
            name: 'Shape Gallery',
            builder: animated_checkbox_animated_checkbox
                .buildAnimatedCheckboxShapeGallery,
          ),
          WidgetbookUseCase(
            name: 'Size Gallery',
            builder: animated_checkbox_animated_checkbox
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
    name: 'application_settings_widget',
    children: [
      WidgetbookComponent(
        name: 'CupertinoSettings',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: application_settings_widget_application_settings_widget
                .buildCupertinoSettingsInteractive,
          ),
          WidgetbookUseCase(
            name: 'Keyboard Open',
            builder: application_settings_widget_application_settings_widget
                .buildCupertinoSettingsKeyboardOpen,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'MaterialSettings',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: application_settings_widget_application_settings_widget
                .buildMaterialSettingsInteractive,
          ),
          WidgetbookUseCase(
            name: 'Keyboard Open',
            builder: application_settings_widget_application_settings_widget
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
    name: 'boundary_timer',
    children: [
      WidgetbookComponent(
        name: 'BoundaryTimer',
        useCases: [
          WidgetbookUseCase(
            name: 'Error',
            builder: boundary_timer_boundary_timer.buildBoundaryTimerError,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                boundary_timer_boundary_timer.buildBoundaryTimerInteractive,
          ),
          WidgetbookUseCase(
            name: 'Overrun',
            builder: boundary_timer_boundary_timer.buildBoundaryTimerOverrun,
          ),
          WidgetbookUseCase(
            name: 'Self-stopping',
            builder:
                boundary_timer_boundary_timer.buildBoundaryTimerSelfStopping,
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
    name: 'contextual_reveal',
    children: [
      WidgetbookComponent(
        name: 'ContextualReveal',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: contextual_reveal_contextual_reveal
                .buildContextualRevealInteractive,
          ),
          WidgetbookUseCase(
            name: 'Placement Gallery',
            builder: contextual_reveal_contextual_reveal
                .buildContextualRevealPlacementGallery,
          ),
          WidgetbookUseCase(
            name: 'Presentation Gallery',
            builder: contextual_reveal_contextual_reveal
                .buildContextualRevealPresentationGallery,
          ),
          WidgetbookUseCase(
            name: 'Shared Content',
            builder: contextual_reveal_contextual_reveal
                .buildContextualRevealSharedContent,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ContextualRevealTheme',
        useCases: [
          WidgetbookUseCase(
            name: 'Defaults Gallery',
            builder: contextual_reveal_contextual_reveal_theme
                .buildContextualRevealThemeDefaultsGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: contextual_reveal_contextual_reveal_theme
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
    name: 'crash_screen',
    children: [
      WidgetbookComponent(
        name: 'CrashScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'Error Only',
            builder: crash_screen_crash_screen.buildCrashScreenErrorOnly,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: crash_screen_crash_screen.buildCrashScreenInteractive,
          ),
          WidgetbookUseCase(
            name: 'Long Stack Trace',
            builder: crash_screen_crash_screen.buildCrashScreenLongStackTrace,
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
    name: 'datetime_delta',
    children: [
      WidgetbookComponent(
        name: 'DateTimeDelta',
        useCases: [
          WidgetbookUseCase(
            name: 'Calendar Gallery',
            builder:
                datetime_delta_datetime_delta.buildDateTimeDeltaCalendarGallery,
          ),
          WidgetbookUseCase(
            name: 'Direction Gallery',
            builder: datetime_delta_datetime_delta
                .buildDateTimeDeltaDirectionGallery,
          ),
          WidgetbookUseCase(
            name: 'First Unit Gallery',
            builder: datetime_delta_datetime_delta
                .buildDateTimeDeltaFirstUnitGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                datetime_delta_datetime_delta.buildDateTimeDeltaInteractive,
          ),
          WidgetbookUseCase(
            name: 'Live',
            builder: datetime_delta_datetime_delta.buildDateTimeDeltaLive,
          ),
          WidgetbookUseCase(
            name: 'Precision Gallery',
            builder: datetime_delta_datetime_delta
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
    name: 'dip_scale',
    children: [
      WidgetbookComponent(
        name: 'DipScale',
        useCases: [
          WidgetbookUseCase(
            name: 'Density Table',
            builder: dip_scale_dip_scale.buildDipScaleDensityTable,
          ),
          WidgetbookUseCase(
            name: 'Gap Gallery',
            builder: dip_scale_dip_scale.buildDipScaleGapGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: dip_scale_dip_scale.buildDipScaleInteractive,
          ),
          WidgetbookUseCase(
            name: 'Padding Gallery',
            builder: dip_scale_dip_scale.buildDipScalePaddingGallery,
          ),
          WidgetbookUseCase(
            name: 'Scale Gallery',
            builder: dip_scale_dip_scale.buildDipScaleScaleGallery,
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
    name: 'duration_display',
    children: [
      WidgetbookComponent(
        name: 'DurationBoard',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                duration_display_duration_board.buildDurationBoardInteractive,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DurationFull',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                duration_display_duration_full.buildDurationFullInteractive,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DurationHeadline',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: duration_display_duration_headline
                .buildDurationHeadlineInteractive,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DurationRings',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder:
                duration_display_duration_rings.buildDurationRingsInteractive,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DurationSentence',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: duration_display_duration_sentence
                .buildDurationSentenceInteractive,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DurationThumbnail',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: duration_display_duration_thumbnail
                .buildDurationThumbnailInteractive,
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
            builder: expanding_textfield_expanding_textfield
                .buildExpandingTextFieldBorderColors,
          ),
          WidgetbookUseCase(
            name: 'Focus',
            builder: expanding_textfield_expanding_textfield
                .buildExpandingTextFieldFocus,
          ),
          WidgetbookUseCase(
            name: 'Growth',
            builder: expanding_textfield_expanding_textfield
                .buildExpandingTextFieldGrowth,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: expanding_textfield_expanding_textfield
                .buildExpandingTextFieldInteractive,
          ),
          WidgetbookUseCase(
            name: 'Label And Hint',
            builder: expanding_textfield_expanding_textfield
                .buildExpandingTextFieldLabelAndHint,
          ),
          WidgetbookUseCase(
            name: 'Line Limits',
            builder: expanding_textfield_expanding_textfield
                .buildExpandingTextFieldLineLimits,
          ),
          WidgetbookUseCase(
            name: 'On Changed',
            builder: expanding_textfield_expanding_textfield
                .buildExpandingTextFieldOnChanged,
          ),
          WidgetbookUseCase(
            name: 'Text Styles',
            builder: expanding_textfield_expanding_textfield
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
    name: 'ext_color',
    children: [
      WidgetbookComponent(
        name: 'ColorExtShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'contrastingColor',
            builder: ext_color_color_ext.contrastingColorUseCase,
          ),
          WidgetbookUseCase(
            name: 'equals',
            builder: ext_color_color_ext.equalsUseCase,
          ),
          WidgetbookUseCase(
            name: 'toInt',
            builder: ext_color_color_ext.toIntUseCase,
          ),
          WidgetbookUseCase(
            name: 'toNeonAccent',
            builder: ext_color_color_ext.toNeonAccentUseCase,
          ),
          WidgetbookUseCase(
            name: 'toNeonCore',
            builder: ext_color_color_ext.toNeonCoreUseCase,
          ),
          WidgetbookUseCase(
            name: 'withAlphaValue',
            builder: ext_color_color_ext.withAlphaValueUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ColorPair',
        useCases: [
          WidgetbookUseCase(
            name: 'Both Themes',
            builder: ext_color_color_pair.buildColorPairBothThemes,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ext_color_color_pair.buildColorPairInteractive,
          ),
          WidgetbookUseCase(
            name: 'Preset Gallery',
            builder: ext_color_color_pair.buildColorPairPresetGallery,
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
    name: 'ext_duration',
    children: [
      WidgetbookComponent(
        name: 'DurationExtShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'animate',
            builder: ext_duration_duration_ext.animateUseCase,
          ),
          WidgetbookUseCase(
            name: 'animate transitions',
            builder: ext_duration_duration_ext.animateTransitionsUseCase,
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
    name: 'ext_iterable',
    children: [
      WidgetbookComponent(
        name: 'IterableExtShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'checkForCycles',
            builder: ext_iterable_iterable_ext.checkForCyclesUseCase,
          ),
          WidgetbookUseCase(
            name: 'checkForCycles acyclic',
            builder: ext_iterable_iterable_ext.checkForCyclesAcyclicUseCase,
          ),
          WidgetbookUseCase(
            name: 'checkForCycles cyclic',
            builder: ext_iterable_iterable_ext.checkForCyclesCyclicUseCase,
          ),
          WidgetbookUseCase(
            name: 'checkForCycles duplicates',
            builder: ext_iterable_iterable_ext.checkForCyclesDuplicatesUseCase,
          ),
          WidgetbookUseCase(
            name: 'checkForCycles unknown',
            builder: ext_iterable_iterable_ext.checkForCyclesUnknownUseCase,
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
    name: 'ext_widget',
    children: [
      WidgetbookComponent(
        name: 'ExtWidgetShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'chaining',
            builder: ext_widget_ext_widget.chainingUseCase,
          ),
          WidgetbookUseCase(
            name: 'hide',
            builder: ext_widget_ext_widget.hideUseCase,
          ),
          WidgetbookUseCase(
            name: 'remove',
            builder: ext_widget_ext_widget.removeUseCase,
          ),
          WidgetbookUseCase(
            name: 'removeAnimated',
            builder: ext_widget_ext_widget.removeAnimatedUseCase,
          ),
          WidgetbookUseCase(
            name: 'squareFit',
            builder: ext_widget_ext_widget.squareFitUseCase,
          ),
          WidgetbookUseCase(
            name: 'withBackground',
            builder: ext_widget_ext_widget.withBackgroundUseCase,
          ),
          WidgetbookUseCase(
            name: 'withBorder',
            builder: ext_widget_ext_widget.withBorderUseCase,
          ),
          WidgetbookUseCase(
            name: 'withOpacity',
            builder: ext_widget_ext_widget.withOpacityUseCase,
          ),
          WidgetbookUseCase(
            name: 'withPadding',
            builder: ext_widget_ext_widget.withPaddingUseCase,
          ),
          WidgetbookUseCase(
            name: 'withPaddingAll',
            builder: ext_widget_ext_widget.withPaddingAllUseCase,
          ),
          WidgetbookUseCase(
            name: 'withSymmetricPadding',
            builder: ext_widget_ext_widget.withSymmetricPaddingUseCase,
          ),
          WidgetbookUseCase(
            name: 'withWrap',
            builder: ext_widget_ext_widget.withWrapUseCase,
          ),
          WidgetbookUseCase(
            name: 'withWrapAll',
            builder: ext_widget_ext_widget.withWrapAllUseCase,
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
            builder: extended_stateful_widget_extended_stateful_widget
                .interactiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'afterFirstLayout',
            builder: extended_stateful_widget_extended_stateful_widget
                .afterFirstLayoutUseCase,
          ),
          WidgetbookUseCase(
            name: 'didChangeAppLifecycleState',
            builder: extended_stateful_widget_extended_stateful_widget
                .didChangeAppLifecycleStateUseCase,
          ),
          WidgetbookUseCase(
            name: 'didChangeMetrics',
            builder: extended_stateful_widget_extended_stateful_widget
                .didChangeMetricsUseCase,
          ),
          WidgetbookUseCase(
            name: 'didChangePlatformBrightness',
            builder: extended_stateful_widget_extended_stateful_widget
                .didChangePlatformBrightnessUseCase,
          ),
          WidgetbookUseCase(
            name: 'didChangeTextScaleFactor',
            builder: extended_stateful_widget_extended_stateful_widget
                .didChangeTextScaleFactorUseCase,
          ),
          WidgetbookUseCase(
            name: 'reportTextScaleFactor',
            builder: extended_stateful_widget_extended_stateful_widget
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
            builder: haptic_intensity_haptic_intensity.interactiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'primaryTarget',
            builder: haptic_intensity_haptic_intensity.primaryTargetUseCase,
          ),
          WidgetbookUseCase(
            name: 'resolve',
            builder: haptic_intensity_haptic_intensity.resolveUseCase,
          ),
          WidgetbookUseCase(
            name: 'trigger',
            builder: haptic_intensity_haptic_intensity.triggerUseCase,
          ),
          WidgetbookUseCase(
            name: 'wrap',
            builder: haptic_intensity_haptic_intensity.wrapUseCase,
          ),
          WidgetbookUseCase(
            name: 'wrapValue',
            builder: haptic_intensity_haptic_intensity.wrapValueUseCase,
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
            builder: ice_chip_ice_chip.buildIceChipBackgroundColors,
          ),
          WidgetbookUseCase(
            name: 'Border',
            builder: ice_chip_ice_chip.buildIceChipBorder,
          ),
          WidgetbookUseCase(
            name: 'Custom child',
            builder: ice_chip_ice_chip.buildIceChipCustomChild,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: ice_chip_ice_chip.buildIceChipInteractive,
          ),
          WidgetbookUseCase(
            name: 'Light and dark theme',
            builder: ice_chip_ice_chip.buildIceChipLightAndDarkTheme,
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
    name: 'json_converts',
    children: [
      WidgetbookComponent(
        name: 'DurationJsonConverterShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: json_converts_duration_json_converter.interactiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'fromJson',
            builder: json_converts_duration_json_converter.fromJsonUseCase,
          ),
          WidgetbookUseCase(
            name: 'toJson',
            builder: json_converts_duration_json_converter.toJsonUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'NullableColorConverterShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: json_converts_nullable_color_converter.interactiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'Precision',
            builder: json_converts_nullable_color_converter.precisionUseCase,
          ),
          WidgetbookUseCase(
            name: 'fromJson',
            builder: json_converts_nullable_color_converter.fromJsonUseCase,
          ),
          WidgetbookUseCase(
            name: 'toJson',
            builder: json_converts_nullable_color_converter.toJsonUseCase,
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
            builder: launch_splash_screen_launch_splash_screen
                .buildLaunchSplashScreenFailingTask,
          ),
          WidgetbookUseCase(
            name: 'Fast task',
            builder: launch_splash_screen_launch_splash_screen
                .buildLaunchSplashScreenFastTask,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: launch_splash_screen_launch_splash_screen
                .buildLaunchSplashScreenInteractive,
          ),
          WidgetbookUseCase(
            name: 'Slow task',
            builder: launch_splash_screen_launch_splash_screen
                .buildLaunchSplashScreenSlowTask,
          ),
          WidgetbookUseCase(
            name: 'Timeout',
            builder: launch_splash_screen_launch_splash_screen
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
            builder: length_colored_border_field_length_colored_border_field
                .buildLengthColoredBorderFieldCallerController,
          ),
          WidgetbookUseCase(
            name: 'Color ramp',
            builder: length_colored_border_field_length_colored_border_field
                .buildLengthColoredBorderFieldColorRamp,
          ),
          WidgetbookUseCase(
            name: 'Emoji',
            builder: length_colored_border_field_length_colored_border_field
                .buildLengthColoredBorderFieldEmoji,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: length_colored_border_field_length_colored_border_field
                .buildLengthColoredBorderFieldInteractive,
          ),
          WidgetbookUseCase(
            name: 'Without limit',
            builder: length_colored_border_field_length_colored_border_field
                .buildLengthColoredBorderFieldWithoutLimit,
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'message_ball',
    children: [
      WidgetbookComponent(
        name: 'MessageBall',
        useCases: [
          WidgetbookUseCase(
            name: 'Bands',
            builder: message_ball_message_ball.buildMessageBallBands,
          ),
          WidgetbookUseCase(
            name: 'Content',
            builder: message_ball_message_ball.buildMessageBallContent,
          ),
          WidgetbookUseCase(
            name: 'Haptics',
            builder: message_ball_message_ball.buildMessageBallHaptics,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: message_ball_message_ball.buildMessageBallInteractive,
          ),
          WidgetbookUseCase(
            name: 'Sizes',
            builder: message_ball_message_ball.buildMessageBallSizes,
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
    name: 'orientation_flex',
    children: [
      WidgetbookComponent(
        name: 'AspectShapeShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: orientation_flex_aspect_shape.interactiveUseCase,
          ),
          WidgetbookUseCase(
            name: 'fromSize',
            builder: orientation_flex_aspect_shape.fromSizeUseCase,
          ),
          WidgetbookUseCase(
            name: 'squareTolerance',
            builder: orientation_flex_aspect_shape.squareToleranceUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'OrientationFlex',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: orientation_flex_orientation_flex
                .buildOrientationFlexInteractive,
          ),
          WidgetbookUseCase(
            name: 'Live viewport',
            builder: orientation_flex_orientation_flex
                .buildOrientationFlexLiveViewport,
          ),
          WidgetbookUseCase(
            name: 'Square tolerance',
            builder: orientation_flex_orientation_flex
                .buildOrientationFlexSquareTolerance,
          ),
          WidgetbookUseCase(
            name: 'Swapped directions',
            builder: orientation_flex_orientation_flex
                .buildOrientationFlexSwappedDirections,
          ),
          WidgetbookUseCase(
            name: 'Viewport shapes',
            builder: orientation_flex_orientation_flex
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
            builder: ping_pong_ping_pong.interactivePingPong,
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
            builder: place_holder_widget_place_holder_screen
                .buildPlaceholderScreenDefault,
          ),
          WidgetbookUseCase(
            name: 'Header and body',
            builder: place_holder_widget_place_holder_screen
                .buildPlaceholderScreenHeaderAndBody,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: place_holder_widget_place_holder_screen
                .buildPlaceholderScreenInteractive,
          ),
          WidgetbookUseCase(
            name: 'withString',
            builder: place_holder_widget_place_holder_screen
                .buildPlaceholderScreenWithString,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'PlaceholderWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Custom body',
            builder: place_holder_widget_place_holder_widget
                .buildPlaceholderWidgetCustomBody,
          ),
          WidgetbookUseCase(
            name: 'Default',
            builder: place_holder_widget_place_holder_widget
                .buildPlaceholderWidgetDefault,
          ),
          WidgetbookUseCase(
            name: 'Header',
            builder: place_holder_widget_place_holder_widget
                .buildPlaceholderWidgetHeader,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: place_holder_widget_place_holder_widget
                .buildPlaceholderWidgetInteractive,
          ),
          WidgetbookUseCase(
            name: 'Small spaces',
            builder: place_holder_widget_place_holder_widget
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
            builder: platform_tools_os_platform.currentUseCase,
          ),
          WidgetbookUseCase(
            name: 'isMobile',
            builder: platform_tools_os_platform.isMobileUseCase,
          ),
          WidgetbookUseCase(
            name: 'override',
            builder: platform_tools_os_platform.overrideUseCase,
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'UnsupportedPlatformExceptionShowcase',
        useCases: [
          WidgetbookUseCase(
            name: 'equality',
            builder:
                platform_tools_unsupported_platform_exception.equalityUseCase,
          ),
          WidgetbookUseCase(
            name: 'platform',
            builder:
                platform_tools_unsupported_platform_exception.platformUseCase,
          ),
          WidgetbookUseCase(
            name: 'toString',
            builder:
                platform_tools_unsupported_platform_exception.toStringUseCase,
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
    name: 'search_widget',
    children: [
      WidgetbookComponent(
        name: 'SearchWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Dictation Gallery',
            builder:
                search_widget_search_widget.buildSearchWidgetDictationGallery,
          ),
          WidgetbookUseCase(
            name: 'Interactive',
            builder: search_widget_search_widget.buildSearchWidgetInteractive,
          ),
          WidgetbookUseCase(
            name: 'Width Gallery',
            builder: search_widget_search_widget.buildSearchWidgetWidthGallery,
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
    name: 'splash_widget',
    children: [
      WidgetbookComponent(
        name: 'SplashWidget',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive',
            builder: splash_widget_splash_widget.buildSplashWidgetInteractive,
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
