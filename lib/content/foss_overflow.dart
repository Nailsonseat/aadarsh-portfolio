import '../sections/eng/stack_section.dart';
import '../sections/media/device_section.dart';
import '../sections/media/image_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

const String _shots = 'lib/assets/images/project_images/foss_overflow/';
const String _icons = 'lib/assets/icons/tech_stack/';

/// Phone screens in frames; [screens] are (label, file name in the project's images).
DeviceSection _phones(List<(String, String)> screens) => DeviceSection.phone(
  screens: [for (final (label, file) in screens) DeviceScreen(label: label, asset: '$_shots$file')],
);

/// The sections of the FOSS Overflow page (Smart Insti App), in page order.
List<ProjectSection> fossOverflowSections() => [
  // description.html
  const TextSection(
    title: 'Description',
    content: [
      SubHeading('Foss Overflow 2024'),
      Para(
        'Foss Overflow is a initiative by IIT Bhilai for developers to collaborate on open-source projects. It is '
        'designed to provide a supportive environment for developers who are new to the open source scene and help '
        'them to learn, grow, and contribute to the open-source community. Foss Overflow 2024 is the latest '
        'iteration of the event, and I was a part of a three member team that developed the amazing all in one '
        'Smart Insti App.',
      ),
      SubHeading('Smart Insti App'),
      Para(
        'The Smart Insti App is an all in one app for student and teachers alike. It provides a variety of '
        'features such as a Lost and Found, Room Vacancy, Chatrooms, Mess Menu. Making the everyday life of '
        'students and teachers easier. The repository and the app itself are made in such a way that it can be '
        'easily adapted and used by any institute with minor changes.',
      ),
    ],
  ),

  // mentors.html
  const TextSection(
    title: 'Mentors',
    content: [
      SubHeading('Henil Panchal'),
      Para(
        'Backend Developer at Fortran Programming Language with a proven track record in creating robust '
        'Python-based solutions. With a track record of optimizing websites and pioneering real-time frameworks',
      ),
      Para(
        'Henil really helped me with getting the backend setup right and provided really good suggestions '
        'regarding overall backend-frontend communication of the project. He also introduced me to the notion of '
        'of pagination / lazy loading which is when we provide limit/size and offset/page params along with the '
        'HTTP request specially in the listing GET methods for a particular resource so that the entire database '
        'is not returned and we only loading the part of the screen which is visible to the user.',
      ),
      SubHeading('Akshat Tripathi'),
      Para('A passionate Full Stack Android Developer with considerable Web Development and DevOps skills'),
      Para(
        'Akshat suggested our team to use less packages as the project continues to scale up and get bigger PR by '
        "PR. He also suggested not a current problem but a problem that may arise in the future as the development "
        "of the app attain further progress. The problem highlighted was regarding the scalability of the app's "
        'state management which was being implemented using the Provider package at that time which does not '
        'scale very well with the growing size of the project. He then suggested to either migrate to Riverpod or '
        'Bloc state management which are more suited to projects of bigger size. So we decided to migrate to '
        'Riverpod as Provider and Riverpod were created by the same creator after all as the migration process '
        'would be faster and easier. It took additional 2 days to migrate to Riverpod but at the end looking back '
        "now our team is glad that we followed through with Akshat's suggestion.",
      ),
      Para(
        'Here is a link to the a comparison between Riverpod and Provider and what makes Riverpod better '
        '[Riverpod vs Provider](https://riverpod.dev/docs/from_provider/provider_vs_riverpod)',
      ),
      SubHeading('Aditya Vinay Dubey'),
      Para(
        "Aditya gave our team insights about the overall schema for the database. Initially our entire team's "
        'focus was to make the models and schema according to the features that we were trying to implement, but '
        'Aditya suggested many changes such which not only focused on current features in our joint proposal but '
        'also for the features which will be implemented in the future, which really prompted me to look the '
        'project with a bigger lens',
      ),
      SubHeading('Tushar Bansal'),
      Para(
        "While Tushar was not a mentor but a maintainer for the project's repository. He was the one to suggest "
        'that we aim for a generalized repository which can be easily be used by any org/institute that wanted to '
        'use the app for themselves. I still remember a really good example that he gave about the Slack team '
        'communication app which by professional teams to collaborate on a project. He pointed that Slack does '
        'not maintain channels for organisations using the the app, but the organisations maintain the their own '
        'team channels under a template called Slack Channels on the app which I think was a very good example.',
      ),
    ],
  ),

  // techstack.html
  const StackSection(
    title: 'Tech Stack',
    items: [
      StackItem(
        name: 'Flutter',
        url: 'https://flutter.dev',
        role: 'Natively compiled apps from a single codebase',
        asset: '${_icons}flutter.svg',
      ),
      StackItem(
        name: 'Node.js',
        url: 'https://nodejs.org/',
        role: 'JavaScript runtime for server-side development',
        asset: '${_icons}node_js_logo.svg',
      ),
      StackItem(
        name: 'Express.js',
        url: 'https://expressjs.com/',
        role: 'Web application framework for Node.js',
        asset: '${_icons}express.svg',
      ),
      StackItem(
        name: 'Riverpod',
        url: 'https://riverpod.dev/',
        role: 'State management library for Flutter',
        asset: '${_icons}riverpod.svg',
      ),
      StackItem(
        name: 'MongoDB',
        url: 'https://www.mongodb.com/',
        role: 'NoSQL, document-oriented database',
        asset: '${_icons}mongodb.svg',
      ),
    ],
  ),
  TextSection(
    content: [
      const SubHeading('Usage:'),
      Bullets.of(const [
        '[**Flutter**](https://flutter.dev) is a popular open-source framework for building natively compiled '
            'applications for mobile, web, and desktop from a single codebase. It provides a rich set of widgets '
            'and tools for creating beautiful and performant apps.',
        "[**Node.js**](https://nodejs.org/) is a JavaScript runtime built on Chrome's V8 JavaScript engine. It's "
            'used for building scalable network applications and is commonly used for server-side development.',
        "[**Express.js**](https://expressjs.com/) is a web application framework for Node.js, designed for "
            "building web applications and APIs. It's minimal and flexible and provides a robust set of features "
            'for web development.',
        '[**Riverpod**](https://riverpod.dev/) is a state management library for Flutter, based on the Provider '
            'package. It provides a simple and intuitive way to manage application state and dependencies.',
        "[**MongoDB**](https://www.mongodb.com/) is a NoSQL database that uses a document-oriented data model. "
            "It's known for its flexibility and scalability and is commonly used in modern web development for "
            'storing and managing data.',
      ]),
    ],
  ),

  // authentication.html
  const TextSection(
    title: 'Authentication',
    content: [
      Para('The Smart Insti App uses two types of authentication:'),
      SubHeading('1. Password Authentication', level: 4),
      Para(
        'The email-password authentication is exclusive to the Admin role and is used to authenticate the Admin. '
        'There is a separate page for admin login with proper validation and error handling.',
      ),
    ],
  ),
  _phones([('Password Authentication', 'admin_auth.png')]),
  const TextSection(
    content: [
      SubHeading('2. OTP Authentication', level: 4),
      Para(
        "The remaining two roles (Student and Faculty) use OTP authentication. The OTP is sent to the user's "
        'email. The user can then use the OTP to login to the app. The OTP is valid for 2 minutes. Using index to '
        'delete the OTP from the database after 2 minutes.',
      ),
    ],
  ),
  _phones([('OTP Authentication', 'user_auth.png')]),

  // database_storage.html
  const TextSection(
    title: 'Database and Storage',
    content: [
      Para(
        'The Smart Insti App uses MongoDB as the database. The database is hosted on MongoDB Atlas. The database '
        'schema is designed to be flexible and scalable. The backend uses Multr to store images in the backend '
        'server itself.',
      ),
    ],
  ),

  // admin.html
  const TextSection(
    title: 'Admin Role',
    content: [
      SubHeading('Admin'),
      Para('The Admin has the following features:'),
      SubHeading('1. Add and Manage Students', level: 4),
      Para(
        'The admin has the option to add, view, delete students. Through this feature the admin can add students '
        'which can access the app for their respective institute.',
      ),
      Para('*Student Entry* | *Multi Choice Roles* | *Graduation Year Picker* | *View Students*'),
    ],
  ),
  _phones([
    ('Student Entry', 'student_entry.png'),
    ('Multi Choice Roles', 'multi_choice_roles.png'),
    ('Graduation Year Picker', 'year_picker.png'),
    ('View Students', 'view_students.png'),
  ]),
  const TextSection(
    content: [
      Para(
        'The add student has probably the most diverse set of input options where we have a year picker for '
        'picking the year of graduation, a multi-choice role picker for extra roles like president, class rep, '
        'etc.',
      ),
      SubHeading('2. Add and Manage Courses', level: 4),
      Para('The admin has the option to add, view, delete courses.'),
      Para('*Course Entry* | *View Courses*'),
    ],
  ),
  _phones([('Course Entry', 'course_entry.png'), ('View Courses', 'view_courses.png')]),
  const TextSection(
    content: [
      Para(
        'The course entry has a single choice picker for selecting the primary room corresponding to the course '
        'and also a multi-choice picker for selecting the branches that the course is being taught in.',
      ),
      SubHeading('3. Add and Manage faculties', level: 4),
      Para('The admin has the option to add, view, delete faculty.'),
      Para('*Faculty Entry* | *View Faculties*'),
    ],
  ),
  _phones([('Faculty Entry', 'faculty_entry.png'), ('View Faculties', 'view_faculties.png')]),
  const TextSection(
    content: [
      Para(
        'Faculty entry has a multiple choice picker for selecting the courses that the faculty is teaching. These '
        'courses are the same courses that the admin has added in the course entry section.',
      ),
      SubHeading('4. Add and Manage Mess Menus', level: 4),
      Para('The admin has the option to add, view, delete mess menus.'),
      Para('*Menu Entry* | *Manage Menu*'),
    ],
  ),
  _phones([('Menu Entry', 'menu_entry.png'), ('Manage Menu', 'manage_menu.png')]),
  const TextSection(
    content: [
      Para(
        'Both the menu entry and view menu pages feature a unique and easy to use UI for adding and viewing mess '
        'menu items.',
      ),
      SubHeading('5. Add and Manage Rooms', level: 4),
      Para('The admin has the option to add, view, delete rooms.'),
      Para('*Manage rooms*'),
    ],
  ),
  _phones([('Manage rooms', 'manage_rooms.png')]),
  const TextSection(
    content: [
      Para('The manage rooms page has a simple grid like UI for adding and viewing rooms same as the home page.'),
      Para(
        'Check out both the PRs for the Admin functions here : '
        '[PR 1](https://github.com/OpenLake/Smart-Insti-App/pull/13) and '
        '[PR 2](https://github.com/OpenLake/Smart-Insti-App/pull/27)',
      ),
    ],
  ),

  // features.html
  const TextSection(
    title: 'User Features',
    content: [
      SubHeading('Students and Faculties'),
      Para(
        'Currently Students and faculty enjoy the same set of features as far as out joint proposal was '
        'concerned. It is only in the future when the roles will be more defined and the features will be more '
        'role specific.',
      ),
      SubHeading('1. Lost and Found', level: 4),
      Para(
        'This feature is for both students and faculties. It is a platform where students and faculties can list '
        'items that they have lost or found. This is a very important feature as it will help in reuniting '
        'people with their lost items. This feature is also very important for the faculty as they can list '
        'items that they have found in their classrooms and students can claim them. There is also a launch '
        'dialer to instantly input the number without the need of copy pasting.',
      ),
    ],
  ),
  _phones([('Lost and Found', 'lost_and_found.png')]),
  const TextSection(
    content: [
      SubHeading('2. Room Vacancy', level: 4),
      Para(
        'Room Vacancy is a feature that is for every role. It is a feature to check if the rooms are vacant and '
        'reserve them if they are. This is a very important feature for the students as they can reserve rooms '
        'for their meetings and group studies. This is also important for the faculty as they can reserve rooms '
        'for their classes and meetings.',
      ),
    ],
  ),
  _phones([('Room Vacancy', 'room_vacancy.png')]),
  const TextSection(
    content: [
      SubHeading('3. Chatrooms (Done by another team member)', level: 4),
      Para(
        'Chatrooms is a feature that is for every role. It is a feature to chat with other students and '
        'faculties. This is a very important feature for the students as they can chat with their classmates and '
        'faculties. This is also important for the faculty as they can chat with their students.',
      ),
    ],
  ),
  _phones([('Chatrooms', 'chatroom.png')]),
  const TextSection(
    content: [
      SubHeading('4. Mess Menu', level: 4),
      Para(
        'Mess Menu is a feature that is for every role. It is a feature to check the mess menu. This is a very '
        'important feature for the students as they can check the mess menu and decide whether to go to the mess '
        'or not.',
      ),
    ],
  ),
  _phones([('Mess Menu', 'mess_menu.png')]),
  const TextSection(
    content: [
      SubHeading('5. TimeTables', level: 4),
      Para(
        'TimeTables is a feature that is for students and faculties. It is a feature to check the time tables. '
        'This is a very important feature for the users as they can check their time tables and plan their day '
        'accordingly. The time tables are basically organized in a landscape grid layout which is entirely '
        'zoomable. The most hard to implement feature of the entire project.',
      ),
    ],
  ),
  const ImageSection(asset: '${_shots}timetable_1.png', caption: 'Time tables 1', aspectRatio: 1684 / 816),
  _phones([('Time tables 2', 'timetable_2.png')]),

  // conclusion.html
  const TextSection(
    title: 'Conclusion',
    content: [
      Para(
        'The project was a great learning experience for me. I got to learn a lot about the open source community '
        'and how to work in a team. Thank you Henil, Akshat, Aditya and Tushar for your guidance. And thank you '
        'Sai and Arin, it was a pleasure working with you guys. I hope to work with you guys again in the '
        'future. Checkout the demo of the project here: [link](https://youtu.be/MHpZLtBzwho)',
      ),
    ],
  ),
];
