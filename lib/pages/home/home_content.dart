import 'package:flutter/painting.dart';
import 'package:portfolio_website/constants/project_constants.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/widgets/shapes.dart';

/// Everything the Home page says, in one place.
///
/// Values written as `[like this]` are the placeholders from the design
/// (README: "Values in [brackets] are placeholders"). They are shown as-is
/// until they are filled in here; each one is marked `TODO(aadarsh)`.
abstract final class HomeContent {
  static const String name = 'Aadarsh Verma';

  // Contact.
  static const String email = 'aadarshv3@gmail.com';
  static const String githubUrl = 'https://github.com/Nailsonseat';
  static const String linkedInUrl = 'https://www.linkedin.com/in/aadarsh-verma-7b4339229/';
  // TODO(aadarsh): add the Kaggle profile as a fourth entry in [socials].
  static const List<SocialLink> socials = [
    SocialLink('GitHub', githubUrl),
    SocialLink('LinkedIn', linkedInUrl),
    SocialLink.resume('Resume (PDF)'),
  ];

  /// The note next to the email button. TODO(aadarsh): fill in the number of days.
  static const String replyTime = 'I reply within [N] days';

  // Hero.
  static const String status = 'Now building Edventures';
  static String intro(int projectCount) =>
      'Co-founder and lead engineer at Edventures, where I own the backend, databases and AI architecture. '
      'Before that: $projectCount projects, from a C++ hospital system to national hackathons.';
  static const List<HeroWord> heroWords = [
    HeroWord('backends', AppColors.sky),
    HeroWord('AI systems', AppColors.butter),
    HeroWord('data pipelines', AppColors.aqua),
    HeroWord('Flutter apps', AppColors.blush),
  ];

  // Numbers. TODO(aadarsh): fill in the two [N] values.
  static const String hackathonCount = '[N]';
  static const String yearsCoding = '[N]+';

  // Technologies on the moving strip: name and dot colour. Dots alternate
  // between circles and squares.
  static const List<(String, Color)> tech = [
    ('Flutter', AppColors.indigo),
    ('Dart', AppColors.teal),
    ('Python', AppColors.amber),
    ('TensorFlow', AppColors.coral),
    ('scikit-learn', AppColors.mint),
    ('XGBoost', AppColors.lilacStrong),
    ('Pandas', Color(0xFF05B2F4)),
    ('Flask', AppColors.ink),
    ('Node.js', Color(0xFFA4DA0C)),
    ('Vue', AppColors.mint),
    ('MongoDB', AppColors.live),
    ('MySQL', Color(0xFF4075E6)),
    ('Redis', Color(0xFFD14A3D)),
    ('Celery', Color(0xFF82D0A7)),
    ('Firebase', AppColors.amber),
    ('Bloc', Color(0xFF5F78EB)),
    ('C++', Color(0xFF7677D2)),
  ];

  // Selected work. Colours, images and page paths come from all_projects.dart.
  static final FeaturedProject featured = FeaturedProject(
    projectTitle: ProjectNames.tarklo,
    title: 'Tarklo',
    category: 'Development | featured',
    glyph: ShapeKind.tile,
    blurb:
        'One classroom for teachers and students. Zuro takes the paperwork off teachers; Pilo helps students '
        'reason it out.',
    note: 'My most ambitious build',
    stack: const ['Flutter', 'Go', 'Python', 'Gemini'],
  );

  static final List<GridProject> work = [
    GridProject(
      projectTitle: ProjectNames.googleGenAiExchange,
      title: 'Gen AI Exchange',
      category: 'Hackathon',
      glyph: ShapeKind.triangle,
      blurb: 'Three months with Google, MeitY Startup Hub and Startup India, using AI on real business problems.',
      // TODO(aadarsh): fill in the stack.
      stack: '[Stack]',
      bannerFit: BoxFit.fitWidth,
    ),
    GridProject(
      projectTitle: ProjectNames.vaulto,
      title: 'Vaulto',
      category: 'Development',
      glyph: ShapeKind.tile,
      blurb: 'A vault for passwords, cards and notes. RSA wraps the keys, symmetric encryption guards the data.',
      stack: 'Flutter | Firebase | Bloc',
    ),
    GridProject(
      projectTitle: ProjectNames.shellAIHackathon,
      title: 'Shell AI Hackathon',
      category: 'Machine learning | Hackathon',
      glyph: ShapeKind.circle,
      blurb: 'Digital and AI solutions for sustainable, affordable energy.',
      stack: 'scikit-learn | TensorFlow',
    ),
  ];

