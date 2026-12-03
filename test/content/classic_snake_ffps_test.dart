import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/content/classic_snake_ffps.dart';
import 'package:portfolio_website/sections/eng/stack_section.dart';
import 'package:portfolio_website/sections/media/image_section.dart';

import 'ecom_group_checks.dart';

void main() {
  test('keeps the section titles of the old page, in order', () {
    expect(titlesOf(classicSnakeSections()), ['Description', 'Tech Stack', 'The Game', 'Conclusion']);
  });

  test('shows the four screenshots and C++', () {
    final sections = classicSnakeSections();
    expect(sections.whereType<ImageSection>(), hasLength(4));
    expect(sections.whereType<StackSection>().single.items.single.name, 'C++');
  });

  expectSectionsLayOut(classicSnakeSections);
  expectContentFileIsClean('lib/content/classic_snake_ffps.dart', minAssets: 5);
  expectTextKept(classicSnakeSections, [
    'The Classic Snake Game in C++ is a simple yet addictive game',
    "Pixels updated only when needed: The game follows a similar method as the 'Dirty Region'",
    'Body Color: Customize the color of the snake\'s body to make it distinct from the background.',
    'File Handling for Customizability Settings:',
    'C++ is a powerful general-purpose programming language created by Bjarne Stroustrup',
    'The original version didn\'t even have a menu.',
    'Exit This is the option that the user will use to quit the game.',
    '7 options for snake\'s body color',
    'This is me digging through the old discontinued conio.h header',
    'I used ASCII code to capture keyboard input',
  ]);
}
