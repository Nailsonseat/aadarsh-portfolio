import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/ecommerce_shoppers.dart';
import 'package:portfolio_website/sections/eng/stack_section.dart';
import 'package:portfolio_website/sections/media/image_section.dart';

import 'ecom_group_checks.dart';

void main() {
  test('keeps the section titles of the old page, in order', () {
    expect(titlesOf(ecommerceShoppersSections()), ['Description', 'Techstack', 'Classifiers Used', 'Results']);
  });

  test('shows the five result charts and the six libraries', () {
    final sections = ecommerceShoppersSections();
    expect(sections.whereType<ImageSection>(), hasLength(5));
    expect(sections.whereType<StackSection>().single.items.map((i) => i.name), [
      'Scikit-Learn',
      'NumPy',
      'Pandas',
      'XGBoost',
      'Matplotlib',
      'Seaborn',
    ]);
  });

  expectSectionsLayOut(ecommerceShoppersSections);
  expectContentFileIsClean('lib/content/ecommerce_shoppers.dart', minAssets: 11);
  expectTextKept(ecommerceShoppersSections, [
    'my first Kaggle competition project',
    'ProductDesriptionPage: Number of times visited this page.',
    'Notebook link - here',
    'NumPy: NumPy is a fundamental package for scientific computing in Python.',
    'Seaborn: Seaborn is built on top of Matplotlib',
    'The voting classifier selects the most frequent class predicted by the individual models',
    'Hyper parameter Tuning:',
    'SVM takes the lead on this.',
    'But my final submission was done with the voting classifier.',
  ]);
}
