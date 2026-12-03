import 'package:flutter/painting.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:portfolio_website/constants/project_constants.dart';
import 'package:portfolio_website/constants/project_kind.dart';
import 'package:portfolio_website/sections/media/document_section.dart';
import 'package:portfolio_website/sections/html_section.dart';
import 'package:portfolio_website/sections/project_section.dart';
import 'package:portfolio_website/sections/media/video_section.dart';

/// One labelled value in the strip under a project's title ("Role", "Stack").
typedef ProjectFact = ({String label, String value});

class Project {
  Project({
    required this.title,
    this.shortTitle,
    this.name,
    required this.kinds,
    required this.blurb,
    required this.stack,
    this.tagline,
    this.year,
    this.facts,
    required this.image,
    this.bannerFit = BoxFit.cover,
    required this.source,
    required this.pagePath,
    required this.briefDescription,
    required this.backgroundShapeColor,
    required this.foregroundShapeColor,
    required this.sections,
  });

  final String title;

  /// Compact name for chips and tight labels; falls back to [title].
  final String? shortTitle;

  /// The name as shown on cards and pages, when it should differ from [title]
  /// (which is also the lookup key): see [displayName].
  final String? name;

  /// What kind of work it was; the first one is its label on cards.
  final List<ProjectKind> kinds;

  /// One or two sentences for cards and lists.
  final String blurb;

  /// Main technologies, separated by " | ". `[Stack]` until it is filled in.
  final String stack;

  /// The line under the title on the project page, when it should differ from
  /// [blurb].
  final String? tagline;

  /// Year shown next to the kind on the project page, when known.
  final String? year;

  /// The strip under the title. Defaults to role, stack and duration, see
  /// [heroFacts].
  final List<ProjectFact>? facts;

  /// Banner picture.
  final String image;

  /// How the banner fills its frame on cards. Wordmark banners use
  /// [BoxFit.contain] so no letter is cut off.
  final BoxFit bannerFit;

  /// Repository link; empty when the code is not public.
  final String source;
  final String pagePath;

  /// The long description from the old site, used as the page text when a
  /// project has no sections yet.
  final String briefDescription;

  /// The project's soft colour.
  final Color backgroundShapeColor;

  /// The project's strong colour.
  final Color foregroundShapeColor;
  final List<ProjectSection> sections;

  String get chipTitle => shortTitle ?? title;

  /// The name shown on cards and pages: [name], or [title] without a "Google - "
  /// style prefix dash.
  String get displayName => name ?? title.replaceAll(' - ', ' ');

  /// Last part of [pagePath] ("Gen_AI_Exchange"), the route name of the page.
  String get slug => pagePath.split('/').last;

  /// Position in [projects], from 1.
  int get number => projects.indexOf(this) + 1;

  String get tagLine => tagline ?? blurb;

  /// "Hackathon | 2023", or just the kind when the year is not known.
  String get kindLabel => [kinds.map((k) => k.label).join(' | '), ?year].join(' | ');

  // TODO(aadarsh): fill in role and duration for each project (the design
  // shows them as [Role] and [Duration] until then).
  List<ProjectFact> get heroFacts =>
      facts ??
      [(label: 'Role', value: '[Role]'), (label: 'Stack', value: stack), (label: 'Duration', value: '[Duration]')];

  ProjectPalette get palette => ProjectPalette(soft: backgroundShapeColor, strong: foregroundShapeColor);
}

Project getProject(String title) {
  for (Project project in projects) {
    if (project.title == title) {
      return project;
    }
  }
  return projects[0];
}

/// The project whose route name is [slug], or null.
Project? projectBySlug(String slug) {
  for (final project in projects) {
    if (project.slug == slug) return project;
  }
  return null;
}

