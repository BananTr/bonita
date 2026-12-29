
import 'package:flutter_test/flutter_test.dart';

import '../../lib/controllers/designer_controller.dart';
import '../../lib/models/bracelet_size.dart';
import '../../lib/models/bead.dart';
import '../../lib/models/bracelet/brick_pattern.dart';

void main() {
  late DesignerController controller;
  late Bead redBead;
  late Bead blueBead;

  const testSize = BraceletSize(
    rows: 2,
    columns: 3,
  );

  setUp(() {
    controller = DesignerController();

    redBead = Bead(
      name: 'Miyuki Delica',
      code: 'DB003',
      colorName: 'Red',
      colorValue: 0xFFFF0000,
      price: 0.25,
    );

    blueBead = Bead(
      name: 'Miyuki Delica',
      code: 'DB002',
      colorName: 'Blue',
      colorValue: 0xFF0000FF,
      price: 0.10,
    );

    controller.createPattern(null, testSize);
  });

  group('DesignerController Tests', () {

    test('Create bracelet grid correctly', () {
      expect(controller.cells.length, 6);
      expect(controller.cells[0].row, 0);
      expect(controller.cells[0].column, 0);
      expect(controller.cells[5].row, 1);
      expect(controller.cells[5].column, 2);
    });

    test('Change bead color correctly', () {
      controller.changeBead(0, redBead);

      expect(
        controller.cells[0].bead?.code,
        'DB003',
      );
    });

    test('Clear bead correctly', () {
      controller.changeBead(0, redBead);
      controller.clearBead(0);

      expect(controller.cells[0].bead, isNull);
    });

    test('Count beads correctly', () {
      controller.changeBead(0, redBead);
      controller.changeBead(1, redBead);
      controller.changeBead(2, blueBead);

      expect(controller.getTotalBeads(), 3);
      expect(controller.getBeadCount('DB003'), 2);
      expect(controller.getBeadCount('DB002'), 1);
    });

    test('Calculate bracelet cost correctly', () {
      controller.changeBead(0, redBead);
      controller.changeBead(1, redBead);
      controller.changeBead(2, blueBead);

      expect(
        controller.getBeadCost(),
        closeTo(0.60, 0.000001),
      );
    });

    test('Changing stitch preserves bead colors', () {
      controller.changeBead(0, redBead);

      controller.setPattern('Brick', testSize);

      expect(
        controller.braceletPattern,
        isA<BrickPattern>(),
      );

      expect(
        controller.cells[0].bead?.code,
        'DB003',
      );

      expect(controller.cells.length, 6);
    });
  });
}
