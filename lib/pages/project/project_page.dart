import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../all_projects.dart';
import '../../sections/project_section.dart';
import '../../sections/text_section.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/page_wrap.dart';
import 'project_flow.dart';
import 'project_hero.dart';

/// A project's page (design/02-pages/ProjectDetail): the colour hero, then
/// the sections beside a pinned table of contents, then the next project.
class ProjectPage extends StatefulWidget {
  const ProjectPage({super.key, required this.project});

  final Project project;

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  final ScrollController _scroll = ScrollController();
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  late final List<ProjectSection> _sections = _sectionsFor(widget.project);
  late final Future<void> _loaded = Future.wait([for (final s in _sections) s.load(rootBundle)]);

  /// Projects whose write-up is not in sections yet show their description.
  static List<ProjectSection> _sectionsFor(Project project) => project.sections.isNotEmpty
      ? project.sections
      : [
          TextSection.paragraphs(title: 'Description', paragraphs: [project.briefDescription]),
        ];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateProgress);
  }

  @override
  void dispose() {
    _scroll.removeListener(_updateProgress);
    _scroll.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _updateProgress() {
    final position = _scroll.position;
    final max = position.maxScrollExtent;
    _progress.value = max > 0 ? (position.pixels / max).clamp(0.0, 1.0) : 0;
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final next = projects[project.number % projects.length];
    return Title(
      title: '${project.displayName} | Aadarsh Verma',
      color: AppColors.ink,
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: DefaultTextStyle(
          style: AppText.body(16),
          child: Stack(
            children: [
              SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProjectHero(project: project, onBack: () => context.go('/work')),
                    PageWrap(
                      padding: const EdgeInsets.symmetric(vertical: 64),
                      child: FutureBuilder<void>(
                        future: _loaded,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState != ConnectionState.done) return const SizedBox(height: 600);
                          return ProjectFlow(
                            sections: _sections,
                            palette: project.palette,
                            scroll: _scroll,
                            progress: _progress,
                            next: next,
                            onOpenNext: () => context.go(next.pagePath),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: ExcludeSemantics(
                  child: ValueListenableBuilder<double>(
                    valueListenable: _progress,
                    builder: (context, value, _) => SizedBox(
                      height: 5,
                      child: ColoredBox(
                        color: const Color(0x0F16161D),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: value,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: project.foregroundShapeColor,
                                borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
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
}
