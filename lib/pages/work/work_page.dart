import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show InputDecoration, Scaffold, TextField, showDialog;

import '../../all_projects.dart';
import '../../components/home/resume_dialog.dart';
import '../../constants/project_kind.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/auto_fit_grid.dart';
import '../../widgets/buttons.dart';
import '../../widgets/entrance.dart';
import '../../widgets/hover_morph.dart';
import '../../widgets/nudge.dart';
import '../../widgets/page_wrap.dart';
import '../../widgets/pressable.dart';
import '../../widgets/shapes.dart';
import '../home/sections/nav_bar.dart';
import 'work_cards.dart';
import 'work_filter.dart';

/// Work (design/02-pages/Projects): every project in a filterable grid or list.
class WorkPage extends StatefulWidget {
  const WorkPage({super.key});

  @override
  State<WorkPage> createState() => _WorkPageState();
}

class _WorkPageState extends State<WorkPage> {
  static const Duration _leaveTime = Duration(milliseconds: 150);

  final ScrollController _scroll = ScrollController();
  ProjectKind? _kind;
  bool _grid = true;
  String _query = '';

  // Changing the category or the view fades the results out, swaps them and
  // lets the new ones enter. [_show] is false for one frame so the cards are
  // created afresh and play their entrance.
  bool _leaving = false;
  bool _show = true;
  Timer? _swapTimer;
  Timer? _showTimer;

