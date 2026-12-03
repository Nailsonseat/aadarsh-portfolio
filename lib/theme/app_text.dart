import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Type of the "Paint chips" scheme: Outfit (display), Instrument Sans (body)
/// and DM Mono (metadata). The fonts are bundled, see pubspec.yaml.
///
/// Outfit and Instrument Sans are variable fonts, so the weight is set on the
/// `wght` axis as well as through [FontWeight] to render identically on every
/// engine.
abstract final class AppText {
  static const String _display = 'Outfit';
  static const String _body = 'InstrumentSans';
  static const String _mono = 'DMMono';

  static FontWeight _weight(int w) => FontWeight.values[(w ~/ 100) - 1];

  /// Display face: 600 weight, -3.5% tracking.
  static TextStyle display(double size, {double height = 1, Color color = AppColors.ink, int weight = 600}) =>
      TextStyle(
        fontFamily: _display,
        fontSize: size,
        height: height,
        color: color,
        letterSpacing: size * -0.035,
        fontWeight: _weight(weight),
        fontVariations: [FontVariation('wght', weight.toDouble())],
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
      );

  /// Body copy and UI text (Instrument Sans).
  static TextStyle body(
    double size, {
    double height = 1.6,
    Color color = AppColors.ink2,
    int weight = 400,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: _body,
    fontSize: size,
    height: height,
    color: color,
    letterSpacing: letterSpacing,
    fontWeight: _weight(weight),
    fontVariations: [FontVariation('wght', weight.toDouble())],
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  /// Metadata (DM Mono), sentence case.
  static TextStyle mono(double size, {Color color = AppColors.muted, int weight = 400, double height = 1.3}) =>
      TextStyle(
        fontFamily: _mono,
        fontSize: size,
        height: height,
        color: color,
        fontWeight: _weight(weight),
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
      );
}
