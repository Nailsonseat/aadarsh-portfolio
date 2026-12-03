import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/auto_fit_grid.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'data_common.dart';

/// One fact about a dataset: "Rows", "Columns", "Source".
///
/// ```dart
/// DatasetFact('Rows', '260,920')          // a number, set large
/// DatasetFact.text('Source', 'Kaggle')    // a word or two, set small
/// ```
class DatasetFact {
  /// A number or short value, set large ("[n]", "12,000").
  const DatasetFact(this.label, this.value) : large = true;

  /// A word or two, set small and heavy ("[Kaggle / own]").
  const DatasetFact.text(this.label, this.value) : large = false;

  final String label;
  final String value;
  final bool large;
}

/// Dataset card (board 32): what a model learned from. Source, size, features
/// and target on one soft card, placed before the results. The card rises, the
/// feature chips pop in and the target chip comes last.
///
/// Reading-width block on the project's soft colour. Everything but [name] and
/// [headline] is optional: leave out [facts], [features] or [target] when the
/// dataset has no such thing and that row is left out too.
///
/// ```dart
/// DatasetSection(
///   name: 'Data Into IPL',
///   headline: 'Every IPL season, ball by ball',
///   facts: [
///     DatasetFact('Rows', '260,920'),
///     DatasetFact('Columns', '17'),
///     DatasetFact.text('Source', 'Kaggle'),
///   ],
///   features: ['batting team', 'venue', 'players'],
///   target: 'powerplay runs',
/// )
/// ```
class DatasetSection extends ProjectSection {
  const DatasetSection({
    super.title,
    required this.name,
    required this.headline,
    this.facts = const [],
    this.features = const [],
    this.target = '',
  });

  /// Shown after "Dataset |" ("Data Into IPL").
  final String name;

  /// "Every IPL season, ball by ball".
  final String headline;

  /// Source, size and the like, in tiles; up to about four fit a row.
  final List<DatasetFact> facts;

  /// The inputs the model looked at, as chips.
  final List<String> features;

  /// What the model predicts ("powerplay runs"); no target chip when empty.
  final String target;

  @override
  String get kind => 'dataset';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_DatasetCard(section: this))];
}

class _DatasetCard extends StatelessWidget {
  const _DatasetCard({required this.section});

  final DatasetSection section;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final features = section.features;
    return VisibleOnce(
      builder: (context, visible) => Semantics(
        container: true,
        excludeSemantics: true,
        label:
            'Dataset, ${section.name}: ${section.headline}. '
            '${[for (final f in section.facts) '${f.label} ${f.value}'].join(', ')}${section.facts.isEmpty ? '' : '. '}'
            '${features.isEmpty ? '' : 'Features: ${features.join(', ')}. '}'
            '${section.target.isEmpty ? '' : 'Target: ${section.target}.'}',
        child: riseIn(
          play: visible,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: ColoredBox(
              color: palette.soft,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    right: -26,
                    top: -26,
                    child: Transform.rotate(
                      angle: 14 * math.pi / 180,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: palette.strong, borderRadius: BorderRadius.circular(24)),
                        child: const SizedBox.square(dimension: 100),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 14,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text('Dataset | ${section.name}', style: AppText.mono(12, color: AppColors.ink)),
                            Text(section.headline, style: AppText.display(24, height: 1.15)),
                          ],
                        ),
                        if (section.facts.isNotEmpty)
                          AutoFitGrid(
                            minCellWidth: 120,
                            gap: 8,
                            children: [for (final fact in section.facts) _FactTile(fact: fact)],
                          ),
                        if (features.isNotEmpty || section.target.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (features.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: Text('Features', style: AppText.mono(12, color: AppColors.ink)),
                                ),
                              for (var i = 0; i < features.length; i++)
                                popIn(
                                  play: visible,
                                  delay: Duration(milliseconds: 300 + 60 * i),
                                  child: _Chip(text: features[i], dark: false),
                                ),
                              if (section.target.isNotEmpty)
                                popIn(
                                  play: visible,
                                  delay: Duration(milliseconds: 300 + 60 * features.length),
                                  child: _Chip(text: 'target: ${section.target}', dark: true),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({required this.fact});

  final DatasetFact fact;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(fact.label, style: AppText.mono(11, color: AppColors.ink2, height: 1.3)),
        SizedBox(height: fact.large ? 2 : 4),
        Text(
          fact.value,
          style: fact.large
              ? AppText.display(22, height: 1.2)
              : AppText.body(14, color: AppColors.ink, weight: 600, height: 1.4),
        ),
      ],
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.dark});

  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
    height: 28,
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(color: dark ? AppColors.ink : AppColors.white, borderRadius: BorderRadius.circular(999)),
    child: Center(
      widthFactor: 1,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.mono(12, color: dark ? AppColors.paper : AppColors.ink, height: 1),
      ),
    ),
  );
}