  @override
  void dispose() {
    _swapTimer?.cancel();
    _showTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _swap(VoidCallback change) {
    _swapTimer?.cancel();
    _showTimer?.cancel();
    if (AppMotion.reduced(context)) {
      setState(change);
      return;
    }
    setState(() => _leaving = true);
    _swapTimer = Timer(_leaveTime, () {
      if (!mounted) return;
      setState(() {
        _leaving = false;
        _show = false;
        change();
      });
      _showTimer = Timer(const Duration(milliseconds: 16), () {
        if (mounted) setState(() => _show = true);
      });
    });
  }

  void _pickKind(ProjectKind? kind) {
    if (kind != _kind) _swap(() => _kind = kind);
  }

  void _pickView(bool grid) {
    if (grid != _grid) _swap(() => _grid = grid);
  }

  void _open(Project project) => context.go(project.pagePath);

  void _home([String? section]) => context.go(section == null ? '/home' : '/home?section=$section');

  void _showResumes() => showDialog<void>(context: context, builder: (_) => const ResumeDialog());

  @override
  Widget build(BuildContext context) {
    final matches = filterProjects(projects, kind: _kind, query: _query);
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
                workCurrent: true,
                onHome: () => _home(),
                onWork: () => _scroll.animateTo(
                  0,
                  duration: AppMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 700),
                  curve: AppMotion.expo,
                ),
                onJourney: () => _home('journey'),
                onAbout: () => _home('about'),
                onContact: () => _home('contact'),
                onResume: _showResumes,
              ),
              const _Header(),
              _Filters(
                kind: _kind,
                grid: _grid,
                onKind: _pickKind,
                onView: _pickView,
                onQuery: (value) => setState(() => _query = value),
              ),
              PageWrap(
                padding: const EdgeInsets.only(top: 12, bottom: 120),
                child: AnimatedOpacity(
                  opacity: _leaving ? 0 : 1,
                  duration: _leaveTime,
                  curve: Curves.easeIn,
                  child: AnimatedScale(
                    scale: _leaving ? .985 : 1,
                    duration: _leaveTime,
                    curve: Curves.easeIn,
                    child: _show
                        ? _Results(projects: matches, grid: _grid, onOpen: _open)
                        : const SizedBox(height: 400),
                  ),
                ),
              ),
              PageWrap(
                padding: const EdgeInsets.only(bottom: 64),
                child: _NextCard(onTap: () => _home()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    return PageWrap(
      padding: const EdgeInsets.only(top: 56, bottom: 44),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (viewport >= 760)
            Positioned(
              right: 64 - PageWrap.gutter(viewport),
              top: -32,
              width: 300,
              height: 220,
              child: ExcludeSemantics(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Entrance.drop(
                        delay: const Duration(milliseconds: 200),
                        child: const ShapeBlock(kind: ShapeKind.circle, color: AppColors.butter, width: 150),
                      ),
                    ),
                    Positioned(
                      right: 120,
                      top: 90,
                      child: Entrance.drop(
                        delay: const Duration(milliseconds: 280),
                        child: const ShapeBlock(kind: ShapeKind.quarter, color: AppColors.indigo, width: 96),
                      ),
                    ),
                    Positioned(
                      right: 20,
                      top: 150,
                      child: Entrance.drop(
                        delay: const Duration(milliseconds: 360),
                        child: const ShapeBlock(kind: ShapeKind.circle, color: AppColors.mint, width: 110, height: 48),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Work | ${projects.length} projects', style: AppText.mono(14)),
              const SizedBox(height: 18),
              Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, line) in const ['Everything', "I've built."].indexed)
                      Entrance.lineUp(
                        delay: Duration(milliseconds: 80 + 80 * i),
                        child: Text(
                          line,
                          style: AppText.display((viewport * .074).clamp(48, 108).toDouble(), height: .95),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  'Each project keeps its own colours. Filter by what kind of work it was, or search a technology.',
                  style: AppText.body(18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.kind,
    required this.grid,
    required this.onKind,
    required this.onView,
    required this.onQuery,
  });

  final ProjectKind? kind;
  final bool grid;
  final ValueChanged<ProjectKind?> onKind;
  final ValueChanged<bool> onView;
  final ValueChanged<String> onQuery;

  @override
  Widget build(BuildContext context) {
    return PageWrap(
      padding: const EdgeInsets.only(bottom: 28),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 16,
        children: [
          Semantics(
            container: true,
            label: 'Filter by category',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _KindChip(
                  label: 'All',
                  count: countProjects(projects, null),
                  selected: kind == null,
                  glyph: const _AllGlyph(),
                  onTap: () => onKind(null),
                ),
                for (final k in ProjectKind.values)
                  _KindChip(
                    label: k.filterLabel,
                    count: countProjects(projects, k),
                    selected: kind == k,
                    glyph: CategoryGlyph(kind: k.glyph, color: AppColors.ink),
                    onTap: () => onKind(k),
                  ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _SearchField(onChanged: onQuery),
              _ViewToggle(grid: grid, onChanged: onView),
            ],
          ),
        ],
      ),
    );
  }
}

/// The category glyph of the "All" chip: a square with a notch top and bottom.
class _AllGlyph extends StatelessWidget {
  const _AllGlyph();

  @override
  Widget build(BuildContext context) =>
      const SizedBox.square(dimension: 10, child: CustomPaint(painter: _AllPainter()));
}

class _AllPainter extends CustomPainter {
  const _AllPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w * .4, 0)
      ..lineTo(w * .4, h * .4)
      ..lineTo(w * .6, h * .4)
      ..lineTo(w * .6, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(w * .6, h)
      ..lineTo(w * .6, h * .6)
      ..lineTo(w * .4, h * .6)
      ..lineTo(w * .4, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.ink);
  }

  @override
  bool shouldRepaint(_AllPainter oldDelegate) => false;
}

/// A category chip: a pill with the category glyph, name and count. Ink when
/// selected; lifts on hover.
class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.glyph,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final Widget glyph;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.paper : AppColors.ink;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Pressable(
        onTap: onTap,
        semanticLabel: '$label, $count projects',
        builder: (context, hovered) => Nudge(
          active: hovered,
          offset: const Offset(0, -2),
          child: AnimatedContainer(
            duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: selected ? AppColors.ink : AppColors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? AppColors.ink : AppColors.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ColorFiltered(colorFilter: ColorFilter.mode(fg, BlendMode.srcIn), child: glyph),
                const SizedBox(width: 8),
                Text(label, style: AppText.body(15, color: fg, weight: 500, height: 1)),
                const SizedBox(width: 8),
                Opacity(
                  opacity: .7,
                  child: Text('$count', style: AppText.mono(12, color: fg, height: 1)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 46,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  const ExcludeSemantics(
                    child: SizedBox.square(dimension: 16, child: CustomPaint(painter: _SearchPainter())),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      label: 'Search projects',
                      textField: true,
                      child: TextField(
                        focusNode: _focus,
                        onChanged: widget.onChanged,
                        style: AppText.body(15, color: AppColors.ink, height: 1.2),
                        cursorColor: AppColors.ink,
                        decoration: InputDecoration.collapsed(
                          hintText: 'Search projects or stack',
                          hintStyle: AppText.body(15, color: AppColors.muted, height: 1.2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
          if (_focused)
            Positioned.fill(
              left: -5,
              top: -5,
              right: -5,
              bottom: -5,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.cobalt, width: 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchPainter extends CustomPainter {
  const _SearchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = AppColors.muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(11 * s, 11 * s), 7 * s, paint);
    canvas.drawLine(Offset(20 * s, 20 * s), Offset(16 * s, 16 * s), paint);
  }

  @override
  bool shouldRepaint(_SearchPainter oldDelegate) => false;
}

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.grid, required this.onChanged});

  final bool grid;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ViewButton(label: 'Grid view', selected: grid, isGrid: true, onTap: () => onChanged(true)),
          _ViewButton(label: 'List view', selected: !grid, isGrid: false, onTap: () => onChanged(false)),
        ],
      ),
    );
  }
}

class _ViewButton extends StatelessWidget {
  const _ViewButton({required this.label, required this.selected, required this.isGrid, required this.onTap});

  final String label;
  final bool selected;
  final bool isGrid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.paper : AppColors.ink2;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        builder: (context, hovered) => AnimatedContainer(
          duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
          width: 44,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : const Color(0x00FFFFFF),
            borderRadius: BorderRadius.circular(999),
          ),
          child: SizedBox.square(
            dimension: 16,
            child: CustomPaint(
              painter: _ViewIconPainter(color: color, grid: isGrid),
            ),
          ),
        ),
      ),
    );
  }
}

