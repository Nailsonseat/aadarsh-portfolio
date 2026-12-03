import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show MaterialPage;
import 'package:portfolio_website/all_projects.dart';
import 'package:portfolio_website/blocs/home/visitor_count_cubit.dart';
import 'package:portfolio_website/data/visitor_repository.dart';
import 'package:portfolio_website/pages/home/home_page.dart';
import 'package:portfolio_website/pages/intro/intro_page.dart';
import 'package:portfolio_website/pages/project/project_page.dart';
import 'package:portfolio_website/pages/sections/section_gallery_page.dart';
import 'package:portfolio_website/pages/work/work_page.dart';

/// A page that fades in over [milliseconds] instead of sliding.
CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child, {int milliseconds = 400}) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: Duration(milliseconds: milliseconds),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      ),
    );

final GoRouter routes = GoRouter(
  initialLocation: '/',
  // Project pages used to live under /home/<name>; keep old links working.
  redirect: (context, state) {
    final old = RegExp(r'^/home/(.+)$').firstMatch(state.uri.path);
    return old == null ? null : '/work/${old.group(1)}';
  },
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => const MaterialPage(child: IntroPage()),
    ),
    GoRoute(
      path: '/home',
      pageBuilder: (context, state) => _fadePage(
        state,
        BlocProvider(
          create: (context) => VisitorCountCubit(visitorRepository: context.read<VisitorRepository>())..load(),
          child: HomePage(initialSection: state.uri.queryParameters['section']),
        ),
        milliseconds: 600,
      ),
    ),
    GoRoute(
      path: '/work',
      pageBuilder: (context, state) => _fadePage(state, const WorkPage()),
      routes: [
        for (final project in projects)
          GoRoute(
            path: project.slug,
            pageBuilder: (context, state) =>
                _fadePage(state, ProjectPage(key: ValueKey(project.slug), project: project)),
          ),
      ],
    ),
    if (SectionGalleryPage.enabled)
      GoRoute(path: '/sections', pageBuilder: (context, state) => _fadePage(state, const SectionGalleryPage())),
  ],
);
