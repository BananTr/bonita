import 'bracelet_pattern.dart';
import '../written_instruction.dart';

class PeyotePattern extends BraceletPattern {
  const PeyotePattern({
    required super.size,
    required super.cells,
  });

  @override
  double getXOffset(int row, int column, double cellSize) {
    return 0;
  }

  @override
  double getYOffset(int row, int column, double cellSize) {
    return column.isOdd ? cellSize / 2 : 0;
  }
  @override
  List<WrittenInstruction> getWrittenInstructions() {
    final List<WrittenInstruction> instructions = [];

    for (int braceletRow = 0;
    braceletRow < size.rows;
    braceletRow++) {

      // Get all beads from the current bracelet row
      final rowCells = cells
          .where((cell) => cell.row == braceletRow)
          .toList()
        ..sort(
              (a, b) => a.column.compareTo(b.column),
        );

      // Odd numbered columns: 1, 3, 5, 7...
      final oddBeads = rowCells
          .where((cell) => cell.column.isEven)
          .map((cell) => cell.bead)
          .toList();

      // Even numbered columns: 2, 4, 6, 8...
      final evenBeads = rowCells
          .where((cell) => cell.column.isOdd)
          .map((cell) => cell.bead)
          .toList();

      // First instruction row: odd columns
      instructions.add(
        WrittenInstruction(
          row: instructions.length + 1,
          beads: oddBeads,
        ),
      );

      // Second instruction row: even columns
      instructions.add(
        WrittenInstruction(
          row: instructions.length + 1,
          beads: evenBeads,
        ),
      );
    }

    return instructions;
  }
}