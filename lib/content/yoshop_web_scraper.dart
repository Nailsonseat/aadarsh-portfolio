import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// Yoshop Web Scraper: the sections of its project page.
List<ProjectSection> yoshopWebScraperSections() => const [
  TextSection(
    title: 'Description',
    content: [
      SubHeading('Web Scraper using Python Beautiful Soup for Yoshops'),
      Para(
        'The Web Scraper for Yoshops is a powerful data extraction tool built using Python and '
        'Beautiful Soup library. Its purpose is to efficiently navigate through the multitude of '
        'web pages on the website https://yoshops.com and gather valuable data regarding the '
        'count of items available in each category. By automating the data collection process, '
        'the web scraper provides valuable insights into the product distribution across '
        'different categories on Yoshops.',
      ),
      SubHeading('Features and Functionality:'),
      Bullets([
        ListItem(
          '**Python and Beautiful Soup:**\nThe scraper is written in Python, a versatile '
          'programming language known for its ease of use and powerful data manipulation '
          'capabilities. It leverages the Beautiful Soup library, a popular Python library '
          'for web scraping, to parse and extract relevant information from the HTML content '
          'of the web pages.',
        ),
        ListItem(
          "**Web Page Navigation:**\nThe scraper efficiently navigates through the web pages "
          "of Yoshops, following links and traversing the website's hierarchical structure to "
          "explore each category page and fetch the item counts.",
        ),
        ListItem(
          '**Category-wise Item Count:**\nThe primary objective of the web scraper is to fetch '
          'the category-wise count of items available on Yoshops. It meticulously extracts '
          'the required data from the HTML elements, ensuring accuracy and completeness of '
          'the item counts in each category.',
        ),
      ]),
    ],
  ),
];
