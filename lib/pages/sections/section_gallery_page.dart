import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../sections/data/data_samples.dart';
import '../../sections/eng/eng_samples.dart';
import '../../sections/media/device_samples.dart';
import '../../sections/media/media_samples.dart';
import '../../sections/project_section.dart';
import '../../sections/section_sample.dart';
import '../../sections/story/story_samples.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/auto_fit_grid.dart';
import '../../widgets/page_wrap.dart';

/// Every project page section with its sample content, as on the boards in
/// design/03-sections. Only reachable in debug builds, or in a release build
/// made with `--dart-define=SECTION_GALLERY=true`: it is a development aid,
/// not part of the site.
class SectionGalleryPage extends StatelessWidget {
  const SectionGalleryPage({super.key});

  /// Whether the gallery route exists in this build.
  static const bool enabled = bool.fromEnvironment('SECTION_GALLERY') || !bool.fromEnvironment('dart.vm.product');

  static List<SectionSample> samples() =>
      [...storySamples(), ...mediaSamples(), ...mediaExtraSamples(), ...dataSamples(), ...engSamples()]
        ..sort((a, b) => a.number.compareTo(b.number));

  @override
  Widget build(BuildContext context) {
    final samples = SectionGalleryPage.samples();
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: DefaultTextStyle(
        style: AppText.body(16),
        child: SingleChildScrollView(
          child: PageWrap(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Section gallery | ${samples.length} types', style: AppText.mono(13)),
                const SizedBox(height: 8),
                Text('Project page sections', style: AppText.display(56)),
                const SizedBox(height: 32),
                AutoFitGrid(
                  minCellWidth: 520,
                  gap: 24,
                  fill: true,
                  children: [for (final sample in samples) _SampleCard(sample: sample)],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SampleCard extends StatelessWidget {
  const _SampleCard({required this.sample});

  final SectionSample sample;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(sample.number.toString().padLeft(2, '0'), style: AppText.mono(13, color: AppColors.note)),
                const SizedBox(width: 12),
                Expanded(child: Text(sample.name, style: AppText.display(26))),
                Text(sample.className, style: AppText.mono(12)),
              ],
            ),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: ProjectColors(
                  palette: sample.palette,
                  child: Builder(
                    builder: (context) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 24,
                      children: [for (final block in sample.section.blocks(context)) block.child],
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
}
