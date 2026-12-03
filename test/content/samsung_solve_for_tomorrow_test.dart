import 'package:flutter/painting.dart' show BoxFit;
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/samsung_solve_for_tomorrow.dart';
import 'package:portfolio_website/sections/media/image_section.dart';

import '../sections/section_harness.dart';
import 'hackathon_content_support.dart';

void main() {
  const file = 'lib/content/samsung_solve_for_tomorrow.dart';

  test('keeps the sections in order', () {
    expect(tocTitles(samsungSolveForTomorrowSections()), ['Description', 'Journey', 'Next Step']);
  });

  test('shows the certificate and the shortlist letter, the letter whole inside its frame', () {
    final images = samsungSolveForTomorrowSections().whereType<ImageSection>().toList();
    expect(images.map((i) => i.caption), ['Certificate', 'Shortlist']);
    expect(images.last.fit, BoxFit.contain);
  });

  expectAssetsExist(file);
  expectNoHtmlLeftovers(file);
  expectLaysOut(samsungSolveForTomorrowSections);

  testWidgets('every write-up is on the page', (tester) async {
    await pumpSection(tester, AllSections(samsungSolveForTomorrowSections()), width: 1072);
    await settle(tester);

    expectSentences(tester, [
      // description.html
      'Samsung Solve for Tomorrow is a national competition',
      'Participants can win substantial prizes, training from FITT Delhi and visit to Samsung R&D center.',
      'inspire the next generation of innovators and leaders.',
      // journey.html
      'Our team did many meeting and brain stormed Gricycle.',
      'we were awarded the certificate of participation.',
      "applications received on the website from all over India will go through experts' radar",
      'select Top 100 teams (50 teams from school track and 50 teams from youth track)',
      // next_step.html
      'we are expected to present on 17th July 2024',
    ]);
    expect(find.text('Application'), findsOneWidget);
    expect(find.text('Shortlisted'), findsOneWidget);
  });
}
