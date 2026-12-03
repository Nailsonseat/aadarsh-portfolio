import '../sections/eng/stack_section.dart';
import '../sections/media/image_section.dart';
import '../sections/media/video_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

const String _shots = 'lib/assets/images/project_images/trance/';
const String _icons = 'lib/assets/icons/tech_stack/';

/// The sections of the Trance page, in page order.
List<ProjectSection> tranceSections() => [
  // description.html
  const TextSection(
    title: 'Description',
    content: [
      Para(
        'The project is a music streaming website called Trance, where there are three roles that can uses the '
        'platform admin, creator and user. The admin has authority to watch all statistics, and remove and '
        'delete any song or album. The creator can add new songs and albums and listen to songs. The user role '
        'has minimal features where they can only listen to songs. Also comes with features such as filters, '
        'reporting, rating songs and search them.',
      ),
    ],
  ),

  // techstack.html
  const StackSection(
    title: 'Tech Stack',
    items: [
      StackItem(
        name: 'Vue',
        url: 'https://vuejs.org',
        role: 'Progressive JavaScript framework for UIs',
        asset: '${_icons}vue.svg',
      ),
      StackItem(
        name: 'Jinja',
        url: 'https://jinja.palletsprojects.com',
        role: 'Templating engine for Python',
        asset: '${_icons}jinja.svg',
      ),
      StackItem(
        name: 'Bootstrap',
        url: 'https://getbootstrap.com',
        role: 'Front-end toolkit for HTML, CSS and JS',
        asset: '${_icons}bootstrap.svg',
      ),
      StackItem(
        name: 'Redis',
        url: 'https://redis.io',
        role: 'In-memory data structure store',
        asset: '${_icons}redis.svg',
      ),
      StackItem(
        name: 'Celery',
        url: 'https://docs.celeryproject.org',
        role: 'Asynchronous task queue',
        asset: '${_icons}celery.svg',
      ),
      StackItem(
        name: 'MySQL',
        url: 'https://www.mysql.com',
        role: 'Open-source relational database',
        asset: '${_icons}mysql.svg',
      ),
    ],
  ),
  TextSection(
    content: [
      const SubHeading('Usage:'),
      Bullets.of(const [
        '[**Vue**](https://vuejs.org) is a progressive JavaScript framework for building user interfaces. It is '
            'designed to be incrementally adoptable and can easily scale between a library and a full-fledged '
            'framework.',
        '[**Jinja**](https://jinja.palletsprojects.com) is a modern and designer-friendly templating engine for '
            'Python. It is fast, secure, and provides a powerful set of tools for dynamic content rendering in '
            'web applications.',
        '[**Bootstrap**](https://getbootstrap.com) is a popular front-end open-source toolkit for developing with '
            'HTML, CSS, and JS. It provides a vast collection of pre-styled components and responsive design '
            'templates to streamline web development.',
        '[**Redis**](https://redis.io) is an in-memory data structure store used as a database, cache, and '
            'message broker. It supports various data structures and provides high performance for read and '
            'write operations.',
        '[**Celery**](https://docs.celeryproject.org) is an asynchronous task queue/job queue based on '
            'distributed message passing. It is focused on real-time operation but supports scheduling tasks for '
            'execution later.',
        '[**MySQL**](https://www.mysql.com) is a widely used open-source relational database management system. '
            'It is known for its reliability, performance, and ease of use, making it a popular choice for web '
            'applications.',
      ]),
    ],
  ),

  // website.html: each heading of the old page is now the caption of its screenshot.
  const ImageSection(
    title: 'Website',
    asset: '${_shots}login_page.png',
    caption: 'Login Page',
    aspectRatio: 3940 / 2000,
    natural: true,
  ),
  const ImageSection(
    asset: '${_shots}creator_page.png',
    caption: 'Creator Portal',
    aspectRatio: 3936 / 2012,
    natural: true,
  ),
  const ImageSection(
    asset: '${_shots}add_song.png',
    caption: 'Add Song Modal',
    aspectRatio: 3934 / 2008,
    natural: true,
  ),
  const ImageSection(
    asset: '${_shots}player_page.png',
    caption: 'Music Player',
    aspectRatio: 3942 / 2014,
    natural: true,
  ),
  const ImageSection(asset: '${_shots}admin_page.png', caption: 'Admin Page', aspectRatio: 3940 / 2018, natural: true),

  const VideoSection(title: 'Demo Video', videoLink: 'https://youtu.be/vqNatIsuscQ'),
];
