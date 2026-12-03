import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/letstalkk.dart';

import 'ecom_group_checks.dart';

void main() {
  test('is the Description section of the old page, without its "Under Construction" placeholder', () {
    expect(titlesOf(letsTalkkSections()), ['Description']);
  });

  expectSectionsLayOut(letsTalkkSections);
  expectContentFileIsClean('lib/content/letstalkk.dart');
  expectTextKept(letsTalkkSections, [
    'Technologies Used:',
    'WhatsApp-Discord Fusion: Letstalkk brings together the best of both worlds',
    'Firebase Realtime Database is utilized to ensure fast and efficient chatting capabilities',
  ]);
}
