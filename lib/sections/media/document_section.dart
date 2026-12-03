import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../utils/open_url.dart';
import '../../widgets/entrance.dart';
import '../../widgets/pressable.dart';
import '../project_section.dart';
import 'media_nav_button.dart';

/// Document (board 13): a report, paper or certificate people should open, not
/// flip through. It shows a stacked-pages cover and the key facts, and opens
/// the file in a new tab. This replaces the old `PDFSection` that embedded a
/// PDF viewer in the page.
class DocumentSection extends ProjectSection {
  const DocumentSection({
    super.title,
    required this.url,
    this.label,
    this.fileType = 'PDF',
    this.pages,
    this.size,
    this.meta,
    this.summary,
    this.chapters = const [],
  });

  /// Where the file opens.
  final String url;

  /// Name on the card. Defaults to the file name in [url].
  final String? label;

  /// "PDF", "DOCX", ...
  final String fileType;

  /// Page count, when known.
  final int? pages;

  /// File size as text ("1.2 MB"), when known.
  final String? size;

  /// Replaces the generated "PDF | 12 pages | 1.2 MB" line.
  final String? meta;

  /// One line on what is inside.
  final String? summary;

  /// Chapter names, shown as a "Contents" row of numbered chips.
  final List<String> chapters;

  @override
  String get kind => 'pdf';

  /// The card's name.
  String get cardTitle {
    if (label != null) return label!;
    final path = Uri.tryParse(url)?.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
    return path == null ? (title.isEmpty ? 'Document' : title) : Uri.decodeComponent(path);
  }

  /// The facts line under the name.
  String get metaLine => meta ?? [fileType, if (pages != null) '$pages pages', ?size].join(' | ');

  // Same width as prose: the board's project page keeps the document card in the reading column.
  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(DocumentCard(section: this))];
}

/// The card of a [DocumentSection].
class DocumentCard extends StatelessWidget {
  const DocumentCard({super.key, required this.section});

  final DocumentSection section;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final summary = section.summary;
    return VisibleOnce(
      builder: (context, visible) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Entrance.rise(
            play: visible,
            distance: 16,
            child: Pressable(
              onTap: () => openUrl(section.url),
              isLink: true,
              semanticLabel: '${section.cardTitle}, ${section.metaLine}. Open in a new tab',
              focusRadius: BorderRadius.circular(25),
              builder: (context, hovered) => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.line),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final narrow = constraints.maxWidth < 440;
                    final text = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Text(section.cardTitle, style: AppText.display(20, height: 1.2)),
                        Text(section.metaLine, style: AppText.mono(12, color: AppColors.muted)),
                        if (summary != null) Text(summary, style: AppText.body(14, height: 1.4)),
                      ],
                    );
                    final cover = _Cover(hovered: hovered, palette: palette);
                    final open = _OpenPill(hovered: hovered);
                    if (narrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              cover,
                              const SizedBox(width: 18),
                              Expanded(child: text),
                            ],
                          ),
                          const SizedBox(height: 14),
                          open,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        cover,
                        const SizedBox(width: 18),
                        Expanded(child: text),
                        const SizedBox(width: 18),
                        open,
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          if (section.chapters.isNotEmpty) ...[
            const SizedBox(height: 14),
            Entrance.rise(
              play: visible,
              delay: const Duration(milliseconds: 80),
              distance: 16,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < section.chapters.length; i++)
                    // Each chip is as wide as its text (a Container with an alignment would fill the row).
                    Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(color: AppColors.chip, borderRadius: BorderRadius.circular(8)),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          '${i == 0 ? 'Contents: ' : ''}${i + 1} ${section.chapters[i]}',
                          style: AppText.mono(12, color: AppColors.ink, height: 1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A page-sized cover with two more pages behind it that fan out a little on
/// hover.
class _Cover extends StatelessWidget {
  const _Cover({required this.hovered, required this.palette});

  final bool hovered;
  final ProjectPalette palette;

  static const double _w = 96;
  static const double _h = 124;

  Widget _page({required Widget child}) => SizedBox(width: _w, height: _h, child: child);

  Widget _back(double offset, double turns) => Transform.translate(
    offset: Offset(offset, offset),
    child: Transform.rotate(
      angle: turns,
      alignment: Alignment.bottomLeft,
      child: _page(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.line),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: hovered ? 1 : 0),
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.reveal,
        curve: AppMotion.spring,
        builder: (context, t, _) => SizedBox(
          width: _w + 12,
          height: _h + 12,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _back(12 + 5 * t, 4 * t * math.pi / 180),
              _back(6 + 3 * t, 2 * t * math.pi / 180),
              _page(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: ColoredBox(
                    color: palette.soft,
                    child: Transform.scale(
                      scale: 1 + .04 * t,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 6,
                          children: [
                            _line(.7, 8, palette.strong, 4),
                            _line(.9, 5, AppColors.white, 3),
                            _line(.8, 5, AppColors.white, 3),
                            _line(.85, 5, AppColors.white, 3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(double factor, double height, Color color, double radius) => FractionallySizedBox(
    widthFactor: factor,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
      child: SizedBox(height: height),
    ),
  );
}

/// "Open ↗": ink, turning cobalt while the card is hovered.
class _OpenPill extends StatelessWidget {
  const _OpenPill({required this.hovered});

  final bool hovered;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: hovered ? AppColors.cobalt : AppColors.ink),
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
        builder: (context, color, _) => Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Open', style: AppText.body(14, color: AppColors.paper, weight: 600, height: 1)),
              const SizedBox(width: 6),
              const MediaGlyphIcon(MediaGlyph.arrowUpRight, color: AppColors.paper, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}
