import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_motion.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/auto_fit_grid.dart';
import 'package:portfolio_website/widgets/buttons.dart';
import 'package:portfolio_website/widgets/entrance.dart';
import 'package:portfolio_website/widgets/hover_morph.dart';
import 'package:portfolio_website/widgets/lazy_asset_image.dart';
import 'package:portfolio_website/widgets/nudge.dart';
import 'package:portfolio_website/widgets/page_wrap.dart';
import 'package:portfolio_website/widgets/pressable.dart';
import 'package:portfolio_website/widgets/shapes.dart';
import 'package:portfolio_website/widgets/tag_note.dart';

/// "01 | Selected work": one featured project in a wide card and three more
/// in a grid. Colours, banners and links come from the project data.
class WorkSection extends StatelessWidget {
  const WorkSection({super.key, required this.onAllProjects, required this.onOpenProject});

  final VoidCallback onAllProjects;
  final ValueChanged<Project> onOpenProject;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    final featured = HomeContent.featured;
    return PageWrap(
      padding: const EdgeInsets.only(bottom: 128),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Reveal(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              runSpacing: 24,
              spacing: 24,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('01 | Selected work', style: AppText.mono(14)),
                    const SizedBox(height: 12),
                    Semantics(
                      header: true,
                      child: Text(
                        "Things I've built",
                        style: AppText.display((viewport * .054).clamp(40, 76).toDouble()),
                      ),
                    ),
                  ],
                ),
                ArrowLink(label: 'All ${projects.length} projects', onTap: onAllProjects),
              ],
            ),
          ),
          const SizedBox(height: 36),
          Reveal(
            child: _FeaturedCard(featured: featured, project: getProject(featured.projectTitle), onOpen: onOpenProject),
          ),
          const SizedBox(height: 36),
          AutoFitGrid(
            minCellWidth: 300,
            gap: 24,
            children: [
              for (var i = 0; i < HomeContent.work.length; i++)
                Reveal(
                  delay: Duration(milliseconds: 60 * i),
                  child: _GridCard(
                    entry: HomeContent.work[i],
                    project: getProject(HomeContent.work[i].projectTitle),
                    onOpen: onOpenProject,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A frame cut off at the bottom edge of its parent with the project banner
/// in it: the "screenshot" peeking out of a card. Tilts up on hover.
class _Shot extends StatelessWidget {
  const _Shot({required this.hovered, required this.project, required this.radius, this.fit = BoxFit.cover});

  final bool hovered;
  final Project project;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: hovered ? 1 : 0),
      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.reveal,
      curve: AppMotion.expo,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(0, -8 * t),
        child: Transform.rotate(angle: -1.5 * math.pi / 180 * t, child: child),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(radius)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: ExcludeSemantics(child: LazyAssetImage(project.image, fit: fit, cacheWidth: 1100)),
        ),
      ),
    );
  }
}

class _Category extends StatelessWidget {
  const _Category({required this.glyph, required this.label});

  final ShapeKind glyph;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CategoryGlyph(kind: glyph, color: AppColors.ink),
        const SizedBox(width: 8),
        Flexible(
          child: Text(label, style: AppText.mono(13, color: AppColors.ink2)),
        ),
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.featured, required this.project, required this.onOpen});

  final FeaturedProject featured;
  final Project project;
  final ValueChanged<Project> onOpen;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    return Pressable(
      onTap: () => onOpen(project),
      isLink: true,
      semanticLabel: '${project.title}. ${featured.blurb}',
      focusRadius: BorderRadius.circular(28),
      builder: (context, hovered) => Nudge(
        active: hovered,
        offset: const Offset(0, -6),
        curve: AppMotion.expo,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: ColoredBox(
            color: project.backgroundShapeColor,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Flex basis 560 for the art and 340 + 2 * 40 padding for the
                // details; the room left over is shared equally.
                const artBasis = 560.0;
                const detailsBasis = 340.0 + 80;
                final wide = constraints.maxWidth >= artBasis + detailsBasis;
                final art = _FeaturedArt(project: project, hovered: hovered);
                final details = _FeaturedDetails(
                  featured: featured,
                  project: project,
                  hovered: hovered,
                  titleSize: (viewport * .036).clamp(36, 52).toDouble(),
                );
                if (wide) {
                  final artWidth = artBasis + (constraints.maxWidth - artBasis - detailsBasis) / 2;
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(width: artWidth, child: art),
                        Expanded(child: details),
                      ],
                    ),
                  );
                }
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [art, details]);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedArt extends StatelessWidget {
  const _FeaturedArt({required this.project, required this.hovered});

  final Project project;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 380,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              right: -60,
              top: -60,
              child: HoverMorph(hovered: hovered, color: project.foregroundShapeColor, size: 280),
            ),
            Positioned(
              left: 40,
              bottom: 40,
              child: ShapeBlock(
                kind: ShapeKind.quarter,
                color: project.foregroundShapeColor.withValues(alpha: .5),
                width: 90,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 56,
              bottom: -24,
              child: FractionallySizedBox(
                widthFactor: .76,
                child: _Shot(hovered: hovered, project: project, radius: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedDetails extends StatelessWidget {
  const _FeaturedDetails({
    required this.featured,
    required this.project,
    required this.hovered,
    required this.titleSize,
  });

  final FeaturedProject featured;
  final Project project;
  final bool hovered;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.white,
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Category(glyph: featured.glyph, label: featured.category),
            const SizedBox(height: 14),
            Text(featured.title, style: AppText.display(titleSize)),
            const SizedBox(height: 14),
            Text(featured.blurb, style: AppText.body(17)),
            const SizedBox(height: 14),
            TagNote(text: featured.note, color: AppColors.lilacInk),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [for (final tech in featured.stack) _TechChip(tech)],
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: ArrowGlyph(active: hovered, size: 26),
            ),
          ],
        ),
      ),
    );
  }
}

class _TechChip extends StatelessWidget {
  const _TechChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: AppColors.chip, borderRadius: BorderRadius.circular(8)),
      child: Center(
        widthFactor: 1,
        child: Text(label, style: AppText.mono(12, color: AppColors.ink, height: 1)),
      ),
    );
  }
}

class _GridCard extends StatelessWidget {
  const _GridCard({required this.entry, required this.project, required this.onOpen});

  final GridProject entry;
  final Project project;
  final ValueChanged<Project> onOpen;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => onOpen(project),
      isLink: true,
      semanticLabel: '${project.title}. ${entry.blurb}',
      focusRadius: BorderRadius.circular(28),
      builder: (context, hovered) => Nudge(
        active: hovered,
        offset: const Offset(0, -6),
        curve: AppMotion.expo,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: ColoredBox(
            color: AppColors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: ColoredBox(
                    color: project.backgroundShapeColor,
                    child: ClipRect(
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            right: -40,
                            top: -40,
                            child: HoverMorph(hovered: hovered, color: project.foregroundShapeColor, size: 170),
                          ),
                          Positioned(
                            left: 24,
                            right: 24,
                            top: 48,
                            bottom: -16,
                            child: _Shot(hovered: hovered, project: project, radius: 14, fit: entry.bannerFit),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Category(glyph: entry.glyph, label: entry.category),
                        const SizedBox(height: 10),
                        Text(entry.title, style: AppText.display(28, height: 1.1)),
                        const SizedBox(height: 10),
                        Expanded(child: Text(entry.blurb, style: AppText.body(15))),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(entry.stack, style: AppText.mono(12, color: AppColors.ink2)),
                            ),
                            ArrowGlyph(active: hovered, size: 20),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
