import 'package:flutter/painting.dart' show BoxFit;
import '../sections/eng/stack_section.dart';
import '../sections/media/device_section.dart';
import '../sections/media/image_section.dart';
import '../sections/project_section.dart';
import '../sections/story/split_section.dart';
import '../sections/text_section.dart';

const String _images = 'lib/assets/images/project_images/acharya_setu';
const String _icons = 'lib/assets/icons/tech_stack';

/// Acharya Setu's page: description, tech stack, the features in detail and the
/// progress of the login and home screens.
List<ProjectSection> acharyaSetuSections() => [
  const TextSection(
    title: 'Description',
    content: [
      Para(
        "My most ambitious project ever. This app aims to reduce a teacher's time in non teaching activities, "
        'since only 19% of a teachers time is actually spent on teaching. The app provides a huge set of features '
        'to manipulate and create questions at the click of a button. This Cross platform application gets many '
        'birds with one stone, with it compatibility spanning over Windows, Mac, Linux, Web, IOS and Android.',
      ),
      Para('Some of the main features include:'),
      Bullets([
        ListItem('Easy to make and manageable question banks.'),
        ListItem('Randomized questions for each and every student for a specific question template.'),
        ListItem(
          'Randomized question sets for a group of students, the user has the choice to divide the question '
          'set/bank in any number of sets, even one set of questions per student.',
        ),
        ListItem('Uses GPT API to to generate, extend and segment questions on a click of a button.'),
      ]),
      Para('These features will be discussed later in great detail.'),
    ],
  ),
  const StackSection(
    title: 'Techstack',
    items: [
      StackItem(
        name: 'Flutter',
        url: 'https://flutter.dev',
        role: 'Cross-platform apps from one codebase',
        asset: '$_icons/flutter.svg',
      ),
      StackItem(
        name: 'Dart',
        url: 'https://dart.dev',
        role: 'Programming language used with Flutter',
        asset: '$_icons/dart.svg',
      ),
      StackItem(
        name: 'Firebase',
        url: 'https://firebase.google.com',
        role: "Google's app development platform",
        asset: '$_icons/firebase.svg',
      ),
      StackItem(
        name: 'Firestore',
        url: 'https://firebase.google.com/docs/firestore',
        role: 'Cloud-hosted NoSQL database',
        asset: '$_icons/firestore.svg',
      ),
      StackItem(
        name: 'Firebase Hosting',
        url: 'https://firebase.google.com/docs/hosting',
        role: 'Web hosting for the web app',
        asset: '$_icons/firebase-hosting.svg',
      ),
    ],
  ),
  const TextSection(
    content: [
      SubHeading('Usage:'),
      Bullets([
        ListItem(
          '**[Flutter](https://flutter.dev)** is a popular open-source framework for building natively compiled '
          'applications for mobile, web, and desktop from a single codebase. It provides a rich set of widgets and '
          'tools for creating beautiful and performant apps.',
        ),
        ListItem(
          "**[Dart](https://dart.dev)** is the programming language used with Flutter. It's known for its fast "
          'performance and is used to build web and mobile applications. Dart provides a strong type system and is '
          'easy to learn.',
        ),
        ListItem(
          '**[Firebase](https://firebase.google.com)** is a powerful development platform from Google that provides '
          'various services for building web and mobile apps, including Firestore, a NoSQL cloud database, and '
          'Firebase Hosting for web hosting.',
        ),
        ListItem(
          "**[Firestore](https://firebase.google.com/docs/firestore)** is a cloud-hosted NoSQL database by Firebase. "
          "It's designed to store and sync data for client and server-side development, making it an excellent "
          'choice for real-time applications.',
        ),
        ListItem(
          '**[Firebase Hosting](https://firebase.google.com/docs/hosting)** is a web hosting service that allows you '
          'to deploy web apps quickly and securely. It integrates seamlessly with Firebase services and offers '
          'features like SSL, CDN, and continuous deployment.',
        ),
      ]),
      Para('The App is currently hosted : [here](https://acharya-setu123.firebaseapp.com/)'),
    ],
  ),
  const TextSection(
    title: 'Features',
    content: [
      SubHeading('Features in detail'),
      SubHeading('Context Generation', level: 4),
      Para(
        'There are times when you encounter a question during your test or exam that is unimpressive, stale, and '
        "devoid of any creativity. This kind of question not only looks bad but their lack of context and "
        "relatability doesn't help the students either. Therefore **Context Generation** aims to introduce context "
        'to the question using GPT models at a click of a button. Thus questions with context will make the '
        'assessment process that much more enjoyable and help the students to better implement the learned concepts '
        'in the real world.',
      ),
    ],
  ),
  const SplitSection(
    problemLabel: 'Before',
    problem: 'A plain question',
    problemDetail:
        'Calculate the area of a square with side = 4 unit. Also find the cost of painting if the cost of '
        'painting is 9 Rs/sq. unit.',
    solutionLabel: 'After',
    solution: 'The same question, with context',
    solutionDetail:
        'You are working on a home improvement project, and you want to calculate the area of a square that '
        'you plan to repaint. The square-shaped wall has a side length of 4 meters. Additionally, you need to '
        'determine the cost of painting the wall, considering the painting cost is 9 Rs / square meter.',
  ),
  const TextSection(
    content: [
      SubHeading('Template Randomizer', level: 4),
      Para(
        'In a question the user has the option to mark variables in a question then they have the option to mark '
        'some variables, so that when the question is published to students, the text marked as variables are '
        'randomized. There are filters that can be applied on a variable so that the randomness of a variable is in '
        'control of the user.',
      ),
    ],
  ),
  const SplitSection(
    problemLabel: 'Template',
    problem: 'Variables are marked',
    problemDetail:
        'Calculate the area of a square with **side** = 4 unit. Also find the cost of painting if the '
        '**cost of painting** = 9 Rs/sq. unit.',
    solutionLabel: 'Published',
    solution: 'Every student gets new values',
    solutionDetail:
        'Calculate the area of a square with **side** = 34 unit. Also find the cost of painting if the '
        '**cost of painting** = 173 Rs/sq. unit.\n\n*Variable limits: 1 <= side <= 100, 5 <= cost of painting <= 500*',
  ),
  const TextSection(
    content: [
      SubHeading('Question segmentation', level: 4),
      Para(
        'Well now that we have introduced context in our questions, it is apparent that the length of questions has '
        'been significantly increased, that is going to be very hectic for the students to read and interpret. Hence '
        'the questions can also be segmented into easy to digest smaller parts.',
      ),
    ],
  ),
  // The old page showed the Template Randomizer picture here; this file is the segmentation one.
  const SplitSection(
    problemLabel: 'Before',
    problem: 'One long question',
    problemDetail:
        'A factory produces widgets at a rate of 120 widgets per hour. The factory operates for 8 hours a '
        'day. The widgets are then packaged in boxes, with each box holding 25 widgets. The packaged boxes are loaded '
        'onto trucks, and each truck can carry 200 boxes. Calculate the total number of widgets produced by the '
        'factory in a single day and the boxes that are needed to package all the widgets produced in a day. Also '
        'determine the minimum number of trucks required to transport all the boxes of widgets to the distribution '
        'center.',
    solutionLabel: 'After',
    solution: 'The same question in small parts',
    solutionDetail:
        'A factory produces widgets at a rate of 120 widgets per hour. The factory operates for 8 hours a '
        'day. The widgets are then packaged in boxes, with each box holding 25 widgets. The packaged boxes are loaded '
        'onto trucks, and each truck can carry 200 boxes.\n\n'
        '•  Calculate the total number of widgets produced by the factory in a single day.\n'
        '•  How many boxes are needed to package all the widgets produced in a day?\n'
        '•  Determine the minimum number of trucks required to transport all the boxes of widgets to the '
        'distribution center.',
  ),
  const TextSection(
    content: [
      SubHeading('Question distribution', level: 4),
      Para(
        'The teachers can create their own classrooms, they can distribute the questions in form of assignments, '
        'tests, exams etc.',
      ),
    ],
  ),
  const SplitSection(
    problemLabel: 'Teacher',
    problem: 'One question for the class',
    problemDetail: 'Calculate the area of a square with **side** = 4 unit.',
    solutionLabel: 'Students',
    solution: 'A different version for each',
    solutionDetail:
        '**Student 1:** Calculate the area of a square with **side** = 43 unit.\n\n'
        '**Student 2:** Calculate the area of a square with **side** = 68 unit.\n\n'
        '**Student 3:** Calculate the area of a square with **side** = 13 unit.',
  ),
  const TextSection(
    title: 'Progress',
    content: [
      SubHeading('Authentication'),
      SubHeading('Login options', level: 4),
      Para(
        "At first, I was unsure about the login options I wanted in the app, then decided that an Anonymous login "
        "wasn't the way to go about this app, since many features here rely on working with an authenticated user "
        'one way or another. Hence finally after long hours of brainstorming, I decided on three options Google, '
        'Phone number, and Email. These options will be used to authenticate a user.',
      ),
    ],
  ),
  const DeviceSection.phone(
    screens: [
      DeviceScreen(label: 'Login options, old', asset: '$_images/login_opt_old.png', caption: 'Old'),
      DeviceScreen(label: 'Login options, new', asset: '$_images/login_opt_new.png', caption: 'New'),
    ],
  ),
  const TextSection(
    content: [
      SubHeading('OTP based Login', level: 4),
      Para(
        "The OTP based login is based on Google's api for SMS but the limitation is that the length of OTP is fixed "
        "to six. So therefore I have wrapped the otp boxes in a 'Wrap' widget.",
      ),
    ],
  ),
  const DeviceSection.phone(
    screens: [
      DeviceScreen(label: 'Number input, old', asset: '$_images/number_input_old.png', caption: 'Old'),
      DeviceScreen(label: 'Number input, new', asset: '$_images/number_input_new.png', caption: 'New'),
    ],
  ),
  const DeviceSection.phone(
    screens: [
      DeviceScreen(label: 'OTP page, old', asset: '$_images/otp_page_old.png', caption: 'Old'),
      DeviceScreen(label: 'OTP page, new', asset: '$_images/otp_page_new.png', caption: 'New'),
    ],
  ),
  const TextSection(
    content: [
      SubHeading('Email based Login', level: 4),
      Para(
        'EmailJs api is used to send email to send OTP, in this case I have also fixed the length of the OTP to six '
        'for consistency for the SMS based login.',
      ),
    ],
  ),
  const DeviceSection.phone(
    screens: [
      DeviceScreen(label: 'Email page, old', asset: '$_images/email_old.png', caption: 'Old'),
      DeviceScreen(label: 'Email page, new', asset: '$_images/email_new.png', caption: 'New'),
    ],
  ),
  const DeviceSection.phone(
    screens: [
      DeviceScreen(label: 'Email registration page, old', asset: '$_images/email_reg_old.png', caption: 'Old'),
      DeviceScreen(label: 'Email registration page, new', asset: '$_images/email_reg_new.png', caption: 'New'),
    ],
  ),
  const TextSection(
    content: [
      SubHeading('Google based Login', level: 4),
      Para(
        'The google based login was easy to implement with firebase on android and such, but for web i had to make '
        'some changes in the manifest file to properly implement the google login.',
      ),
    ],
  ),
  const ImageSection(
    asset: '$_images/google_web.png',
    caption: 'Google login on the web',
    aspectRatio: 3948 / 2102,
    natural: true,
    fit: BoxFit.contain,
  ),
  const TextSection(
    content: [
      SubHeading('Home page', level: 4),
      Para(
        'The home page is just a dummy page with an expansion tile and hard-coded questions. So there is not much to '
        'look at here. It is just so that one can explore the search engine. So it is just for show for now.',
      ),
    ],
  ),
  const DeviceSection.phone(
    screens: [
      DeviceScreen(label: 'Home page, first screen', asset: '$_images/home1.png'),
      DeviceScreen(label: 'Home page, second screen', asset: '$_images/home2.png'),
      DeviceScreen(label: 'Home page, third screen', asset: '$_images/home3.png'),
    ],
  ),
];
