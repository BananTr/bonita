
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../../lib/models/bead.dart';
import '../../lib/views/designer/widgets/bead_palette.dart';

void main() {
  late List<Bead> beads;
  late Rx<Bead?> selectedBead;
  late RxBool isEraseMode;

  setUp(() {
    beads = [
      Bead(
        name: 'Miyuki Delica',
        code: 'DB003',
        colorName: 'Red',
        colorValue: 0xFFFF0000,
        price: 0.25,
      ),
      Bead(
        name: 'Miyuki Delica',
        code: 'DB002',
        colorName: 'Blue',
        colorValue: 0xFF0000FF,
        price: 0.10,
      ),
    ];

    selectedBead = Rx<Bead?>(null);
    isEraseMode = false.obs;
  });

  Widget createWidget() {
    return MaterialApp(
      home: Scaffold(
        body: BeadPalette(
          beads: beads,
          selectedBeadForCell: selectedBead,
          isEraseMode: isEraseMode,
          getBeadColor: (color) {
            switch (color) {
              case 'Red':
                return Colors.red;
              case 'Blue':
                return Colors.blue;
              default:
                return Colors.grey;
            }
          },
        ),
      ),
    );
  }

  testWidgets('Selecting a bead updates selected color',
          (tester) async {
        await tester.pumpWidget(createWidget());

        await tester.tap(find.text('Red'));
        await tester.pump();

        expect(selectedBead.value?.code, 'DB003');
        expect(isEraseMode.value, false);
      });

  testWidgets('Tapping erase activates erase mode',
          (tester) async {
        await tester.pumpWidget(createWidget());

        await tester.tap(find.byIcon(Icons.clear));
        await tester.pump();

        expect(isEraseMode.value, true);
      });
}