List<Project> projects = [
  Project(
    title: ProjectNames.googleGenAiExchange,
    kinds: [ProjectKind.hackathon],
    blurb: 'A 3-month Google hackathon with MeitY Startup Hub and Startup India: AI for real business problems.',
    stack: '[Stack]',
    shortTitle: 'Gen AI Exchange',
    image: 'lib/assets/images/project_banners/gen_ai_exchange.jpg',
    bannerFit: BoxFit.contain,
    source: '',
    pagePath: '/work/Gen_AI_Exchange',
    briefDescription:
        'Gen AI Exchange Hackathon by Google, supported by MEITY Startup Hub and Startup India is a 3 month long hackathon which aims to harness the power of AI to unlock real-world business and societal opportunities. This hackathon endeavors to unlock the collective potential of over 13 million developers and leverage the unparalleled capabilities of AI to unlock large-scale business opportunities in India.',
    backgroundShapeColor: HexColor('#f2e3dc'),
    foregroundShapeColor: HexColor('#d14a3d'),
    sections: [],
  ),
  Project(
    title: ProjectNames.ondcBuildForBharat,
    kinds: [ProjectKind.hackathon],
    blurb: 'Digitising product catalogues so small sellers can list on ONDC with less effort.',
    stack: '[Stack]',
    shortTitle: 'ONDC',
    image: 'lib/assets/images/project_banners/ondc.png',
    source: "https://github.com/HareNTortoise/ONDC-Build-For-Bharat",
    pagePath: '/work/ONDC_Build_For_Bharat',
    briefDescription:
        """The challenge is to develop innovative solutions that leverage cutting-edge technologies to seamlessly digitalize and enhance product catalogs, offering a user-friendly experience for sellers and seller apps.""",
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/ondc_build_for_bharat/description.html"),
      HtmlSection(title: "Conditions", bodyPath: "lib/pages/projects/ondc_build_for_bharat/conditions.html"),
      HtmlSection(title: "Team", bodyPath: "lib/pages/projects/ondc_build_for_bharat/team.html"),
      HtmlSection(title: "Project", bodyPath: "lib/pages/projects/ondc_build_for_bharat/project.html"),
      HtmlSection(title: "Conclusion", bodyPath: "lib/pages/projects/ondc_build_for_bharat/conclusion.html"),
      HtmlSection(title: "Results", bodyPath: "lib/pages/projects/ondc_build_for_bharat/results.html"),
      VideoSection(title: "Prototype Demo", videoLink: 'https://youtu.be/BMog5sdsCuQ'),
    ],
    foregroundShapeColor: HexColor('#8f9fef'),
    backgroundShapeColor: HexColor('#e9f4ff'),
  ),
  Project(
    title: ProjectNames.samsungSolveForTomorrow,
    name: 'Samsung Solve for Tomorrow',
    kinds: [ProjectKind.hackathon],
    blurb: 'A national STEM competition for solving real problems in your own community.',
    stack: '[Stack]',
    shortTitle: 'Samsung SFT',
    image: 'lib/assets/images/project_banners/samsung_solve_for_tomorrow.jpg',
    bannerFit: BoxFit.contain,
    source: '',
    pagePath: '/work/Samsung_Solve_For_Tomorrow',
    briefDescription:
        'Samsung Solve for Tomorrow is a national competition that encourages students to apply STEM(Science, Technology, Engineering, and Math) skills to address real-world issues in their communities. Open to public school students aged 14-17 and college students aged 17-22, the program provides an opportunity to develop innovative solutions to societal challenges.',
    backgroundShapeColor: HexColor('#ffad99'),
    foregroundShapeColor: HexColor('#f55138'),
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/samsung_solve_for_tomorrow/description.html"),
      HtmlSection(title: "Journey", bodyPath: "lib/pages/projects/samsung_solve_for_tomorrow/journey.html"),
      HtmlSection(title: "Next Step", bodyPath: "lib/pages/projects/samsung_solve_for_tomorrow/next_step.html"),
    ],
  ),
  Project(
    title: ProjectNames.smartIndiaHackathon2023,
    kinds: [ProjectKind.hackathon],
    blurb: 'Team 404 Founders topped the internal round with 78.33 points. I gave the pitch.',
    stack: '[Stack]',
    shortTitle: 'SIH 2023',
    year: '2023',
    tagline:
        "A nationwide hackathon run by the Ministry of Education's Innovation Cell and AICTE. Our team, 404 Founders, topped the internal round.",
    // TODO(aadarsh): fill in the [role] and [Duration] placeholders.
    facts: [
      (label: 'Role', value: 'Presenter, [role]'),
      (label: 'Team', value: '404 Founders'),
      (label: 'Result', value: '1st, internal round'),
      (label: 'Stack', value: '[Stack]'),
      (label: 'Duration', value: '[Duration]'),
    ],
    image: 'lib/assets/images/project_banners/smart_india_hackathon_2023.png',
    bannerFit: BoxFit.contain,
    source: '',
    pagePath: '/work/Smart_India_Hackathon_2023',
    briefDescription:
        "The Smart India Hackathon (SIH) is a nationwide initiative in India aimed at fostering innovation and solving real-world problems through technology. Launched in 2017 by the Ministry of Education's Innovation Cell and the All India Council for Technical Education (AICTE), SIH brings together students, academicians, industry experts, and government officials to collaborate on solving pressing challenges.",
    backgroundShapeColor: HexColor('#80ffb1'),
    foregroundShapeColor: HexColor('#00ba48'),
    sections: [
      HtmlSection(title: "Description", bodyPath: 'lib/pages/projects/smart_india_hackathon_2023/description.html'),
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
      HtmlSection(title: "Hackathon Results", bodyPath: 'lib/pages/projects/smart_india_hackathon_2023/internals.html'),
    ],
  ),
  Project(
    title: ProjectNames.fossOverflow,
    kinds: [ProjectKind.development],
    blurb: 'One app for the day-to-day needs of students and faculty at IIT Bhilai.',
    stack: 'Flutter | Node.js | MongoDB',
    image: 'lib/assets/images/project_banners/foss_overflow.png',
    bannerFit: BoxFit.contain,
    source: "https://github.com/OpenLake/Smart-Insti-App",
    pagePath: '/work/Foss_Overflow',
    briefDescription:
        "This app aims to solve the day-to-day problems that students and faculty face in IIT Bhilai and aims to consolidate a lot of useful applications into single app. This could include features like Time Table, Classroom Vacancy, Lost and Found, Chatrooms on various topics like Internet Issues. It could also have a broadcast feature which would be very useful in emergency situations.",
    sections: [
      HtmlSection(title: "Description", bodyPath: 'lib/pages/projects/foss_overflow/description.html'),
      HtmlSection(title: "Mentors", bodyPath: 'lib/pages/projects/foss_overflow/mentors.html'),
      HtmlSection(title: "Tech Stack", bodyPath: 'lib/pages/projects/foss_overflow/techstack.html'),
      HtmlSection(title: "Authentication", bodyPath: 'lib/pages/projects/foss_overflow/authentication.html'),
      HtmlSection(title: "Database and Storage", bodyPath: 'lib/pages/projects/foss_overflow/database_storage.html'),
      HtmlSection(title: "Admin Role", bodyPath: 'lib/pages/projects/foss_overflow/admin.html'),
      HtmlSection(title: "User Features", bodyPath: 'lib/pages/projects/foss_overflow/features.html'),
      HtmlSection(title: "Conclusion", bodyPath: 'lib/pages/projects/foss_overflow/conclusion.html'),
    ],
    foregroundShapeColor: HexColor('#4075e6'),
    backgroundShapeColor: HexColor('#c3dbf7'),
  ),
  Project(
    title: ProjectNames.shellAIHackathon,
    kinds: [ProjectKind.machineLearning, ProjectKind.hackathon],
    blurb: 'Digital and AI solutions for sustainable, affordable energy.',
    stack: 'scikit-learn | TensorFlow',
    shortTitle: 'Shell AI',
    image: 'lib/assets/images/project_banners/shell.jpg',
    source: 'https://github.com/Nailsonseat/Shell_AI_Hackathon',
    pagePath: '/work/Shell_AI_Hackathon',
    briefDescription:
        'Shell.ai Hackathon for Sustainable and Affordable Energy, a platform that brings together brilliant minds passionate about digital solutions and AI, to tackle real energy challenges and help build a lower-carbon world.',
    backgroundShapeColor: HexColor('#ffe98c'),
    foregroundShapeColor: HexColor('#ff584f'),
    sections: [
      HtmlSection(title: "Description", bodyPath: 'lib/pages/projects/shell_ai_hackathon/description.html'),
      HtmlSection(title: "Tech Stack", bodyPath: 'lib/pages/projects/shell_ai_hackathon/techstack.html'),
      HtmlSection(title: "Project", bodyPath: 'lib/pages/projects/shell_ai_hackathon/project.html'),
      HtmlSection(title: "Results", bodyPath: 'lib/pages/projects/shell_ai_hackathon/results.html'),
    ],
  ),
  Project(
    title: ProjectNames.vaulto,
    kinds: [ProjectKind.development],
    blurb: 'Passwords, cards and notes behind RSA-wrapped keys and symmetric encryption.',
    stack: 'Flutter | Firebase | Bloc',
    image: 'lib/assets/images/project_banners/vaulto.png',
    source: 'https://github.com/Nailsonseat/Vaulto',
    pagePath: '/work/Vaulto',
    briefDescription:
        'A safe place to store all your passwords, cards, notes, etc. This app is packed with all the security features like Asymmetric RSA algorithm for passwords encryption sandwiched with symmetric algorithm for an extra layer of security alongwith the traditional hashing algorithm and finally the cherry on the top biometric authentication!!!',
    backgroundShapeColor: HexColor('#e0e0e0'),
    foregroundShapeColor: HexColor('#212121'),
    sections: [
      HtmlSection(title: "Description", bodyPath: 'lib/pages/projects/vaulto/description.html'),
      HtmlSection(title: "Tech Stack", bodyPath: 'lib/pages/projects/vaulto/techstack.html'),
      HtmlSection(title: "Security", bodyPath: 'lib/pages/projects/vaulto/security.html'),
      HtmlSection(title: "Workflow", bodyPath: 'lib/pages/projects/vaulto/workflow.html'),
    ],
  ),
  Project(
    title: ProjectNames.groceryMandi,
    kinds: [ProjectKind.development],
    blurb: 'A grocery marketplace with admin, seller and buyer roles.',
    stack: 'Flask | Jinja | MySQL',
    image: 'lib/assets/images/project_banners/grocery_mandi.png',
    source: 'https://github.com/Nailsonseat/Grocery-Mandi',
    pagePath: '/work/Grocery_Mandi',
    briefDescription:
        'The project is a grocery shopping website called Grocery Mandi, where there are three roles that can uses the platform admin, seller and buyer. An all in one platform for all your grocery needs.',
    backgroundShapeColor: HexColor('#9effdd'),
    foregroundShapeColor: HexColor('#00c781'),
    sections: [
      HtmlSection(title: "Description", bodyPath: 'lib/pages/projects/grocery_mandi/description.html'),
      HtmlSection(title: "Tech Stack", bodyPath: 'lib/pages/projects/grocery_mandi/techstack.html'),
      VideoSection(title: "Demo Video", videoLink: 'https://youtu.be/fScVpIC1Yys'),
    ],
  ),
  Project(
    title: ProjectNames.trance,
    kinds: [ProjectKind.development],
    blurb: 'Music streaming with admin, creator and listener roles.',
    stack: 'Vue | Redis | Celery',
    image: 'lib/assets/images/project_banners/trance.png',
    source: 'https://github.com/Nailsonseat/Trance',
    pagePath: '/work/Trance',
    briefDescription:
        'The project is a music streaming website called Trance, where there are three roles that can uses the platform admin, creator and user. The admin has authority to watch all statistics, and remove and delete any song or album. The creator can add new songs and albums and listen to songs. The user role has minimal features where they can only listen to songs. Also comes with features such as filters, reporting, rating songs and search them.',
    backgroundShapeColor: HexColor('#bdbeff'),
    foregroundShapeColor: HexColor('#5c5ffa'),
    sections: [
      HtmlSection(title: "Description", bodyPath: 'lib/pages/projects/trance/description.html'),
      HtmlSection(title: "Tech Stack", bodyPath: 'lib/pages/projects/trance/techstack.html'),
      HtmlSection(title: "Website", bodyPath: 'lib/pages/projects/trance/website.html'),
      VideoSection(title: "Demo Video", videoLink: 'https://youtu.be/vqNatIsuscQ'),
    ],
  ),
  Project(
    title: ProjectNames.businessDataManagement,
    kinds: [ProjectKind.machineLearning],
    blurb: 'Capstone: primary data from a real business, analysed into recommendations.',
    stack: '[Stack]',
    shortTitle: 'BDM',
    image: 'lib/assets/images/project_banners/business_data_management.jpg',
    source: '',
    pagePath: '/work/Business_Data_Management',
    briefDescription:
        'BDM Capstone Project is an independent research project where the student is expected to reach out to a business firm, identify the problems they face, collect primary data pertaining to it, clean the data, analyze it, and provide valuable insights to the decision maker(s).',
    backgroundShapeColor: HexColor('#90C0F0'),
    foregroundShapeColor: HexColor('#012E46'),
    sections: [
      HtmlSection(title: "Description", bodyPath: 'lib/pages/projects/business_data_management/description.html'),
      DocumentSection(
        title: 'Proposal',
        url:
            'https://raw.githubusercontent.com/Nailsonseat/Portfolio_Website/master/lib/pages/projects/business_data_management/proposal.pdf',
        pages: 6,
        size: '486 KB',
      ),
      DocumentSection(
        title: 'Interim Report',
        url:
            'https://raw.githubusercontent.com/Nailsonseat/Portfolio_Website/master/lib/pages/projects/business_data_management/mid_report.pdf',
        pages: 9,
        size: '524 KB',
      ),
      DocumentSection(
        title: 'Final Report',
        url:
            'https://raw.githubusercontent.com/Nailsonseat/Portfolio_Website/master/lib/pages/projects/business_data_management/final_submission.pdf',
        pages: 18,
        size: '796 KB',
      ),
      DocumentSection(
        title: 'Presentation',
        url:
            'https://raw.githubusercontent.com/Nailsonseat/Portfolio_Website/master/lib/pages/projects/business_data_management/presentation.pdf',
        pages: 9,
        size: '957 KB',
      ),
    ],
  ),
  Project(
    title: ProjectNames.acharyaSetu,
    kinds: [ProjectKind.development],
    blurb: 'Takes admin work off teachers, who spend only 19% of their time teaching.',
    stack: 'Flutter | Firebase',
    image: 'lib/assets/images/project_banners/acharya_setu.jpg',
    source: "https://github.com/Nailsonseat/Acharya_Setu",
    pagePath: '/work/Acharya_Setu',
    briefDescription:
        "My most ambitious project ever, This app aims to reduce a teacher's time in non teaching activities, since only 19% of a teachers time is actually sent on teaching. The app provides a huge set of features to manipulate and create questions at the click of a button.",
    sections: [
      HtmlSection(title: "Description", bodyPath: 'lib/pages/projects/acharya_setu/description.html'),
      HtmlSection(title: "Techstack", bodyPath: 'lib/pages/projects/acharya_setu/techstack.html'),
      HtmlSection(title: "Features", bodyPath: 'lib/pages/projects/acharya_setu/features.html'),
      HtmlSection(title: "Progress", bodyPath: 'lib/pages/projects/acharya_setu/progress.html'),
    ],
    foregroundShapeColor: HexColor('#b388ff'),
    backgroundShapeColor: HexColor('#ebddff'),
  ),
  Project(
    title: ProjectNames.portfolioWebsite,
    kinds: [ProjectKind.development],
    blurb: 'This site. Every project, explained in a way that is easy to digest.',
    stack: 'Flutter | Bloc',
    shortTitle: 'Portfolio',
    image: 'lib/assets/images/project_banners/portfolio.png',
    source: "https://github.com/Nailsonseat/Portfolio_Website",
    pagePath: '/work/Portfolio_Website',
    briefDescription:
        "A website to showcase myself, my work and progress in a beautiful website, with easy to digest descriptions of each and every one of my project. ",
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/portfolio_website/description.html"),
      HtmlSection(title: "Under Construction...", bodyPath: "lib/pages/templates/under_construction_template.html"),
    ],
    foregroundShapeColor: HexColor('#fe7866'),
    backgroundShapeColor: HexColor('#ffdad7'),
  ),
  Project(
    title: ProjectNames.hospitalManagementUtility,
    kinds: [ProjectKind.development],
    blurb: 'Patient records and 30-minute appointments that never overlap, in pure C++.',
    stack: 'C++',
    shortTitle: 'Hospital Mgmt',
    image: 'lib/assets/images/project_banners/hospital_management_utility.png',
    source: "https://github.com/Nailsonseat/Hospital-Management-Utility",
    pagePath: '/work/Hospital_Management_Utility',
    briefDescription:
        "A hospital management software fully implemented in C++ that keeps records of patients and assigns them a appointment time, with 30 minutes of gaps with no overlapping of appointments. This also comes with a search engine with filters to find patients. ",
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/hospital_management_utility/description.html"),
      HtmlSection(title: "Under Construction...", bodyPath: "lib/pages/templates/under_construction_template.html"),
    ],
    foregroundShapeColor: HexColor('#05b2f4'),
    backgroundShapeColor: HexColor('#d8efff'),
  ),
  Project(
    title: ProjectNames.ecommerceShoppersBehaviourAndUnderstanding,
    name: "E-commerce Shopper's Behaviour",
    kinds: [ProjectKind.machineLearning],
    blurb: 'My first Kaggle competition: predicting purchases from browsing behaviour.',
    stack: 'scikit-learn | XGBoost',
    shortTitle: 'E-commerce',
    image: 'lib/assets/images/project_banners/e_commerce_behaviour_understanding.png',
    source: "https://github.com/Nailsonseat/E-commerce-Shopper-s-Behaviour-Understanding",
    pagePath: '/work/Ecommerce_Shoppers_Behaviour_and_Understanding',
    briefDescription:
        "My first Kaggle competition. This model predicts whether a person is going to buy a product based on a variety of factors ranging from time spent on product's page to current season to user's device info and bounce and exit rates. ",
    sections: [
      HtmlSection(
        title: "Description",
        bodyPath: "lib/pages/projects/ecommerce_shoppers_behaviour_and_understanding/description.html",
      ),
      HtmlSection(
        title: "Techstack",
        bodyPath: "lib/pages/projects/ecommerce_shoppers_behaviour_and_understanding/techstack.html",
      ),
      HtmlSection(
        title: "Classifiers Used",
        bodyPath: "lib/pages/projects/ecommerce_shoppers_behaviour_and_understanding/models.html",
      ),
      HtmlSection(
        title: "Results",
        bodyPath: "lib/pages/projects/ecommerce_shoppers_behaviour_and_understanding/results.html",
      ),
    ],
    foregroundShapeColor: HexColor('#25bcb8'),
    backgroundShapeColor: HexColor('#d7eff1'),
  ),
  Project(
    title: ProjectNames.dataIntoIPL,
    kinds: [ProjectKind.machineLearning],
    blurb: 'Predicts powerplay runs from every IPL season of player and match data.',
    stack: '[Stack]',
    image: 'lib/assets/images/project_banners/data_in_ipl.png',
    source: "https://github.com/Nailsonseat/Data_into_IPL",
    pagePath: '/work/Data_Into_IPL',
    briefDescription:
        "This model predicts how much runs a team will score in the first 6 overs (also called power play). It uses data of players, their teams and the matches won by them, ever since the IPL started in 2008. ",
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/data_into_ipl/description.html"),
      HtmlSection(title: "Dataset", bodyPath: "lib/pages/projects/data_into_ipl/dataset.html"),
      HtmlSection(title: "Project", bodyPath: "lib/pages/projects/data_into_ipl/project.html"),
      HtmlSection(title: "Results", bodyPath: "lib/pages/projects/data_into_ipl/results.html"),
    ],
    foregroundShapeColor: HexColor('#a4da0c'),
    backgroundShapeColor: HexColor('#e9f6c7'),
  ),
  Project(
    title: ProjectNames.kastor,
    kinds: [ProjectKind.development],
    blurb: 'Trivago for games: scrapes prices across stores to find the best deal.',
    stack: '[Stack]',
    image: 'lib/assets/images/project_banners/kastor.png',
    source: "https://github.com/Nailsonseat/Kastor",
    pagePath: '/work/Kastor',
    briefDescription:
        "This is a Website that is supposed to fetch game prices from different platforms using web scraping and give you the best deal. Just like Trivago but for Games! ",
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/kastor/description.html"),
      HtmlSection(title: "Under Construction...", bodyPath: "lib/pages/templates/under_construction_template.html"),
    ],
    foregroundShapeColor: HexColor('#c17851'),
    backgroundShapeColor: HexColor('#f2e3dc'),
  ),
  Project(
    title: ProjectNames.classicSnake,
    name: 'Classic Snake, focused FPS',
    kinds: [ProjectKind.development],
    blurb: 'My first project. A snake game that only redraws the cells that changed.',
    stack: 'C++',
    shortTitle: 'Classic Snake',
    image: 'lib/assets/images/project_banners/snake.png',
    source: "https://github.com/Nailsonseat/Classic-Snake-By-2D-Focused-Frames-per-second",
    pagePath: '/work/Classic_Snake_FFPS',
    briefDescription:
        "My first ever project! The classic snake game with a twist! It only updates the screen where data is updated. It records high score and saves it along with the options for snake customization as well!",
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/classic_snake_ffps/description.html"),
      HtmlSection(title: "Tech Stack", bodyPath: "lib/pages/projects/classic_snake_ffps/techstack.html"),
      HtmlSection(title: "The Game", bodyPath: "lib/pages/projects/classic_snake_ffps/game.html"),
      HtmlSection(title: "Conclusion", bodyPath: "lib/pages/projects/classic_snake_ffps/conclusion.html"),
    ],
    foregroundShapeColor: HexColor('#82d0a7'),
    backgroundShapeColor: HexColor('#e7f6ee'),
  ),
  Project(
    title: ProjectNames.machineLearning,
    kinds: [ProjectKind.machineLearning],
    blurb: 'Classic algorithms implemented from scratch, no ML libraries allowed.',
    stack: 'Python | NumPy',
    image: 'lib/assets/images/project_banners/machine_learning.png',
    source: "https://github.com/Nailsonseat/Machine-Learning",
    pagePath: '/work/Machine_Learning',
    briefDescription:
        "This projects has my entire machine learning journey where I hard code and implement various machine learning algorithms from scratch without using any machine learning library. ",
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/machine_learning/description.html"),
      HtmlSection(title: "Under Construction...", bodyPath: "lib/pages/templates/under_construction_template.html"),
    ],
    foregroundShapeColor: HexColor('#8f9fef'),
    backgroundShapeColor: HexColor('#e9f4ff'),
  ),
  Project(
    title: ProjectNames.letsTalkk,
    kinds: [ProjectKind.development],
    blurb: 'Discord features with the easy navigation of a WhatsApp-style chat.',
    stack: '[Stack]',
    image: 'lib/assets/images/project_banners/messaging.png',
    source: "https://github.com/Nailsonseat/LetsTalkk",
    pagePath: '/work/LetsTalkk',
    briefDescription:
        "A unique fusion of a chat app between whatsapp and discord that provides features like discord but with the easy to navigate UI of whatsapp like realtime chat apps.",
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/letstalkk/description.html"),
      HtmlSection(title: "Under Construction...", bodyPath: "lib/pages/templates/under_construction_template.html"),
    ],
    foregroundShapeColor: HexColor('#5f78eb'),
    backgroundShapeColor: HexColor('#eceffe'),
  ),
  Project(
    title: ProjectNames.yoshopWebScraper,
    kinds: [ProjectKind.development],
    blurb: 'Counts products per category with Beautiful Soup and Selenium.',
    stack: 'Python | Selenium',
    shortTitle: 'Yoshop',
    image: 'lib/assets/images/project_banners/yoshop_scraper.png',
    source: "https://github.com/Nailsonseat/Yoshop-Web-Scraper",
    pagePath: '/work/Yoshop_Web_Scraper',
    briefDescription:
        "A web scraping project which scraps number of products category wise. It scrapes using Beautiful Soup and Selenium like libraries.",
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/yoshop_web_scraper/description.html"),
      HtmlSection(title: "Under Construction...", bodyPath: "lib/pages/templates/under_construction_template.html"),
    ],
    foregroundShapeColor: HexColor('#7677d2'),
    backgroundShapeColor: HexColor('#e2f8fd'),
  ),
  Project(
    title: ProjectNames.holomorphicBot,
    kinds: [ProjectKind.development],
    blurb: 'A three-wheeled holonomic bot that moves its limbs in any direction.',
    stack: '[Stack]',
    image: 'lib/assets/images/project_banners/hola_bot.png',
    source: "https://github.com/Nailsonseat/Hola_bot",
    pagePath: '/work/Hola_bot',
    briefDescription: "A tri-wheeler holomorphic bot that is able to traverse and move its limbs in all directions.",
    sections: [
      HtmlSection(title: "Description", bodyPath: "lib/pages/projects/holomorphic_bot/description.html"),
      HtmlSection(title: "Description", bodyPath: "lib/pages/templates/under_construction_template.html"),
    ],
    foregroundShapeColor: HexColor('#f29c73'),
    backgroundShapeColor: HexColor('#f7e1d7'),
  ),
];
