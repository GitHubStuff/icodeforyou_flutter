// packages/contextual_reveal/lib/src/contextual_reveal.dart
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'contextual_reveal_presentation.dart' show ContextualRevealPresentation;
import 'contextual_reveal_theme.dart' show ContextualRevealTheme;

part 'util/popover.dart';
part 'widgets/dismissible_content.dart';
part 'widgets/reveal_page.dart';

/// {@template contextual_reveal}
/// A widget that reveals contextual content when its [child] is tapped,
/// long-pressed or double-tapped.
///
/// Each gesture reveals its own content:
///
/// * A tap shows [tapContent] in a passive popover beside [child] for a
///   short time.
/// * A long press shows [longPressContent] in the same passive popover
///   for as long as the press is held.
/// * A double tap shows [doubleTapContent], which is interactive, on
///   the surface selected by [doubleTapPresentation].
///
/// Colours, spacing and timings come from the ambient
/// [ContextualRevealTheme].
///
/// ```dart
/// ContextualReveal(
///   tapContent: const Text('Ada Lovelace'),
///   longPressContent: const ProfileSummary(),
///   doubleTapContent: const ProfileEditor(),
///   doubleTapPresentation: .bottomSheet,
///   child: const CircleAvatar(child: Text('AL')),
/// );
/// ```
/// {@endtemplate}
class ContextualReveal extends StatefulWidget {
  /// {@macro contextual_reveal}
  const ContextualReveal({
    required this.tapContent,
    required this.longPressContent,
    required this.doubleTapContent,
    required this.child,
    this.doubleTapPresentation = .dialog,
    super.key,
  });

  /// Creates a [ContextualReveal] whose three gestures all reveal the
  /// same [content].
  ///
  /// ```dart
  /// ContextualReveal.shared(
  ///   content: const Text('Ada Lovelace'),
  ///   child: const CircleAvatar(child: Text('AL')),
  /// );
  /// ```
  const ContextualReveal.shared({
    required Widget content,
    required Widget child,
    ContextualRevealPresentation doubleTapPresentation = .dialog,
    Key? key,
  }) : this(
         tapContent: content,
         longPressContent: content,
         doubleTapContent: content,
         doubleTapPresentation: doubleTapPresentation,
         key: key,
         child: child,
       );

  /// Revealed by a tap.
  ///
  /// Shown in a passive popover and dismissed automatically once
  /// [ContextualRevealTheme.tapDwellDuration] has passed.
  final Widget tapContent;

  /// Revealed by a long press.
  ///
  /// Shown in a passive popover while the press is held and dismissed
  /// when it is released.
  final Widget longPressContent;

  /// Revealed by a double tap.
  ///
  /// Always interactive. Shown on the surface selected by
  /// [doubleTapPresentation] and dismissed by that surface's own
  /// control.
  final Widget doubleTapContent;

  /// The surface that [doubleTapContent] is presented on.
  ///
  /// Defaults to [ContextualRevealPresentation.dialog].
  final ContextualRevealPresentation doubleTapPresentation;

  /// The widget the gestures are detected on.
  ///
  /// It is also the anchor that popover content is placed beside.
  final Widget child;

  @override
  State<ContextualReveal> createState() => _ContextualRevealState();
}

