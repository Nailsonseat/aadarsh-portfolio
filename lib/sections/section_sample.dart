import 'project_section.dart';

/// One section type with sample content, as drawn on the boards in
/// design/03-sections. The section gallery (a debug-only page) lists them so
/// every type can be looked at, and tests build them to check nothing breaks.
class SectionSample {
  const SectionSample({
    required this.number,
    required this.name,
    required this.className,
    required this.palette,
    required this.section,
  });

  /// Position on the boards, 1 to 43.
  final int number;

  /// Name on the board ("Pull quote").
  final String name;

  /// The section class ("QuoteSection"; "DeviceSection(phone)" for variants).
  final String className;

  /// The project colours the board shows it in.
  final ProjectPalette palette;

  final ProjectSection section;
}
