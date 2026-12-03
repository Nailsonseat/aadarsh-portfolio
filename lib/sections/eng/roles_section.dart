import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'eng_common.dart';

/// A column of a [RolesSection]: one kind of user.
class RoleColumn {
  const RoleColumn({required this.name, this.color});

  final String name;

  /// Colour of the role's pill; defaults to the project's soft colour.
  final Color? color;
}

/// A row of a [RolesSection]: something a user can do, and for each role (in
/// the order of the roles) whether it may.
class RoleAction {
  const RoleAction(this.name, this.can);

  final String name;
  final List<bool> can;
}

/// Roles and permissions (board 40): who can do what, for apps with several
/// kinds of user. A dot per role and action, dark for "can" and pale for
/// "can't", popping in row by row. Scrolls sideways on narrow screens.
///
/// Each [RoleAction.can] lists one flag per role, in the order of [roles].
///
/// ```dart
/// RolesSection(
///   roles: [RoleColumn(name: 'Admin'), RoleColumn(name: 'Buyer')],
///   actions: [
///     RoleAction('Browse products', [true, true]),
///     RoleAction('See all statistics', [true, false]),
///   ],
/// )
/// ```
class RolesSection extends ProjectSection {
  const RolesSection({super.title, required this.roles, required this.actions});

  final List<RoleColumn> roles;
  final List<RoleAction> actions;

  @override
  String get kind => 'roles';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_RolesTable(section: this), media: true)];
}

class _RolesTable extends StatelessWidget {
  const _RolesTable({required this.section});

  final RolesSection section;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final roles = section.roles;
    // The board's 420px minimum is for three roles; each extra one adds a column.
    final minWidth = 420.0 + (roles.length - 3).clamp(0, 99) * 100;
    return VisibleOnce(
      builder: (context, visible) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth < minWidth ? minWidth : constraints.maxWidth;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                primary: false,
                child: SizedBox(
                  width: width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 6,
                    children: [
                      Row(
                        children: [
                          const Spacer(flex: 16),
                          for (final role in roles)
                            Expanded(
                              flex: 10,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: role.color ?? palette.soft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(role.name, style: AppText.display(14, height: 1.2)),
                                ),
                              ),
                            ),
                        ],
                      ),
                      for (var i = 0; i < section.actions.length; i++)
                        _ActionRow(action: section.actions[i], roles: roles, play: visible, delay: ms(200 + 100 * i)),
                    ],
                  ),
                ),
              );
            },
          ),
          const _Legend(),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.action, required this.roles, required this.play, required this.delay});

  final RoleAction action;
  final List<RoleColumn> roles;
  final bool play;
  final Duration delay;

  @override
  Widget build(BuildContext context) => Semantics(
    // The row is named after its action, so each dot's "Admin can" is read
    // with what it is about.
    container: true,
    label: action.name,
    child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(
            flex: 16,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: ExcludeSemantics(
                child: Text(action.name, style: AppText.body(14, weight: 500, color: AppColors.ink, height: 1.3)),
              ),
            ),
          ),
          for (var i = 0; i < roles.length; i++)
            Expanded(
              flex: 10,
              child: Center(
                child: Semantics(
                  container: true,
                  label: '${roles[i].name} ${i < action.can.length && action.can[i] ? 'can' : 'cannot'}',
                  child: engPop(
                    play: play,
                    delay: delay,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: i < action.can.length && action.can[i] ? AppColors.ink : AppColors.line,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 20),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      spacing: 14,
      children: [
        for (final (color, label) in const [(AppColors.ink, 'can'), (AppColors.line, "can't")])
          Row(
            spacing: 6,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: const SizedBox.square(dimension: 12),
              ),
              Text(label, style: AppText.mono(11, color: AppColors.ink2, height: 1.3)),
            ],
          ),
      ],
    ),
  );
}
