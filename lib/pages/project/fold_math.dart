import 'dart:math' as math;

/// The arithmetic behind the project page's table of contents and "fold
/// line" (design/02-pages/ProjectDetail), kept free of widgets so it can be
/// tested.
///
/// The table of contents is pinned beside the text. Everything level with it
/// has to move out of its way, everything below it may use the full width.
/// The fold line is the bottom edge of the pinned table of contents: a block
/// whose top is above the line is "narrow" (shifted right past the table of
/// contents), a block below it is free.
abstract final class FoldMath {
  /// Width of the expanded table of contents.
  static const double tocWidth = 260;

  /// Width of the collapsed table of contents (a pill).
  static const double pillWidth = 240;

  /// Space between the table of contents and the text beside it.
  static const double gap = 48;

  /// Width of the reading column.
  static const double textWidth = 680;

  /// Distance of the pinned table of contents from the top of the window.
  static const double stickyTop = 96;

  /// Space between the table of contents and the fold line.
  static const double lineGap = 14;

  /// A narrow block stays narrow until it is this far below the line, so it
  /// does not flicker while it sits on it.
  static const double hysteresis = 48;

  /// Pages narrower than this have no pinned table of contents.
  static const double wideBreakpoint = 900;

  /// How far a narrow block shifts right.
  static double offset({required bool collapsed}) => collapsed ? pillWidth + 24 : tocWidth + gap;

  /// Width of text blocks in a column [columnWidth] wide: the reading width,
  /// less when there is not room beside the expanded table of contents.
  static double textWidthFor(double columnWidth) =>
      math.max(320, math.min(textWidth, columnWidth - offset(collapsed: false)));

  /// Where the pinned table of contents sits inside the flow: it scrolls with
  /// the flow until it reaches [stickyTop], then stays there, and stops at the
  /// bottom of the flow.
  ///
  /// [flowTop] is the window position of the flow's top edge.
  static double tocTop({required double flowTop, required double flowHeight, required double tocHeight}) {
    final pinned = stickyTop - flowTop;
    return pinned.clamp(0.0, math.max(0.0, flowHeight - tocHeight)).toDouble();
  }

  /// Window position of the fold line.
  static double lineY({required double flowTop, required double tocTop, required double tocHeight}) =>
      flowTop + tocTop + tocHeight + lineGap;

  /// Which blocks are narrow, given each block's window top. [previous] gives
  /// the hysteresis; a block with no previous state starts wide.
  static List<bool> narrow({required List<double> tops, required double lineY, List<bool> previous = const []}) => [
    for (var i = 0; i < tops.length; i++)
      (i < previous.length && previous[i]) ? tops[i] < lineY + hysteresis : tops[i] < lineY,
  ];

  /// Index of the section being read: the last whose heading has passed 40%
  /// of the window height. At the very bottom of the page it is the last one.
  static int activeSection({required List<double> headingTops, required double windowHeight, required bool atBottom}) {
    if (headingTops.isEmpty) return 0;
    if (atBottom) return headingTops.length - 1;
    var active = 0;
    for (var i = 0; i < headingTops.length; i++) {
      if (headingTops[i] < windowHeight * .4) active = i;
    }
    return active;
  }

  /// Duration of a jump to a section from the table of contents: longer for
  /// longer distances, between 450 and 900 ms.
  static Duration jumpDuration(double distance) =>
      Duration(milliseconds: (380 + distance * .18).clamp(450, 900).round());
}
