import 'package:get/get.dart';
import '../models/pattern_cell.dart';
import '../models/bead.dart';
import '../models/bracelet_size.dart';
import '../services/pricing_service.dart';

class DesignerController extends GetxController {
  final RxList<PatternCell> cells = <PatternCell>[].obs;
  final PricingService pricingService = PricingService();

  void addCell(PatternCell cell) {
    cells.add(cell);
  }

  void createPattern(Bead? bead, BraceletSize size) {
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
  }

  void changeBead(int index, Bead bead) {
    cells[index].bead = bead;
    cells.refresh();
  }

  void clearBead(int index) {
    cells[index].bead = null;
    cells.refresh();
  }

  int countBeads(String code) {
    int count = 0;

    for (final cell in cells) {
      if (cell.bead?.code == code) {
        count++;
      }
    }

    return count;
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

  double getBeadCost() {
    double total = 0;

    for (final cell in cells) {
      if (cell.bead != null) {
        total += cell.bead!.price;
      }
    }

    return total;
  }
}