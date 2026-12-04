import 'dart:ui' show Color;

import '../sections/data/stats_section.dart';
import '../sections/eng/changelog_section.dart';
import '../sections/eng/diagram_section.dart';
import '../sections/eng/features_section.dart';
import '../sections/eng/links_section.dart';
import '../sections/eng/stack_section.dart';
import '../sections/eng/tabs_section.dart';
import '../sections/media/device_section.dart';
import '../sections/media/gallery_section.dart';
import '../sections/media/image_section.dart';
import '../sections/media/media_picture.dart';
import '../sections/project_section.dart';
import '../sections/story/callout_section.dart';
import '../sections/story/quote_section.dart';
import '../sections/story/split_section.dart';
import '../sections/story/takeaways_section.dart';
import '../sections/story/timeline_section.dart';
import '../sections/text_section.dart';
import '../widgets/shapes.dart' show ShapeKind;
import 'acharya_setu.dart';

const String _images = 'lib/assets/images/project_images/tarklo';
const String _icons = 'lib/assets/icons/tech_stack';

// Tarklo's brand colours (tarklo-design): cobalt is the page colour, marigold
// is Zuro's, coral the teacher's red pen, mint for done.
const Color _cobalt = Color(0xFF2459E8);
const Color _marigold = Color(0xFFFFB81F);
const Color _marigoldSoft = Color(0xFFFFF1CC);
const Color _coral = Color(0xFFFF6B4A);
const Color _mint = Color(0xFF22C08A);

// The desktop wireframes are 16:10; the gallery shows each at 82% of the strip.
const double _screens = 1.6 / .82;

