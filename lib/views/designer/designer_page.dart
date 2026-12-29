import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/bracelet_size.dart';
import '../../models/bead.dart';
import '../../controllers/designer_controller.dart';
import 'widgets/bracelet_grid.dart';
import 'widgets/bead_palette.dart';
import 'widgets/designer_toolbar.dart';
import 'widgets/designer_info_section.dart';
import 'sheets/size_bottom_sheet.dart';
import 'sheets/stitch_bottom_sheet.dart';
import 'sheets/bead_summary_sheet.dart';
import 'sheets/written_instructions_sheet.dart';
import 'dialogs/bracelet_preview_dialog.dart';

class DesignerPage extends StatefulWidget {
  const DesignerPage({super.key});

  @override
  State<DesignerPage> createState() => _DesignerPageState();
}

class _DesignerPageState extends State<DesignerPage> {

  final List<Bead> beads = [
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
    Bead(
      name: 'Miyuki Delica',
      code: 'DB001',
      colorName: 'Green',
      colorValue: 0xFF008000,
      price: 0.20,
    ),
  ];

  BraceletSize braceletSize = braceletSizes[0];

  String selectedStitch = 'Peyote';

  final Rx<Bead?> selectedBeadForCell =
  Rx<Bead?>(null);

  final RxBool isEraseMode = false.obs;

  @override
  void initState() {
    super.initState();

    Get.put(DesignerController());

    final controller =
    Get.find<DesignerController>();

    controller.createPattern(
      null,
      braceletSize,
      stitch: selectedStitch,
    );
  }

  Color getBeadColor(String color) {
    switch (color) {
      case 'Green':
        return Colors.green;

      case 'Blue':
        return Colors.blue;

      case 'Red':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller =
    Get.find<DesignerController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bonita Designer',
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              BeadPalette(
                beads: beads,
                selectedBeadForCell: selectedBeadForCell,
                isEraseMode: isEraseMode,
                getBeadColor: getBeadColor,
              ),
            ],
          ),

          const SizedBox(height: 16),

          DesignerInfoSection(
            braceletSize: braceletSize,
            controller: controller,
            selectedBeadForCell: selectedBeadForCell,
            getBeadColor: getBeadColor,
          ),

          const SizedBox(height: 16),

          DesignerToolbar(
            selectedStitch: selectedStitch,

            onSizePressed: () {
              SizeBottomSheet.show(
                context,
                onCreate: (newSize) {
                  setState(() {
                    braceletSize = newSize;
                  });

                  controller.createPattern(
                    null,
                    braceletSize,
                    stitch: selectedStitch,
                  );

                  selectedBeadForCell.value = null;
                  isEraseMode.value = false;
                },
              );
            },

            onStitchPressed: () {
              StitchBottomSheet.show(
                context,
                selectedStitch: selectedStitch,
                onSelect: (stitch) {
                  setState(() {
                    selectedStitch = stitch;
                  });

                  controller.setPattern(
                    stitch,
                    braceletSize,
                  );
                },
              );
            },

            onInstructionsPressed: () {
              WrittenInstructionsSheet.show(
                context,
                instructions: controller.getWrittenInstructions(),
                getBeadColor: getBeadColor,
              );
            },
            onSummaryPressed: () {
              BeadSummarySheet.show(
                context,
                beads: beads,
                controller: controller,
                getBeadColor: getBeadColor,
              );
            },

            onPreviewPressed: () {
              BraceletPreviewDialog.show(
                context,
                pattern: controller.braceletPattern,
              );
            },
          ),

          const SizedBox(height: 16),

          BraceletGrid(
            controller: controller,
            braceletSize: braceletSize,
            selectedStitch: selectedStitch,
            selectedBeadForCell: selectedBeadForCell,
            isEraseMode: isEraseMode,
            getBeadColor: getBeadColor,
          ),
        ],
      ),
    );

  }
}