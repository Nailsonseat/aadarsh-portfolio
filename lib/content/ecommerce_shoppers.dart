import '../sections/eng/stack_section.dart';
import '../sections/media/image_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// E-commerce Shopper's Behaviour: the sections of its project page.
List<ProjectSection> ecommerceShoppersSections() => const [
  TextSection(
    title: 'Description',
    content: [
      SubHeading("E-commerce Shopper's Behaviour Understanding using Machine Learning"),
      Para(
        'The "E-commerce Shopper\'s Behaviour Understanding" is my first Kaggle competition '
        'project that aims to predict whether a user is likely to buy a product on an e-commerce '
        'website based on a wide range of factors. This data-driven model leverages various '
        'machine learning algorithms to analyze user behavior and offer insights into their '
        'purchase intentions.',
      ),
      SubHeading('Data Description:'),
      Para(
        'The dataset comprises several features that capture user interactions with the '
        'e-commerce website. The first six columns represent the number of visits and total '
        'duration spent on different pages, including HomePage, LandingPage, and '
        'ProductDescriptionPage. GoogleMetrics like Bounce Rate, Exit Rate, and Page Value '
        'provide crucial metrics indicating user engagement and behavior on the website. '
        'Additionally, seasonal attributes and various user demographics like OS, Search Engine, '
        'Zone, Customer Type, Gender, and more are used as self-explanatory variables to further '
        'understand customer behavior.',
      ),
      Para(
        'The first six columns represent the different pages in the e-commerce website visited by '
        'a user from other sites.',
      ),
      Bullets([
        ListItem('HomePage: Number of times visited this page.'),
        ListItem('HomePage_Duration: Total number of duration spent on this page.'),
        ListItem('LandingPage: Number of times visited this page.'),
        ListItem('LandingPage_Duration: Total number of duration spent on this page.'),
        ListItem('ProductDesriptionPage: Number of times visited this page.'),
        ListItem('ProductDescriptionPage_Duration: Total number of duration spent on this page.'),
        ListItem(
          'GoogleMetric-Bounce Rate: Whenever a user comes to any one web-page of the website '
          'and he/she does not go to any other page and exits from the website from the same '
          'page, then this activity done by the user is called Bounce. And the percentage of '
          'the total number of times the user visiting our website and bounce it, is called '
          'Bounce Rate',
        ),
        ListItem(
          'GoogleMetric-Exit Rate: The bounce rate is calculated based on the user exiting a '
          'website after visiting one page. But some users exit from the second, third, '
          'fourth, or any other page of our website, then those visitors’ data help determine '
          'the exit rate. The percentage of the total number of times the user to our website '
          'who do not exit from the first page (Landing Page) but exit after exploring other '
          'website pages is called the Exit Rate.',
        ),
        ListItem(
          'GoogleMetric-Page Value: Page Value is the average value for a page that a user '
          'visited before landing on the goal page or completing an Ecommerce transaction.',
        ),
        ListItem(
          "SeasonalPurchase: It is a weight indicator to track the seasonal purchase. If a "
          "user makes a purchase during any seasonal time (Mother’s Day, Diwali, Valentine's "
          "Day), we will assign based on internal heuristic.",
        ),
        ListItem('Month_SeasonalPurchase: Month of the special day considered for seasonal purchase.'),
      ]),
      Para(
        'The other attributes like, OS, Search Engine, Zone, Type of Traffic, Customer Type, '
        'Gender, Cookies Setting, Education, Marital Status and Weekend Purchase are '
        'self-explanatory variables',
      ),
      Para(
        'Notebook link - '
        '[here](https://github.com/Nailsonseat/E-commerce-Shopper-s-Behaviour-Understanding/blob/9e21f6a459771c49f8afa2f8acb6526d66a8c63f/Final%20Notebook.ipynb)',
      ),
    ],
  ),
  StackSection(
    title: 'Techstack',
    items: [
      StackItem(
        name: 'Scikit-Learn',
        url: 'https://scikit-learn.org/stable/',
        role: 'Machine learning in Python',
        asset: 'lib/assets/icons/tech_stack/scikit-learn.svg',
      ),
      StackItem(
        name: 'NumPy',
        url: 'https://numpy.org/doc/',
        role: 'Scientific computing in Python',
        asset: 'lib/assets/icons/tech_stack/numpy.svg',
      ),
      StackItem(
        name: 'Pandas',
        url: 'https://pandas.pydata.org/docs/',
        role: 'Data manipulation and analysis',
        asset: 'lib/assets/icons/tech_stack/pandas.svg',
      ),
      StackItem(
        name: 'XGBoost',
        url: 'https://xgboost.readthedocs.io/en/latest/',
        role: 'Optimized gradient boosting',
        asset: 'lib/assets/icons/tech_stack/xgboost.svg',
      ),
      StackItem(
        name: 'Matplotlib',
        url: 'https://matplotlib.org/stable/contents.html',
        role: 'Static, animated and interactive plots',
        asset: 'lib/assets/icons/tech_stack/matplotlib.svg',
      ),
      StackItem(
        name: 'Seaborn',
        url: 'https://seaborn.pydata.org/introduction.html',
        role: 'Statistical graphics on top of Matplotlib',
        asset: 'lib/assets/icons/tech_stack/seaborn.svg',
      ),
    ],
  ),
  TextSection(
    content: [
      SubHeading('Usage:'),
      Bullets([
        ListItem(
          '**[Scikit-Learn](https://scikit-learn.org/stable/):** Scikit-Learn is a powerful '
          'library for machine learning in Python. It provides efficient tools for data '
          'analysis and modeling, making it an essential choice for data scientists and '
          'researchers.',
        ),
        ListItem(
          '**[NumPy](https://numpy.org/doc/):** NumPy is a fundamental package for scientific '
          'computing in Python. It provides support for large, multi-dimensional arrays and '
          'matrices, along with a variety of mathematical functions.',
        ),
        ListItem(
          '**[Pandas](https://pandas.pydata.org/docs/):** Pandas is a versatile data '
          'manipulation and analysis library. It offers data structures and functions needed '
          'to work with structured data efficiently.',
        ),
        ListItem(
          "**[XGBoost](https://xgboost.readthedocs.io/en/latest/):** XGBoost is an optimized "
          "gradient boosting library known for its speed and performance in machine learning "
          "competitions. It's widely used for regression and classification problems.",
        ),
        ListItem(
          "**[Matplotlib](https://matplotlib.org/stable/contents.html):** Matplotlib is a "
          "comprehensive library for creating static, animated, and interactive "
          "visualizations in Python. It's a valuable tool for data visualization and "
          "exploration.",
        ),
        ListItem(
          '**[Seaborn](https://seaborn.pydata.org/introduction.html):** Seaborn is built on '
          'top of Matplotlib and provides an interface for creating informative and '
          'attractive statistical graphics. It simplifies complex data visualizations.',
        ),
      ]),
    ],
  ),
  TextSection(
    title: 'Classifiers Used',
    content: [
      Para(
        'The project incorporates a wide range of machine learning classifiers to analyze and '
        'predict user behavior. The following algorithms have been utilized:',
      ),
      Bullets([
        ListItem(
          '**K-Nearest Neighbors (KNN) Classifier:**\nKNN is used to classify users based on '
          'their similarity to others in the dataset. It predicts whether a user will buy a '
          'product by considering the behaviors of similar users.',
        ),
        ListItem(
          '**Support Vector Machine (SVM) Classifier:**\nSVM is applied to create a hyperplane '
          'that optimally separates users into purchase and non-purchase categories, '
          'maximizing the margin between the two classes.',
        ),
        ListItem(
          '**XGBoost (Extreme Gradient Boosting) Classifier:**\nXGBoost is a powerful boosting '
          'technique that creates an ensemble of weak learners to improve predictive accuracy.',
        ),
        ListItem(
          '**Decision Tree Classifier:**\nDecision trees are used to create a hierarchical '
          'model that splits users based on the most influential features to make predictions.',
        ),
        ListItem(
          '**Random Forest Classifier:**\nRandom Forests are an ensemble method that leverages '
          'multiple decision trees to achieve better generalization and reduce over-fitting.',
        ),
        ListItem(
          '**Multilayer Perceptron (MLP) Classifier:**\nMLP is a deep learning model that uses '
          'artificial neural networks to learn complex patterns in the data.',
        ),
        ListItem(
          '**Ensemble Learning:**\nThe project employs ensemble techniques such as bagging and '
          'boosting to combine the predictions of multiple models for improved accuracy and '
          'robustness.',
        ),
        ListItem(
          '**Voting Classifier:**\nIn the final stage, a voting classifier is implemented, '
          'combining the outputs of three classifiers: Decision Tree Classifier, Bagged '
          'Decision Tree Classifier, and MLP Classifier. The voting classifier selects the '
          'most frequent class predicted by the individual models, leading to a robust and '
          'balanced prediction.',
        ),
      ]),
      SubHeading('Hyper parameter Tuning:'),
      Para(
        "To optimize the performance of each classifier, hyper parameter tuning is conducted. "
        "Hyper parameter tuning involves searching for the best set of hyper parameters that "
        "maximize the model's predictive capabilities. Techniques like Grid Search or Random "
        "Search are employed to fine-tune the model parameters.",
      ),
      Para(
        'The "E-commerce Shopper\'s Behaviour Understanding" project represents a significant step '
        'in analyzing customer behavior and predicting purchase decisions in the e-commerce '
        'domain. With the integration of various machine learning algorithms, ensemble '
        'techniques, and hyper parameter tuning, the model offers valuable insights to e-commerce '
        'businesses, enabling them to make data-driven decisions and enhance the shopping '
        'experience for their customers.',
      ),
    ],
  ),
  TextSection(
    title: 'Results',
    content: [
      SubHeading('Correlation'),
      Para(
        'Most correlation is observed between features dealing with the duration in which the '
        'visitor interacts or just says on a certain page. Also the number of times a page was '
        'visited.',
      ),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/ecommerce_shoppers_behaviour_and_understanding/e_comm_heatmap.png',
    caption: 'Correlation heatmap',
    figure: 1,
    aspectRatio: 1.165,
    natural: true,
  ),
  TextSection(
    content: [
      SubHeading('Accuracy of all the models'),
      Para(
        "So the top models in terms of accuracy here is the Decision Tree Classifier (CART) on "
        "Bagging Classifier and also is tuned for hyper-parameters. Voting classifier with has "
        "been fed three models - MLP classifier, CART Tuned, CART Tuned Bagged. I really had high "
        "hopes with the Voting classifier but it didn't perform as expected and came in the "
        "second place. The third place is tied with many classifiers.",
      ),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/ecommerce_shoppers_behaviour_and_understanding/e_comm_accuracy.png',
    caption: 'Accuracy of all the models',
    figure: 2,
    aspectRatio: 2.03,
    natural: true,
  ),
  TextSection(
    content: [
      SubHeading('Precision of all the models'),
      Para(
        'The precision seems low indicating more work to be done. If I had to go back and make '
        'some changes i would probably do some sampling so that the distribution is somewhat '
        'balanced and then run everything over again.',
      ),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/ecommerce_shoppers_behaviour_and_understanding/e_comm_precision.png',
    caption: 'Precision of all the models',
    figure: 3,
    aspectRatio: 2.019,
    natural: true,
  ),
  TextSection(
    content: [
      SubHeading('Recall of all the models'),
      Para(
        "SVM takes the lead on this. I think i could've added some more classifiers to the voting "
        "classifier.",
      ),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/ecommerce_shoppers_behaviour_and_understanding/e_comm_recall.png',
    caption: 'Recall of all the models',
    figure: 4,
    aspectRatio: 2.019,
    natural: true,
  ),
  TextSection(
    content: [
      SubHeading('F1 of all the models'),
      Para(
        'F1 score is the culmination for precision and recall, here the SVM takes the lead. But '
        'my final submission was done with the voting classifier.',
      ),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/ecommerce_shoppers_behaviour_and_understanding/e_comm_f1.png',
    caption: 'F1 of all the models',
    figure: 5,
    aspectRatio: 2.019,
    natural: true,
  ),
];
