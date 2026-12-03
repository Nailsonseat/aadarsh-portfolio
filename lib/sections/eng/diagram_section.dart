import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'eng_common.dart';

/// How a diagram node is drawn: a rounded box, or a dome for a data store.
enum DiagramShape { box, store }

/// A box of an architecture diagram.
class DiagramNode {
  const DiagramNode({required this.kind, required this.name, this.detail, this.color, this.shape = DiagramShape.box});

  /// Small label above the name: "client", "api", "data".
  final String kind;
  final String name;

  /// Small line below the name: the framework or the cluster.
  final String? detail;

  /// Fill colour; defaults to the project's soft colour.
  final Color? color;
  final DiagramShape shape;
}

/// The line between a node and the next one.
class DiagramLink {
  const DiagramLink({this.label = '', this.color});

  /// What travels along it: "REST", "query".
  final String label;

  /// Colour of the dot that travels the line; defaults to the project's strong
  /// colour.
  final Color? color;
}

/// Architecture (board 34): the system in one picture, boxes for services and
/// lines for how data moves. Boxes pop in left to right, the lines draw, and a
/// dot travels each line three times, then stops.
///
/// [links] holds one entry per gap between nodes (`nodes.length - 1`); a
/// missing entry is an unlabelled line. [note] is the dashed pill underneath,
/// for something that sits beside the whole chain, like authentication. The
/// nodes sit in a row when there is room and stack with vertical lines on a
/// phone.
///
/// ```dart
/// DiagramSection(
///   nodes: [
///     DiagramNode(kind: 'client', name: 'Flutter app', detail: 'Riverpod'),
///     DiagramNode(kind: 'api', name: 'Node.js', detail: 'Express'),
///     DiagramNode(kind: 'data', name: 'MongoDB', shape: DiagramShape.store),
///   ],
///   links: [DiagramLink(label: 'REST'), DiagramLink(label: 'query')],
///   note: 'Auth: Firebase | sits beside the API',
/// )
/// ```
class DiagramSection extends ProjectSection {
  const DiagramSection({super.title, required this.nodes, this.links = const [], this.note});

  final List<DiagramNode> nodes;
  final List<DiagramLink> links;
  final String? note;

  DiagramLink linkAt(int index) => index < links.length ? links[index] : const DiagramLink();

  /// The diagram in words, for screen readers.
  String get description {
    final parts = <String>[];
    for (var i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      parts.add([node.name, if (node.detail != null) node.detail!].join(' '));
      if (i < nodes.length - 1) {
        final label = linkAt(i).label;
        parts.add(label.isEmpty ? 'connects to' : 'sends $label to');
      }
    }
    return 'Architecture diagram: ${parts.join(', ')}.${note == null ? '' : ' Note: $note.'}';
  }

  @override
  String get kind => 'diagram';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Diagram(section: this), media: true)];
}

class _Diagram extends StatelessWidget {
  const _Diagram({required this.section});

  final DiagramSection section;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: section.description,
    child: ExcludeSemantics(
      child: VisibleOnce(
        builder: (context, visible) => _DiagramView(section: section, visible: visible),
      ),
    ),
  );
}

class _DiagramView extends StatefulWidget {
  const _DiagramView({required this.section, required this.visible});

  final DiagramSection section;
  final bool visible;

  @override
  State<_DiagramView> createState() => _DiagramViewState();
}

class _DiagramViewState extends State<_DiagramView> with SingleTickerProviderStateMixin {
  static const int _loops = 3;
  static const int _loopMs = 1600;
  static const int _firstPacketMs = 900;
  static const int _packetStaggerMs = 400;

  late final AnimationController _packets;
  bool _started = false;

  int get _linkCount => widget.section.nodes.length < 2 ? 0 : widget.section.nodes.length - 1;

  int get _totalMs => _firstPacketMs + (_linkCount - 1).clamp(0, 99) * _packetStaggerMs + _loops * _loopMs;

