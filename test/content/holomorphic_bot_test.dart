import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/holomorphic_bot.dart';

import 'ecom_group_checks.dart';

void main() {
  test('is the Description section of the old page, without its "Under Construction" placeholder', () {
    expect(titlesOf(holomorphicBotSections()), ['Description']);
  });

  expectSectionsLayOut(holomorphicBotSections);
  expectContentFileIsClean('lib/content/holomorphic_bot.dart');
  expectTextKept(holomorphicBotSections, [
    'Holomorphic Bot: E-Yantra 22-23',
    'wheels positioned 120 degrees apart',
    'ROS Noetic Ninjemys and Gazebo',
  ]);
}
