import '../widgets/shapes.dart';

/// What kind of work a project was. A project can be more than one (Shell AI
/// is machine learning and a hackathon).
enum ProjectKind {
  development('Development', 'Development', ShapeKind.tile),
  machineLearning('Machine learning', 'Machine learning', ShapeKind.circle),
  hackathon('Hackathon', 'Hackathons', ShapeKind.triangle);

  const ProjectKind(this.label, this.filterLabel, this.glyph);

  /// Singular, for a project's own label ("Hackathon").
  final String label;

  /// Plural, for the filter chip ("Hackathons").
  final String filterLabel;

  /// The small shape in front of the label.
  final ShapeKind glyph;
}
