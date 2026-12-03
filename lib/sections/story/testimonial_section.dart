import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../media_placeholder.dart';
import '../project_section.dart';
import 'story_motion.dart';

/// Feedback quote (board 07): what a judge, mentor, client or user said, on a
/// white card with an avatar. Real words only: use the exact words, not a
/// paraphrase. One block of reading width; the card rises and the avatar pops.
///
/// ```dart
/// TestimonialSection(
///   name: 'Jane Doe',
///   role: 'Mentor, Example Labs',
///   quote: 'The cleanest demo of the day.',
///   photo: 'lib/assets/images/project_images/example/jane.jpg', // optional
/// )
/// ```
class TestimonialSection extends ProjectSection {
  const TestimonialSection({
    super.title,
    required this.name,
    required this.role,
    required this.quote,
    this.photo,
    this.initials,
  });

  final String name;

  /// Role and organisation.
  final String role;

  /// The exact words, without quotation marks (they are added).
  final String quote;

  /// Flutter asset path of a portrait. Without it the avatar shows [initials].
  final String? photo;

  /// Letters in the avatar; defaults to the first letters of the first two
  /// words of [name].
  final String? initials;

  @override
  String get kind => 'quote';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_Testimonial(section: this))];

  /// Up to two capital letters from [name], ignoring brackets and symbols.
  static String initialsOf(String name) {
    final words = name.split(RegExp(r'\s+')).map((w) => w.replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), ''));
    return words.where((w) => w.isNotEmpty).take(2).map((w) => w.characters.first.toUpperCase()).join();
  }
}

class _Testimonial extends StatelessWidget {
  const _Testimonial({required this.section});

  final TestimonialSection section;

  @override
  Widget build(BuildContext context) {
    final palette = ProjectColors.of(context);
    final photo = section.photo;
    return VisibleOnce(
      builder: (context, visible) => riseIn(
        visible,
        Semantics(
          container: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: popIn(
                      visible,
                      ClipOval(
                        child: SizedBox.square(
                          dimension: 56,
                          child: photo != null
                              ? SectionImage(asset: photo, label: section.name, cacheWidth: 200)
                              : ColoredBox(
                                  color: palette.soft,
                                  child: Center(
                                    child: Text(
                                      section.initials ?? TestimonialSection.initialsOf(section.name),
                                      style: AppText.display(20, height: 1),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      delay: const Duration(milliseconds: 200),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('“${section.quote}”', style: AppText.body(18, color: AppColors.ink, height: 1.5)),
                        const SizedBox(height: 10),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: section.name,
                                style: AppText.body(14, color: AppColors.ink, weight: 700, height: 1.5),
                              ),
                              TextSpan(text: ' | ${section.role}'),
                            ],
                          ),
                          style: AppText.body(14, height: 1.5),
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
