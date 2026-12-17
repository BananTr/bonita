import 'bracelet_size.dart';
import 'pattern_cell.dart';

class BraceletPattern {
  final BraceletSize size;
  final List<PatternCell> cells;

  const BraceletPattern({
    required this.size,
    required this.cells,
  });
}