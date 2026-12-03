import '../sections/media/document_section.dart';
import '../sections/media/image_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// The sections of the Smart India Hackathon 2023 page.
List<ProjectSection> smartIndiaHackathon2023Sections() => const [
  TextSection(
    title: 'Description',
    content: [
      Para(
        'The Smart India Hackathon (SIH) is a nationwide initiative in India aimed at fostering innovation and '
        "solving real-world problems through technology. Launched in 2017 by the Ministry of Education's "
        'Innovation Cell and the All India Council for Technical Education (AICTE), SIH brings together '
        'students, academicians, industry experts, and government officials to collaborate on solving pressing '
        'challenges.',
      ),
    ],
  ),
  DocumentSection(
    title: 'Our Presentation',
    url:
        'https://raw.githubusercontent.com/Nailsonseat/Portfolio_Website/master/lib/pages/projects/smart_india_hackathon_2023/presentation.pdf',
    pages: 4,
    size: '494 KB',
  ),
  DocumentSection(
    title: 'Our Project Report',
    url:
        'https://raw.githubusercontent.com/Nailsonseat/Portfolio_Website/master/lib/pages/projects/smart_india_hackathon_2023/prospective.pdf',
    pages: 8,
    size: '353 KB',
  ),
  TextSection(
    title: 'Hackathon Results',
    content: [
      Para(
        'During the preparations for the internals, we had to present our idea to the experts. And finally we '
        'came in first in the hackathon. I was the one who gave the presentation and our team 404 Founders came '
        'on top with 78.33 points.',
      ),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/smart_india_hackathon_2023/internal_results.jpeg',
    caption: 'Internal Results',
    aspectRatio: 877 / 723,
    natural: true,
  ),
];
