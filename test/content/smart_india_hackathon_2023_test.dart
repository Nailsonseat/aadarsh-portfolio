import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/smart_india_hackathon_2023.dart';
import 'package:portfolio_website/sections/media/document_section.dart';
import 'package:portfolio_website/sections/media/image_section.dart';

import '../sections/section_harness.dart';
import 'hackathon_content_support.dart';

void main() {
  const file = 'lib/content/smart_india_hackathon_2023.dart';

  test('keeps the sections in order, with the two documents between the text', () {
    final sections = smartIndiaHackathon2023Sections();
    expect(tocTitles(sections), ['Description', 'Our Presentation', 'Our Project Report', 'Hackathon Results']);
    final documents = sections.whereType<DocumentSection>().toList();
    expect(documents.map((d) => d.pages), [4, 8]);
    expect(documents.map((d) => d.size), ['494 KB', '353 KB']);
    expect(documents.every((d) => d.url.endsWith('.pdf')), isTrue);
  });

  test('shows the internal results table as a picture with its caption', () {
    final image = smartIndiaHackathon2023Sections().whereType<ImageSection>().single;
    expect(image.caption, 'Internal Results');
    expect(image.asset, endsWith('internal_results.jpeg'));
  });

  expectAssetsExist(file);
  expectNoHtmlLeftovers(file);
  expectLaysOut(smartIndiaHackathon2023Sections);

  testWidgets('every write-up is on the page', (tester) async {
    await pumpSection(tester, AllSections(smartIndiaHackathon2023Sections()), width: 1072);
    await settle(tester);

    expectSentences(tester, [
      // description.html
      'The Smart India Hackathon (SIH) is a nationwide initiative in India',
      "Launched in 2017 by the Ministry of Education's Innovation Cell",
      'collaborate on solving pressing challenges.',
      // internals.html
      'we had to present our idea to the experts.',
      'I was the one who gave the presentation and our team 404 Founders came on top with 78.33 points.',
    ]);
  });
}
