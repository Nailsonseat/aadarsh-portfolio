import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The page column: at most 1200 wide, with side padding of 5% of the
/// viewport clamped to 16-64 (`.wrap` in the boards).
class PageWrap extends StatelessWidget {
  const PageWrap({super.key, required this.child, this.padding = EdgeInsets.zero});

  final Widget child;

  /// Extra padding inside the column (vertical, usually).
  final EdgeInsetsGeometry padding;

  static const double maxWidth = 1200;

  /// Side padding for a viewport of [viewportWidth].
  static double gutter(double viewportWidth) => math.min(64, math.max(16, viewportWidth * .05));

  @override
  Widget build(BuildContext context) {
    final gutter = PageWrap.gutter(MediaQuery.sizeOf(context).width);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        // Fill the column like a block element would; without this a child
        // that shrink-wraps ends up centred instead of at the left edge.
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter).add(padding),
            child: child,
          ),
        ),
      ),
    );
  }
}
