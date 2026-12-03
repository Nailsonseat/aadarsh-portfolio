import 'package:flutter/painting.dart' show BoxFit;

import '../sections/media/image_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// The sections of the Samsung Solve for Tomorrow page.
List<ProjectSection> samsungSolveForTomorrowSections() => const [
  TextSection(
    title: 'Description',
    content: [
      Para(
        'Samsung Solve for Tomorrow is a national competition that encourages students to apply STEM (Science, '
        'Technology, Engineering, and Math) skills to address real-world issues in their communities. Open to '
        'public school students aged 14-17 and college students aged 17-22, the program provides an opportunity '
        'to develop innovative solutions to societal challenges. Participants can win substantial prizes, '
        'training from FITT Delhi and visit to Samsung R&D center. The competition aims to foster critical '
        'thinking, problem-solving, and collaboration among students. By engaging young minds, Samsung seeks to '
        'inspire the next generation of innovators and leaders.',
      ),
    ],
  ),
  TextSection(
    title: 'Journey',
    content: [
      SubHeading('Application'),
      Para(
        'Our team did many meeting and brain stormed Gricycle. Upon finalizing the submission of the application '
        'form which was very long, we were awarded the certificate of participation.',
      ),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/samsung_solve_for_tomorrow/certificate.png',
    caption: 'Certificate',
    aspectRatio: 1693 / 1156,
    natural: true,
  ),
  TextSection(
    content: [
      SubHeading('Shortlisted'),
      Para(
        "In this phase, applications received on the website from all over India will go through experts' radar, "
        'who will then select Top 100 teams (50 teams from school track and 50 teams from youth track). This is '
        'a region based shortlist comprising of 10 teams of each region in each track. The website portal allows '
        'teams to check the status of their applications and the regions under which the application will be '
        'considered.',
      ),
    ],
  ),
  // A portrait letter: the frame is square and the letter sits inside it whole, so it stays readable at full
  // width instead of becoming 1600 pixels tall. Tapping it opens it full screen.
  ImageSection(
    asset: 'lib/assets/images/project_images/samsung_solve_for_tomorrow/shortlist.png',
    caption: 'Shortlist',
    aspectRatio: 1,
    natural: true,
    fit: BoxFit.contain,
  ),
  TextSection(
    title: 'Next Step',
    content: [
      Para(
        'Currently we are attending the training sessions organized by FITT Delhi, and preparing our idea '
        'presentation which we are expected to present on 17th July 2024',
      ),
    ],
  ),
];
