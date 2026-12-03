import '../sections/eng/stack_section.dart';
import '../sections/media/image_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// The sections of the Shell AI Hackathon page.
List<ProjectSection> shellAiHackathonSections() => [
  const TextSection(
    title: 'Description',
    content: [
      Para(
        'This solution tries to accurately forecast the spatial distribution of biomass availability in the '
        'given region and select optimal location for all the assets in the supply chain i.e., preprocessing '
        'Depots and Bio-refineries , such that the supply chain is robust, while satisfying practical objectives '
        'and constraints.',
      ),
    ],
  ),
  const StackSection(
    title: 'Tech Stack',
    items: [
      StackItem(
        name: 'Scikit-learn',
        url: 'https://scikit-learn.org',
        role: 'Machine learning algorithms in Python',
        asset: 'lib/assets/icons/tech_stack/scikit-learn.svg',
      ),
      StackItem(
        name: 'TensorFlow',
        url: 'https://www.tensorflow.org',
        role: 'End-to-end open-source platform for machine learning',
        asset: 'lib/assets/icons/tech_stack/tensorflow.svg',
      ),
      StackItem(
        name: 'NumPy',
        url: 'https://numpy.org',
        role: 'Scientific computing with Python',
        asset: 'lib/assets/icons/tech_stack/numpy.svg',
      ),
      StackItem(
        name: 'Matplotlib',
        url: 'https://matplotlib.org',
        role: 'Static, animated and interactive visualizations',
        asset: 'lib/assets/icons/tech_stack/matplotlib.svg',
      ),
    ],
  ),
  TextSection(
    content: [
      const SubHeading('Usage:'),
      Bullets.of(const [
        '**[Scikit-learn](https://scikit-learn.org)** is a Python module integrating a wide range of '
            'state-of-the-art machine learning algorithms for medium-scale supervised and unsupervised problems. '
            'It is built on NumPy, SciPy, and matplotlib.',
        '**[TensorFlow](https://www.tensorflow.org)** is an end-to-end open-source platform for machine '
            'learning. It has a comprehensive, flexible ecosystem of tools, libraries, and community resources '
            'that lets researchers push the state-of-the-art in ML, and developers easily build and deploy '
            'ML-powered applications.',
        '**[NumPy](https://numpy.org)** is the fundamental package for scientific computing with Python. It '
            'contains among other things a powerful N-dimensional array object, useful linear algebra, Fourier '
            'transform, and random number capabilities.',
        '**[Matplotlib](https://matplotlib.org)** is a comprehensive library for creating static, animated, and '
            'interactive visualizations in Python. It makes easy things easy and hard things possible with its '
            'flexible and robust API.',
      ]),
    ],
  ),
  const TextSection(
    title: 'Project',
    content: [
      Para(
        'Let’s try to understand the Waste-to-Energy problem using the map shown in Figure below. It '
        'corresponds to the yearly residual biomass available in the state of Gujarat in Western India. The '
        'geographic region is divided into equisised grid blocks, and the average biomass production of each '
        'grid block is represented on the color scale. The spatial distribution will change year after year, and '
        'the biomass available in these grid blocks will serve as feedstock to biofuel production Figure below '
        'showing Spatial residual biomass production plants i.e., biorefineries. The biomass feedstock needs to '
        'be optimally collected and transported to the biorefineries’ gate, and the grid blocks in Figure below '
        'i.e., the Harvesting Sites serve as the starting point in the supply chain. At each Harvesting Site , '
        'biomass availability can be forecasted using historical data. External parameters such as weather, '
        'rainfall, government regulation etc. may also influence the biomass production.',
      ),
    ],
  ),
  const ImageSection(
    asset: 'lib/assets/images/project_images/shell_ai_hackathon/initial_biomass.png',
    caption: 'Initial Biomass Image',
    aspectRatio: 1412 / 1008,
    natural: true,
  ),
  const TextSection(
    content: [
      Para(
        'Bales of biomass will be collected from these Harvesting Sites and transported to the pre-processing '
        'Depots for densification and pelletisation. The pellets will then be transported from each of these '
        'Depots to each Biorefinery, in quantities that cater to each Biorefinery’s demand. The locations of the '
        'Depot and the Biorefinery will remain constant.',
      ),
    ],
  ),
  const ImageSection(
    asset: 'lib/assets/images/project_images/shell_ai_hackathon/solution_flow.png',
    caption: 'Solution Flow Image',
    aspectRatio: 2772 / 1112,
    natural: true,
  ),
  const TextSection(
    content: [
      Para(
        'We were able to take the first step towards solving this problem by forecasting by the data provided to '
        'us and apply LSTM model to forecast the biomass availability in the given region.',
      ),
      Para(
        'We also tried to select the optimal location for all the assets in the supply chain i.e., preprocessing '
        'Depots and Bio-refineries, such that the supply chain is robust, while satisfying practical objectives '
        'and constraints.',
      ),
    ],
  ),
  const ImageSection(
    asset: 'lib/assets/images/project_images/shell_ai_hackathon/unclustered.png',
    caption: 'Unclustered',
    aspectRatio: 563 / 455,
    natural: true,
  ),
  const ImageSection(
    asset: 'lib/assets/images/project_images/shell_ai_hackathon/clustered.png',
    caption: 'Clustered',
    aspectRatio: 563 / 455,
    natural: true,
  ),
  const TextSection(
    title: 'Results',
    content: [
      Para(
        'During the the course of this hackathon, the majority of the time was actually taken by our end '
        'semester exams. Therefore we had to manage our time and basically finish our submission within one week '
        'whereas the entire hackathon was for 1 month. At the end we got the score of 19/100 which was expected '
        'considering the time we had to work on the project. The winner has about 150+ submissions (Only latest '
        'submission was considered as final), and we could only do one. So why would I even make a page for this '
        'project? Well, it was a great learning experience and we got to learn a lot of new things. We got to '
        'learn about LSTM models, Clustering, how to forecast data etc. So at the end of the day, it was a great '
        'learning experience, regardless of the end result.',
      ),
    ],
  ),
];
