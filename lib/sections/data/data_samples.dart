import 'package:flutter/painting.dart';

import '../project_section.dart';
import '../section_sample.dart';
import 'bar_chart_section.dart';
import 'dataset_section.dart';
import 'donut_section.dart';
import 'gauge_section.dart';
import 'leaderboard_section.dart';
import 'line_chart_section.dart';
import 'matrix_section.dart';
import 'stats_section.dart';
import 'table_section.dart';

/// The Data boards' sections (design/03-sections/CompData, numbers 24 to 32)
/// with their sample content. Charts marked `sample: true` show the shape of
/// the chart only; real values come from each project.
List<SectionSample> dataSamples() {
  // Smart India Hackathon 2023.
  const sih = ProjectPalette(soft: Color(0xFF80FFB1), strong: Color(0xFF00BA48));
  // E-commerce Shopper's Behaviour.
  const ecommerce = ProjectPalette(soft: Color(0xFFD7EFF1), strong: Color(0xFF25BCB8));
  // LetsTalkk.
  const letsTalkk = ProjectPalette(soft: Color(0xFFECEFFE), strong: Color(0xFF5F78EB));
  // Data Into IPL.
  const ipl = ProjectPalette(soft: Color(0xFFE9F6C7), strong: Color(0xFFA4DA0C));
  return [
    SectionSample(
      number: 24,
      name: 'Stat tiles',
      className: 'StatsSection',
      palette: sih,
      section: const StatsSection(
        stats: [
          StatItem.count(78, 'points (78.33)'),
          StatItem.text('1st', 'internal round'),
          StatItem.count(404, 'Founders'),
        ],
      ),
    ),
    SectionSample(
      number: 25,
      name: 'Bar chart',
      className: 'BarChartSection',
      palette: ecommerce,
      section: const BarChartSection(
        description: 'accuracy of five models',
        min: 60,
        max: 100,
        sample: true,
        bars: [
          BarDatum('LogReg', 81),
          BarDatum('KNN', 78),
          BarDatum('SVM', 84),
          BarDatum('Forest', 86),
          BarDatum('XGBoost', 89),
        ],
      ),
    ),
    SectionSample(
      number: 26,
      name: 'Line chart',
      className: 'LineChartSection',
      palette: letsTalkk,
      section: const LineChartSection(
        description: 'loss falling over 10 epochs',
        caption: 'Epoch | the ring marks where validation stops improving',
        marker: LineMarker(series: 1, index: 7),
        sample: true,
        series: [
          LineSeries(
            label: 'Training',
            color: Color(0xFF5F78EB),
            values: [1.0, .73, .49, .33, .23, .15, .09, .05, .02, .01, 0],
          ),
          LineSeries(
            label: 'Validation',
            color: Color(0xFFFF584F),
            dashed: true,
            values: [.94, .68, .47, .31, .21, .18, .17, .18, .2, .22, .25],
          ),
        ],
      ),
    ),
    SectionSample(
      number: 27,
      name: 'Donut',
      className: 'DonutSection',
      palette: ipl,
      section: const DonutSection(
        description: 'train, validation and test split',
        sample: true,
        slices: [
          DonutSlice('Training', 70, color: Color(0xFFA4DA0C)),
          DonutSlice('Validation', 15, color: Color(0xFF25BCB8)),
          DonutSlice('Test', 15, color: Color(0xFF5F78EB)),
        ],
      ),
    ),
    SectionSample(
      number: 28,
      name: 'Confusion matrix',
      className: 'MatrixSection',
      palette: ecommerce,
      section: MatrixSection.binary(
        sample: true,
        trueNegative: const MatrixCell(caption: 'true negative', depth: .67),
        falsePositive: const MatrixCell(caption: 'false positive'),
        falseNegative: const MatrixCell(caption: 'false negative', depth: .33),
        truePositive: const MatrixCell(caption: 'true positive', depth: 1),
      ),
    ),
    SectionSample(
      number: 29,
      name: 'Leaderboard',
      className: 'LeaderboardSection',
      palette: sih,
      section: const LeaderboardSection(
        highlight: 0,
        rows: [
          LeaderboardRow(rank: '1', name: '404 Founders (us)', score: '78.33'),
          LeaderboardRow(rank: '2', name: '[Team]', score: '[score]'),
          LeaderboardRow(rank: '3', name: '[Team]', score: '[score]'),
          LeaderboardRow(rank: '4', name: '[Team]', score: '[score]'),
          LeaderboardRow(rank: '5', name: '[Team]', score: '[score]'),
        ],
      ),
    ),
    SectionSample(
      number: 30,
      name: 'Metrics table',
      className: 'TableSection',
      palette: ipl,
      section: const TableSection(
        sample: true,
        columns: [
          MetricColumn('Accuracy', best: BestOf.highest),
          MetricColumn('F1', best: BestOf.highest),
          MetricColumn('Train time', best: BestOf.lowest),
        ],
        rows: [
          MetricRow('Logistic regression', ['0.81', '0.62', '4s']),
          MetricRow('Random forest', ['0.86', '0.68', '41s']),
          MetricRow('XGBoost', ['0.89', '0.71', '28s'], bold: true),
        ],
      ),
    ),
    SectionSample(
      number: 31,
      name: 'Score gauge',
      className: 'GaugeSection',
      palette: sih,
      section: const GaugeSection(
        value: 78.33,
        unit: 'of 100 points',
        headline: 'Highest in the internal round',
        caption: 'Smart India Hackathon 2023',
      ),
    ),
    SectionSample(
      number: 32,
      name: 'Dataset card',
      className: 'DatasetSection',
      palette: ipl,
      section: const DatasetSection(
        name: 'Data Into IPL',
        headline: 'Every IPL season, ball by ball',
        facts: [
          DatasetFact('Rows', '[n]'),
          DatasetFact('Columns', '[n]'),
          DatasetFact.text('Source', '[Kaggle / own]'),
        ],
        features: ['batting team', 'venue', 'players'],
        target: 'powerplay runs',
      ),
    ),
  ];
}
