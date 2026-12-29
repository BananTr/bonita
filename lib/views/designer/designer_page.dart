import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/gestures.dart';
import '../../models/bracelet_size.dart';
import '../../models/bead.dart';
import '../../controllers/designer_controller.dart';
import 'package:gal/gal.dart';
import '../../services/bracelet_image_service.dart';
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

  final TextEditingController rowsController =
  TextEditingController();

  final TextEditingController columnsController =
  TextEditingController();

  final Rx<Bead?> selectedBeadForCell =
  Rx<Bead?>(null);

  final RxBool isEraseMode = false.obs;

  int? selectedCellIndex;

  final Set<int> _paintedCellsDuringDrag = {};

  Offset? _lastPaintPosition;

  static const double cellSize = 30;
  bool isMoveMode = false;

  int? _activePaintPointer;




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
  }Widget buildGrid(
      DesignerController controller,
      ) {
    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          const spacing = 4.0;
          final step = cellSize + spacing;

          final pattern = controller.braceletPattern;

          if (pattern == null) {
            return const SizedBox();
          }

          final baseWidth =
              braceletSize.columns * cellSize +
                  (braceletSize.columns - 1) * spacing;

          final baseHeight =
              braceletSize.rows * cellSize +
                  (braceletSize.rows - 1) * spacing;

          final extraWidth =
          selectedStitch == 'Brick'
              ? cellSize / 2
              : 0.0;

          final extraHeight =
          selectedStitch == 'Peyote'
              ? cellSize / 2
              : 0.0;

          final boardWidth = baseWidth + extraWidth;
          final boardHeight = baseHeight + extraHeight;

          final availableWidth =
          boardWidth < constraints.maxWidth
              ? constraints.maxWidth
              : boardWidth;

          // Paint one cell.
          void paintCellAt(Offset position) {
            final selectedBead = selectedBeadForCell.value;
            final eraseMode = isEraseMode.value;

            if (!eraseMode && selectedBead == null) {
              return;
            }

            for (int index = 0;
            index < controller.cells.length;
            index++) {
              final cell = controller.cells[index];

              final x =
                  cell.column * step +
                      pattern.getXOffset(
                        cell.row,
                        cell.column,
                        cellSize,
                      );

              final y =
                  cell.row * step +
                      pattern.getYOffset(
                        cell.row,
                        cell.column,
                        cellSize,
                      );

              final isInsideCell =
                  position.dx >= x &&
                      position.dx < x + cellSize &&
                      position.dy >= y &&
                      position.dy < y + cellSize;

              if (!isInsideCell) {
                continue;
              }

              if (!_paintedCellsDuringDrag.add(index)) {
                return;
              }

              selectedCellIndex = index;

              if (eraseMode) {
                if (cell.bead != null) {
                  controller.clearBead(index);
                }
              } else if (cell.bead?.code != selectedBead!.code) {
                controller.changeBead(
                  index,
                  selectedBead,
                );
              }

              return;
            }
          }

          // Paint continuously along the drag path.
          void paintAlongPath(Offset currentPosition) {
            final previousPosition = _lastPaintPosition;

            if (previousPosition == null) {
              paintCellAt(currentPosition);
            } else {
              final distance =
                  (currentPosition - previousPosition).distance;

              final steps =
              (distance / (cellSize / 2)).ceil();

              for (int i = 1; i <= steps; i++) {
                final progress = i / steps;

                final point = Offset(
                  previousPosition.dx +
                      (currentPosition.dx -
                          previousPosition.dx) *
                          progress,
                  previousPosition.dy +
                      (currentPosition.dy -
                          previousPosition.dy) *
                          progress,
                );

                paintCellAt(point);
              }
            }

            _lastPaintPosition = currentPosition;
          }

          void stopPainting() {
            _paintedCellsDuringDrag.clear();
            _lastPaintPosition = null;
            _activePaintPointer = null;
          }

          const scrollPhysics = ClampingScrollPhysics();

          final activePhysics = isMoveMode
              ? scrollPhysics
              : const NeverScrollableScrollPhysics();

          return ScrollConfiguration(
            behavior: const MaterialScrollBehavior().copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
                PointerDeviceKind.stylus,
              },
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: activePhysics,
              child: SizedBox(
                width: availableWidth,
                child: Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    physics: activePhysics,
                    child: SizedBox(
                      width: boardWidth,
                      height: boardHeight,
                      child: Listener(
                        behavior: HitTestBehavior.opaque,

                        onPointerDown: (event) {
                          if (isMoveMode) return;

                          // Mouse: require left button.
                          if (event.kind == PointerDeviceKind.mouse &&
                              (event.buttons & kPrimaryButton) == 0) {
                            return;
                          }

                          _activePaintPointer = event.pointer;

                          _paintedCellsDuringDrag.clear();
                          _lastPaintPosition = null;

                          paintAlongPath(event.localPosition);
                        },

                        onPointerMove: (event) {
                          if (isMoveMode) return;

                          if (_activePaintPointer != event.pointer) {
                            return;
                          }

                          // Stop if the mouse left button was released.
                          if (event.kind == PointerDeviceKind.mouse &&
                              (event.buttons & kPrimaryButton) == 0) {
                            stopPainting();
                            return;
                          }

                          paintAlongPath(event.localPosition);
                        },

                        onPointerUp: (event) {
                          if (_activePaintPointer == event.pointer) {
                            stopPainting();
                          }
                        },

                        onPointerCancel: (event) {
                          if (_activePaintPointer == event.pointer) {
                            stopPainting();
                          }
                        },

                        child: Obx(
                              () => Stack(
                            children: controller.cells.map((cell) {
                              final x =
                                  cell.column * step +
                                      pattern.getXOffset(
                                        cell.row,
                                        cell.column,
                                        cellSize,
                                      );

                              final y =
                                  cell.row * step +
                                      pattern.getYOffset(
                                        cell.row,
                                        cell.column,
                                        cellSize,
                                      );

                              return Positioned(
                                left: x,
                                top: y,
                                child: Container(
                                  width: cellSize,
                                  height: cellSize,
                                  color: cell.bead == null
                                      ? Colors.grey
                                      : getBeadColor(
                                    cell.bead!.colorName,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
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

  void showStitchBottomSheet(
      BuildContext context,
      DesignerController controller,
      ) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Stitch Type',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              ...[
                'Square',
                'Loom',
                'Brick',
                'Peyote',
              ].map((stitch) {
                return ListTile(
                  title: Text(stitch),
                  trailing: selectedStitch == stitch
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () {
                    setState(() {
                      selectedStitch = stitch;
                    });

                    controller.setPattern(
                      stitch,
                      braceletSize,
                    );

                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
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

                  setState(() {
                    braceletSize = BraceletSize(
                      rows: rows,
                      columns: columns,
                    );
                  });

                  controller.createPattern(
                    null,
                    braceletSize,
                    stitch: selectedStitch,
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
  void showWrittenInstructionsBottomSheet(
      BuildContext context,
      DesignerController controller,
      ) {
    final instructions = controller.getWrittenInstructions();

    if (instructions.isEmpty) {
      showModalBottomSheet(
        context: context,
        builder: (context) {
          return const SizedBox(
            height: 200,
            child: Center(
              child: Text('No written instructions'),
            ),
          );
        },
      );

      return;
    }

    const double rowLabelWidth = 70;
    const double cellWidth = 82;
    const double cellHeight = 82;

    final maxColumns = instructions
        .map((instruction) => instruction.beads.length)
        .reduce(
          (a, b) => a > b ? a : b,
    );

    final tableWidth =
        rowLabelWidth + (maxColumns * cellWidth);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.85,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Table(
                  border: TableBorder.all(
                    color: Colors.grey.shade300,
                  ),
                  columnWidths: {
                    0: const FixedColumnWidth(
                      rowLabelWidth,
                    ),
                    for (int i = 1; i <= maxColumns; i++)
                      i: const FixedColumnWidth(
                        cellWidth,
                      ),
                  },
                  children: [
                    TableRow(
                      children: [
                        const SizedBox(
                          height: 40,
                          child: Center(
                            child: Text(
                              'Row',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        ...List.generate(
                          maxColumns,
                              (index) => SizedBox(
                            height: 40,
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    ...instructions.map(
                          (instruction) {
                        return TableRow(
                          children: [
                            SizedBox(
                              height: cellHeight,
                              child: Center(
                                child: Text(
                                  '${instruction.row}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            ...List.generate(
                              maxColumns,
                                  (columnIndex) {
                                final bead =
                                columnIndex <
                                    instruction.beads.length
                                    ? instruction
                                    .beads[columnIndex]
                                    : null;

                                if (bead == null) {
                                  return const SizedBox(
                                    height: cellHeight,
                                    child: Center(
                                      child: Text('-'),
                                    ),
                                  );
                                }

                                return SizedBox(
                                  height: cellHeight,
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        color: getBeadColor(
                                          bead.colorName,
                                        ),
                                      ),

                                      const SizedBox(height: 4),

                                      Text(
                                        bead.name,
                                        maxLines: 1,
                                        overflow:
                                        TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10,
                                        ),
                                      ),

                                      Text(
                                        bead.code,
                                        style: const TextStyle(
                                          fontSize: 9,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Future<void> showBraceletPreview(
      DesignerController controller,
      ) async {
    final pattern = controller.braceletPattern;

    if (pattern == null) {
      Get.snackbar('Error', 'No bracelet design found');
      return;
    }

    try {
      final imageBytes =
      await BraceletImageService().generateImage(pattern);

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) {
          return Dialog(
            insetPadding: const EdgeInsets.all(16),
            child: SizedBox(
              width: MediaQuery.of(dialogContext).size.width * 0.9,
              height: MediaQuery.of(dialogContext).size.height * 0.8,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Bracelet Preview',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Expanded(
                    child: InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 5,
                      child: Center(
                        child: Image.memory(
                          imageBytes,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          await Gal.putImageBytes(
                            imageBytes,
                            album: 'Bonita',
                            name:
                            'bonita_bracelet_${DateTime.now().millisecondsSinceEpoch}',
                          );

                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }

                          if (mounted) {
                            Get.snackbar(
                              'Saved',
                              'Bracelet image saved successfully',
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          }
                        } catch (error) {
                          if (mounted) {
                            Get.snackbar(
                              'Save Error',
                              error.toString(),
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.save_alt),
                      label: const Text('Save Image'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (error) {
      if (mounted) {
        Get.snackbar(
          'Preview Error',
          error.toString(),
          snackPosition: SnackPosition.BOTTOM,
        );
      }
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
              buildColorSection(),
            ],
          ),

          const SizedBox(height: 16),

          buildInfoSection(
            controller,
          ),

          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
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
                  showStitchBottomSheet(
                    context,
                    controller,
                  );
                },
                child: Text(
                  selectedStitch,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  showWrittenInstructionsBottomSheet(
                    context,
                    controller,
                  );
                },
                child: const Text(
                  'Written Instructions',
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
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(
                  value: false,
                  label: Text('Paint'),
                  icon: Icon(Icons.brush),
                ),
                ButtonSegment<bool>(
                  value: true,
                  label: Text('Move'),
                  icon: Icon(Icons.pan_tool_alt),
                ),
              ],
              selected: {isMoveMode},
              onSelectionChanged: (selection) {
                setState(() {
                  isMoveMode = selection.first;
                });

                _paintedCellsDuringDrag.clear();
                _lastPaintPosition = null;
                _activePaintPointer = null;
              },
            ),
          ),
          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () {
              showBraceletPreview(controller);
            },
            icon: const Icon(Icons.image_outlined),
            label: const Text('Bracelet Preview'),
          ),

          buildGrid(controller),
        ],
      ),
    );

  }
}