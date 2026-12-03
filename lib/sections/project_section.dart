import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// Width of the reading column on a project page. Text blocks keep this width
/// (or less on narrow screens); media blocks fill the column.
const double kTextColumnWidth = 680;

/// One piece of a section as it sits in the project page's flow.
///
/// The page moves each block on its own as it passes the table of contents
/// ("fold line"), so a section that is long or mixes prose with a picture
/// returns several blocks instead of one tall one.
class SectionBlock {
  const SectionBlock(this.child, {this.media = false, this.gapBefore});

  final Widget child;

  /// Space above this block when it follows another one; the page's default
  /// is 24. Text sections ask for more above a sub-heading and less below it.
  final double? gapBefore;

  /// Media blocks fill the column and scale between the narrow column beside
  /// the table of contents and the full width below it. Every other block
  /// keeps the [kTextColumnWidth] reading width.
  final bool media;
}

/// A section of a project page (design/03-sections: the 43 section types).
///
/// A section is plain data. The page asks it for its blocks, so a project's
/// section list can be built once at start up without creating any widget
/// state, players or controllers until the section is on screen.
abstract class ProjectSection {
  const ProjectSection({this.title = ''});

  /// The heading above the section and its row in the table of contents.
  ///
  /// Leave it empty for a section that belongs to the one before it (a pull
  /// quote or a row of numbers under "Results"): it gets no heading and no
  /// table of contents row, and sits close to the section above.
  final String title;

  /// Short kind shown on the section's table of contents row ("text",
  /// "slides", "pdf").
  String get kind;

  /// Loads whatever the section needs before it can lay out its blocks (an
  /// HTML file, say). The project page awaits this for every section before
  /// it shows them, so [blocks] itself stays synchronous. Most sections have
  /// nothing to load.
  Future<void> load(AssetBundle bundle) async {}

  /// The blocks of this section, in reading order. Called with a context under
  /// the project page, so [ProjectColors.of] gives the project's colours.
  List<SectionBlock> blocks(BuildContext context);
}

/// The soft and strong colours of one project (`backgroundShapeColor` and
/// `foregroundShapeColor` in `all_projects.dart`).
class ProjectPalette {
  const ProjectPalette({required this.soft, required this.strong});

  /// Washes: card backgrounds, callouts, the hero.
  final Color soft;

  /// Shapes, markers, chart fills and progress.
  final Color strong;

  /// Readable colour for text drawn on [strong].
  Color get onStrong => strong.computeLuminance() > .45 ? AppColors.ink : AppColors.white;

  /// Used outside a project page (previews, tests): the green pair of Smart
  /// India Hackathon, which the boards use as their default.
  static const ProjectPalette fallback = ProjectPalette(soft: Color(0xFF80FFB1), strong: Color(0xFF00BA48));

  @override
  bool operator ==(Object other) => other is ProjectPalette && other.soft == soft && other.strong == strong;

  @override
  int get hashCode => Object.hash(soft, strong);
}

/// Provides the current project's [ProjectPalette] to its sections.
class ProjectColors extends InheritedWidget {
  const ProjectColors({super.key, required this.palette, required super.child});

  final ProjectPalette palette;

  static ProjectPalette of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProjectColors>()?.palette ?? ProjectPalette.fallback;

  @override
  bool updateShouldNotify(ProjectColors oldWidget) => oldWidget.palette != palette;
}
