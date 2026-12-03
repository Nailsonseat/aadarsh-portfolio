import 'package:flutter/painting.dart';

import '../project_section.dart';
import '../section_sample.dart';
import 'audio_section.dart';
import 'device_section.dart';
import 'embed_section.dart';
import 'loop_section.dart';
import 'mosaic_section.dart';

/// Boards 18 to 23 of the Media board (design/03-sections/CompMedia) with
/// their sample content: devices, loop, audio, mosaic and embed. None of them
/// starts a player or an iframe until it is pressed.
List<SectionSample> mediaExtraSamples() => const [
  SectionSample(
    number: 18,
    name: 'Phone screens',
    className: 'DeviceSection(phone)',
    palette: ProjectPalette(soft: Color(0xFFEBDDFF), strong: Color(0xFFB388FF)),
    section: DeviceSection.phone(
      screens: [
        DeviceScreen(label: 'Login'),
        DeviceScreen(label: 'Home'),
        DeviceScreen(label: 'Detail'),
      ],
    ),
  ),
  SectionSample(
    number: 19,
    name: 'Browser screenshot',
    className: 'DeviceSection(browser)',
    palette: ProjectPalette(soft: Color(0xFFD9F5EB), strong: Color(0xFF00C781)),
    section: DeviceSection.browser(url: '[project-url]'),
  ),
  SectionSample(
    number: 20,
    name: 'Looping demo',
    className: 'LoopSection',
    palette: ProjectPalette(soft: Color(0xFFFFF2CC), strong: Color(0xFFFFB800)),
    section: LoopSection(),
  ),
  SectionSample(
    number: 21,
    name: 'Audio',
    className: 'AudioSection',
    palette: ProjectPalette(soft: Color(0xFFBDBEFF), strong: Color(0xFF5C5FFA)),
    section: AudioSection(name: '[Track or recording name]'),
  ),
  SectionSample(
    number: 22,
    name: 'Mosaic',
    className: 'MosaicSection',
    palette: ProjectPalette(soft: Color(0xFF80FFB1), strong: Color(0xFF00BA48)),
    section: MosaicSection(
      tiles: [
        MosaicTile(label: 'team at work', rows: 2, color: Color(0xFF80FFB1)),
        MosaicTile(label: 'stage', color: Color(0xFFFFE98C)),
        MosaicTile(label: 'badge', shape: MosaicShape.circle, color: Color(0xFFFFAD99)),
        MosaicTile(label: 'results board', columns: 2, color: Color(0xFFC3DBF7)),
      ],
    ),
  ),
  SectionSample(
    number: 23,
    name: 'Embed',
    className: 'EmbedSection',
    palette: ProjectPalette(soft: Color(0xFFD7EFF1), strong: Color(0xFF25BCB8)),
    section: EmbedSection(
      provider: 'Kaggle notebook',
      heading: '[Notebook title]',
      embedUrl: 'https://www.kaggle.com/',
      openLink: 'https://www.kaggle.com/',
      openLabel: 'Open on Kaggle',
    ),
  ),
];
