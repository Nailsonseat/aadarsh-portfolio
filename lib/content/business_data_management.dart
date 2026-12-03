import '../sections/media/document_section.dart';
import '../sections/project_section.dart';
import '../sections/text_section.dart';

const String _documents =
    'https://raw.githubusercontent.com/Nailsonseat/Portfolio_Website/master/lib/pages/projects/business_data_management';

/// Business Data Management's page: the description and the four documents of
/// the capstone.
List<ProjectSection> businessDataManagementSections() => [
  const TextSection(
    title: 'Description',
    content: [
      Para(
        'BDM Capstone Project is an independent research project where the student is expected to reach out to a '
        'business firm (either from organized sectors viz., well established businesses in manufacturing, IT, '
        'automobile sectors etc. which has excellent systems in place to handle and manage data or from an '
        'unorganized sectors like Kirana stores, vegetable vendors etc. which do not maintain proper records), '
        'identify the issues or the problem(s) they face, collect primary data pertaining to it, clean the data, '
        'analyze it, and provide novel/ valuable insights to the decision maker(s).',
      ),
    ],
  ),
  const DocumentSection(title: 'Proposal', url: '$_documents/proposal.pdf', pages: 6, size: '486 KB'),
  const DocumentSection(title: 'Interim Report', url: '$_documents/mid_report.pdf', pages: 9, size: '524 KB'),
  const DocumentSection(title: 'Final Report', url: '$_documents/final_submission.pdf', pages: 18, size: '796 KB'),
  const DocumentSection(title: 'Presentation', url: '$_documents/presentation.pdf', pages: 9, size: '957 KB'),
];
