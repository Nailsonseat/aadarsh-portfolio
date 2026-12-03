import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/ondc_build_for_bharat.dart';
import 'package:portfolio_website/sections/media/image_section.dart';
import 'package:portfolio_website/sections/media/video_section.dart';

import '../sections/section_harness.dart';
import 'hackathon_content_support.dart';

void main() {
  const file = 'lib/content/ondc_build_for_bharat.dart';

  test('keeps the sections in order, with the prototype video last', () {
    final sections = ondcBuildForBharatSections();
    expect(tocTitles(sections), [
      'Description',
      'Conditions',
      'Team',
      'Project',
      'Conclusion',
      'Results',
      'Prototype Demo',
    ]);
    final video = sections.last as VideoSection;
    expect(video.videoLink, 'https://youtu.be/BMog5sdsCuQ');
  });

  test('shows the five screens of the prototype, each with a caption', () {
    final images = ondcBuildForBharatSections().whereType<ImageSection>().toList();
    expect(images.map((i) => i.caption), [
      'Landing Page',
      'Add Product',
      'Loading Page',
      'Product Edit/Confirmation Page',
      'Metrics',
    ]);
    expect(images.every((i) => i.asset != null && i.title.isEmpty), isTrue);
  });

  expectAssetsExist(file);
  expectNoHtmlLeftovers(file);
  expectLaysOut(ondcBuildForBharatSections);

  testWidgets('every write-up is on the page', (tester) async {
    await pumpSection(tester, AllSections(ondcBuildForBharatSections()), width: 1072);
    await settle(tester);

    expectSentences(tester, [
      // description.html
      'The Open Network for Digital Commerce (ONDC) is a government initiative',
      'Provide a mechanism to measure the throughput of digitization',
      'This catalog is to be digitized using a combination of intuitive interfaces',
      // conditions.html
      'Deploying your projects/POCs/MVPs on Google Cloud is mandatory',
      'You can create a team of up to 4 members.',
      // team.html
      'Team leader of the team Hare & Tortoise.',
      'gluing all the bits and pieces together till 4:30 AM in the morning 😵‍💫',
      'he made a comprehensive backend spread sheet',
      'His counsel towards the designing the framework of the prototype has been a great help.',
      // project.html
      'A simple grid builder to display the added products',
      'the most amount of async and Future related code I have ever written.',
      'before adding it to the list of products in the landing page.',
      'average time taken to each input to process.',
      // conclusion.html
      'seamlessly list a product with unstructured data in Indic languages',
      // results.html
      'declared as the runner up of the hackathon',
      '100K USD worth of GCP credits',
    ]);
    for (final heading in [
      'ONDC Build for Bharat',
      'Overview',
      'Aim',
      'Problem Statement',
      'Landing Page',
      'Metrics',
    ]) {
      expect(find.text(heading), findsAtLeastNWidgets(1), reason: heading);
    }
  });
}
