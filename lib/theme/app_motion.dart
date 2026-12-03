import 'package:flutter/widgets.dart';

/// Motion tokens (design/01-scheme/Motion).
///
/// Three curves and four durations. Anything bouncy uses [spring]; reveals and
/// hover lifts use [expo]; colour floods and rails use [inOut].
abstract final class AppMotion {
  /// Overshoots, then settles. Hover pops, drops, chips and buttons.
  static const Curve spring = Cubic(.34, 1.56, .64, 1);

  /// Fast start, long soft landing. Reveals, lifts and line-ups.
  static const Curve expo = Cubic(.16, 1, .3, 1);

  /// Symmetric ease for things that travel and leave.
  static const Curve inOut = Cubic(.65, 0, .35, 1);

  /// Press, colour and focus ring.
  static const Duration press = Duration(milliseconds: 150);

  /// Hover lift, chips, TOC marker.
  static const Duration hover = Duration(milliseconds: 300);

  /// Reveals, shape morphs, colour flood.
  static const Duration reveal = Duration(milliseconds: 600);

  /// Hero, intro, odometer.
  static const Duration hero = Duration(milliseconds: 900);

  /// Whether the visitor asked the system for reduced motion. Flutter maps the
  /// browser's `prefers-reduced-motion` to this flag.
  static bool reduced(BuildContext context) => MediaQuery.disableAnimationsOf(context);
}
