import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/bracelet_size.dart';
import '../../models/bead.dart';
import '../../controllers/designer_controller.dart';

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

  BraceletSize braceletSize = braceletSizes[1];

  final TextEditingController rowsController =
  TextEditingController();

  final TextEditingController columnsController =
  TextEditingController();

  final Rx<Bead?> selectedBeadForCell =
  Rx<Bead?>(null);

  final RxBool isEraseMode = false.obs;

  int? selectedCellIndex;

  static const double cellSize = 30;

  @override
  void initState() {
    super.initState();

    Get.put(DesignerController());

    final controller =
    Get.find<DesignerController>();

    controller.createPattern(
      null,
      braceletSize,
    );
  }

  @override
  void dispose() {
    rowsController.dispose();
    columnsController.dispose();
    super.dispose();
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

  Widget buildBeadButton(Bead bead) {
    return GestureDetector(
      onTap: () {
        isEraseMode.value = false;
        selectedBeadForCell.value = bead;
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: getBeadColor(bead.colorName),
              shape: BoxShape.circle,
              border: Border.all(
                color:
                selectedBeadForCell.value?.code ==
                    bead.code
                    ? Colors.black
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            bead.colorName,
            style: const TextStyle(
              fontSize: 12,
            ),
          ),

          Text(
            bead.code,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildColorSection() {
    return Obx(
          () => Row(
        children: [
          ...beads.map(
                (bead) => Padding(
              padding:
              const EdgeInsets.only(right: 12),
              child: buildBeadButton(bead),
            ),
          ),

          GestureDetector(
            onTap: () {
              isEraseMode.value = true;
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isEraseMode.value
                    ? Colors.grey.shade600
                    : Colors.grey.shade300,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isEraseMode.value
                      ? Colors.black
                      : Colors.grey,
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.clear,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildInfoSection(
      DesignerController controller,
      ) {
    return Column(
      children: [
        Obx(
              () => Text(
            'Selected: '
                '${selectedBeadForCell.value?.colorName ?? 'None'}',
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Size: '
              '${braceletSize.columns} × '
              '${braceletSize.rows} beads',
        ),

        const SizedBox(height: 8),

        Obx(
              () => Text(
            'Total Beads: '
                '${controller.getTotalBeads()}',
          ),
        ),
      ],
    );
  }

  Widget buildGrid(
      DesignerController controller,
      ) {
    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gridWidth =
              braceletSize.rows * 34.0;

          final containerWidth =
          gridWidth < constraints.maxWidth
              ? constraints.maxWidth
              : gridWidth;

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: containerWidth,
              child: Center(
                child: SizedBox(
                  width: gridWidth,
                  child: Obx(
                        () => GridView.builder(
                      gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                        braceletSize.rows,
                        mainAxisExtent: 30,
                        childAspectRatio: 1,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                      ),
                      itemCount:
                      controller.cells.length,
                      itemBuilder:
                          (context, index) {
                        final cell =
                        controller.cells[index];

                        return GestureDetector(
                          onTap: () {
                            selectedCellIndex =
                                index;

                            final selectedBead =
                                selectedBeadForCell
                                    .value;

                            if (isEraseMode.value) {
                              controller
                                  .clearBead(index);
                            } else if (
                            selectedBead !=
                                null) {
                              controller.changeBead(
                                index,
                                selectedBead,
                              );
                            }
                          },
                          child: Container(
                            color: cell.bead == null
                                ? Colors.grey
                                : getBeadColor(
                              cell.bead!.colorName,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void showSizeBottomSheet(
      BuildContext context,
      DesignerController controller,
      ) {
    rowsController.clear();
    columnsController.clear();

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Bracelet Size',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                child: TextField(
                  controller: rowsController,
                  keyboardType:
                  TextInputType.number,
                  decoration:
                  const InputDecoration(
                    labelText: 'Rows',
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Padding(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                child: TextField(
                  controller: columnsController,
                  keyboardType:
                  TextInputType.number,
                  decoration:
                  const InputDecoration(
                    labelText: 'Columns',
                  ),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  if (rowsController
                      .text
                      .isEmpty ||
                      columnsController
                          .text
                          .isEmpty) {
                    Get.snackbar(
                      'Error',
                      'Please enter rows and columns',
                      snackPosition:
                      SnackPosition.BOTTOM,
                    );

                    return;
                  }

                  final rows =
                  int.tryParse(
                    rowsController.text,
                  );

                  final columns =
                  int.tryParse(
                    columnsController.text,
                  );

                  if (rows == null ||
                      columns == null) {
                    Get.snackbar(
                      'Error',
                      'Please enter rows and columns',
                      snackPosition:
                      SnackPosition.BOTTOM,
                    );

                    return;
                  }

                  braceletSize =
                      BraceletSize(
                        rows: rows,
                        columns: columns,
                      );

                  controller.createPattern(
                    null,
                    braceletSize,
                  );

                  selectedBeadForCell.value =
                  null;

                  isEraseMode.value = false;

                  Navigator.pop(context);
                },
                child: const Text('Create'),
              ),
            ],
          ),
        );
      },
    );
  }

  void showBeadSummaryBottomSheet(
      BuildContext context,
      DesignerController controller,
      ) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: Obx(
                () {
              final usedBeads = beads
                  .where(
                    (bead) =>
                controller.getBeadCount(
                  bead.code,
                ) >
                    0,
              )
                  .toList();

              int totalBeads = 0;
              double totalCost = 0;

              for (final bead in usedBeads) {
                final count =
                controller.getBeadCount(
                  bead.code,
                );

                totalBeads += count;
                totalCost +=
                    count * bead.price;
              }

              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text(
                        'Bead Summary',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    if (usedBeads.isEmpty)
                      const Center(
                        child: Text(
                          'No beads selected',
                        ),
                      ),

                    ...usedBeads.map(
                          (bead) {
                        final count =
                        controller
                            .getBeadCount(
                          bead.code,
                        );

                        final cost =
                            count * bead.price;

                        return Padding(
                          padding:
                          const EdgeInsets
                              .symmetric(
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration:
                                BoxDecoration(
                                  color:
                                  getBeadColor(
                                    bead.colorName,
                                  ),
                                  shape:
                                  BoxShape.circle,
                                ),
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                                  children: [
                                    Text(
                                      '${bead.colorName} — '
                                          '${bead.code}',
                                      style:
                                      const TextStyle(
                                        fontWeight:
                                        FontWeight
                                            .bold,
                                      ),
                                    ),

                                    Text(
                                      'Quantity: '
                                          '$count',
                                    ),

                                    Text(
                                      'Unit price: '
                                          '${bead.price.toStringAsFixed(2)}',
                                    ),
                                  ],
                                ),
                              ),

                              Text(
                                cost.toStringAsFixed(
                                  2,
                                ),
                                style:
                                const TextStyle(
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const Divider(),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                      children: [
                        const Text(
                          'Total Beads',
                          style:
                          TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                        Text(
                          '$totalBeads',
                          style:
                          const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                      children: [
                        const Text(
                          'Bead Cost',
                          style:
                          TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                        Text(
                          totalCost
                              .toStringAsFixed(
                            2,
                          ),
                          style:
                          const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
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
              buildColorSection(),
            ],
          ),

          const SizedBox(height: 16),

          buildInfoSection(
            controller,
          ),

          const SizedBox(height: 16),

          Row(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  showSizeBottomSheet(
                    context,
                    controller,
                  );
                },
                child: const Text(
                  'Bracelet Size',
                ),
              ),

              const SizedBox(width: 12),

              ElevatedButton(
                onPressed: () {
                  showBeadSummaryBottomSheet(
                    context,
                    controller,
                  );
                },
                child: const Text(
                  'Bead Summary',
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          buildGrid(controller),
        ],
      ),
    );
  }
}