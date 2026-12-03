import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// LetsTalkk: the sections of its project page.
List<ProjectSection> letsTalkkSections() => const [
  TextSection(
    title: 'Description',
    content: [
      SubHeading('Letstalkk - Your Ultimate Collaborative Chatting App'),
      Para(
        'Introducing "Letstalkk," a revolutionary collaborative chatting app that combines the '
        'best features of WhatsApp and Discord, offering a seamless and user-friendly '
        'communication experience. Unlike traditional messaging apps, Letstalkk aims to strike '
        'the perfect balance between simplicity and functionality, catering to both casual and '
        'advanced users. Made with Kotlin and powered by Firebase Realtime Database, Letstalkk '
        'promises fast and efficient chatting for an unparalleled chatting experience.',
      ),
      SubHeading('Key Features:'),
      Bullets([
        ListItem(
          '**WhatsApp-Discord Fusion:**\nLetstalkk brings together the best of both worlds, '
          'offering the user-friendly UI of WhatsApp and the rich features of Discord. Say '
          'goodbye to overwhelming screens and embrace a more versatile and customizable '
          'chatting environment.',
        ),
        ListItem(
          "**User-Friendly Interface:**\nLetstalkk's intuitive interface ensures a smooth "
          "on-boarding experience for all users. Whether you're new to chatting apps or a "
          "seasoned communicator, Letstalkk is designed to make your interactions seamless "
          "and enjoyable.",
        ),
        ListItem(
          "**Customization Options:**\nTailor your chatting experience to suit your "
          "preferences with Letstalkk's extensive customization options. Choose from a range "
          "of themes, chat backgrounds, and notification settings, making your chats truly "
          "your own.",
        ),
        ListItem(
          '**Fast and Efficient Communication:**\nPowered by Firebase Realtime Database, '
          'Letstalkk ensures real-time message delivery, eliminating delays in communication '
          'and enhancing the overall chatting experience.',
        ),
        ListItem(
          '**Collaborative Chatting:**\nCreate and join chat groups to collaborate with '
          'friends, family, or colleagues. Share text, images, videos, and more in a secure '
          'and private space, fostering seamless collaboration and communication.',
        ),
      ]),
      SubHeading('Technologies Used:'),
      Para(
        'Letstalkk is developed using Kotlin, a powerful programming language for Android app '
        'development. Firebase Realtime Database is utilized to ensure fast and efficient '
        'chatting capabilities, enabling users to stay connected in real time.',
      ),
    ],
  ),
];