/// The state of a [ContextualReveal].
///
/// Maps each gesture on the anchor to its content, owns the one popover
/// that tap, long-press and popover-presented double-tap content share,
/// and drives the fade that brings that popover on and off screen.
class _ContextualRevealState extends State<ContextualReveal>
    with SingleTickerProviderStateMixin {
  /// The space kept below content presented as a bottom sheet, in
  /// logical pixels.
  static const _bottomSheetBottomPadding = 48.0;

  /// Identifies the anchor so the popover can be placed beside it.
  final GlobalKey _anchorKey = GlobalKey();

  /// Runs the popover's fade in both directions.
  late final AnimationController _fadeController;

  /// The eased opacity the popover fades with.
  late final Animation<double> _opacity;

  /// Dismisses tap content when it fires; `null` while none is pending.
  Timer? _tapDismissTimer;

  /// The one popover this state ever owns.
  ///
  /// It is created on first use, in [didChangeDependencies], and
  /// restyled in place from then on. Replacing it would orphan an
  /// overlay entry that is on screen, leaving it there for good.
  late final _Popover _popover = _Popover(
    content: widget.tapContent,
    theme: ContextualRevealTheme.of(context),
    anchorKey: _anchorKey,
    opacity: _opacity,
  );

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this);
    _opacity = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _popover.theme = ContextualRevealTheme.of(context);
  }

  @override
  void dispose() {
    _cancelTapDismissTimer();
    _popover.hide();
    _fadeController.dispose();
    super.dispose();
  }

  /// Shows [ContextualReveal.tapContent] and schedules its dismissal.
  ///
  /// Ignored while the popover is on screen, whatever it is showing.
  void _onTap() {
    if (_popover.isVisible) return;
    _popover
      ..content = widget.tapContent
      ..showPassive(context);
    _fadeIn();
    _tapDismissTimer = Timer(
      ContextualRevealTheme.of(context).tapDwellDuration,
      _dismissPopover,
    );
  }

  /// Shows [ContextualReveal.longPressContent] for as long as the press
  /// is held.
  ///
  /// Takes over a popover that is showing tap content.
  void _onLongPressStart() {
    _cancelTapDismissTimer();
    _popover
      ..content = widget.longPressContent
      ..showPassive(context);
    _fadeIn();
  }

  /// Dismisses the long-press content when the press is released.
  void _onLongPressEnd() => _dismissPopover();

  /// Presents [ContextualReveal.doubleTapContent] on the surface
  /// selected by [ContextualReveal.doubleTapPresentation].
  void _onDoubleTap() {
    switch (widget.doubleTapPresentation) {
      case .popover:
        _presentAsPopover();
      case .dialog:
        _presentAsDialog();
      case .bottomSheet:
        _presentAsBottomSheet();
      case .page:
        _presentAsPage();
    }
  }

  /// Presents the double-tap content in the popover, in interactive
  /// mode.
  ///
  /// Takes over a popover that is showing tap content.
  void _presentAsPopover() {
    _cancelTapDismissTimer();
    _popover
      ..content = _DismissibleContent(
        onDismiss: _dismissPopover,
        child: widget.doubleTapContent,
      )
      ..showInteractive(context, onBarrierTap: _dismissPopover);
    _fadeIn();
  }

  /// Presents the double-tap content in a dialog centred over the
  /// theme's barrier.
  void _presentAsDialog() {
    unawaited(
      showDialog<void>(
        context: context,
        barrierColor: ContextualRevealTheme.of(context).barrierColor,
        builder: (dialogContext) => Center(
          child: IntrinsicWidth(
            child: Material(
              color: Colors.transparent,
              child: _DismissibleContent(
                onDismiss: () => Navigator.of(dialogContext).pop(),
                child: widget.doubleTapContent,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Presents the double-tap content in a modal bottom sheet on the
  /// theme's surface colour.
  void _presentAsBottomSheet() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: ContextualRevealTheme.of(context).surfaceColor,
        builder: (sheetContext) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: _bottomSheetBottomPadding),
            child: _DismissibleContent(
              onDismiss: () => Navigator.of(sheetContext).pop(),
              child: widget.doubleTapContent,
            ),
          ),
        ),
      ),
    );
  }

  /// Presents the double-tap content on a page pushed onto the nearest
  /// [Navigator].
  void _presentAsPage() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _RevealPage(
          backButton: ContextualRevealTheme.of(context).pageBackButton,
          child: widget.doubleTapContent,
        ),
      ),
    );
  }

  /// Fades the popover in over the theme's fade-in duration.
  void _fadeIn() {
    _fadeController
      ..duration = ContextualRevealTheme.of(context).fadeInDuration
      ..forward();
  }

  /// Fades the popover out over the theme's fade-out duration, then
  /// hides it.
  ///
  /// Also cancels a pending tap dismissal, so the popover is never
  /// dismissed twice.
  void _dismissPopover() {
    _cancelTapDismissTimer();
    _fadeController.duration = ContextualRevealTheme.of(context)
        .fadeOutDuration;
    unawaited(_fadeController.reverse().whenComplete(_popover.hide));
  }

  /// Stops the tap content's automatic dismissal.
  ///
  /// The popover is shared by all gestures, so a gesture that takes it
  /// over must call this, or the tap's timer would dismiss its content.
  void _cancelTapDismissTimer() {
    _tapDismissTimer?.cancel();
    _tapDismissTimer = null;
  }

  // No onLongPressCancel handler on purpose. The framework reports a
  // cancel only for a press that never became a long press, which
  // includes every tap, so there is no long-press content to dismiss
  // and handling it would dismiss the tap content instead.
  @override
  Widget build(BuildContext context) => GestureDetector(
    key: _anchorKey,
    onTap: _onTap,
    onLongPressStart: (_) => _onLongPressStart(),
    onLongPressEnd: (_) => _onLongPressEnd(),
    onDoubleTap: _onDoubleTap,
    child: widget.child,
  );
}
