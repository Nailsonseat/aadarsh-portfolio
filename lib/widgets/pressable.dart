import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// A tappable area with a pointer cursor, hover state, keyboard activation
/// (Enter/Space) and the cobalt focus ring shown for keyboard focus only.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.semanticLabel,
    this.isLink = false,
    this.focusRadius = const BorderRadius.all(Radius.circular(999)),
  });

  final VoidCallback? onTap;

  /// Builds the content; [hovered] is true while the pointer is over it.
  final Widget Function(BuildContext context, bool hovered) builder;

  /// Replaces the text content as the accessible name.
  final String? semanticLabel;

  /// Announce as a link rather than a button.
  final bool isLink;

  /// Corner radius of the focus ring.
  final BorderRadius focusRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: !widget.isLink,
      link: widget.isLink,
      enabled: enabled,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              widget.builder(context, _hovered),
              if (_focused)
                Positioned.fill(
                  left: -5,
                  top: -5,
                  right: -5,
                  bottom: -5,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: widget.focusRadius,
                        border: Border.all(color: AppColors.cobalt, width: 2),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
