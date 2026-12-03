import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/yoshop_web_scraper.dart';

import 'ecom_group_checks.dart';

void main() {
  test('is the Description section of the old page, without its "Under Construction" placeholder', () {
    expect(titlesOf(yoshopWebScraperSections()), ['Description']);
  });

  expectSectionsLayOut(yoshopWebScraperSections);
  expectContentFileIsClean('lib/content/yoshop_web_scraper.dart');
  expectTextKept(yoshopWebScraperSections, [
    'Category-wise Item Count:',
    'The Web Scraper for Yoshops is a powerful data extraction tool',
    'https://yoshops.com',
  ]);
}
