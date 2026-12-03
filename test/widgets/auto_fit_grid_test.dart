import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/widgets/auto_fit_grid.dart';

void main() {
  group('AutoFitGrid.columnsFor', () {
    int columns(double width, {int count = 4}) =>
        AutoFitGrid.columnsFor(width: width, minCellWidth: 220, gap: 16, count: count);

    test('fits as many cells as the minimum width allows', () {
      expect(columns(1072), 4); // 4 * 220 + 3 * 16 = 928
      expect(columns(700), 3); // 3 * 220 + 2 * 16 = 692
      expect(columns(600), 2);
      expect(columns(400), 1);
    });

    test('never makes more columns than there are items', () {
      expect(columns(1072, count: 3), 3);
      expect(columns(1072, count: 1), 1);
    });

    test('is one column when even a single cell does not fit', () {
      expect(columns(100), 1);
    });

    test('keeps empty columns when it fills, like CSS auto-fill', () {
      int filled(double width, {int count = 1}) =>
          AutoFitGrid.columnsFor(width: width, minCellWidth: 220, gap: 16, count: count, fill: true);
      expect(filled(1072), 4);
      expect(filled(1072, count: 2), 4);
      expect(filled(100), 1);
    });
  });

  testWidgets('cells share the width and the height of the tallest', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 700,
            child: AutoFitGrid(
              minCellWidth: 300,
              gap: 20,
              children: const [
                SizedBox(key: Key('a'), height: 50),
                SizedBox(key: Key('b'), height: 120),
                SizedBox(key: Key('c'), height: 30),
              ],
            ),
          ),
        ),
      ),
    );

    // 700 wide, 300 minimum, 20 gap: two columns of 340.
    expect(tester.getSize(find.byKey(const Key('a'))), const Size(340, 120));
    expect(tester.getSize(find.byKey(const Key('b'))), const Size(340, 120));
    expect(tester.getTopLeft(find.byKey(const Key('b'))).dx, 360);
    // The third item starts a new row, under the first column, same width.
    expect(tester.getSize(find.byKey(const Key('c'))), const Size(340, 30));
    expect(tester.getTopLeft(find.byKey(const Key('c'))), const Offset(0, 140));
  });
}
