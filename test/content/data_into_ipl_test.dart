import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/data_into_ipl.dart';
import 'package:portfolio_website/sections/media/image_section.dart';

import 'ecom_group_checks.dart';

void main() {
  test('keeps the section titles of the old page, in order', () {
    expect(titlesOf(dataIntoIplSections()), ['Description', 'Dataset', 'Project', 'Results']);
  });

  test('shows the histogram', () {
    expect(dataIntoIplSections().whereType<ImageSection>(), hasLength(1));
  });

  expectSectionsLayOut(dataIntoIplSections);
  expectContentFileIsClean('lib/content/data_into_ipl.dart', minAssets: 1);
  expectTextKept(dataIntoIplSections, [
    'a part of a research initiative at IIT Madras',
    'Ball by Ball Dataset: This dataset contains detailed information',
    'Matches Result Dataset: This dataset provides comprehensive',
    'Classification: This approach assumes that the runs scored by a batsman fall in the range [0,8]',
    'Dataset Descriptions',
    'fielders_involved: Names of fielders involved in the dismissal.',
    'Umpire2: Name of the second umpire.',
    'Player dataset - This dataset contains the details of every player',
    'We made a list of possible runs that can be scored by a batter and bowler in a delivery as [0,1,2,3,4,5,6,7].',
    'we were able to secure first spot in one of the sub categories',
  ]);
}
