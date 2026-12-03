import '../sections/eng/stack_section.dart';
import '../sections/media/image_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

const String _shots = 'lib/assets/images/project_images/vaulto/';
const String _icons = 'lib/assets/icons/tech_stack/';

/// The sections of the Vaulto page, in page order.
List<ProjectSection> vaultoSections() => [
  // description.html
  const TextSection(
    title: 'Description',
    content: [
      Para(
        'The inspiration for this mobile application was a really personal one, I have been a user of Dashlane '
        'password manager for a long time now and I have always been impressed by the security and the ease of '
        'use of the application. But lately its free tier has substantially reduced its free features to the '
        'point wheere I could not even add, copy or edit my passwords without a paid subscription. So I decided '
        'to make my own password vault called Vaulto.',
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
        name: 'Firebase',
        url: 'https://firebase.google.com/',
        role: 'Platform by Google for mobile and web apps',
        asset: '${_icons}firebase.svg',
      ),
      StackItem(
        name: 'Bloc',
        url: 'https://bloclibrary.dev/',
        role: 'State management library for Flutter',
        asset: '${_icons}bloc.svg',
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
        '[**Firebase**](https://firebase.google.com/) is a platform developed by Google for creating mobile and '
            'web applications. It provides a variety of services like authentication, real-time database, cloud '
            'storage, and more, to help developers build high-quality apps quickly.',
        '[**Bloc**](https://bloclibrary.dev/) is a state management library for Flutter that helps in managing '
            'the state of an application and updating the UI based on the state changes. It follows the BLoC '
            '(Business Logic Component) architecture pattern to separate the business logic from the UI layer.',
      ]),
    ],
  ),

  // security.html
  TextSection(
    title: 'Security',
    content: [
      const SubHeading('Below are the some of the prominent algorithms used in the app.', level: 4),
      Bullets.of(const [
        '**The RSA algorithm -** It is an asymmetric cryptographic method that uses a pair of keys, a public key '
            'for encryption and a private key for decryption, based on the mathematical difficulty of factoring '
            'large prime numbers. It ensures secure data transmission by allowing anyone to encrypt a message '
            "using the recipient's public key, which can only be decrypted by the recipient's private key.",
        '**The Blowfish algorithm -** it is a symmetric key block cipher designed to provide fast and secure '
            'encryption, using a variable-length key from 32 bits to 448 bits, and operates on 64-bit blocks of '
            'data through a 16-round Feistel network. It is known for its speed and effectiveness, making it '
            'suitable for applications where encryption performance is critical.',
        '**The Secure Hash Algorithm (SHA) -** It is a family of cryptographic hash functions designed to ensure '
            'data integrity by generating a fixed-size hash value from input data.',
        '**Fingerprint authentication -** It is a biometric security method that verifies an '
            "individual's identity by comparing their fingerprint against a pre-stored fingerprint template. It "
            'ensures secure and convenient access control by using unique patterns of ridges and valleys on a '
            "person's fingertip, making it difficult to forge or duplicate.",
        '**Flutter Secure Storage -** It is a Flutter plugin that provides a secure way to store key-value pairs '
            "on a mobile device. It leverages platform-specific secure storage mechanisms, such as iOS's Keychain "
            "and Android's EncryptedSharedPreferences, to protect sensitive data like tokens, passwords, and "
            'other credentials. This ensures that the stored data is encrypted and accessible only by the app, '
            'enhancing the security of mobile applications.',
      ]),
    ],
  ),

  // workflow.html
  const TextSection(
    title: 'Workflow',
    content: [
      SubHeading('Registration workflow'),
      Para('Here is a handy flowchart, that explain what happens when you register for Vaulto.'),
    ],
  ),
  const ImageSection(
    asset: '${_shots}vaulto_register.png',
    caption: 'Register workflow',
    aspectRatio: 1927 / 1091,
    natural: true,
  ),
  const TextSection(
    content: [
      SubHeading('Login workflow'),
      Para('Here is a handy flowchart, that explain what happens when you login to Vaulto.'),
    ],
  ),
  const ImageSection(
    asset: '${_shots}vaulto_login.png',
    caption: 'Login workflow',
    aspectRatio: 2518 / 935,
    natural: true,
  ),
];