  @override
  void initState() {
    super.initState();
    _packets = AnimationController(vsync: this, duration: ms(_totalMs));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeStart();
  }

  @override
  void didUpdateWidget(_DiagramView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeStart();
  }

  void _maybeStart() {
    // With reduced motion the dots never travel; they rest at the start.
    if (_started || !widget.visible || AppMotion.reduced(context)) return;
    _started = true;
    _packets.forward();
  }

  @override
  void dispose() {
    _packets.dispose();
    super.dispose();
  }

  Animation<double> _packet(int link) =>
      _packets.drive(_PacketPath(delayMs: _firstPacketMs + link * _packetStaggerMs, totalMs: _totalMs));

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final palette = ProjectColors.of(context);
    final nodes = section.nodes;
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= nodes.length * _NodeBox.defaultWidth + (nodes.length - 1) * 72;
        final chain = horizontal
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (var i = 0; i < nodes.length; i++) ...[
                    if (i > 0)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Connector(
                            axis: Axis.horizontal,
                            play: widget.visible,
                            delay: ms(200 * (i - 1)),
                            label: section.linkAt(i - 1).label,
                            packet: _packet(i - 1),
                            packetColor: section.linkAt(i - 1).color ?? palette.strong,
                          ),
                        ),
                      ),
                    _NodeBox(node: nodes[i], play: widget.visible, delay: ms(150 * i), fill: palette.soft),
                  ],
                ],
              )
            : Column(
                children: [
                  for (var i = 0; i < nodes.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Connector(
                          axis: Axis.vertical,
                          play: widget.visible,
                          delay: ms(200 * (i - 1)),
                          label: section.linkAt(i - 1).label,
                          packet: _packet(i - 1),
                          packetColor: section.linkAt(i - 1).color ?? palette.strong,
                        ),
                      ),
                    _NodeBox(
                      node: nodes[i],
                      play: widget.visible,
                      delay: ms(150 * i),
                      fill: palette.soft,
                      width: (constraints.maxWidth).clamp(0, 280).toDouble(),
                    ),
                  ],
                ],
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            chain,
            if (section.note != null) ...[
              const SizedBox(height: 12),
              engPop(
                play: widget.visible,
                delay: ms(450),
                child: DashedPill(
                  child: Text(
                    section.note!,
                    textAlign: TextAlign.center,
                    style: AppText.body(13, weight: 600, color: AppColors.ink, height: 1.3),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Progress 0..1 of one packet over the whole timeline: waits [delayMs], runs
/// the line three times with the symmetric ease, then rests at the start.
class _PacketPath extends Animatable<double> {
  const _PacketPath({required this.delayMs, required this.totalMs});

  final int delayMs;
  final int totalMs;

  @override
  double transform(double t) {
    final loops = (t * totalMs - delayMs) / _DiagramViewState._loopMs;
    if (loops <= 0 || loops >= _DiagramViewState._loops) return 0;
    return AppMotion.inOut.transform(loops - loops.floorToDouble());
  }
}

class _NodeBox extends StatelessWidget {
  const _NodeBox({
    required this.node,
    required this.play,
    required this.delay,
    required this.fill,
    this.width = defaultWidth,
  });

  static const double defaultWidth = 120;

  final DiagramNode node;
  final bool play;
  final Duration delay;
  final Color fill;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final store = node.shape == DiagramShape.store;
    return engPop(
      play: play,
      delay: delay,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: node.color ?? fill,
          borderRadius: store
              ? const BorderRadius.vertical(top: Radius.circular(60), bottom: Radius.circular(2))
              : BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: store ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(node.kind, style: AppText.mono(11, height: 1.3, color: AppColors.ink)),
            Text(
              node.name,
              textAlign: store ? TextAlign.center : TextAlign.start,
              style: AppText.display(17, height: 1.15),
            ),
            if (node.detail != null) Text(node.detail!, style: AppText.mono(11, height: 1.3, color: AppColors.ink2)),
          ],
        ),
      ),
    );
  }
}
