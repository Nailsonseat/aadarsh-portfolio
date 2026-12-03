import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../utils/open_url.dart';
import '../../widgets/buttons.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'embed_frame.dart';

/// Builds the embedded page. The default is an iframe on the web build.
typedef EmbedFrameBuilder = Widget Function(BuildContext context, String url, String title);

/// A live thing that cannot be screenshotted well: a Kaggle notebook, a Colab,
/// a Figma file or a deployed demo (board 23).
///
/// It is a card with a "Load it here" button. Nothing from the other site is
/// requested until that button is pressed; then the card grows to the embed's
/// height and the frame fades in. "Open on ..." always opens the page itself.
class EmbedSection extends ProjectSection {
  const EmbedSection({
    super.title,
    required this.provider,
    required this.heading,
    required this.embedUrl,
    this.openLink,
    this.openLabel = 'Open',
    this.embedHeight = 520,
    this.frameBuilder,
  });

  /// What it is, in the small line above the heading ("Kaggle notebook").
  final String provider;

  /// The card's heading.
  final String heading;

  /// Address loaded into the frame (https only).
  final String embedUrl;

  /// Address "Open on ..." goes to; no button when null.
  final String? openLink;

  /// Text of the open button ("Open on Kaggle").
  final String openLabel;

  /// Height of the frame once loaded.
  final double embedHeight;

  /// Replaces the iframe (tests).
  final EmbedFrameBuilder? frameBuilder;

  @override
  String get kind => 'embed';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(
      _EmbedCard(
        provider: provider,
        heading: heading,
        embedUrl: embedUrl,
        openLink: openLink,
        openLabel: openLabel,
        embedHeight: embedHeight,
        frameBuilder: frameBuilder ?? buildEmbedFrame,
      ),
      media: true,
    ),
  ];
}

class _EmbedCard extends StatefulWidget {
  const _EmbedCard({
    required this.provider,
    required this.heading,
    required this.embedUrl,
    required this.openLink,
    required this.openLabel,
    required this.embedHeight,
    required this.frameBuilder,
  });

  final String provider;
  final String heading;
  final String embedUrl;
  final String? openLink;
  final String openLabel;
  final double embedHeight;
  final EmbedFrameBuilder frameBuilder;

  @override
  State<_EmbedCard> createState() => _EmbedCardState();
}

class _EmbedCardState extends State<_EmbedCard> {
  bool _loaded = false;

  /// Only web addresses are ever put in a frame.
  bool get _embeddable => Uri.tryParse(widget.embedUrl)?.scheme == 'https';

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final reduced = AppMotion.reduced(context);
    final openLink = widget.openLink;
    return VisibleOnce(
      builder: (context, visible) => Entrance.rise(
        play: visible,
        distance: 16,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: ColoredBox(
            color: palette.soft,
            child: Stack(
              children: [
                Positioned(
                  right: -30,
                  top: -30,
                  child: ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: palette.strong, shape: BoxShape.circle),
                      child: const SizedBox.square(dimension: 120),
                    ),
                  ),
                ),
                _Grow(
                  reduced: reduced,
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(widget.provider, style: AppText.mono(12, color: AppColors.ink)),
                        const SizedBox(height: 14),
                        Semantics(header: true, child: Text(widget.heading, style: AppText.display(24, height: 1.15))),
                        const SizedBox(height: 14),
                        // Long labels shrink to the card instead of overflowing it.
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            if (!_loaded && _embeddable)
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: InkButton(
                                  label: 'Load it here',
                                  height: 46,
                                  onTap: () => setState(() => _loaded = true),
                                ),
                              ),
                            if (openLink != null)
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: LineButton(
                                  label: '${widget.openLabel} ↗',
                                  height: 46,
                                  onTap: () => openUrl(openLink),
                                ),
                              ),
                          ],
                        ),
                        if (_loaded) ...[
                          const SizedBox(height: 14),
                          Entrance(
                            delay: const Duration(milliseconds: 250),
                            duration: AppMotion.reveal,
                            builder: (context, t, child) => Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                            child: Semantics(
                              label: '${widget.heading}, embedded from ${widget.provider}',
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  height: widget.embedHeight,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    border: Border.all(color: AppColors.line),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: widget.frameBuilder(context, widget.embedUrl, widget.heading),
                                ),
                              ),
                            ),
                          ),
                        ],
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

/// Eases the card's height when the frame is added; with reduced motion it
/// jumps. (`AnimatedSize` cannot take a zero duration, so it is left out.)
class _Grow extends StatelessWidget {
  const _Grow({required this.reduced, required this.child});

  final bool reduced;
  final Widget child;

  @override
  Widget build(BuildContext context) => reduced
      ? child
      : AnimatedSize(alignment: Alignment.topCenter, duration: AppMotion.reveal, curve: AppMotion.expo, child: child);
}
