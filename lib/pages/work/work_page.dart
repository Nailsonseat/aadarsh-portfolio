import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio_website/blocs/project_filter/project_filter_bloc.dart';
import 'package:portfolio_website/pages/project_browser/project_browser_main.dart';
import 'package:responsive_framework/responsive_framework.dart';

/// Stand-in for the redesigned Work page (design/02-pages/Projects), which is
/// not built yet: the existing project browser under a plain header. Replace
/// it when the new page lands; Home already links here.
class WorkPage extends StatefulWidget {
  const WorkPage({super.key});

  @override
  State<WorkPage> createState() => _WorkPageState();
}

class _WorkPageState extends State<WorkPage> {
  final GlobalKey _projectsHeadingKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final portrait = MediaQuery.sizeOf(context).height > MediaQuery.sizeOf(context).width;
    return BlocProvider(
      create: (_) => ProjectFilterBloc(),
      child: ResponsiveScaledBox(
        width: portrait ? 455 : 1978,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Back to home',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/home'),
            ),
            title: const Text('Work'),
          ),
          body: SingleChildScrollView(child: ProjectPageMain(sectionKey: _projectsHeadingKey)),
        ),
      ),
    );
  }
}
