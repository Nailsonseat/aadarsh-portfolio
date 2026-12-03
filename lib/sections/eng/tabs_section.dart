import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../../widgets/pressable.dart';
import '../project_section.dart';
import 'eng_common.dart';

/// One tab of a [TabsSection]: its label and the sections shown under it.
class TabEntry {
  const TabEntry({required this.label, required this.sections, this.soft, this.strong});

  final String label;
  final List<ProjectSection> sections;

  /// Replaces the project's soft colour for the sections under this tab.
  final Color? soft;

  /// Replaces the project's strong colour for the sections under this tab.
  final Color? strong;
}

/// Tabs (board 43): a container that holds other sections and switches between
/// them, for example one tab per role or per platform, which keeps long pages
/// short. The black pill slides to the chosen tab with a spring and the new
/// panel rises in, replaying its sections' entrances. The sections inside show
/// their blocks one under the other; their own headings are not drawn.
class TabsSection extends ProjectSection {
  const TabsSection({super.title, required this.tabs});

  final List<TabEntry> tabs;

  @override
  String get kind => 'tabs';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Tabs(tabs: tabs), media: true)];
}

class _Tabs extends StatefulWidget {
  const _Tabs({required this.tabs});

  final List<TabEntry> tabs;

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  static const double _minTabWidth = 120;
  static const double _tabHeight = 42;
  static const double _inset = 5;

  int _index = 0;

  /// Once a tab was chosen the panel plays straight away; before that it waits
  /// for the section to scroll into view.
  bool _chosen = false;
  late final List<GlobalKey> _tabKeys = List.generate(widget.tabs.length, (_) => GlobalKey());

  /// Width of each tab: 120 at least, wider for a long label.
  List<double> _widths() {
    final style = AppText.body(14, weight: 600, height: 1);
    return [
      for (final tab in widget.tabs)
        math.max(
          _minTabWidth,
          (TextPainter(
                text: TextSpan(text: tab.label, style: style),
                textDirection: TextDirection.ltr,
              )..layout()).width +
              44,
        ),
    ];
  }

  void _select(int index) {
    if (index == _index) return;
    setState(() {
      _index = index;
      _chosen = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tabContext = _tabKeys[index].currentContext;
      if (tabContext != null && tabContext.mounted) {
        Scrollable.ensureVisible(tabContext, duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tabs.isEmpty) return const SizedBox.shrink();
    final reduced = AppMotion.reduced(context);
    final widths = _widths();
    final offsets = <double>[];
    var running = 0.0;
    for (final w in widths) {
      offsets.add(running);
      running += w;
    }
    final base = ProjectColors.of(context);
    final tab = widget.tabs[_index];
    final palette = ProjectPalette(soft: tab.soft ?? base.soft, strong: tab.strong ?? base.strong);
    return VisibleOnce(
      builder: (context, visible) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              primary: false,
              child: Semantics(
                role: SemanticsRole.tabBar,
                container: true,
                label: 'Views',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: SizedBox(
                    width: running + _inset * 2,
                    height: _tabHeight + _inset * 2,
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: reduced ? Duration.zero : ms(450),
                          curve: AppMotion.spring,
                          left: _inset + offsets[_index],
                          top: _inset,
                          width: widths[_index],
                          height: _tabHeight,
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.ink,
                              borderRadius: BorderRadius.all(Radius.circular(999)),
                            ),
                          ),
                        ),
                        for (var i = 0; i < widget.tabs.length; i++)
                          Positioned(
                            key: _tabKeys[i],
                            left: _inset + offsets[i],
                            top: _inset,
                            width: widths[i],
                            height: _tabHeight,
                            child: _TabButton(
                              label: widget.tabs[i].label,
                              selected: i == _index,
                              onTap: () => _select(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            role: SemanticsRole.tabPanel,
            container: true,
            label: tab.label,
            child: KeyedSubtree(
              key: ValueKey(_index),
              child: Entrance.rise(
                play: _chosen || visible,
                distance: 16,
                child: ProjectColors(
                  palette: palette,
                  child: _Panel(sections: tab.sections),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    role: SemanticsRole.tab,
    selected: selected,
    child: Pressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, hovered) => Center(
        child: AnimatedDefaultTextStyle(
          duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
          style: AppText.body(14, weight: 600, height: 1, color: selected ? AppColors.paper : AppColors.ink),
          child: Text(label),
        ),
      ),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.sections});

  final List<ProjectSection> sections;

  @override
  Widget build(BuildContext context) {
    final blocks = [for (final section in sections) ...section.blocks(context)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final block in blocks)
          block.media
              ? block.child
              : Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: kTextColumnWidth),
                    child: block.child,
                  ),
                ),
      ],
    );
  }
}
