import 'bracelet_pattern.dart';
import '../written_instruction.dart';

class LoomPattern extends BraceletPattern {
  const LoomPattern({
    required super.size,
    required super.cells,
  });

  @override
  double getXOffset(int row, int column, double cellSize) {
    return 0;
  }

  @override
  double getYOffset(int row, int column, double cellSize) {
    return 0;
  }

  @override
  List<WrittenInstruction> getWrittenInstructions() {
    final List<WrittenInstruction> instructions = [];

    for (int row = 0; row < size.rows; row++) {
      final rowCells = cells
          .where((cell) => cell.row == row)
          .toList()
        ..sort(
              (a, b) => a.column.compareTo(b.column),
        );

      instructions.add(
        WrittenInstruction(
          row: row + 1,
          beads: rowCells.map((cell) => cell.bead).toList(),
        ),
      );
    }

    return instructions;
  }
}