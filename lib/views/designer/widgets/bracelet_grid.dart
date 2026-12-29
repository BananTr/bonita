
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/bracelet_size.dart';
import '../../../models/bead.dart';
import '../../../controllers/designer_controller.dart';

class BraceletGrid extends StatefulWidget {
  final DesignerController controller;
  final BraceletSize braceletSize;
  final String selectedStitch;
  final Rx<Bead?> selectedBeadForCell;
  final RxBool isEraseMode;
  final Color Function(String) getBeadColor;

  static const double cellSize = 30;

  const BraceletGrid({
    super.key,
    required this.controller,
    required this.braceletSize,
    required this.selectedStitch,
    required this.selectedBeadForCell,
    required this.isEraseMode,
    required this.getBeadColor,
  });

  @override
  State<BraceletGrid> createState() => _BraceletGridState();
}

class _BraceletGridState extends State<BraceletGrid> {
  bool isMoveMode = false;

  int? activePaintPointer;

  final Set<int> paintedCellsDuringDrag = {};

  Offset? lastPaintPosition;

  void stopPainting() {
    paintedCellsDuringDrag.clear();
    lastPaintPosition = null;
    activePaintPointer = null;
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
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

                stopPainting();
              },
            ),
          ),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 4.0;
                const cellSize = BraceletGrid.cellSize;

                final step = cellSize + spacing;

                final controller = widget.controller;
                final pattern = controller.braceletPattern;

                if (pattern == null) {
                  return const SizedBox();
                }

                final size = widget.braceletSize;

                final baseWidth =
                    size.columns * cellSize +
                        (size.columns - 1) * spacing;

                final baseHeight =
                    size.rows * cellSize +
                        (size.rows - 1) * spacing;

                final extraWidth =
                widget.selectedStitch == 'Brick'
                    ? cellSize / 2
                    : 0.0;

                final extraHeight =
                widget.selectedStitch == 'Peyote'
                    ? cellSize / 2
                    : 0.0;

                final boardWidth = baseWidth + extraWidth;
                final boardHeight = baseHeight + extraHeight;

                final availableWidth =
                boardWidth < constraints.maxWidth
                    ? constraints.maxWidth
                    : boardWidth;

                void paintCellAt(Offset position) {
                  final selectedBead =
                      widget.selectedBeadForCell.value;

                  final eraseMode = widget.isEraseMode.value;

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

                    if (!paintedCellsDuringDrag.add(index)) {
                      return;
                    }

                    if (eraseMode) {
                      if (cell.bead != null) {
                        controller.clearBead(index);
                      }
                    } else if (cell.bead?.code != selectedBead!.code) {
                      controller.changeBead(index, selectedBead);
                    }

                    return;
                  }
                }

                void paintAlongPath(Offset currentPosition) {
                  final previousPosition = lastPaintPosition;

                  if (previousPosition == null) {
                    paintCellAt(currentPosition);
                  } else {
                    final distance =
                        (currentPosition - previousPosition).distance;

                    final steps = (distance / (cellSize / 2)).ceil();

                    if (steps == 0) {
                      paintCellAt(currentPosition);
                    } else {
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
                  }

                  lastPaintPosition = currentPosition;
                }

                final activePhysics = isMoveMode
                    ? const ClampingScrollPhysics()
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

                                if (event.kind == PointerDeviceKind.mouse &&
                                    (event.buttons & kPrimaryButton) == 0) {
                                  return;
                                }

                                activePaintPointer = event.pointer;
                                paintedCellsDuringDrag.clear();
                                lastPaintPosition = null;

                                paintAlongPath(event.localPosition);
                              },

                              onPointerMove: (event) {
                                if (isMoveMode) return;

                                if (activePaintPointer != event.pointer) {
                                  return;
                                }

                                if (event.kind == PointerDeviceKind.mouse &&
                                    (event.buttons & kPrimaryButton) == 0) {
                                  stopPainting();
                                  return;
                                }

                                paintAlongPath(event.localPosition);
                              },

                              onPointerUp: (event) {
                                if (activePaintPointer == event.pointer) {
                                  stopPainting();
                                }
                              },

                              onPointerCancel: (event) {
                                if (activePaintPointer == event.pointer) {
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
                                            : widget.getBeadColor(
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
          ),
        ],
      ),
    );
  }
}