class _ViewIconPainter extends CustomPainter {
  const _ViewIconPainter({required this.color, required this.grid});

  final Color color;
  final bool grid;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round;
    if (grid) {
      RRect cell(double x, double y, double r) =>
          RRect.fromRectAndRadius(Rect.fromLTWH(x * s, y * s, 7 * s, 7 * s), Radius.circular(r * s));
      canvas
        ..drawRRect(cell(4, 4, 2), paint)
        ..drawRRect(cell(13, 4, 3.5), paint)
        ..drawRRect(cell(4, 13, 3.5), paint)
        ..drawRRect(cell(13, 13, 2), paint);
    } else {
      for (final y in const [6.0, 12.0, 18.0]) {
        canvas.drawLine(Offset(4 * s, y * s), Offset(20 * s, y * s), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ViewIconPainter old) => old.color != color || old.grid != grid;
}

class _Results extends StatelessWidget {
  const _Results({required this.projects, required this.grid, required this.onOpen});

  final List<Project> projects;
  final bool grid;
  final ValueChanged<Project> onOpen;

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) return const _Empty();
    if (grid) {
      return AutoFitGrid(
        minCellWidth: 320,
        gap: 24,
        fill: true,
        children: [
          for (final (i, project) in projects.indexed)
            WorkEntrance(
              key: ValueKey(project.title),
              index: i,
              child: WorkGridCard(project: project, onOpen: () => onOpen(project)),
            ),
        ],
      );
    }
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.ink, width: 1.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, project) in projects.indexed)
            WorkEntrance(
              key: ValueKey(project.title),
              index: i,
              child: WorkListRow(project: project, onOpen: () => onOpen(project)),
            ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Column(
        children: [
          const ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                ShapeBlock(kind: ShapeKind.circle, color: AppColors.butter, width: 28),
                ShapeBlock(kind: ShapeKind.tile, color: AppColors.sky, width: 28, tileRadius: 8),
                ShapeBlock(kind: ShapeKind.triangle, color: AppColors.salmon, width: 28),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text('Nothing matches that yet', textAlign: TextAlign.center, style: AppText.display(32)),
          const SizedBox(height: 14),
          Text('Try a technology like Flutter, or another category.', style: AppText.body(16)),
        ],
      ),
    );
  }
}

/// "Next: See how it all started": a card that leads back to the home page.
class _NextCard extends StatelessWidget {
  const _NextCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).width;
    return Pressable(
      onTap: onTap,
      isLink: true,
      semanticLabel: 'Next: See how it all started',
      focusRadius: BorderRadius.circular(28),
      builder: (context, hovered) => Nudge(
        active: hovered,
        offset: const Offset(0, -6),
        curve: AppMotion.expo,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: ColoredBox(
            color: AppColors.butter,
            child: Stack(
              children: [
                Positioned(
                  right: -40,
                  bottom: -60,
                  child: ExcludeSemantics(
                    child: HoverMorph(hovered: hovered, color: AppColors.coral, size: 200),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(44),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Next', style: AppText.mono(13, color: AppColors.ink2)),
                            const SizedBox(height: 8),
                            Text(
                              'See how it all started',
                              style: AppText.display((viewport * .04).clamp(30, 52).toDouble(), height: 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      ArrowGlyph(active: hovered, size: 32),
                    ],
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
