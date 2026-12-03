import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/asset_picture.dart';
import '../../widgets/auto_fit_grid.dart';
import '../../widgets/entrance.dart';
import '../../widgets/shapes.dart';
import '../project_section.dart';
import 'eng_common.dart';

/// One tool of a [StackSection] with the job it did.
class StackItem {
  const StackItem({required this.name, required this.role, this.color, this.shape, this.asset, this.logo});

  final String name;

  /// The job it did: "Cross-platform app UI".
  final String role;

  /// Colour of the shape; defaults to the project's colours in turn.
  final Color? color;

  /// The shape in the 40px slot; defaults to circle, tile, quarter, half in turn.
  final ShapeKind? shape;

  /// A logo that replaces the shape (a Flutter asset path, PNG, JPEG or SVG).
  final String? asset;

  /// Any widget that replaces the shape, for example an SVG logo. It is shown
  /// in a 40px square.
  final Widget? logo;
}

/// Tech stack (board 35): every tool with the job it did, which says more than
/// a row of logos. Tiles rise 60ms apart; a logo replaces the shape when given.
class StackSection extends ProjectSection {
  const StackSection({super.title, required this.items});

  final List<StackItem> items;

  @override
  String get kind => 'stack';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_StackGrid(items: items), media: true)];
}

class _StackGrid extends StatelessWidget {
  const _StackGrid({required this.items});

  static const List<ShapeKind> _shapes = [ShapeKind.circle, ShapeKind.tile, ShapeKind.quarter, ShapeKind.half];

  final List<StackItem> items;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    return VisibleOnce(
      builder: (context, visible) => AutoFitGrid(
        minCellWidth: 250,
        gap: 10,
        children: [
          for (var i = 0; i < items.length; i++)
            engRise(
              play: visible,
              delay: ms(60 * i),
              child: _StackTile(
                item: items[i],
                color: items[i].color ?? (i.isEven ? palette.strong : palette.soft),
                shape: items[i].shape ?? _shapes[i % _shapes.length],
              ),
            ),
        ],
      ),
    );
  }
}

class _StackTile extends StatelessWidget {
  const _StackTile({required this.item, required this.color, required this.shape});

  final StackItem item;
  final Color color;
  final ShapeKind shape;

  Widget _slot() {
    if (item.logo != null) return SizedBox.square(dimension: 40, child: item.logo);
    final asset = item.asset;
    if (asset != null) {
      return SizedBox.square(
        dimension: 40,
        child: AssetPicture(asset, fit: BoxFit.contain, alignment: Alignment.center, semanticLabel: item.name),
      );
    }
    return ShapeBlock(kind: shape, color: color, width: 40, tileRadius: 10);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '${item.name}: ${item.role}',
    child: ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            spacing: 12,
            children: [
              _slot(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(item.name, style: AppText.body(15, weight: 600, color: AppColors.ink, height: 1.3)),
                    Text(item.role, style: AppText.body(13, color: AppColors.ink2, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
