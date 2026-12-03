import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/pages/project/fold_math.dart';

void main() {
  group('tocTop', () {
    test('scrolls with the flow until it reaches the sticky position', () {
      expect(FoldMath.tocTop(flowTop: 700, flowHeight: 3000, tocHeight: 340), 0);
      expect(FoldMath.tocTop(flowTop: 96, flowHeight: 3000, tocHeight: 340), 0);
    });

    test('stays pinned once the flow top is above it', () {
      expect(FoldMath.tocTop(flowTop: -400, flowHeight: 3000, tocHeight: 340), 496);
    });

    test('stops at the bottom of the flow', () {
      expect(FoldMath.tocTop(flowTop: -5000, flowHeight: 3000, tocHeight: 340), 2660);
    });

    test('never goes negative when the flow is shorter than the table', () {
      expect(FoldMath.tocTop(flowTop: -100, flowHeight: 200, tocHeight: 340), 0);
    });
  });

  group('narrow', () {
    test('blocks above the line are narrow, blocks below it are free', () {
      expect(FoldMath.narrow(tops: [100, 400, 500, 900], lineY: 500), [true, true, false, false]);
    });

    test('a narrow block stays narrow within the hysteresis band', () {
      final first = FoldMath.narrow(tops: [480], lineY: 500);
      expect(first, [true]);
      expect(FoldMath.narrow(tops: [520], lineY: 500, previous: first), [true]);
      expect(FoldMath.narrow(tops: [548], lineY: 500, previous: first), [false]);
    });

    test('a free block does not turn narrow inside the band', () {
      expect(FoldMath.narrow(tops: [510], lineY: 500, previous: [false]), [false]);
    });
  });

  test('lineY is the bottom of the table plus the gap', () {
    expect(FoldMath.lineY(flowTop: -400, tocTop: 496, tocHeight: 340), 450);
  });

  group('offset and text width', () {
    test('the collapsed pill needs less room', () {
      expect(FoldMath.offset(collapsed: false), 308);
      expect(FoldMath.offset(collapsed: true), 264);
    });

    test('text keeps the reading width when there is room', () {
      expect(FoldMath.textWidthFor(1072), 680);
    });

    test('text narrows beside the table, but never below 320', () {
      expect(FoldMath.textWidthFor(900), 592);
      expect(FoldMath.textWidthFor(500), 320);
    });
  });

  group('activeSection', () {
    test('is the last heading above 40% of the window', () {
      expect(FoldMath.activeSection(headingTops: [-300, 200, 900], windowHeight: 900, atBottom: false), 1);
    });

    test('is the first section before anything has been passed', () {
      expect(FoldMath.activeSection(headingTops: [500, 1200], windowHeight: 900, atBottom: false), 0);
    });

    test('is the last section at the bottom of the page', () {
      expect(FoldMath.activeSection(headingTops: [-900, 700, 1500], windowHeight: 900, atBottom: true), 2);
    });
  });

  test('jumps take longer over longer distances, within 450 to 900 ms', () {
    expect(FoldMath.jumpDuration(100).inMilliseconds, 450);
    expect(FoldMath.jumpDuration(1000).inMilliseconds, 560);
    expect(FoldMath.jumpDuration(100000).inMilliseconds, 900);
  });
}
