import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/auto_fit_grid.dart';
import '../../widgets/entrance.dart';
import '../media_placeholder.dart';
import '../project_section.dart';
import 'story_motion.dart';

/// The shape of a team member's avatar.
enum AvatarShape { circle, tile, quarter }

/// One person on the team.
class TeamMember {
  const TeamMember({required this.name, required this.role, this.isYou = false, this.shape, this.color, this.photo});

  final String name;

  /// What they did, in a word or two ("presenter", "backend").
  final String role;

  /// Marks the owner of the portfolio: the card is outlined in ink.
  final bool isYou;

  /// Defaults to a circle for [isYou] and otherwise cycles through tile,
  /// quarter and circle, starting with the first member who is not [isYou].
  final AvatarShape? shape;

  /// Defaults to amber for [isYou] and otherwise cycles through the soft
  /// washes of the colour kit (sky, blush, aqua, butter, lilac), starting with
  /// the first member who is not [isYou].
  final Color? color;

  /// Flutter asset path of a portrait, shown instead of the plain shape.
  final String? photo;
}

/// Team (board 10): who built it with you, as a row of cards. Your own card is
/// outlined so roles are clear. Hovering a card morphs the avatar's shape.
/// Avatars without a [TeamMember.photo] are plain shapes; the cards pop in 80ms
/// apart. One block of reading width, wrapping onto more rows when it is tight.
///
/// ```dart
/// TeamSection(
///   members: [
///     TeamMember(name: 'Aadarsh', role: 'presenter', isYou: true),
///     TeamMember(name: 'Asha', role: 'design'),
///     TeamMember(name: 'Ravi', role: 'backend', photo: 'lib/assets/images/example/ravi.jpg'),
///   ],
/// )
/// ```
class TeamSection extends ProjectSection {
  const TeamSection({super.title, required this.members});

  final List<TeamMember> members;

  @override
  String get kind => 'team';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Team(members: members))];
}

class _Team extends StatelessWidget {
  const _Team({required this.members});

  final List<TeamMember> members;

  static const List<Color> _colors = [
    AppColors.sky,
    AppColors.blush,
    AppColors.aqua,
    AppColors.butter,
    AppColors.lilac,
  ];
  static const List<AvatarShape> _shapes = [AvatarShape.tile, AvatarShape.quarter, AvatarShape.circle];

  /// For each member, how many members before it are not [TeamMember.isYou]:
  /// the position in the colour and shape cycle, which the board starts at the
  /// first member who is not the owner.
  List<int> get _othersBefore {
    var count = 0;
    return [
      for (final member in members)
        if (member.isYou) count else count++,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final others = _othersBefore;
    return VisibleOnce(
      builder: (context, visible) => AutoFitGrid(
        minCellWidth: 120,
        gap: 12,
        children: [
          for (var i = 0; i < members.length; i++)
            popIn(
              visible,
              _MemberCard(
                member: members[i],
                color: members[i].color ?? (members[i].isYou ? AppColors.amber : _colors[others[i] % _colors.length]),
                shape:
                    members[i].shape ?? (members[i].isYou ? AvatarShape.circle : _shapes[others[i] % _shapes.length]),
              ),
              delay: stagger(i, 80),
            ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatefulWidget {
  const _MemberCard({required this.member, required this.color, required this.shape});

  final TeamMember member;
  final Color color;
  final AvatarShape shape;

  @override
  State<_MemberCard> createState() => _MemberCardState();
}

class _MemberCardState extends State<_MemberCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        container: true,
        label: '${member.name}, ${member.role}${member.isYou ? ', that is me' : ''}',
        excludeSemantics: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: member.isYou ? AppColors.ink : AppColors.line, width: member.isYou ? 2 : 1),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Avatar(
                  shape: widget.shape,
                  color: widget.color,
                  photo: member.photo,
                  label: member.name,
                  morph: _hovered,
                ),
                const SizedBox(height: 8),
                Text(
                  member.name,
                  textAlign: TextAlign.center,
                  style: AppText.body(14, color: AppColors.ink, weight: 600, height: 1.4),
                ),
                const SizedBox(height: 8),
                Text(member.role, textAlign: TextAlign.center, style: AppText.mono(11)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A 56px avatar. While [morph] is true it turns into the next shape: a circle
/// squares off, a tile and a quarter round out.
class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.shape,
    required this.color,
    required this.photo,
    required this.label,
    required this.morph,
  });

  final AvatarShape shape;
  final Color color;
  final String? photo;
  final String label;
  final bool morph;

  static const double _size = 56;

  /// Corner radii (top left, top right, bottom right, bottom left).
  static List<double> _corners(AvatarShape shape) => switch (shape) {
    AvatarShape.circle => const [28, 28, 28, 28],
    AvatarShape.tile => const [16, 16, 16, 16],
    AvatarShape.quarter => const [56, 0, 0, 0],
  };

  static AvatarShape _other(AvatarShape shape) => switch (shape) {
    AvatarShape.circle => AvatarShape.tile,
    AvatarShape.tile => AvatarShape.circle,
    AvatarShape.quarter => AvatarShape.circle,
  };

  @override
  Widget build(BuildContext context) {
    final from = _corners(shape);
    final to = _corners(_other(shape));
    final photo = this.photo;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: morph ? 1 : 0),
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.reveal,
        curve: AppMotion.spring,
        builder: (context, t, _) {
          // The spring overshoots; a corner never goes past either shape's value.
          double corner(int i) =>
              (from[i] + (to[i] - from[i]) * t).clamp(math.min(from[i], to[i]), math.max(from[i], to[i])).toDouble();
          final radius = BorderRadius.only(
            topLeft: Radius.circular(corner(0)),
            topRight: Radius.circular(corner(1)),
            bottomRight: Radius.circular(corner(2)),
            bottomLeft: Radius.circular(corner(3)),
          );
          return ClipRRect(
            borderRadius: radius,
            child: SizedBox.square(
              dimension: _size,
              child: photo == null
                  ? ColoredBox(color: color)
                  : SectionImage(asset: photo, label: label, cacheWidth: 200, placeholderColor: color),
            ),
          );
        },
      ),
    );
  }
}
