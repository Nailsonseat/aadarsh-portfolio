import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/machine_learning.dart';

import 'ecom_group_checks.dart';

void main() {
  test('is the Description section of the old page, without its "Under Construction" placeholder', () {
    expect(titlesOf(machineLearningSections()), ['Description']);
  });

  expectSectionsLayOut(machineLearningSections);
  expectContentFileIsClean('lib/content/machine_learning.dart');
  expectTextKept(machineLearningSections, [
    'Perceptron Algorithm:',
    'hard-coded implementations of fundamental machine learning algorithms',
    'Regularization Techniques: Gain insights into techniques like L1 and L2 regularization',
  ]);
}
