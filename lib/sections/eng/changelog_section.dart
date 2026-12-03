import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'eng_common.dart';

/// What a [ChangelogEntry] did to the project.
enum ChangeKind {
  added(Color(0xFFD9F5EB)),
  changed(Color(0xFFFFF2CC)),
  removed(Color(0xFFFDE5DF));

  const ChangeKind(this.color);

  final Color color;
}

class ChangelogEntry {
  const ChangelogEntry(this.kind, this.text);

  final ChangeKind kind;
  final String text;
}

/// Version changes (board 42): how the project grew, from v1 to v2 or from the
/// hackathon build to the final one. The version line draws, v2 pops, and the
/// added, changed and removed rows follow.
///
/// ```dart
/// ChangelogSection(
///   from: 'Hackathon build',
///   to: 'Final',
///   entries: [
///     ChangelogEntry(ChangeKind.added, 'Seller dashboard'),
///     ChangelogEntry(ChangeKind.changed, 'Cart moved to the server, so it survives a reinstall'),
///     ChangelogEntry(ChangeKind.removed, 'Guest checkout'),
///   ],
/// )
/// ```
class ChangelogSection extends ProjectSection {
  const ChangelogSection({super.title, required this.from, required this.to, required this.entries});

  final String from;
  final String to;
  final List<ChangelogEntry> entries;

  @override
  String get kind => 'changes';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Changelog(section: this))];
}

class _Changelog extends StatelessWidget {
  const _Changelog({required this.section});

  final ChangelogSection section;

  @override
  Widget build(BuildContext context) => VisibleOnce(
    builder: (context, visible) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Semantics(
          label: 'From ${section.from} to ${section.to}',
          excludeSemantics: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // A long version label shortens with an ellipsis instead of
              // pushing the line out of the column; the line keeps some room.
              final pillWidth = ((constraints.maxWidth - 2 * 10 - 32) / 2).clamp(0.0, double.infinity);
              return Row(
                spacing: 10,
                children: [
                  _VersionPill(
                    label: section.from,
                    background: AppColors.line,
                    foreground: AppColors.ink,
                    maxWidth: pillWidth,
                  ),
                  Expanded(
                    child: SizedBox(height: 2, child: GrowLine(play: visible)),
                  ),
                  engPop(
                    play: visible,
                    delay: ms(400),
                    child: _VersionPill(
                      label: section.to,
                      background: AppColors.ink,
                      foreground: AppColors.paper,
                      maxWidth: pillWidth,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        for (var i = 0; i < section.entries.length; i++)
          engRise(
            play: visible,
            delay: ms(500 + 60 * i),
            child: _EntryRow(entry: section.entries[i]),
          ),
      ],
    ),
  );
}

class _VersionPill extends StatelessWidget {
  const _VersionPill({required this.label, required this.background, required this.foreground, required this.maxWidth});

  final String label;
  final Color background;
  final Color foreground;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: maxWidth),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.display(14, color: foreground, height: 1.2),
      ),
    ),
  );
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final ChangelogEntry entry;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '${entry.kind.name}: ${entry.text}',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: entry.kind.color, borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 10,
        children: [
          SizedBox(
            width: 64,
            child: Text(entry.kind.name, style: AppText.mono(11, color: AppColors.ink, height: 1.4)),
          ),
          Expanded(
            child: Text(entry.text, style: AppText.body(14, color: AppColors.ink, height: 1.5)),
          ),
        ],
      ),
    ),
  );
}
