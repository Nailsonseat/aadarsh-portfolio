import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// The portfolio website's page: the description.
List<ProjectSection> portfolioWebsiteSections() => [
  const TextSection(
    title: 'Description',
    content: [
      SubHeading('Welcome to My Portfolio Website'),
      Para(
        "You've landed on my portfolio website, a showcase of my journey in the world of software development and "
        'machine learning. This website is designed and developed using Dart over the Flutter framework, this '
        'platform is a reflection of my skills, projects, and accomplishments.Thank you for visiting my portfolio '
        'website. As you navigate through my projects and achievements, with this website I hope to demonstrate my '
        'dedication to lifelong learning and passion for technology. Feel free to reach out, explore, and connect '
        'with me.',
      ),
    ],
  ),
];
