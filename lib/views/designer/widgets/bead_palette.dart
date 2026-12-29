import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/bead.dart';

class BeadPalette extends StatelessWidget {
  final List<Bead> beads;
  final Rx<Bead?> selectedBeadForCell;
  final RxBool isEraseMode;
  final Color Function(String) getBeadColor;

  const BeadPalette({
    super.key,
    required this.beads,
    required this.selectedBeadForCell,
    required this.isEraseMode,
    required this.getBeadColor,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Row(
        children: [
          ...beads.map(
                (bead) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () {
                  isEraseMode.value = false;
                  selectedBeadForCell.value = bead;
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: getBeadColor(
                          bead.colorName,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color:
                          selectedBeadForCell.value?.code ==
                              bead.code
                              ? Colors.black
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bead.colorName,
                      style: const TextStyle(
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      bead.code,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          GestureDetector(
            onTap: () {
              isEraseMode.value = true;
              selectedBeadForCell.value = null;
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isEraseMode.value
                    ? Colors.grey.shade600
                    : Colors.grey.shade300,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isEraseMode.value
                      ? Colors.black
                      : Colors.grey,
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.clear,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}