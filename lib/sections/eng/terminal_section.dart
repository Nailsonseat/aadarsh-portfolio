import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'code_highlighter.dart';
import 'eng_common.dart';

/// One line of a [TerminalSection]'s output. A [highlight] line is drawn in
/// the success colour ("done in 4.2s").
class TerminalLine {
  const TerminalLine(this.text, {this.highlight = false});

  final String text;
  final bool highlight;
}

/// Terminal (board 38): a command and its real output, such as a training run,
/// a benchmark or a deploy. The command types itself once, then the output
/// lines appear 200ms apart. Long lines scroll sideways.
///
/// ```dart
/// TerminalSection(
///   command: 'python train.py --epochs 10',
///   lines: [
///     TerminalLine('epoch 10/10 | loss 0.21 | val_acc 0.94'),
///     TerminalLine('done in 4m 12s', highlight: true),
///   ],
/// )
/// ```
class TerminalSection extends ProjectSection {
  const TerminalSection({super.title, required this.command, this.lines = const [], this.prompt = r'$'});

  final String command;
  final List<TerminalLine> lines;
  final String prompt;

  @override
  String get kind => 'terminal';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Terminal(section: this))];
}

class _Terminal extends StatelessWidget {
  const _Terminal({required this.section});

  final TerminalSection section;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: ['Terminal', '${section.prompt} ${section.command}', for (final line in section.lines) line.text].join('. '),
    child: ExcludeSemantics(
      child: VisibleOnce(
        builder: (context, visible) => _TerminalView(section: section, visible: visible),
      ),
    ),
  );
}

class _TerminalView extends StatefulWidget {
  const _TerminalView({required this.section, required this.visible});

  final TerminalSection section;
  final bool visible;

  @override
  State<_TerminalView> createState() => _TerminalViewState();
}

class _TerminalViewState extends State<_TerminalView> with SingleTickerProviderStateMixin {
  static const int _typingStartMs = 300;
  static const int _blinkMs = 1000;
  static const int _blinks = 6;

  late final AnimationController _clock;
  bool _started = false;

  /// The board types 24 characters in 900ms; longer commands take longer.
  int get _typingMs => (widget.section.command.length * 38).clamp(500, 2400);

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(vsync: this, duration: ms(_blinkMs * _blinks));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeStart();
  }

  @override
  void didUpdateWidget(_TerminalView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeStart();
  }

  void _maybeStart() {
    if (_started) return;
    if (AppMotion.reduced(context)) {
      _started = true;
      _clock.value = 1;
    } else if (widget.visible) {
      _started = true;
      _clock.forward();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final command = section.command;
    final base = AppText.mono(13, color: CodeColors.text, height: 1.8);
    final outputStart = _typingStartMs + _typingMs + 100;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: CodeColors.background,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(spacing: 6, children: [_Dot(AppColors.coral), _Dot(AppColors.amber), _Dot(AppColors.mint)]),
              const SizedBox(height: 12),
              // Output is laid out in columns, so a long line scrolls sideways
              // instead of wrapping.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                primary: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedBuilder(
                      animation: _clock,
                      builder: (context, _) {
                        final elapsed = _clock.value * _clock.duration!.inMilliseconds;
                        final typed = _clock.isCompleted
                            ? command.length
                            : (((elapsed - _typingStartMs) / _typingMs).clamp(0.0, 1.0) * command.length).floor();
                        final caretOn = _clock.isCompleted || elapsed % _blinkMs < _blinkMs / 2;
                        return Text.rich(
                          TextSpan(
                            style: base,
                            children: [
                              TextSpan(
                                text: '${section.prompt} ',
                                style: const TextStyle(color: CodeColors.keyword),
                              ),
                              TextSpan(text: command.substring(0, typed)),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 1),
                                  child: SizedBox(
                                    width: 8,
                                    height: 15,
                                    child: ColoredBox(color: caretOn ? CodeColors.keyword : const Color(0x00000000)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          softWrap: false,
                        );
                      },
                    ),
                    for (var i = 0; i < section.lines.length; i++)
                      engRise(
                        play: widget.visible,
                        delay: ms(outputStart + 200 * i),
                        child: Text(
                          section.lines[i].text,
                          softWrap: false,
                          style: base.copyWith(
                            color: section.lines[i].highlight ? CodeColors.keyword : const Color(0xFFC9CED4),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: const SizedBox.square(dimension: 10),
  );
}
