import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// Machine Learning: the sections of its project page.
List<ProjectSection> machineLearningSections() => const [
  TextSection(
    title: 'Description',
    content: [
      SubHeading('Machine Learning Essentials Repository'),
      Para(
        'Welcome to the "Machine Learning Essentials" repository, your go-to repository for '
        'hard-coded implementations of fundamental machine learning algorithms. Developed from '
        'scratch, emphasizing simplicity and transparency, using basic libraries like Matplotlib, '
        'NumPy, and Pandas.',
      ),
      SubHeading('Key Algorithms:'),
      Bullets([
        ListItem(
          '**K-Means Clustering:**\nDiscover the power of unsupervised learning with our '
          'hard-coded implementation of the classic K-Means clustering algorithm. Understand '
          'how this versatile algorithm clusters data points into groups, facilitating '
          'pattern discovery and segmentation.',
        ),
        ListItem(
          '**K-Means++:**\nDive into the enhanced version of K-Means with K-Means++ and '
          'explore how it optimizes the initial centroids selection, improving the efficiency '
          'and robustness of the clustering process.',
        ),
        ListItem(
          '**Linear Regression:**\nUnravel the fundamentals of supervised learning with our '
          'implementation of Linear Regression. Witness how this simple yet powerful '
          'algorithm predicts continuous values based on input features.',
        ),
        ListItem(
          '**Linear Regression Gradient Descent:**\nDelve deeper into Linear Regression by '
          'exploring Gradient Descent, a vital optimization technique used to fine-tune the '
          'regression model for better accuracy and performance.',
        ),
        ListItem(
          "**Naive Bayes Classifier:**\nExperience the realm of probabilistic classifiers with "
          "our Naive Bayes implementation. Discover how this algorithm excels in handling "
          "high-dimensional data and making predictions based on Bayes' theorem.",
        ),
        ListItem(
          '**Polynomial Regression:**\nElevate your regression skills with Polynomial '
          'Regression, an extension of linear regression that models nonlinear relationships '
          'between variables.',
        ),
        ListItem(
          '**Regularization Techniques:**\nGain insights into techniques like L1 and L2 '
          'regularization, essential for preventing over-fitting and optimizing model '
          'performance.',
        ),
        ListItem(
          '**Support Vector Machine (SVM):**\nUnleash the power of SVM, a popular algorithm '
          'for classification and regression tasks, used extensively in real-world '
          'applications.',
        ),
        ListItem(
          '**Perceptron Algorithm:**\nExplore the world of single-layer neural networks with '
          'our implementation of the Perceptron algorithm, a foundational concept in the '
          'field of deep learning.',
        ),
      ]),
    ],
  ),
];
