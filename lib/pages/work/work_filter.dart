import '../../all_projects.dart';
import '../../constants/project_kind.dart';

/// The projects that match the Work page's category chip and search box.
///
/// [kind] null means every category. The search looks at the title, the stack
/// and the blurb, ignoring case.
List<Project> filterProjects(List<Project> all, {ProjectKind? kind, String query = ''}) {
  final needle = query.trim().toLowerCase();
  return [
    for (final project in all)
      if ((kind == null || project.kinds.contains(kind)) &&
          (needle.isEmpty || '${project.title} ${project.stack} ${project.blurb}'.toLowerCase().contains(needle)))
        project,
  ];
}

/// How many of [all] are in [kind] (null: all of them), for the chip counts.
int countProjects(List<Project> all, ProjectKind? kind) =>
    kind == null ? all.length : all.where((p) => p.kinds.contains(kind)).length;
