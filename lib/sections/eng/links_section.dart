import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../utils/open_url.dart';
import '../../widgets/auto_fit_grid.dart';
import '../../widgets/entrance.dart';
import '../../widgets/nudge.dart';
import '../../widgets/pressable.dart';
import '../project_section.dart';
import 'eng_common.dart';

/// How a link card is coloured.
enum LinkTone {
  /// Ink with paper text: the repository.
  ink,

  /// The project's soft colour: the live demo.
  soft,

  /// The project's strong colour.
  strong,
}

/// One card of a [LinksSection].
class ProjectLink {
  const ProjectLink({
    required this.label,
    required this.title,
    required this.url,
    this.detail,
    this.tone = LinkTone.soft,
    this.color,
  });

  /// The repository on GitHub.
  const ProjectLink.repo({required this.title, required this.url, this.detail})
    : label = 'GitHub',
      tone = LinkTone.ink,
      color = null;

  /// The deployed demo.
  const ProjectLink.demo({this.title = 'Try it ↗', required this.url, this.detail})
    : label = 'Live demo',
      tone = LinkTone.soft,
      color = null;

  /// The app in a store.
  const ProjectLink.store({this.label = 'Play Store', this.title = 'Get the app ↗', required this.url, this.detail})
    : tone = LinkTone.strong,
      color = null;

  /// Small label: "GitHub", "Live demo".
  final String label;
  final String title;

  /// Where it goes. An empty address makes a card that does not open anything.
  final String url;

  /// Small line at the bottom: the language and stars, the address, installs.
  final String? detail;
  final LinkTone tone;

  /// Replaces the tone's background colour.
  final Color? color;
}

/// Links and repo (board 41): where to see it for real. Cards rise 80ms apart
/// and lift on hover. Put it last on a page, just above the next project. A
/// link with an empty address is drawn but opens nothing.
///
/// ```dart
/// LinksSection(
///   links: [
///     ProjectLink.repo(title: 'vaulto', url: 'https://github.com/me/vaulto', detail: 'Dart | 12 stars'),
///     ProjectLink.demo(url: 'https://vaulto.example.com', detail: 'vaulto.example.com'),
///     ProjectLink.store(url: 'https://play.google.com/store/apps/details?id=x', detail: '1k installs'),
///   ],
/// )
/// ```
class LinksSection extends ProjectSection {
  const LinksSection({super.title, required this.links});

  final List<ProjectLink> links;

  @override
  String get kind => 'links';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_LinkGrid(links: links), media: true)];
}

class _LinkGrid extends StatelessWidget {
  const _LinkGrid({required this.links});

  final List<ProjectLink> links;

  @override
  Widget build(BuildContext context) => VisibleOnce(
    builder: (context, visible) => AutoFitGrid(
      minCellWidth: 200,
      gap: 10,
      children: [
        for (var i = 0; i < links.length; i++)
          engRise(
            play: visible,
            delay: ms(80 * i),
            child: _LinkCard(link: links[i]),
          ),
      ],
    ),
  );
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.link});

  final ProjectLink link;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final ink = link.tone == LinkTone.ink;
    final background =
        link.color ??
        switch (link.tone) {
          LinkTone.ink => AppColors.ink,
          LinkTone.soft => palette.soft,
          LinkTone.strong => palette.strong,
        };
    final foreground = link.color != null || link.tone != LinkTone.ink
        ? (background.computeLuminance() > .45 ? AppColors.ink : AppColors.white)
        : AppColors.paper;
    final secondary = ink ? const Color(0xFFC9CED4) : foreground;
    return Pressable(
      onTap: link.url.isEmpty ? null : () => openUrl(link.url),
      isLink: true,
      semanticLabel: '${link.label}: ${link.title}${link.detail == null ? '' : ', ${link.detail}'}',
      focusRadius: BorderRadius.circular(18),
      builder: (context, hovered) => Nudge(
        active: hovered,
        offset: const Offset(0, -3),
        duration: AppMotion.hover,
        child: Container(
          // Fill the grid cell: Pressable loosens its constraints, which would
          // shrink the card to its text.
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(18)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Text(link.label, style: AppText.mono(11, color: secondary, height: 1.3)),
              Text(link.title, style: AppText.display(17, color: foreground, height: 1.15)),
              if (link.detail != null) Text(link.detail!, style: AppText.mono(11, color: secondary, height: 1.3)),
            ],
          ),
        ),
      ),
    );
  }
}
