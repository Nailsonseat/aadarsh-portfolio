import 'dart:async';
import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/pressable.dart';
import '../project_section.dart';
import 'code_highlighter.dart';
import 'eng_common.dart';

/// One file of a [CodeSection]: a tab with its source.
class CodeFile {
  const CodeFile({required this.name, required this.code, this.language});

  /// Tab label, usually the file name ("vault.dart").
  final String name;
  final String code;

  /// Overrides the language the file name suggests.
  final CodeLanguage? language;

  CodeLanguage get resolvedLanguage => language ?? CodeLanguage.fromFileName(name);
}

/// Code (board 33): a short, meaningful snippet in a dark card, with a tab per
/// file when the same idea exists in several, and a Copy button that copies
/// the open file. Long lines scroll sideways; the language is coloured from
/// the file name (see [CodeLanguage]).
///
/// ```dart
/// CodeSection(
///   title: 'Key wrapping',
///   files: [
///     CodeFile(name: 'vault.dart', code: 'final key = await rsa.decrypt(wrapped);'),
///     CodeFile(name: 'schema.sql', code: 'create table users (id uuid primary key);'),
///   ],
/// )
/// ```
class CodeSection extends ProjectSection {
  const CodeSection({super.title, required this.files});

  final List<CodeFile> files;

  @override
  String get kind => 'code';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_CodeCard(files: files))];
}

class _CodeCard extends StatefulWidget {
  const _CodeCard({required this.files});

  final List<CodeFile> files;

  @override
  State<_CodeCard> createState() => _CodeCardState();
}

class _CodeCardState extends State<_CodeCard> {
  static const Duration _copiedFor = Duration(milliseconds: 1600);

  int _index = 0;
  bool _copied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  CodeFile get _file => widget.files[_index.clamp(0, widget.files.length - 1)];

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _file.code));
    if (!mounted) return;
    setState(() => _copied = true);
    _resetTimer?.cancel();
    _resetTimer = Timer(_copiedFor, () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.files.isEmpty) return const SizedBox.shrink();
    final reduced = AppMotion.reduced(context);
    final file = _file;
    final base = AppText.mono(13, color: CodeColors.text, height: 1.7);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: CodeColors.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: CodeColors.tabBar,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        primary: false,
                        child: Semantics(
                          role: SemanticsRole.tabBar,
                          container: true,
                          child: Row(
                            spacing: 4,
                            children: [
                              for (var i = 0; i < widget.files.length; i++)
                                _CodeTab(
                                  label: widget.files[i].name,
                                  selected: i == _index,
                                  onTap: () => setState(() => _index = i),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _CopyButton(copied: _copied, onTap: _copy),
                  ],
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: reduced ? Duration.zero : ms(150),
              layoutBuilder: (current, previous) =>
                  Stack(alignment: Alignment.topLeft, children: [...previous, ?current]),
              child: SingleChildScrollView(
                key: ValueKey(_index),
                scrollDirection: Axis.horizontal,
                primary: false,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: Text.rich(
                  highlightCode(file.code, file.resolvedLanguage, base),
                  softWrap: false,
                  semanticsLabel: file.code,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CodeTab extends StatelessWidget {
  const _CodeTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      role: SemanticsRole.tab,
      selected: selected,
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        focusRadius: const BorderRadius.vertical(top: Radius.circular(10)),
        builder: (context, hovered) => SizedBox(
          height: 44,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedContainer(
              duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? CodeColors.background : const Color(0x00202028),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
                style: AppText.mono(12, height: 1, color: selected || hovered ? CodeColors.text : CodeColors.tabText),
                child: Text(label),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.copied, required this.onTap});

  final bool copied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    return Pressable(
      onTap: onTap,
      semanticLabel: copied ? 'Copied' : 'Copy code',
      builder: (context, hovered) => SizedBox(
        height: 44,
        child: Center(
          // A new key restarts the pop each time the label flips to "Copied".
          child: TweenAnimationBuilder<double>(
            key: ValueKey(copied),
            tween: Tween<double>(begin: copied ? .5 : 1, end: 1),
            duration: reduced ? Duration.zero : ms(400),
            curve: AppMotion.spring,
            builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: copied ? AppColors.aqua : (hovered ? const Color(0xFFFFF0AB) : AppColors.butter),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(copied ? 'Copied' : 'Copy', style: AppText.mono(12, height: 1, color: AppColors.ink)),
            ),
          ),
        ),
      ),
    );
  }
}
