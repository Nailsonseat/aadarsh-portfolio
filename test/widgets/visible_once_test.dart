import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/widgets/entrance.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  setUp(() => VisibilityDetectorController.instance.updateInterval = Duration.zero);

  final controller = ScrollController();

  Future<void> scrollTo(WidgetTester tester, double offset) async {
    controller.jumpTo(offset);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<ValueNotifier<bool>> pumpBlock(WidgetTester tester, {required double blockHeight}) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final seen = ValueNotifier<bool>(false);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          controller: controller,
          child: Column(
            children: [
              const SizedBox(height: 1200),
              VisibleOnce(
                builder: (context, visible) {
                  seen.value = visible;
                  return SizedBox(height: blockHeight, width: 400);
                },
              ),
            ],
          ),
        ),
      ),
    );
    return seen;
  }

  testWidgets('stays hidden while it is off screen', (tester) async {
    final seen = await pumpBlock(tester, blockHeight: 300);
    await tester.pump(const Duration(milliseconds: 50));
    expect(seen.value, isFalse);
  });

  testWidgets('shows once 15% of a block is on screen', (tester) async {
    final seen = await pumpBlock(tester, blockHeight: 400);
    // The block starts at 1200; scroll so only 50 of its 400 pixels (12.5%) show.
    await scrollTo(tester, 350);
    expect(seen.value, isFalse);
    await scrollTo(tester, 380);
    expect(seen.value, isTrue);
  });

  testWidgets('a block taller than the screen shows once 240 pixels of it are inside the window', (tester) async {
    final seen = await pumpBlock(tester, blockHeight: 12000);
    expect(seen.value, isFalse);
    await scrollTo(tester, 500);
    // 200 pixels of the block show: not enough yet (and far below 15% of it).
    expect(seen.value, isFalse);
    await scrollTo(tester, 600);
    expect(seen.value, isTrue);
  });
}
