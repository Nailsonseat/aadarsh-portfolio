import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/components/home/resume_dialog.dart';
import 'package:portfolio_website/pages/home/sections/about_section.dart';
import 'package:portfolio_website/pages/home/sections/contact_section.dart';
import 'package:portfolio_website/pages/home/sections/hero_section.dart';
import 'package:portfolio_website/pages/home/sections/journey_section.dart';
import 'package:portfolio_website/pages/home/sections/nav_bar.dart';
import 'package:portfolio_website/pages/home/sections/site_footer.dart';
import 'package:portfolio_website/pages/home/sections/stats_section.dart';
import 'package:portfolio_website/pages/home/sections/tech_marquee.dart';
import 'package:portfolio_website/pages/home/sections/work_section.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_motion.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/utils/open_url.dart';

/// Home (design/02-pages/Home): nav, hero, numbers, tech strip, selected work,
/// journey, about, contact and footer in one scrolling page.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.initialSection});

  /// Section to scroll to when the page opens: `journey`, `about` or
  /// `contact` (the other pages link to them as `/home?section=about`).
  final String? initialSection;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _journeyKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final key = switch (widget.initialSection) {
      'journey' => _journeyKey,
      'about' => _aboutKey,
      'contact' => _contactKey,
      _ => null,
    };
    if (key != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = key.currentContext;
        if (mounted && target != null) Scrollable.ensureVisible(target);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Duration get _scrollTime => AppMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 700);

  void _scrollToTop() => _scroll.animateTo(0, duration: _scrollTime, curve: AppMotion.expo);

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(target, duration: _scrollTime, curve: AppMotion.expo);
  }

  void _openWork() => context.go('/work');

  void _openProject(Project project) => context.go(project.pagePath);

  void _showResumes() => showDialog<void>(context: context, builder: (_) => const ResumeDialog());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: DefaultTextStyle(
        style: AppText.body(16),
        child: SingleChildScrollView(
          controller: _scroll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NavBar(
                homeCurrent: true,
                onHome: _scrollToTop,
                onWork: _openWork,
                onJourney: () => _scrollTo(_journeyKey),
                onAbout: () => _scrollTo(_aboutKey),
                onContact: () => _scrollTo(_contactKey),
                onResume: _showResumes,
              ),
              HeroSection(onSeeWork: _openWork, onResume: _showResumes, onOpenProject: _openProject),
              const StatsSection(),
              const TechMarquee(),
              WorkSection(onAllProjects: _openWork, onOpenProject: _openProject),
              KeyedSubtree(key: _journeyKey, child: const JourneySection()),
              KeyedSubtree(key: _aboutKey, child: const AboutSection()),
              KeyedSubtree(
                key: _contactKey,
                child: ContactSection(onResume: _showResumes, onOpenUrl: openUrl),
              ),
              const SiteFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
