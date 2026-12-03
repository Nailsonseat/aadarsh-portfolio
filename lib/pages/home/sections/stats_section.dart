import 'package:flutter/widgets.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/auto_fit_grid.dart';
import 'package:portfolio_website/widgets/entrance.dart';
import 'package:portfolio_website/widgets/page_wrap.dart';
import 'package:portfolio_website/widgets/shapes.dart';

/// Four number cards, each a soft wash with one shape peeking in a corner.
class StatsSection extends StatelessWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = [
      _Stat('${projects.length}', 'projects documented', AppColors.butter, AppColors.coral, ShapeKind.circle),
      _Stat(
        HomeContent.hackathonCount,
        'hackathons and competitions',
        AppColors.sky,
        const Color(0xFF4075E6),
        ShapeKind.tile,
      ),
      _Stat(HomeContent.yearsCoding, 'years writing code', AppColors.aqua, AppColors.mint, ShapeKind.quarter),
      _Stat('1', 'startup co-founded', AppColors.blush, const Color(0xFFFE7866), ShapeKind.circle),
    ];
    return Semantics(
      container: true,
      label: 'Numbers',
      child: PageWrap(
        padding: const EdgeInsets.only(bottom: 64),
        child: AutoFitGrid(
          minCellWidth: 220,
          gap: 16,
          children: [
            for (var i = 0; i < stats.length; i++)
              Reveal(
                delay: Duration(milliseconds: 60 * i),
                child: _StatCard(stat: stats[i]),
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat {
  const _Stat(this.big, this.label, this.background, this.shapeColor, this.shape);

  final String big;
  final String label;
  final Color background;
  final Color shapeColor;
  final ShapeKind shape;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: stat.background,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              right: -18,
              top: -18,
              child: ExcludeSemantics(
                child: ShapeBlock(kind: stat.shape, color: stat.shapeColor, width: 72, tileRadius: 18),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(stat.big, style: AppText.display(60)),
                  const SizedBox(height: 8),
                  Text(stat.label, style: AppText.body(15, height: 1.3)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
