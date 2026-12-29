import 'package:get/get.dart';
import '../models/written_instruction.dart';
import '../models/pattern_cell.dart';
import '../models/bead.dart';
import '../models/bracelet_size.dart';
import '../models/bracelet/bracelet_pattern.dart';
import '../models/bracelet/square_pattern.dart';
import '../models/bracelet/loom_pattern.dart';
import '../models/bracelet/brick_pattern.dart';
import '../models/bracelet/peyote_pattern.dart';
import '../services/pricing_service.dart';

class DesignerController extends GetxController {
  final RxList<PatternCell> cells = <PatternCell>[].obs;

  final PricingService pricingService = PricingService();

  BraceletPattern? braceletPattern;

  void addCell(PatternCell cell) {
    cells.add(cell);
  }

  void createPattern(
      Bead? bead,
      BraceletSize size, {
        String stitch = 'Square',
      }) {
    cells.clear();

    for (int index = 0; index < size.rows * size.columns; index++) {
      final row = index ~/ size.columns;
      final column = index % size.columns;

      final cell = PatternCell(
        row: row,
        column: column,
        bead: bead,
      );

      addCell(cell);
    }

    setPattern(stitch, size);
  }
  void setPattern(String stitch, BraceletSize size) {
    switch (stitch) {
      case 'Square':
        braceletPattern = SquarePattern(
          size: size,
          cells: cells,
        );
        break;

      case 'Loom':
        braceletPattern = LoomPattern(
          size: size,
          cells: cells,
        );
        break;

      case 'Brick':
        braceletPattern = BrickPattern(
          size: size,
          cells: cells,
        );
        break;

      case 'Peyote':
        braceletPattern = PeyotePattern(
          size: size,
          cells: cells,
        );
        break;
    }
  }

  void changeBead(int index, Bead bead) {
    cells[index].bead = bead;
    cells.refresh();
  }

  void clearBead(int index) {
    cells[index].bead = null;
    cells.refresh();
  }

  int getTotalBeads() {
    int total = 0;

    for (final cell in cells) {
      if (cell.bead != null) {
        total++;
      }
    }

    return total;
  }

  int getBeadCount(String code) {
    int count = 0;

    for (final cell in cells) {
      if (cell.bead?.code == code) {
        count++;
      }
    }

    return count;
  }
  List<WrittenInstruction> getWrittenInstructions() {
    if (braceletPattern == null) {
      return [];
    }

    return braceletPattern!.getWrittenInstructions();
  }

  double getBeadCostFor(String code, double price) {
    final count = getBeadCount(code);

    return pricingService.calculateBeadCost(
      count,
      price,
    );
  }

  double getBeadCost() {
    double total = 0;

    for (final cell in cells) {
      final bead = cell.bead;

      if (bead != null) {
        total += pricingService.calculateBeadCost(
          1,
          bead.price,
        );
      }
    }

    return total;
  }
}

