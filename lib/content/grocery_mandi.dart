import '../sections/eng/stack_section.dart';
import '../sections/media/video_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

const String _icons = 'lib/assets/icons/tech_stack/';

/// The sections of the Grocery Mandi page, in page order.
List<ProjectSection> groceryMandiSections() => [
  // description.html
  const TextSection(
    title: 'Description',
    content: [
      Para(
        'The project is a grocery shopping website called Grocery Mandi, where there are three roles that can '
        'uses the platform admin, seller and buyer. The admin has authority to watch all statistics, and remove '
        'and delete any product. The seller can add new products and listen to products. The buyer role has '
        'minimal features where they can only listen to products. Also comes with features such as filters, '
        'reporting, rating products and search them.',
      ),
    ],
  ),

  // techstack.html
  const StackSection(
    title: 'Tech Stack',
    items: [
      StackItem(
        name: 'Flask',
        url: 'https://flask.palletsprojects.com',
        role: 'Lightweight WSGI web framework in Python',
        asset: '${_icons}flask.svg',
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
        '[**Flask**](https://flask.palletsprojects.com) is a lightweight WSGI web application framework in '
            'Python. It is designed with simplicity and flexibility in mind, allowing developers to build '
            'scalable web applications quickly.',
        '[**Jinja**](https://jinja.palletsprojects.com) is a modern and designer-friendly templating engine for '
            'Python. It is fast, secure, and provides a powerful set of tools for dynamic content rendering in '
            'web applications.',
        '[**Bootstrap**](https://getbootstrap.com) is a popular front-end open-source toolkit for developing with '
            'HTML, CSS, and JS. It provides a vast collection of pre-styled components and responsive design '
            'templates to streamline web development.',
        '[**MySQL**](https://www.mysql.com) is a widely used open-source relational database management system. '
            'It is known for its reliability, performance, and ease of use, making it a popular choice for web '
            'applications.',
      ]),
    ],
  ),

  const VideoSection(title: 'Demo Video', videoLink: 'https://youtu.be/fScVpIC1Yys'),
];
