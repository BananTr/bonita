import 'bead.dart';

class PatternCell {
  final int row;
  final int column;
   Bead? bead;

   PatternCell({
    required this.row,
    required this.column,
    required this.bead,
  });
}