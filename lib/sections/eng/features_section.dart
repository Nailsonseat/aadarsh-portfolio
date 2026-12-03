import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/auto_fit_grid.dart';
import '../../widgets/entrance.dart';
import '../../widgets/nudge.dart';
import '../project_section.dart';
import 'eng_common.dart';

/// One card of a [FeaturesSection].
class FeatureItem {
  const FeatureItem({required this.title, required this.text, this.color});

  final String title;

  /// One line on what it does.
  final String text;

  /// Colour of the icon shape; defaults to the project's strong colour.
  final Color? color;
}

/// Features (board 39): what the product does, as cards. They rise 60ms apart;
/// on hover a card lifts and its circle turns into a rounded square. Cards sit
/// side by side in the full column and one under the other on a phone.
///
/// ```dart
/// FeaturesSection(
///   title: 'What it does',
///   items: [
///     FeatureItem(title: 'RSA-wrapped keys', text: 'Every secret has its own key.'),
///     FeatureItem(title: 'Cards and notes', text: 'More than passwords.', color: AppColors.sky),
///   ],
/// )
/// ```
class FeaturesSection extends ProjectSection {
  const FeaturesSection({super.title, required this.items});

  final List<FeatureItem> items;

  @override
  String get kind => 'features';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_FeatureGrid(items: items), media: true)];
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid({required this.items});

  final List<FeatureItem> items;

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
              child: _FeatureCard(item: items[i], color: items[i].color ?? palette.strong),
            ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatefulWidget {
  const _FeatureCard({required this.item, required this.color});

  final FeatureItem item;
  final Color color;

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Semantics(
      container: true,
      label: '${item.title}: ${item.text}',
      child: ExcludeSemantics(
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Nudge(
            active: _hovered,
            offset: const Offset(0, -5),
            curve: AppMotion.expo,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    _IconMorph(hovered: _hovered, color: widget.color),
                    Text(item.title, style: AppText.body(15, weight: 600, color: AppColors.ink, height: 1.3)),
                    Text(item.text, style: AppText.body(13, color: AppColors.ink2, height: 1.45)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The 36px circle that turns a quarter and squares off to a 10px corner.
class _IconMorph extends StatelessWidget {
  const _IconMorph({required this.hovered, required this.color});

  static const double _size = 36;
  static const double _squareRadius = 10;

  final bool hovered;
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(end: hovered ? 1 : 0),
    duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.reveal,
    curve: AppMotion.spring,
    builder: (context, t, _) {
      // The spring overshoots; the corners stay between circle and square.
      final radius = lerpDouble(_size / 2, _squareRadius, t)!.clamp(_squareRadius, _size / 2).toDouble();
      return Transform.rotate(
        angle: t * math.pi / 2,
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
          child: const SizedBox.square(dimension: _size),
        ),
      );
    },
  );
}
