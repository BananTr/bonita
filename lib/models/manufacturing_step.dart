import 'bead.dart';

enum ManufacturingStepType {
  foundation,
  row,
  turn,
}

enum ManufacturingDirection {
  leftToRight,
  rightToLeft,
}

class ManufacturingStep {
  final ManufacturingStepType type;
  final int? row;
  final ManufacturingDirection? direction;
  final List<Bead?> beads;

  const ManufacturingStep({
    required this.type,
    this.row,
    this.direction,
    this.beads = const [],
  });
}