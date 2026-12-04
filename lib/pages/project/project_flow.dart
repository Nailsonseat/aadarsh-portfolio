import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../all_projects.dart';
import '../../sections/project_section.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import 'fold_math.dart';
import 'project_next_card.dart';
import 'toc_panel.dart';

/// One block in the page flow: a section heading, a piece of a section, or
/// the next-project card.
class _PageBlock {
  const _PageBlock({required this.child, this.media = false, this.heading, this.topGap = 24});

  final Widget child;
  final bool media;

  /// Index among the headings (the table of contents rows) when this block is
  /// a section heading.
  final int? heading;

  /// Space above the block.
  final double topGap;
}

/// The body of a project page: the sections' blocks in a column with the
/// table of contents pinned beside them.
///
/// Blocks level with the pinned table of contents move aside to make room for
/// it and slide back out to the full width once they have scrolled below its
/// bottom edge (the "fold line"). See [FoldMath].
class ProjectFlow extends StatefulWidget {
  const ProjectFlow({
    super.key,
    required this.sections,
    required this.palette,
    required this.scroll,
    required this.progress,
    required this.next,
    required this.onOpenNext,
    this.section,
    this.onSectionChanged,
  });

  final List<ProjectSection> sections;
  final ProjectPalette palette;
  final ScrollController scroll;

  /// Scroll progress of the whole page, 0 to 1.
  final ValueListenable<double> progress;
  final Project next;
  final VoidCallback onOpenNext;

  /// Anchor of the section to scroll to when the page opens (and whenever it
  /// changes), or null for the top.
  final String? section;

  /// Called with the anchor of the section being read, or null while the top
  /// of the page (above the first heading) is showing.
  final ValueChanged<String?>? onSectionChanged;

  @override
  State<ProjectFlow> createState() => _ProjectFlowState();
}

class _ProjectFlowState extends State<ProjectFlow> with SingleTickerProviderStateMixin {
  static const Duration _settleTime = Duration(milliseconds: 700);

  final GlobalKey _flowKey = GlobalKey();
  final GlobalKey _tocKey = GlobalKey();
  final List<GlobalKey> _blockKeys = [];
  final List<ValueNotifier<bool>> _narrow = [];
  final ValueNotifier<double> _tocTop = ValueNotifier<double>(0);
  final ValueNotifier<int> _active = ValueNotifier<int>(0);

  // Window positions of each block's top, kept for the heading lookups.
  List<int?> _headingBlock = const [];
  bool _collapsed = false;
  bool _wide = true;

