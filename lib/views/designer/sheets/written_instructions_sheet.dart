
import 'package:flutter/material.dart';

import '../../../models/written_instruction.dart';

class WrittenInstructionsSheet extends StatelessWidget {
  final List<WrittenInstruction> instructions;
  final Color Function(String) getBeadColor;

  const WrittenInstructionsSheet({
    super.key,
    required this.instructions,
    required this.getBeadColor,
  });

  static Future<void> show(
      BuildContext context, {
        required List<WrittenInstruction> instructions,
        required Color Function(String) getBeadColor,
      }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return WrittenInstructionsSheet(
          instructions: instructions,
          getBeadColor: getBeadColor,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (instructions.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Text('No written instructions'),
        ),
      );
    }

    const double rowLabelWidth = 70;
    const double cellWidth = 82;
    const double cellHeight = 82;

    final maxColumns = instructions
        .map((instruction) => instruction.beads.length)
        .reduce((a, b) => a > b ? a : b);

    final tableWidth =
        rowLabelWidth + (maxColumns * cellWidth);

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
                0: const FixedColumnWidth(rowLabelWidth),
                for (int i = 1; i <= maxColumns; i++)
                  i: const FixedColumnWidth(cellWidth),
              },
              children: [
                // Table header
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

                // Instruction rows
                ...instructions.map((instruction) {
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
                          final bead = columnIndex <
                              instruction.beads.length
                              ? instruction.beads[columnIndex]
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
                                  overflow: TextOverflow.ellipsis,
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
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
