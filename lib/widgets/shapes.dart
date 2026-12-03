import 'package:flutter/widgets.dart';

/// The six shapes of the shape kit. They are always drawn in a project's
/// strong colour (design/01-scheme/Main, "Shape kit").
enum ShapeKind {
  /// A full circle (or a pill when the box is wider than tall).
  circle,

  /// The top half of a circle; the box should be twice as wide as tall.
  half,

  /// A quarter circle with its curved corner at the top left.
  quarter,

  /// A rounded square.
  tile,

  /// An upward-pointing triangle.
  triangle,
}

/// One block of the shape kit, filled with [color].
class ShapeBlock extends StatelessWidget {
  const ShapeBlock({
    super.key,
    required this.kind,
    required this.color,
    required this.width,
    double? height,
    this.tileRadius,
    this.child,
  }) : height = height ?? width;

  final ShapeKind kind;
  final Color color;
  final double width;
  final double height;

  /// Corner radius of a [ShapeKind.tile]. Defaults to 28% of the shorter side.
  final double? tileRadius;

  /// Optional content, clipped to the shape (not for triangles).
  final Widget? child;

  static const double _round = 999;

  BorderRadius get _radius => switch (kind) {
    ShapeKind.circle => BorderRadius.circular(_round),
    ShapeKind.half => BorderRadius.vertical(top: Radius.circular(width / 2)),
    ShapeKind.quarter => BorderRadius.only(topLeft: Radius.circular(width)),
    ShapeKind.tile => BorderRadius.circular(tileRadius ?? (width < height ? width : height) * .28),
    ShapeKind.triangle => BorderRadius.zero,
  };

  @override
  Widget build(BuildContext context) {
    final box = SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, borderRadius: _radius),
        child: child == null ? null : ClipRRect(borderRadius: _radius, child: child),
      ),
    );
    if (kind != ShapeKind.triangle) return box;
    return ClipPath(clipper: const _TriangleClipper(), child: box);
  }
}

class _TriangleClipper extends CustomClipper<Path> {
  const _TriangleClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width / 2, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// The small glyph in front of a project category: square for development,
/// circle for machine learning, triangle for hackathons.
class CategoryGlyph extends StatelessWidget {
  const CategoryGlyph({super.key, required this.kind, required this.color});

  final ShapeKind kind;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      ShapeBlock(kind: kind, color: color, width: kind == ShapeKind.triangle ? 11 : 10, height: 10, tileRadius: 2);
}
