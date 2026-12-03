import '../sections/eng/stack_section.dart';
import '../sections/media/image_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// Classic Snake, focused FPS: the sections of its project page.
List<ProjectSection> classicSnakeSections() => const [
  TextSection(
    title: 'Description',
    content: [
      SubHeading('Classic Snake Game in C++'),
      Para(
        'The Classic Snake Game in C++ is a simple yet addictive game that runs in the command '
        'line interface. It offers a nostalgic experience for players, bringing back memories of '
        'the early days of computer gaming. Despite its simple text-based nature, the game '
        'provides hours of entertainment and challenges players to beat their own high scores.',
      ),
      Bullets([
        ListItem(
          "**Pixels updated only when needed:**\nThe game follows a similar method as the "
          "'Dirty Region', where instead of rendering the entire frame, the parts of frames "
          "are updated where the objets are updated",
        ),
        ListItem(
          '**No Graphics, Pure Command Line Game:**\nThe game is entirely text-based and runs '
          'in the command line interface. Players control the snake using the arrow keys to '
          'navigate through the grid.',
        ),
        ListItem(
          "**Overlay Scoreboard:**\nThe game features an overlay scoreboard that displays the "
          "player's current score and highest score achieved in the current session. Players "
          "can aim to beat their own records and compete with friends for the top spot on the "
          "scoreboard.",
        ),
        ListItem(
          '**Customizability Options:**\nThe game offers various customizability options to make the '
          'experience unique for each player. Players can customize the following aspects of the '
          'game:',
          children: [
            ListItem(
              "**Snake Head Shape:**\nPlayers can choose from different shapes for the snake's "
              "head, such as square, triangle, or circle.",
            ),
            ListItem(
              "**Snake Head Color:**\nCustomize the color of the snake's head to make it stand "
              "out on the grid.",
            ),
            ListItem(
              '**Food Shape:**\nPlayers can select the shape of the food that the snake eats, '
              'such as square or circle.',
            ),
            ListItem(
              '**Food Shape Color:**\nCustomize the color of the food shape to make it '
              'visually appealing.',
            ),
            ListItem(
              "**Body Shape:**\nChoose from various shapes for the snake's body segments, like "
              "rectangle or oval.",
            ),
            ListItem(
              "**Body Color:**\nCustomize the color of the snake's body to make it distinct "
              "from the background.",
            ),
          ],
        ),
        ListItem(
          '**File Handling for Customizability Settings:**\nThe game uses file handling to '
          'save the customizability settings in binary format. This way, players can have '
          'their preferred settings every time they launch the game, even after closing it.',
        ),
      ]),
    ],
  ),
  StackSection(
    title: 'Tech Stack',
    items: [
      StackItem(
        name: 'C++',
        url: 'https://isocpp.org/',
        role: 'General-purpose programming language',
        asset: 'lib/assets/icons/tech_stack/cpp.svg',
      ),
    ],
  ),
  TextSection(
    content: [
      SubHeading('Usage:'),
      Bullets([
        ListItem(
          "**[C++](https://isocpp.org/)** is a powerful general-purpose programming language "
          "created by Bjarne Stroustrup as an extension of the C programming language. It's "
          "widely used for developing system and application software, game development, and "
          "more.",
        ),
      ]),
    ],
  ),
  TextSection(
    title: 'The Game',
    content: [
      SubHeading('A brand new Menu'),
      Para(
        "The original version didn't even have a menu. This is a brand new menu that I have "
        "created. It is a simple menu with a few options. The menu is as follows:",
      ),
      Numbered([
        ListItem(
          '**Start**\nThis is the main option. It is the option that the user will use to play '
          'the game. When the user clicks on this option, the game will start.',
        ),
        ListItem(
          '**Options**\nThis is the option that the user will use to change the settings of '
          'the game. When the user clicks on this option, the game will take the user to the '
          'options menu.',
        ),
        ListItem(
          '**Exit**\nThis is the option that the user will use to quit the game. When the user '
          'clicks on this option, the game will quit.',
        ),
      ]),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/classic_snake/menu.png',
    caption: 'Menu',
    figure: 1,
    aspectRatio: 1.684,
    natural: true,
  ),
  TextSection(
    content: [
      SubHeading('Options Section'),
      Para(
        'The options section is where the user can change the appearance of the snake and the '
        'food. All of these options are created using Unicode characters. There are six '
        'appearance options for the snake and the food. The options are as follows:',
      ),
      Bullets([
        ListItem("2 options for snake's body"),
        ListItem("2 options for snake's head"),
        ListItem('4 options for food'),
        ListItem('4 options for food color'),
        ListItem("7 options for snake's head color"),
        ListItem("7 options for snake's body color"),
      ]),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/classic_snake/options.png',
    caption: 'Options',
    figure: 2,
    aspectRatio: 1.628,
    natural: true,
  ),
  TextSection(
    content: [
      SubHeading('Gameplay'),
      Para(
        'The gameplay is simple. The user controls the snake using the arrow keys or WASD. The '
        'snake has to eat the food to grow. The walls are not solid, so the snake can go through '
        'the walls and come out of the other side. The game ends when the snake collides with '
        'itself.',
      ),
      Para(
        'The coordinates of the snake and the food are stored in a list vector and its length is '
        'increased everytime the snake eats the food. The upper right corner of the screen shows '
        'the score of the player.',
      ),
      Para(
        "The focused frames per second basically means that the game doesn't loop the terminal on "
        "which the game is displayed row or column wise, but just jumps to the coordinates "
        "straightaway. This is me digging through the old discontinued conio.h header and making "
        "some adjustments to use it in the game.",
      ),
    ],
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/classic_snake/gameplay.png',
    caption: 'Gameplay',
    figure: 3,
    aspectRatio: 1.513,
    natural: true,
  ),
  ImageSection(
    asset: 'lib/assets/images/project_images/classic_snake/gameplay_two.png',
    caption: 'Gameplay',
    figure: 4,
    aspectRatio: 1.587,
    natural: true,
  ),
  TextSection(
    title: 'Conclusion',
    content: [
      Para(
        'This was the first solo passion project that I have ever done without looking any video '
        'online. I have learned a lot from this project. This was also the first time I learned '
        'about dynamic arrays called vectors and how to use them in C++. I used ASCII code to '
        'capture keyboard input to the point where I still remember some of the keyboard ASCII to '
        'this date as im writing this. This is also the first time I ever used the concept of '
        'modularity in my code. I have learned a lot from this project and it has helped me to '
        'become a better programmer.',
      ),
    ],
  ),
];
