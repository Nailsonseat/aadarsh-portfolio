import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'data_common.dart';

/// One line of a [LeaderboardSection].
///
/// ```dart
/// LeaderboardRow(rank: '1', name: '404 Founders (us)', score: '78.33')
/// ```
class LeaderboardRow {
  const LeaderboardRow({required this.rank, required this.name, required this.score});

  /// "1", "2"... or whatever the board prints ("12th").
  final String rank;
  final String name;

  /// As printed ("78.33").
  final String score;
}

/// Leaderboard (board 29): where you placed against others in a Kaggle
/// competition, Shell AI or a hackathon round. The [highlight] row is yours: it
/// has the project's soft colour and an ink outline. The other rows rise top to
/// bottom, 80ms apart; your row slides in last from the side and settles.
///
/// Reading-width block. Ranks and scores are printed exactly as given, so use
/// "12th", "0.9134" or "[score]" freely. Long names and scores are cut with an
/// ellipsis (the row is read out in full to screen readers), and the rank column
/// is as wide as the longest rank, up to 56px. Rows are 52px tall, taller when
/// the reader has a larger text size.
///
/// ```dart
/// LeaderboardSection(
///   highlight: 0,
///   rows: [
///     LeaderboardRow(rank: '1', name: '404 Founders (us)', score: '78.33'),
///     LeaderboardRow(rank: '2', name: 'WhiteHats 001', score: '73.00'),
///     LeaderboardRow(rank: '3', name: 'ByteBeetles', score: '71.33'),
///   ],
/// )
/// ```
class LeaderboardSection extends ProjectSection {
  const LeaderboardSection({super.title, required this.rows, this.highlight});

  final List<LeaderboardRow> rows;

  /// Index of your row, or null for none. An index past the last row is ignored.
  final int? highlight;

  @override
  String get kind => 'leaderboard';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Leaderboard(section: this))];
}

class _Leaderboard extends StatelessWidget {
  const _Leaderboard({required this.section});

  final LeaderboardSection section;

  @override
  Widget build(BuildContext context) {
    final rows = section.rows;
    final highlight = section.highlight != null && section.highlight! >= 0 && section.highlight! < rows.length
        ? section.highlight
        : null;
    final others = rows.length - (highlight == null ? 0 : 1);
    // Ranks line up in a column as wide as the widest ("12th" is wider than
    // "1"), but never wider than 56px so the name and score keep their room on
    // a 320px screen.
    final rankStyle = AppText.display(20, height: 1.2);
    final rankWidth = [
      32.0,
      for (final row in rows) measureText(context, row.rank, rankStyle).ceilToDouble() + 2,
    ].reduce(math.max).clamp(32.0, 56.0);
    return VisibleOnce(
      builder: (context, visible) {
        var otherIndex = 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            for (var i = 0; i < rows.length; i++)
              _announced(
                rows[i],
                i == highlight,
                i == highlight
                    ? Entrance(
                        play: visible,
                        delay: Duration(milliseconds: 80 * others + 80),
                        curve: AppMotion.spring,
                        builder: (context, t, child) => Opacity(
                          opacity: t.clamp(0.0, 1.0),
                          child: Transform.translate(offset: Offset(48 * (1 - t), 0), child: child),
                        ),
                        child: _RowView(row: rows[i], own: true, rankWidth: rankWidth),
                      )
                    : riseIn(
                        play: visible,
                        delay: Duration(milliseconds: 80 * otherIndex++),
                        child: _RowView(row: rows[i], own: false, rankWidth: rankWidth),
                      ),
              ),
          ],
        );
      },
    );
  }
}

/// Names a row for screen readers outside its entrance, so it is announced
/// even before it has come into view.
Widget _announced(LeaderboardRow row, bool own, Widget child) => Semantics(
  container: true,
  label: 'Rank ${row.rank}, ${row.name}, score ${row.score}${own ? ', your row' : ''}',
  excludeSemantics: true,
  child: child,
);

class _RowView extends StatelessWidget {
  const _RowView({required this.row, required this.own, required this.rankWidth});

  final LeaderboardRow row;
  final bool own;
  final double rankWidth;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    return Container(
      // 52px, or taller when the reader has chosen a larger text size.
      constraints: const BoxConstraints(minHeight: 52),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: own ? palette.soft : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: own ? AppColors.ink : AppColors.line, width: own ? 1.5 : 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: rankWidth,
            child: Text(
              row.rank,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.display(20, height: 1.2),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              row.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(15, color: AppColors.ink, weight: own ? 700 : 500, height: 1.3),
            ),
          ),
          const SizedBox(width: 14),
          // A score is short; a very long one is cut so the name keeps a share.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              row.score,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: AppText.mono(14, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