  // Journey, newest first. TODO(aadarsh): fill in the [Year] values.
  static const List<JourneyStop> journey = [
    JourneyStop(
      when: '[Year] - now',
      title: 'Co-founder and lead engineer, Edventures',
      text: 'I own the backend, databases and AI architecture behind an AI coach for first-time founders.',
      kind: ShapeKind.circle,
      color: AppColors.coral,
    ),
    JourneyStop(
      when: '[Years]',
      title: 'National hackathons',
      text: 'Google Gen AI Exchange, ONDC Build for Bharat, Shell AI and Samsung Solve for Tomorrow.',
      kind: ShapeKind.tile,
      color: AppColors.indigo,
    ),
    JourneyStop(
      when: '2023',
      title: 'Smart India Hackathon',
      text: 'I presented for team 404 Founders. We topped the internal round with 78.33 points.',
      kind: ShapeKind.triangle,
      color: AppColors.live,
    ),
    JourneyStop(
      when: '[Year]',
      title: 'First line of code',
      text: 'C++ in 10th grade. The first project was a snake game that only redraws what changed.',
      kind: ShapeKind.quarter,
      color: AppColors.amber,
    ),
  ];

  // About.
  static const List<String> aboutParagraphs = [
    'I wrote my first line of C++ in 10th grade and never really left the keyboard. Machine learning pulled me in '
        'next: I implemented the classic algorithms from scratch before I let myself touch a library.',
    'Hackathons taught me to ship under pressure. Edventures is where it comes together: I build the systems behind '
        'an AI coach for founders who have never had one.',
  ];
  static const String photoCaption = 'Lucknow | [year]'; // TODO(aadarsh): fill in the year.
  static const List<AboutFact> aboutFacts = [
    AboutFact('Based in', 'Lucknow, India', AppColors.blush),
    AboutFact('Studying', 'BS Data Science and Applications, IIT Madras', AppColors.sky),
    AboutFact('Learning now', '[Topic]', Color(0xFFE9F6C7)), // TODO(aadarsh): fill in the topic.
  ];
}

class HeroWord {
  const HeroWord(this.text, this.color);

  final String text;
  final Color color;
}

class SocialLink {
  const SocialLink(this.name, this.url) : isResume = false;

  /// A row that opens the resume chooser instead of a web page.
  const SocialLink.resume(this.name) : url = null, isResume = true;

  final String name;
  final String? url;
  final bool isResume;
}

class FeaturedProject {
  const FeaturedProject({
    required this.projectTitle,
    required this.title,
    required this.category,
    required this.glyph,
    required this.blurb,
    required this.note,
    required this.stack,
  });

  /// Title in `all_projects.dart`, used to look up colours, banner and page.
  final String projectTitle;

  /// Heading shown on the card.
  final String title;
  final String category;
  final ShapeKind glyph;
  final String blurb;

  /// The one tag note allowed on this card.
  final String note;
  final List<String> stack;
}

class GridProject {
  const GridProject({
    required this.projectTitle,
    required this.title,
    required this.category,
    required this.glyph,
    required this.blurb,
    required this.stack,
    this.bannerFit = BoxFit.cover,
  });

  /// Title in `all_projects.dart`, used to look up colours, banner and page.
  final String projectTitle;

  /// Heading shown on the card.
  final String title;
  final String category;
  final ShapeKind glyph;
  final String blurb;
  final String stack;

  /// How the banner fills the card's screenshot frame. Wordmark banners use
  /// [BoxFit.fitWidth] so the title is not cut off at the sides.
  final BoxFit bannerFit;
}

class JourneyStop {
  const JourneyStop({
    required this.when,
    required this.title,
    required this.text,
    required this.kind,
    required this.color,
  });

  final String when;
  final String title;
  final String text;
  final ShapeKind kind;
  final Color color;
}

class AboutFact {
  const AboutFact(this.label, this.value, this.color);

  final String label;
  final String value;
  final Color color;
}
