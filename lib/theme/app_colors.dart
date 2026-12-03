import 'package:flutter/painting.dart';

/// Colours of the "Paint chips" scheme (design/01-scheme/Main).
///
/// The chrome is paper and ink so the projects can be loud: every project
/// brings its own soft/strong pair from `all_projects.dart`. Cobalt is for
/// links and focus only; ink fills the buttons.
abstract final class AppColors {
  // Chrome.
  static const Color paper = Color(0xFFFAF9F6);
  static const Color white = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF16161D);
  static const Color ink2 = Color(0xFF4A4A55);
  static const Color muted = Color(0xFF6B6B76);
  static const Color line = Color(0xFFE4E2DC);
  static const Color cobalt = Color(0xFF3D5AFE);

  // Neutral helpers used by the boards.
  static const Color dashed = Color(0xFFD3D0C7);
  static const Color chip = Color(0xFFEFEDE7);

  // Shape kit (always drawn in a strong colour).
  static const Color coral = Color(0xFFFF584F);
  static const Color indigo = Color(0xFF5C5FFA);
  static const Color amber = Color(0xFFFFB800);
  static const Color mint = Color(0xFF00C781);
  static const Color teal = Color(0xFF25BCB8);
  static const Color apricot = Color(0xFFF29C73);

  // Soft washes.
  static const Color lilac = Color(0xFFEBDDFF);
  static const Color lilacStrong = Color(0xFFB388FF);
  static const Color lilacInk = Color(0xFF7B4FE0);
  static const Color sky = Color(0xFFC3DBF7);
  static const Color butter = Color(0xFFFFE98C);
  static const Color aqua = Color(0xFF9EFFDD);
  static const Color blush = Color(0xFFFFDAD7);
  static const Color salmon = Color(0xFFFFAD99);
  static const Color sage = Color(0xFFE7F6EE);
  static const Color live = Color(0xFF00BA48);

  /// Red used for tag notes and section numbers.
  static const Color note = Color(0xFFC8372A);
}
