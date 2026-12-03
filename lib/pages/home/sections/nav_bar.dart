import 'package:flutter/widgets.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/buttons.dart';
import 'package:portfolio_website/widgets/entrance.dart';
import 'package:portfolio_website/widgets/page_wrap.dart';
import 'package:portfolio_website/widgets/pressable.dart';
import 'package:portfolio_website/widgets/shapes.dart';

/// Top bar: the three-shape logo with the name, five links and the resume
/// button. It scrolls with the page.
class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.onHome,
    required this.onWork,
    required this.onJourney,
    required this.onAbout,
    required this.onContact,
    required this.onResume,
    this.workCurrent = false,
    this.homeCurrent = false,
  });

  final VoidCallback onHome;
  final VoidCallback onWork;
  final VoidCallback onJourney;
  final VoidCallback onAbout;
  final VoidCallback onContact;
  final VoidCallback onResume;

  /// The Work page is showing: its link keeps its underline.
  final bool workCurrent;

  /// The home page is showing: the Home link keeps its underline.
  final bool homeCurrent;

  /// Below this width the links no longer fit; the phone menu is a later
  /// design, so only the logo and the resume button stay.
  static const double _linksMinWidth = 760;

  @override
  Widget build(BuildContext context) {
    final showLinks = MediaQuery.sizeOf(context).width >= _linksMinWidth;
    return Entrance.rise(
      child: PageWrap(
        child: SizedBox(
          height: 84,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Logo(onTap: onHome),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showLinks) ...[
                    NavTextLink(label: 'Home', onTap: onHome, current: homeCurrent),
                    const SizedBox(width: 30),
                    NavTextLink(label: 'Work', onTap: onWork, current: workCurrent),
                    const SizedBox(width: 30),
                    NavTextLink(label: 'Journey', onTap: onJourney),
                    const SizedBox(width: 30),
                    NavTextLink(label: 'About', onTap: onAbout),
                    const SizedBox(width: 30),
                    NavTextLink(label: 'Contact', onTap: onContact),
                    const SizedBox(width: 30),
                  ],
                  LineButton(label: 'Resume', onTap: onResume, height: 46),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      isLink: true,
      semanticLabel: '${HomeContent.name}, home',
      focusRadius: BorderRadius.circular(10),
      builder: (context, hovered) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 3,
              children: [
                ShapeBlock(kind: ShapeKind.circle, color: AppColors.coral, width: 14),
                ShapeBlock(kind: ShapeKind.tile, color: AppColors.indigo, width: 14, tileRadius: 4),
                ShapeBlock(kind: ShapeKind.triangle, color: AppColors.amber, width: 14),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text('aadarsh verma', style: AppText.display(22, height: 1.2)),
        ],
      ),
    );
  }
}