  // The ticker re-measures every frame while blocks are sliding, since their
  // heights change as they move, and while a jump from the contents runs.
  late final Ticker _ticker = createTicker(_onTick);
  Duration _settleUntil = Duration.zero;
  _Jump? _jump;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_measure);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measure();
      _openSection(widget.section);
    });
  }

  /// Anchors of the table of contents entries, made unique with -2, -3.
  List<String> _anchors = const [];
  String? _reported;

  void _openSection(String? anchor) {
    if (anchor == null || !mounted) return;
    final heading = _anchors.indexOf(anchor);
    if (heading >= 0) _goTo(heading);
  }

  /// Tells [ProjectFlow.onSectionChanged] about the section being read: none
  /// while the first heading is still in the lower half of the window.
  void _report(int active, double? firstHeading, double windowHeight) {
    final callback = widget.onSectionChanged;
    if (callback == null || active >= _anchors.length) return;
    final anchor = firstHeading != null && firstHeading > windowHeight / 2 && _jump == null ? null : _anchors[active];
    if (anchor == _reported) return;
    _reported = anchor;
    callback(anchor);
  }

  @override
  void didUpdateWidget(ProjectFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scroll != widget.scroll) {
      oldWidget.scroll.removeListener(_measure);
      widget.scroll.addListener(_measure);
    }
    if (oldWidget.section != widget.section && widget.section != _reported) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openSection(widget.section));
    }
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_measure);
    _ticker.dispose();
    _tocTop.dispose();
    _active.dispose();
    for (final n in _narrow) {
      n.dispose();
    }
    super.dispose();
  }

  void _ensureBlocks(int count) {
    while (_blockKeys.length < count) {
      _blockKeys.add(GlobalKey());
      _narrow.add(ValueNotifier<bool>(false));
    }
  }

  void _keepMeasuring() {
    _settleUntil = (_lastTick ?? Duration.zero) + _settleTime;
    if (!_ticker.isActive) _ticker.start();
  }

  Duration? _lastTick;

  void _onTick(Duration elapsed) {
    _lastTick = elapsed;
    final jump = _jump;
    if (jump != null) {
      jump.step(elapsed, widget.scroll, _headingTop(jump.index));
      if (jump.done) _jump = null;
    }
    _measure();
    if (_jump == null && elapsed > _settleUntil) _ticker.stop();
  }

  RenderBox? _box(GlobalKey key) {
    final object = key.currentContext?.findRenderObject();
    return object is RenderBox && object.attached && object.hasSize ? object : null;
  }

  double? _topOf(GlobalKey key) => _box(key)?.localToGlobal(Offset.zero).dy;

  double? _headingTop(int heading) {
    final block = _headingBlock.indexOf(heading);
    return block < 0 ? null : _topOf(_blockKeys[block]);
  }

  void _measure() {
    if (!mounted) return;
    final flow = _box(_flowKey);
    if (flow == null) return;
    final flowTop = flow.localToGlobal(Offset.zero).dy;
    final windowHeight = MediaQuery.sizeOf(context).height;

    if (_wide) {
      final tocHeight = _box(_tocKey)?.size.height ?? 340;
      final tocTop = FoldMath.tocTop(flowTop: flowTop, flowHeight: flow.size.height, tocHeight: tocHeight);
      if (tocTop != _tocTop.value) _tocTop.value = tocTop;
      final lineY = FoldMath.lineY(flowTop: flowTop, tocTop: tocTop, tocHeight: tocHeight);
      final tops = [for (var i = 0; i < _headingBlock.length; i++) _topOf(_blockKeys[i]) ?? double.infinity];
      final next = FoldMath.narrow(tops: tops, lineY: lineY, previous: [for (final n in _narrow) n.value]);
      var changed = false;
      for (var i = 0; i < next.length; i++) {
        if (_narrow[i].value != next[i]) {
          _narrow[i].value = next[i];
          changed = true;
        }
      }
      if (changed) _keepMeasuring();
    }

    final position = widget.scroll.hasClients ? widget.scroll.position : null;
    final headings = [for (var h = 0; h < _tocEntries.length; h++) _headingTop(h) ?? double.infinity];
    final active =
        _jump?.index ??
        FoldMath.activeSection(
          headingTops: headings,
          windowHeight: windowHeight,
          atBottom: position != null && position.maxScrollExtent > 0 && position.pixels >= position.maxScrollExtent - 2,
        );
    if (active != _active.value) _active.value = active;
    if (position != null) _report(active, headings.isEmpty ? null : headings.first, windowHeight);
  }

  List<TocEntry> _tocEntries = const [];

  void _toggleToc() {
    setState(() => _collapsed = !_collapsed);
    _keepMeasuring();
  }

  void _goTo(int heading) {
    final top = _headingTop(heading);
    if (top == null || !widget.scroll.hasClients) return;
    final reduced = AppMotion.reduced(context);
    final distance = (top - 110).abs();
    _jump = _Jump(
      index: heading,
      from: widget.scroll.offset,
      duration: reduced ? Duration.zero : FoldMath.jumpDuration(distance),
      reduced: reduced,
    );
    _active.value = heading;
    if (!_ticker.isActive) _ticker.start();
  }

  /// Any manual scrolling ends a jump from the contents.
  void _cancelJump() {
    _jump = null;
  }

  List<_PageBlock> _assemble(BuildContext context) {
    final blocks = <_PageBlock>[];
    final entries = <TocEntry>[];
    var heading = 0;
    for (final section in widget.sections) {
      final title = section.title;
      if (title.isNotEmpty) {
        blocks.add(
          _PageBlock(
            heading: heading++,
            topGap: blocks.isEmpty ? 0 : 56,
            child: Semantics(header: true, child: Text(title, style: AppText.display(44, height: 1))),
          ),
        );
        entries.add((title: title, kind: section.kind));
      }
      for (final block in section.blocks(context)) {
        blocks.add(
          _PageBlock(child: block.child, media: block.media, topGap: blocks.isEmpty ? 0 : block.gapBefore ?? 24),
        );
      }
    }
    blocks.add(
      _PageBlock(
        media: true,
        topGap: 56,
        child: ProjectNextCard(project: widget.next, onTap: widget.onOpenNext),
      ),
    );
    _tocEntries = entries;
    final seen = <String, int>{};
    _anchors = [
      for (final entry in entries)
        switch (seen.update(sectionAnchor(entry.title), (n) => n + 1, ifAbsent: () => 1)) {
          1 => sectionAnchor(entry.title),
          final n => '${sectionAnchor(entry.title)}-$n',
        },
    ];
    _headingBlock = [for (final b in blocks) b.heading];
    _ensureBlocks(blocks.length);
    return blocks;
  }

  @override
  Widget build(BuildContext context) {
    final blocks = _assemble(context);
    final reduced = AppMotion.reduced(context);
    return ProjectColors(
      palette: widget.palette,
      child: Listener(
        onPointerSignal: (_) => _cancelJump(),
        onPointerDown: (_) => _cancelJump(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final wide = MediaQuery.sizeOf(context).width >= FoldMath.wideBreakpoint;
            _wide = wide;
            final textWidth = wide ? FoldMath.textWidthFor(width) : kTextColumnWidth;
            final offset = FoldMath.offset(collapsed: _collapsed);

            Widget toc({required bool pinned}) => ValueListenableBuilder<int>(
              valueListenable: _active,
              builder: (context, active, _) => TocPanel(
                key: pinned ? _tocKey : null,
                entries: _tocEntries,
                active: active,
                progress: widget.progress,
                collapsed: _collapsed,
                palette: widget.palette,
                fullWidth: !pinned,
                onToggle: _toggleToc,
                onPick: _goTo,
              ),
            );

            final column = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!wide && _tocEntries.isNotEmpty)
                  Padding(padding: const EdgeInsets.only(bottom: 32), child: toc(pinned: false)),
                for (final (i, block) in blocks.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: block.topGap),
                    child: _FoldBlock(
                      key: _blockKeys[i],
                      narrow: _narrow[i],
                      offset: wide ? offset : 0,
                      textWidth: block.media ? null : textWidth,
                      reduced: reduced,
                      child: block.child,
                    ),
                  ),
              ],
            );

            return Stack(
              key: _flowKey,
              clipBehavior: Clip.none,
              children: [
                column,
                if (wide && _tocEntries.isNotEmpty)
                  ValueListenableBuilder<double>(
                    valueListenable: _tocTop,
                    builder: (context, top, child) => Positioned(left: 0, top: top, child: child!),
                    child: toc(pinned: true),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Moves a block aside by [offset] while [narrow], easing over 560 ms. Text
/// blocks keep their width and slide; media blocks give up that width.
class _FoldBlock extends StatelessWidget {
  const _FoldBlock({
    super.key,
    required this.narrow,
    required this.offset,
    required this.textWidth,
    required this.reduced,
    required this.child,
  });

  final ValueListenable<bool> narrow;
  final double offset;

  /// Width of a text block; null for a media block.
  final double? textWidth;
  final bool reduced;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = textWidth;
    final content = width == null
        ? child
        : Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: child),
          );
    return ValueListenableBuilder<bool>(
      valueListenable: narrow,
      builder: (context, isNarrow, child) => AnimatedPadding(
        duration: reduced ? Duration.zero : const Duration(milliseconds: 560),
        curve: AppMotion.expo,
        padding: EdgeInsets.only(left: isNarrow ? offset : 0),
        child: child,
      ),
      child: content,
    );
  }
}

