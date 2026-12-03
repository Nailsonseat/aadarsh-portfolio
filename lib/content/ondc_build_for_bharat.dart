import '../sections/media/image_section.dart';
import '../sections/media/video_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// The sections of the ONDC Build for Bharat page.
List<ProjectSection> ondcBuildForBharatSections() => [
  const TextSection(
    title: 'Description',
    content: [
      SubHeading('ONDC Build for Bharat'),
      SubHeading('Overview'),
      Para(
        'The Open Network for Digital Commerce (ONDC) is a government initiative to create a unified digital '
        'commerce platform for the country. The platform aims to provide a level playing field for all '
        'participants in the digital commerce ecosystem, including buyers, sellers, and service providers. The '
        'ONDC platform will enable small and medium businesses to reach a wider audience and compete with larger '
        'players in the market. It will also provide consumers with a wide range of choices and a seamless '
        'shopping experience.',
      ),
      SubHeading('Aim'),
      Para(
        'The aim of the ONDC Build for Bharat hackathon is to develop a innovative solution that will be able to '
        'help shop owners to list their products or entire catalogues on the ONDC platform so that those products '
        'can be discovered by a wider audience irrespective of the seller app or website. The solution should be '
        'able to help the shop owners to manage their inventory, orders, and payments in a seamless manner.',
      ),
      SubHeading('Problem Statement'),
      Para(
        'The challenge is to develop innovative solutions that leverage cutting-edge technologies to seamlessly '
        'digitalize and enhance product catalogs, offering a user-friendly experience for sellers and seller '
        'apps. Consider a sample catalog with at least 1000 SKUs, with attributes such as SKU id, product name, '
        'description, price, image, inventory, colour, size, brand, etc. This catalog is to be digitized using a '
        'combination of intuitive interfaces such as text / voice / image input, with text & voice input using '
        'any of the Indic languages. In some cases, a combination of these interfaces are required to digitize an '
        'SKU e.g. scan image which pre-fills the product name from the repository, with the remaining attributes '
        'filled using text or voice input.',
      ),
      SubHeading('Solution Expected & Deliverables'),
      Para(
        'Showcase a solution that allows catalog digitization using a combination of interfaces as explained '
        'above. Provide a mechanism to measure the throughput of digitization (for e.g x number of catalog '
        'digitisation in one day). All artefact used should be elaborated. All assumptions should be elaborated.',
      ),
    ],
  ),
  const TextSection(
    title: 'Conditions',
    content: [
      Para(
        '**Mandatory:** Deploying your projects/POCs/MVPs on Google Cloud is mandatory for the Hackathon '
        'participants. There is no compulsion for Next Gen Venture participants for the same. (Note: 300 Google '
        'Cloud credits are free for the new users.)',
      ),
      Para('**Team Formation** - You can create a team of up to 4 members.'),
    ],
  ),
  const TextSection(
    title: 'Team',
    content: [
      SubHeading('Aadarsh Verma'),
      Para(
        'Team leader of the team Hare & Tortoise. Lead the team for the prototype development and deployment on '
        'Google Cloud. Delegated the tasks to the team members and ensured the timely completion of the tasks. '
        'Also, worked on the development of the prototype and gluing all the bits and pieces together till 4:30 '
        'AM in the morning 😵‍💫 on the last day of submission.',
      ),
      SubHeading('Palkush Dave'),
      Para(
        'Palkush has a management/ business background and has been working on the presentation side of things. '
        'He started on the project with the aim of learning and understanding the technical aspects alongwith us '
        'techies and has been a great help in the development of the prototype.',
      ),
      SubHeading('Varun Vilva'),
      Para(
        'Varun has been working on the development of the prototype and has been a great help in the backend '
        'side, he made a comprehensive backend spread sheet for all the APIs and their endpoints. His counsel '
        'has been a great help towards the contribution of the project.',
      ),
      SubHeading('Aditya Singh'),
      Para(
        'Aditya joined the team late but has been a great help in the development of the prototype. He provided '
        'constant support and has been a great help in the development of the prototype. His counsel towards the '
        'designing the framework of the prototype has been a great help.',
      ),
    ],
  ),
  const TextSection(
    title: 'Project',
    content: [
      SubHeading('Landing Page'),
      Para(
        'The landing page is a simple appbar with two buttons and add product and metrics. A simple grid builder '
        'to display the added products',
      ),
    ],
  ),
  const ImageSection(
    asset: 'lib/assets/images/project_images/ondc_build_for_bharat/landing_page.png',
    caption: 'Landing Page',
    aspectRatio: _screenshotAspect,
    natural: true,
  ),
  const TextSection(
    content: [
      SubHeading('Add Product'),
      Para('The add product page is divided into three parts, basically inputs for text, image, audio respectively'),
    ],
  ),
  const ImageSection(
    asset: 'lib/assets/images/project_images/ondc_build_for_bharat/add_product.png',
    caption: 'Add Product',
    aspectRatio: _screenshotAspect,
    natural: true,
  ),
  const TextSection(
    content: [
      SubHeading('Loading Page'),
      Para(
        'The loading page features amazing asynchronous magic behind the screens, I think this is the most '
        'amount of async and Future related code I have ever written.',
      ),
    ],
  ),
  const ImageSection(
    asset: 'lib/assets/images/project_images/ondc_build_for_bharat/loading_screen.png',
    caption: 'Loading Page',
    aspectRatio: _screenshotAspect,
    natural: true,
  ),
  const TextSection(
    content: [
      SubHeading('Product Edit/Confirmation Page'),
      Para(
        'As the generated content is prone to errors therefore we introduced a edit product page to correct and '
        'edit the product details before adding it to the list of products in the landing page.',
      ),
    ],
  ),
  const ImageSection(
    asset: 'lib/assets/images/project_images/ondc_build_for_bharat/edit_product.png',
    caption: 'Product Edit/Confirmation Page',
    aspectRatio: _screenshotAspect,
    natural: true,
  ),
  const TextSection(
    content: [
      SubHeading('Metrics'),
      Para('The metrics page is a simple page describing the average time taken to each input to process.'),
    ],
  ),
  const ImageSection(
    asset: 'lib/assets/images/project_images/ondc_build_for_bharat/metrics.png',
    caption: 'Metrics',
    aspectRatio: _screenshotAspect,
    natural: true,
  ),
  const TextSection(
    title: 'Conclusion',
    content: [
      Para(
        'ONDC Build for Bharat hackathon was the first ever hackathon in which I have used generative AI to '
        'create a solution to a very real problem. Our team was able to create a solution that was able '
        'seamlessly list a product with unstructured data in Indic languages. The solution was able to process '
        'the data and list the product on the platform. We ere also able to introduce google sign in '
        'authentication to the prototype, make it responsive for mobile screen and also link it to the firestore '
        'database.',
      ),
    ],
  ),
  const TextSection(
    title: 'Results',
    content: [
      Para(
        'We were invited to the Google office Bangalore to present our solution to the judges. And eventually we '
        'were declared as the runner up of the hackathon. The experience was amazing and I learned a lot about '
        'the power of AI and how it can be used to solve real world problems. We were also awarded prizes and '
        '100K USD worth of GCP credits.',
      ),
    ],
  ),
  const VideoSection(title: 'Prototype Demo', videoLink: 'https://youtu.be/BMog5sdsCuQ'),
];

/// The screenshots are 3944 x 2074 pixels, give or take a few.
const double _screenshotAspect = 3944 / 2074;
