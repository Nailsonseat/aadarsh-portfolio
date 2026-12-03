import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/auto_fit_grid.dart';
import 'package:portfolio_website/widgets/buttons.dart';
import 'package:portfolio_website/widgets/entrance.dart';
import 'package:portfolio_website/widgets/nudge.dart';
import 'package:portfolio_website/widgets/page_wrap.dart';
import 'package:portfolio_website/widgets/pressable.dart';
import 'package:portfolio_website/widgets/shapes.dart';
import 'package:portfolio_website/widgets/tag_note.dart';

/// "04 | Contact": the big closing line, a copy-the-email button and the
/// social links, with two shapes behind.
class ContactSection extends StatelessWidget {
  const ContactSection({super.key, required this.onResume, required this.onOpenUrl});

  final VoidCallback onResume;
  final ValueChanged<String> onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    final headline = AppText.display((viewport * .09).clamp(52, 136).toDouble(), height: .92);
    return ClipRect(
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            right: -160,
            top: 40,
            child: ExcludeSemantics(
              child: Reveal(
                child: const ShapeBlock(kind: ShapeKind.circle, color: AppColors.salmon, width: 520),
              ),
            ),
          ),
          Positioned(
            right: 240,
            top: 380,
            child: ExcludeSemantics(
              child: Reveal(
                delay: const Duration(milliseconds: 120),
                child: Transform.rotate(
                  angle: 18 * math.pi / 180,
                  child: const ShapeBlock(kind: ShapeKind.tile, color: AppColors.indigo, width: 120, tileRadius: 30),
                ),
              ),
            ),
          ),
          PageWrap(
            padding: const EdgeInsets.only(top: 128, bottom: 72),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Reveal(child: Text('04 | Contact', style: AppText.mono(14))),
                const SizedBox(height: 36),
                Reveal(
                  child: Semantics(
                    header: true,
                    child: Text.rich(
                      TextSpan(
                        style: headline,
                        children: [
                          const TextSpan(text: "Let's build\nsomething "),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.baseline,
                            baseline: TextBaseline.alphabetic,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: headline.fontSize! * .14),
                              decoration: BoxDecoration(
                                color: AppColors.butter,
                                borderRadius: BorderRadius.circular(headline.fontSize! * .14),
                              ),
                              child: Text('real.', style: headline),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                Reveal(
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const CopyEmailButton(email: HomeContent.email),
                      const TagNote(text: HomeContent.replyTime, color: AppColors.ink2),
                    ],
                  ),
                ),
                const SizedBox(height: 56),
                Reveal(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: _Socials(onResume: onResume, onOpenUrl: onOpenUrl),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The email address as a button. Tapping copies it and the chip on the right
/// turns from "Copy" to "Copied" for a moment.
class CopyEmailButton extends StatefulWidget {
  const CopyEmailButton({super.key, required this.email});

  final String email;

  @override
  State<CopyEmailButton> createState() => _CopyEmailButtonState();
}

class _CopyEmailButtonState extends State<CopyEmailButton> {
  Timer? _reset;
  bool _copied = false;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.email));
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: _copy,
      semanticLabel: _copied ? 'Email address copied' : 'Copy email address ${widget.email}',
      builder: (context, hovered) => Nudge(
        active: hovered,
        offset: const Offset(0, -3),
        child: Container(
          height: 60,
          padding: const EdgeInsets.fromLTRB(26, 0, 10, 0),
          decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(999)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.email, style: AppText.mono(17, color: AppColors.paper, weight: 500, height: 1)),
              const SizedBox(width: 14),
              // The chip pops each time it turns to "Copied".
              if (_copied)
                Entrance.pop(duration: const Duration(milliseconds: 400), child: const _Chip(copied: true))
              else
                const _Chip(copied: false),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.copied});

  final bool copied;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: copied ? AppColors.aqua : AppColors.butter,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(copied ? 'Copied' : 'Copy', style: AppText.body(14, color: AppColors.ink, weight: 600, height: 1)),
    );
  }
}

class _Socials extends StatelessWidget {
  const _Socials({required this.onResume, required this.onOpenUrl});

  final VoidCallback onResume;
  final ValueChanged<String> onOpenUrl;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.ink, width: 1.5)),
      ),
      child: AutoFitGrid(
        minCellWidth: 240,
        gap: 0,
        children: [
          for (final link in HomeContent.socials)
            _SocialRow(name: link.name, onTap: link.isResume ? onResume : () => onOpenUrl(link.url!)),
        ],
      ),
    );
  }
}

class _SocialRow extends StatelessWidget {
  const _SocialRow({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      isLink: true,
      semanticLabel: name,
      focusRadius: BorderRadius.circular(8),
      builder: (context, hovered) => Container(
        height: 76,
        decoration: BoxDecoration(
          color: hovered ? AppColors.white : const Color(0x00FFFFFF),
          border: const Border(bottom: BorderSide(color: AppColors.ink, width: 1.5)),
        ),
        // Padding grows on hover, pushing the name right.
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(left: hovered ? 16 : 0, right: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(name, style: AppText.display(26))),
              ArrowGlyph(active: hovered, glyph: '↗', size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