/// A scroll to a section heading that re-aims at the heading every frame, so
/// it lands exactly even while blocks above it slide and change height.
class _Jump {
  _Jump({required this.index, required this.from, required this.duration, required this.reduced});

  final int index;
  final double from;
  final Duration duration;
  final bool reduced;
  Duration? _start;
  bool done = false;

  static const Duration _settle = Duration(milliseconds: 700);

  void step(Duration now, ScrollController scroll, double? headingTop) {
    if (!scroll.hasClients || headingTop == null) {
      done = true;
      return;
    }
    _start ??= now;
    final elapsed = now - _start!;
    final position = scroll.position;
    final target = (position.pixels + headingTop - 110).clamp(position.minScrollExtent, position.maxScrollExtent);
    final p = duration == Duration.zero ? 1.0 : (elapsed.inMicroseconds / duration.inMicroseconds).clamp(0.0, 1.0);
    if (p < 1) {
      // Interpolate from where the jump started towards the target as it is now.
      final eased = Curves.easeInOutCubic.transform(p);
      scroll.jumpTo((from + (target - from) * eased).clamp(position.minScrollExtent, position.maxScrollExtent));
      return;
    }
    scroll.jumpTo(target);
    // Keep the heading pinned while blocks above it finish moving.
    if (reduced || elapsed - duration >= _settle) done = true;
  }
}
