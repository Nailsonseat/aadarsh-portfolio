import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/shell_ai_hackathon.dart';
import 'package:portfolio_website/sections/eng/stack_section.dart';
import 'package:portfolio_website/sections/media/image_section.dart';
import 'package:portfolio_website/sections/text_markup.dart';
import 'package:portfolio_website/sections/text_section.dart';

import '../sections/section_harness.dart';
import 'hackathon_content_support.dart';

void main() {
  const file = 'lib/content/shell_ai_hackathon.dart';

  test('keeps the sections in order', () {
    expect(tocTitles(shellAiHackathonSections()), ['Description', 'Tech Stack', 'Project', 'Results']);
  });

  test('the tech stack has the four logos, and the usage text keeps the links of the logos', () {
    final sections = shellAiHackathonSections();
    final stack = sections.whereType<StackSection>().single;
    expect(stack.items.map((i) => i.name), ['Scikit-learn', 'TensorFlow', 'NumPy', 'Matplotlib']);
    expect(stack.items.every((i) => i.asset!.endsWith('.svg')), isTrue);

    final usage = sections[2] as TextSection;
    final bullets = usage.content.whereType<Bullets>().single;
    final urls = [for (final item in bullets.items) parseInline(item.markup).first.url];
    expect(urls, [
      'https://scikit-learn.org',
      'https://www.tensorflow.org',
      'https://numpy.org',
      'https://matplotlib.org',
    ]);
    expect(parseInline(bullets.items.first.markup).first.bold, isTrue);
  });

  test('shows the four figures in the order of the write-up', () {
    final images = shellAiHackathonSections().whereType<ImageSection>().toList();
    expect(images.map((i) => i.caption), ['Initial Biomass Image', 'Solution Flow Image', 'Unclustered', 'Clustered']);
  });

  expectAssetsExist(file);
  expectNoHtmlLeftovers(file);
  expectLaysOut(shellAiHackathonSections);

  testWidgets('every write-up is on the page', (tester) async {
    await pumpSection(tester, AllSections(shellAiHackathonSections()), width: 1072);
    await settle(tester);

    expectSentences(tester, [
      // description.html
      'forecast the spatial distribution of biomass availability in the given region',
      // techstack.html
      'It is built on NumPy, SciPy, and matplotlib.',
      'lets researchers push the state-of-the-art in ML',
      'a powerful N-dimensional array object',
      'It makes easy things easy and hard things possible with its flexible and robust API.',
      // project.html
      'The geographic region is divided into equisised grid blocks',
      'Bales of biomass will be collected from these Harvesting Sites',
      'apply LSTM model to forecast the biomass availability in the given region.',
      'We also tried to select the optimal location for all the assets in the supply chain',
      // results.html
      'we got the score of 19/100',
      'it was a great learning experience, regardless of the end result.',
    ]);
    expect(find.text('Usage:'), findsOneWidget);
  });
}
