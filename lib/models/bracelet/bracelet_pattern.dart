import '../bracelet_size.dart';
import '../pattern_cell.dart';
import '../written_instruction.dart';

abstract class BraceletPattern {
  final BraceletSize size;
  final List<PatternCell> cells;

  const BraceletPattern({
    required this.size,
    required this.cells,
  });

  double getXOffset(int row, int column, double cellSize);

  double getYOffset(int row, int column, double cellSize);

  List<WrittenInstruction> getWrittenInstructions();
}