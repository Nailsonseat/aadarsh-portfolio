import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../utils/open_url.dart';
import '../../widgets/asset_picture.dart';
import '../../widgets/auto_fit_grid.dart';
import '../../widgets/entrance.dart';
import '../../widgets/nudge.dart';
import '../../widgets/pressable.dart';
import '../../widgets/shapes.dart';
import '../project_section.dart';
import 'eng_common.dart';

/// One tool of a [StackSection] with the job it did.
class StackItem {
  const StackItem({required this.name, required this.role, this.color, this.shape, this.asset, this.logo, this.url});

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

  /// Makes the tile a link to the tool's site: it opens in a new tab, the
  /// border turns cobalt and an arrow steps up on hover, and it can be focused
  /// and opened with Enter or Space. Without an address (or with an empty one)
  /// the tile is plain.
  final String? url;
}

/// Tech stack (board 35): every tool with the job it did, which says more than
/// a row of logos. Tiles rise 60ms apart; a logo replaces the shape when given.
/// Two tiles per row in the full column, one per row on a phone. A tile with a
/// [StackItem.url] links to the tool's site.
///
/// ```dart
/// StackSection(
///   title: 'Tech stack',
///   items: [
///     StackItem(
///       name: 'Flutter',
///       role: 'Cross-platform app UI',
///       asset: 'lib/assets/icons/tech_stack/flutter.svg',
///       url: 'https://flutter.dev', // optional: the tile becomes a link
///     ),
///     StackItem(name: 'Firestore', role: 'Real-time data'), // no logo: a shape in the project colours
///   ],
/// )
/// ```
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

  Widget _card(BuildContext context, {required bool linked, bool hovered = false}) {
    final reduced = AppMotion.reduced(context);
    return AnimatedContainer(
      duration: reduced ? Duration.zero : AppMotion.hover,
      // A link's Pressable loosens its constraints, which would shrink the tile
      // to its text; fill the grid cell instead.
      width: linked ? double.infinity : null,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: hovered ? AppColors.cobalt : AppColors.line),
      ),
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
          if (linked)
            Nudge(
              active: hovered,
              offset: const Offset(2, -2),
              child: AnimatedDefaultTextStyle(
                duration: reduced ? Duration.zero : AppMotion.hover,
                style: AppText.body(16, weight: 600, color: hovered ? AppColors.cobalt : AppColors.ink2, height: 1),
                child: const Text('↗'),
              ),
            ),
        ],
      ),
    );
  }

  /// "flutter.dev", for the link's accessible name; empty when the address does
  /// not parse.
  static String _host(String url) {
    final host = Uri.tryParse(url)?.host ?? '';
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  @override
  Widget build(BuildContext context) {
    final url = item.url;
    if (url == null || url.isEmpty) {
      return Semantics(
        container: true,
        label: '${item.name}: ${item.role}',
        child: ExcludeSemantics(child: _card(context, linked: false)),
      );
    }
    final host = _host(url);
    return Pressable(
      onTap: () => openUrl(url),
      isLink: true,
      semanticLabel: '${item.name}: ${item.role}, link${host.isEmpty ? '' : ' to $host'}',
      focusRadius: BorderRadius.circular(18),
      builder: (context, hovered) => _card(context, linked: true, hovered: hovered),
    );
  }
}
