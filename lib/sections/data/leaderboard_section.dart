import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'data_common.dart';

/// One line of a [LeaderboardSection].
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
class LeaderboardSection extends ProjectSection {
  const LeaderboardSection({super.title, required this.rows, this.highlight});

  final List<LeaderboardRow> rows;

  /// Index of your row, or null for none.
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
    final others = rows.length - (section.highlight == null ? 0 : 1);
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
                i == section.highlight,
                i == section.highlight
                    ? Entrance(
                        play: visible,
                        delay: Duration(milliseconds: 80 * others + 80),
                        curve: AppMotion.spring,
                        builder: (context, t, child) => Opacity(
                          opacity: t.clamp(0.0, 1.0),
                          child: Transform.translate(offset: Offset(48 * (1 - t), 0), child: child),
                        ),
                        child: _RowView(row: rows[i], own: true),
                      )
                    : riseIn(
                        play: visible,
                        delay: Duration(milliseconds: 80 * otherIndex++),
                        child: _RowView(row: rows[i], own: false),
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
  const _RowView({required this.row, required this.own});

  final LeaderboardRow row;
  final bool own;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: own ? palette.soft : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: own ? AppColors.ink : AppColors.line, width: own ? 1.5 : 1),
      ),
      child: Row(
        children: [
          SizedBox(width: 32, child: Text(row.rank, style: AppText.display(20, height: 1.2))),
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
          Text(row.score, style: AppText.mono(14, color: AppColors.ink)),
        ],
      ),
    );
  }
}
