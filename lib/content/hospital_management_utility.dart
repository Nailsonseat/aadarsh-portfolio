import '../sections/project_section.dart';
import '../sections/text_section.dart';

/// The hospital management utility's page: the description and its features.
List<ProjectSection> hospitalManagementUtilitySections() => [
  const TextSection(
    title: 'Description',
    content: [
      SubHeading('Hospital Management Utility'),
      Para(
        'The "Hospital Management Utility" is a C++ application designed to efficiently manage patients\' '
        'appointments and medical histories. Operating entirely in the console window, this application streamlines '
        'the process of recording patient details, medical history, and scheduling appointments, ensuring smooth and '
        'organized patient management.',
      ),
      SubHeading('Features:'),
      Bullets([
        ListItem(
          '**Patient Details:** The application allows healthcare providers to input patients\' essential '
          'information, including their name, age, and gender, creating a comprehensive database of patient records.',
        ),
        ListItem(
          "**Medical History:** Patients' medical histories are recorded in detail, allowing healthcare professionals "
          'to access vital medical information during consultations and treatments.',
        ),
        ListItem(
          '**Appointment Scheduling:** The application automates the process of assigning appointment times to '
          'patients, ensuring a 30-minute margin between appointments to prevent overlaps and overwork for '
          'healthcare providers. This feature helps maintain a well-organized schedule and ensures that each patient '
          'receives ample attention and care.',
        ),
        ListItem(
          "**File Handling:** The application employs file handling to save patients' data in binary format, "
          'providing a secure and efficient method of storing patient records. This enables easy retrieval and '
          'updating of patient information whenever necessary.',
        ),
        ListItem(
          '**Search Engine with Filters:** The search engine within the application enables users to find specific '
          'patients based on their name, age, gender, and appointment time. The built-in filters streamline the '
          'process of locating patient records, facilitating quick access to relevant information.',
        ),
      ]),
    ],
  ),
];