/// Tarklo's page: what it is, the teacher and student sides, how it is built,
/// and the two earlier versions it grew from (Acharya Setu and Lumenslate).
List<ProjectSection> tarkloSections() => [
  const TextSection(
    title: 'Description',
    content: [
      Para(
        'Tarklo is one classroom for teachers and students. It makes the papers, drafts the marking and writes the '
        'reports, so teachers get their evenings back. Students get a patient tutor that helps them reason it out, '
        'one step at a time.',
      ),
      Para(
        'The name is तर्क लो, Hindi for *"reason it out"*. It is the third name for the same idea: it started in '
        '2022 as **Acharya Setu**, was rebuilt in 2025 as **Lumenslate**, and was rebuilt again in 2026 as Tarklo.',
      ),
    ],
  ),
  const TakeawaysSection(
    points: [
      "Teachers spend only 19% of their time teaching. Tarklo takes the paperwork, so that number can grow.",
      '**Zuro** works with the teacher: papers, fresh variants, marking drafts and reports, by text or by voice.',
      '**Pilo** sits with the student: one hint at a time, and a separate guard model stops it from giving the '
          'answer away.',
      'Rebuilt twice since 2022: Acharya Setu, then Lumenslate, now Tarklo.',
    ],
  ),
  const StatsSection(
    stats: [
      StatItem.count(3, 'names since 2022'),
      StatItem.count(19, 'AI agent roles'),
      StatItem.count(8, 'question types'),
      StatItem.count(4, 'app languages'),
    ],
  ),
  const DeviceSection.browser(
    title: 'The front door',
    url: 'tarklo | landing page',
    screenshot: '$_images/landing_full.jpg',
    screenshotLabel: "Tarklo's landing page, top to bottom",
    screenshotCaption: 'The landing page from the design wireframes. Hover to scroll it.',
  ),
  const SplitSection(
    title: 'The problem',
    problem: 'Teaching is more than paperwork',
    problemDetail:
        "Only 19% of a teacher's time goes to teaching. The rest is papers to set, answers to mark, reports to "
        'write and the same doubt answered five times.',
    solution: 'Two AIs, one classroom',
    solutionDetail:
        'Zuro drafts the papers, marks and reports, and the teacher checks and releases them. Pilo answers '
        "students' doubts with hints, and passes the hard ones to the teacher with where they got stuck.",
  ),
  const ImageSection(
    title: 'Meet Zuro and Pilo',
    asset: '$_images/mascots.jpg',
    caption: 'Zuro, a marigold paper plane, is the teacher\'s AI. Pilo, a round blue buddy, is the student\'s.',
    aspectRatio: 1824 / 858,
    natural: true,
  ),
  const TabsSection(
    title: 'Two sides of the classroom',
    tabs: [
      TabEntry(
        label: 'Teacher',
        soft: _marigoldSoft,
        strong: _marigold,
        sections: [
          TextSection(
            content: [
              Para(
                'The teacher opens Tarklo to a short list: what to mark, the doubts waiting, and what Zuro has '
                'drafted. Every draft is a card to keep, edit or discard. These screens are from the design '
                'wireframes.',
              ),
            ],
          ),
          GallerySection(
            aspectRatio: _screens,
            images: [
              MediaPicture(
                label: 'Today: what needs the teacher, and what Zuro drafted',
                asset: '$_images/teacher_home.jpg',
              ),
              MediaPicture(
                label: 'Talking to Zuro in Hinglish to set an assignment',
                asset: '$_images/teacher_zuro_voice.jpg',
              ),
              MediaPicture(label: 'Zuro chat with practice sets for two students', asset: '$_images/teacher_zuro.jpg'),
              MediaPicture(
                label: 'Question banks: every question ever set, by type',
                asset: '$_images/teacher_question_banks.jpg',
              ),
              MediaPicture(label: 'A question paper with a PDF export', asset: '$_images/teacher_papers.jpg'),
              MediaPicture(label: 'Doubts from Pilo, grouped into themes', asset: '$_images/teacher_doubts.jpg'),
              MediaPicture(label: 'Reports across every class', asset: '$_images/teacher_reports.jpg'),
              MediaPicture(label: 'Classes, with a nudge from Zuro', asset: '$_images/teacher_classes.jpg'),
            ],
          ),
        ],
      ),
      TabEntry(
        label: 'Student',
        sections: [
          TextSection(
            content: [
              Para(
                'Student screens stay calm on purpose: one task per screen, how long it takes, and feedback that '
                'starts with what went right. Pilo is one tap away, by typing or talking in Hindi, Hinglish or '
                'English.',
              ),
            ],
          ),
          GallerySection(
            aspectRatio: _screens,
            images: [
              MediaPicture(label: 'Today: homework, classes and doubts', asset: '$_images/student_home.jpg'),
              MediaPicture(label: 'Working a question with Pilo beside it', asset: '$_images/student_pilo.jpg'),
              MediaPicture(label: 'Pilo on its own, for any chapter', asset: '$_images/student_pilo_home.jpg'),
              MediaPicture(label: 'Taking a test, one question at a time', asset: '$_images/student_attempt.jpg'),
              MediaPicture(label: 'A marked result with the teacher\'s note', asset: '$_images/student_result.jpg'),
              MediaPicture(label: 'Progress: where marks are lost', asset: '$_images/student_progress.jpg'),
              MediaPicture(label: 'My doubts, and the teacher\'s replies', asset: '$_images/student_doubts.jpg'),
            ],
          ),
          DeviceSection.phone(
            screens: [
              DeviceScreen(label: 'Student home on a phone', asset: '$_images/phone_home.jpg', caption: 'Today'),
              DeviceScreen(label: 'Pilo giving hints in Hinglish', asset: '$_images/phone_pilo.jpg', caption: 'Pilo'),
              DeviceScreen(
                label: 'Passing a doubt to the teacher',
                asset: '$_images/phone_ask_teacher.jpg',
                caption: 'Ask the teacher',
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  const FeaturesSection(
    title: 'What it does',
    items: [
      FeatureItem(
        title: 'Fresh variants',
        text:
            'Questions are saved as templates. Zuro changes the wording or the numbers, so each student gets their '
            'own version and the method stays the same.',
        color: _cobalt,
      ),
      FeatureItem(
        title: 'Zuro, by voice',
        text:
            'Talk to Zuro in Hindi, Hinglish or English. It reads back what it will do and waits for a yes before '
            'it changes anything.',
        color: _marigold,
      ),
      FeatureItem(
        title: 'Pilo, the tutor',
        text: 'One hint at a time. A separate guard model checks every reply so Pilo never hands over the answer.',
        color: _cobalt,
      ),
      FeatureItem(
        title: 'Marking drafts',
        text:
            'Objective answers are marked automatically. For written ones Zuro drafts marks and feedback; the '
            'teacher checks and releases.',
        color: _coral,
      ),
      FeatureItem(
        title: 'Doubts, grouped',
        text: 'When six students stop at the same step, the teacher sees one theme, not six messages.',
        color: _mint,
      ),
      FeatureItem(
        title: 'Four languages',
        text: 'The whole app is in English, हिन्दी, मराठी and தமிழ்.',
        color: _coral,
      ),
    ],
  ),
  const QuoteSection(
    quote: 'Agents propose, the teacher decides.',
    attribution: "Tarklo's one rule for AI: nothing Zuro drafts reaches a student until the teacher releases it",
  ),
  const DiagramSection(
    title: 'How it is built',
    nodes: [
      DiagramNode(kind: 'client', name: 'Flutter app', detail: 'Bloc, web and mobile'),
      DiagramNode(kind: 'api', name: 'tarklo-server', detail: 'Go, Gin, OpenAPI'),
      DiagramNode(kind: 'agents', name: 'AI service', detail: 'Python, Google ADK'),
      DiagramNode(kind: 'model', name: 'Gemini', detail: 'text and Live voice'),
    ],
    links: [
      DiagramLink(label: 'REST + SSE'),
      DiagramLink(label: 'SSE'),
      DiagramLink(label: 'ADK'),
    ],
    note: 'PostgreSQL and Redis jobs beside the server | a Go worker sends the emails',
  ),
  const TextSection(
    content: [
      Para(
        'Answers stream end to end: the AI service sends server-sent events (tokens, steps, cards, a request for '
        'confirmation) through the Go server to the app, so a teacher watches Zuro work instead of waiting for it. '
        'Voice runs over a WebSocket to Gemini Live.',
      ),
      Para(
        'Every agent is a role with its own prompt, and each role can run on a different provider: Gemini by '
        'default, or Anthropic, OpenAI or Sarvam. Only Live voice is fixed to Gemini.',
      ),
    ],
  ),
  const StackSection(
    title: 'Tech stack',
    items: [
      StackItem(
        name: 'Flutter',
        role: 'The app, for web and phones',
        asset: '$_icons/flutter.svg',
        url: 'https://flutter.dev',
      ),
      StackItem(
        name: 'Bloc',
        role: 'State for every screen',
        asset: '$_icons/bloc.svg',
        url: 'https://bloclibrary.dev',
      ),
      StackItem(
        name: 'Go',
        role: 'The API server: Gin, GORM, OpenAPI',
        color: Color(0xFF00ADD8),
        shape: ShapeKind.tile,
        url: 'https://go.dev',
      ),
      StackItem(
        name: 'Python + FastAPI',
        role: 'The AI service',
        color: Color(0xFF3776AB),
        shape: ShapeKind.circle,
        url: 'https://fastapi.tiangolo.com',
      ),
      StackItem(
        name: 'Google ADK',
        role: 'Zuro, Pilo and the specialist agents',
        color: _cobalt,
        shape: ShapeKind.quarter,
        url: 'https://google.github.io/adk-docs/',
      ),
      StackItem(
        name: 'Gemini',
        role: 'Text models and Live voice',
        color: _marigold,
        shape: ShapeKind.triangle,
        url: 'https://ai.google.dev',
      ),
      StackItem(
        name: 'PostgreSQL',
        role: 'Classes, questions and marks',
        color: Color(0xFF336791),
        shape: ShapeKind.tile,
        url: 'https://www.postgresql.org',
      ),
      StackItem(name: 'Redis', role: 'Background jobs with Asynq', asset: '$_icons/redis.svg', url: 'https://redis.io'),
      StackItem(
        name: 'Firebase',
        role: 'Sign-in with Google',
        asset: '$_icons/firebase.svg',
        url: 'https://firebase.google.com',
      ),
    ],
  ),
  const TimelineSection(
    title: 'Three names, one idea',
    items: [
      TimelineItem(
        when: 'Dec 2022',
        what:
            'Acharya Setu: a Flutter and Firebase app that uses GPT to add context to questions and gives each '
            'student their own numbers',
      ),
      TimelineItem(when: '2023', what: 'Sign-in by Google, phone and email, and the first question screens'),
      TimelineItem(when: 'Jun 2025', what: 'Rebuilt as Lumenslate: a Flutter app, a Go server and a Python AI service'),
      TimelineItem(when: 'Nov 2026', what: 'Renamed Tarklo and rebuilt around Zuro and Pilo, in four languages'),
    ],
  ),
  const ChangelogSection(
    title: 'From Acharya Setu to Tarklo',
    from: 'Acharya Setu',
    to: 'Tarklo',
    entries: [
      ChangelogEntry(ChangeKind.changed, 'One Firebase app became a Flutter app, a Go server and a Python AI service'),
      ChangelogEntry(ChangeKind.changed, 'GPT calls became agents with their own roles, prompts and checks'),
      ChangelogEntry(ChangeKind.added, 'Zuro for teachers, with voice in Hindi, Hinglish and English'),
      ChangelogEntry(ChangeKind.added, 'Pilo for students, with a guard against giving answers away'),
      ChangelogEntry(ChangeKind.added, 'Marking, reports, doubts and attendance'),
      ChangelogEntry(ChangeKind.removed, 'Firestore: the data now lives in PostgreSQL'),
    ],
  ),
  TabsSection(
    title: 'Where it started',
    tabs: [
      const TabEntry(
        label: 'Lumenslate, 2025',
        sections: [
          TextSection(
            content: [
              Para(
                'Lumenslate was the first rebuild. The single Firebase app was split into three parts: a Flutter '
                'app, a Go server and a Python AI service with agents.',
              ),
              Bullets([
                ListItem('A chat interface for asking the AI for questions and papers'),
                ListItem('Question variations from a popup, and PDF papers with a watermark'),
                ListItem('Documents the AI could read from (RAG), with their processing status'),
                ListItem('A report-card agent and an assessor agent'),
                ListItem('Classrooms, a student dashboard and email sign-in'),
              ]),
              Para(
                'In November 2026 Lumenslate became Tarklo: a new name, a new design and the work organised '
                'around two characters, Zuro and Pilo.',
              ),
            ],
          ),
        ],
      ),
      TabEntry(
        label: 'Acharya Setu, 2022',
        soft: const Color(0xFFEBDDFF),
        strong: const Color(0xFFB388FF),
        sections: [
          const CalloutSection(
            callout: CalloutKind.note,
            heading: 'The original write-up',
            text:
                'This is the page as I wrote it for Acharya Setu, with its screens. The '
                '[code is on GitHub](https://github.com/Nailsonseat/Acharya_Setu).',
          ),
          ...acharyaSetuSections(),
        ],
      ),
    ],
  ),
  const LinksSection(
    title: 'Links',
    links: [
      ProjectLink.repo(title: 'tarklo-app ↗', url: 'https://github.com/Tarklo/tarklo-app', detail: 'The Flutter app'),
      ProjectLink.repo(
        title: 'tarklo-ai-service ↗',
        url: 'https://github.com/Tarklo/tarklo-ai-service',
        detail: 'Zuro, Pilo and the agents',
      ),
      ProjectLink(
        label: 'Where it started',
        title: 'Acharya Setu ↗',
        url: 'https://github.com/Nailsonseat/Acharya_Setu',
        detail: 'The 2022 version',
        tone: LinkTone.soft,
      ),
    ],
  ),
];
