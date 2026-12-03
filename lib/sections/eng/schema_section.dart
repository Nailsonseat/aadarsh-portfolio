import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'eng_common.dart';

/// A column of a [SchemaTable]. A [key] field is drawn with its name in bold.
class SchemaField {
  const SchemaField(this.name, this.type, {this.key = false});

  final String name;
  final String type;
  final bool key;
}

/// A table or collection of a [SchemaSection].
class SchemaTable {
  const SchemaTable({required this.name, required this.fields, this.color});

  final String name;
  final List<SchemaField> fields;

  /// Header colour; defaults to the project's soft colour.
  final Color? color;
}

/// Data model (board 37): the main tables or collections and how they link.
/// Three or four, not the whole database. [links] holds one label per gap
/// between tables ("1:n", "n:m"). The tables sit in a row when there is room
/// and stack on a phone.
///
/// ```dart
/// SchemaSection(
///   tables: [
///     SchemaTable(name: 'users', fields: [SchemaField('id', 'uuid', key: true), SchemaField('name', 'text')]),
///     SchemaTable(name: 'orders', fields: [SchemaField('id', 'uuid', key: true), SchemaField('user_id', 'fk')]),
///   ],
///   links: ['1:n'],
/// )
/// ```
class SchemaSection extends ProjectSection {
  const SchemaSection({super.title, required this.tables, this.links = const []});

  final List<SchemaTable> tables;
  final List<String> links;

  String linkAt(int index) => index < links.length ? links[index] : '';

  /// The model in words, for screen readers.
  String get description {
    final parts = <String>[];
    for (var i = 0; i < tables.length; i++) {
      final table = tables[i];
      parts.add('${table.name} with ${table.fields.map((f) => '${f.name} ${f.type}').join(', ')}');
      if (i < tables.length - 1) {
        final link = linkAt(i);
        parts.add(link.isEmpty ? 'linked to' : 'linked $link to');
      }
    }
    return 'Data model: ${parts.join('; ')}.';
  }

  @override
  String get kind => 'schema';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Schema(section: this), media: true)];
}

class _Schema extends StatelessWidget {
  const _Schema({required this.section});

  final SchemaSection section;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final tables = section.tables;
    return Semantics(
      container: true,
      label: section.description,
      child: ExcludeSemantics(
        child: VisibleOnce(
          builder: (context, visible) => LayoutBuilder(
            builder: (context, constraints) {
              // Three tables sit side by side in the reading column; more, or a
              // phone, stack them with the links running downwards.
              final horizontal = constraints.maxWidth >= tables.length * 150 + (tables.length - 1) * 40;
              if (horizontal) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (var i = 0; i < tables.length; i++) ...[
                      if (i > 0)
                        SizedBox(
                          width: 40,
                          child: Connector(
                            axis: Axis.horizontal,
                            play: visible,
                            delay: ms(200 * (i - 1)),
                            label: section.linkAt(i - 1),
                          ),
                        ),
                      Expanded(
                        child: _TableCard(table: tables[i], fill: palette.soft, play: visible, delay: ms(150 * i)),
                      ),
                    ],
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (var i = 0; i < tables.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Connector(
                          axis: Axis.vertical,
                          length: 36,
                          play: visible,
                          delay: ms(200 * (i - 1)),
                          label: section.linkAt(i - 1),
                        ),
                      ),
                    SizedBox(
                      width: constraints.maxWidth.clamp(0, 320).toDouble(),
                      child: _TableCard(table: tables[i], fill: palette.soft, play: visible, delay: ms(150 * i)),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TableCard extends StatelessWidget {
  const _TableCard({required this.table, required this.fill, required this.play, required this.delay});

  final SchemaTable table;
  final Color fill;
  final bool play;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final style = AppText.mono(12, color: AppColors.ink, height: 1.3);
    return engPop(
      play: play,
      delay: delay,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ColoredBox(
                color: table.color ?? fill,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Text(table.name, style: AppText.display(16, height: 1.2)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    for (final field in table.fields)
                      Text.rich(
                        TextSpan(
                          style: style,
                          children: [
                            TextSpan(
                              text: field.name,
                              style: field.key
                                  ? AppText.mono(12, color: AppColors.ink, weight: 500, height: 1.3)
                                  : null,
                            ),
                            TextSpan(text: ' ${field.type}'),
                          ],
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
