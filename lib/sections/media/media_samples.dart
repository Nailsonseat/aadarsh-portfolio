import 'package:flutter/painting.dart';

import '../project_section.dart';
import '../section_sample.dart';
import 'compare_section.dart';
import 'document_section.dart';
import 'gallery_section.dart';
import 'image_section.dart';
import 'media_picture.dart';
import 'slides_section.dart';
import 'video_section.dart';

/// Sections 12 to 17 of the Media board (design/03-sections/CompMedia) with
/// their sample content: slides, document, image, gallery, before and after,
/// and video. Each is shown in the colours of a different project.
List<SectionSample> mediaSamples() => [
  SectionSample(
    number: 12,
    name: 'Slide deck',
    className: 'SlidesSection',
    palette: const ProjectPalette(soft: Color(0xFFC3DBF7), strong: Color(0xFF4075E6)),
    section: const SlidesSection(
      slides: [
        MediaPicture(label: 'Slide 1', color: Color(0xFFE9F4FF)),
        MediaPicture(label: 'Slide 2', color: Color(0xFFC3DBF7)),
        MediaPicture(label: 'Slide 3', color: Color(0xFFE5E9FF)),
        MediaPicture(label: 'Slide 4', color: Color(0xFFBDBEFF)),
        MediaPicture(label: 'Slide 5', color: Color(0xFFECEFFE)),
      ],
    ),
  ),
  SectionSample(
    number: 13,
    name: 'Document',
    className: 'DocumentSection',
    palette: const ProjectPalette(soft: Color(0xFFD8EFFF), strong: Color(0xFF05B2F4)),
    section: const DocumentSection(
      url: 'https://example.com/project-report.pdf',
      label: 'Project report',
      meta: 'PDF | [N] pages | [size]',
      summary: "[One line: what's inside]",
      chapters: ['Intro', 'Method', 'Results'],
    ),
  ),
  SectionSample(
    number: 14,
    name: 'Image',
    className: 'ImageSection',
    palette: const ProjectPalette(soft: Color(0xFFF2E3DC), strong: Color(0xFFC17851)),
    section: const ImageSection(caption: '[What the reader should notice in this image]', figure: 1),
  ),
  SectionSample(
    number: 15,
    name: 'Gallery',
    className: 'GallerySection',
    palette: const ProjectPalette(soft: Color(0xFFFFDAD7), strong: Color(0xFFFE7866)),
    section: const GallerySection(
      images: [
        MediaPicture(label: 'Screen 1', color: Color(0xFFF2E3DC)),
        MediaPicture(label: 'Screen 2', color: Color(0xFFFFDAD7)),
        MediaPicture(label: 'Screen 3', color: Color(0xFFFFAD99)),
        MediaPicture(label: 'Screen 4', color: Color(0xFFF7E1D7)),
      ],
    ),
  ),
  SectionSample(
    number: 16,
    name: 'Before and after',
    className: 'CompareSection',
    palette: const ProjectPalette(soft: Color(0xFFBDBEFF), strong: Color(0xFF5C5FFA)),
    section: const CompareSection(
      before: MediaPicture(label: 'Before', color: Color(0xFFE0E0E0)),
      after: MediaPicture(label: 'After', color: Color(0xFFBDBEFF)),
    ),
  ),
  SectionSample(
    number: 17,
    name: 'Video with chapters',
    className: 'VideoSection',
    palette: const ProjectPalette(soft: Color(0xFFFFE98C), strong: Color(0xFFFF584F)),
    section: const VideoSection(
      videoLink: 'https://youtu.be/dQw4w9WgXcQ',
      // A placeholder poster keeps the sample from loading the video's thumbnail.
      poster: MediaPicture(label: 'Poster frame'),
      chapters: [('Intro', 0), ('Sign up', 42), ('Main flow', 90), ('Admin', 175)],
    ),
  ),
];
