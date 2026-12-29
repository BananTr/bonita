
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/bead.dart';
import '../../../controllers/designer_controller.dart';

class BeadSummarySheet extends StatelessWidget {
  final List<Bead> beads;
  final DesignerController controller;
  final Color Function(String) getBeadColor;

  const BeadSummarySheet({
    super.key,
    required this.beads,
    required this.controller,
    required this.getBeadColor,
  });

  static Future<void> show(
      BuildContext context, {
        required List<Bead> beads,
        required DesignerController controller,
        required Color Function(String) getBeadColor,
      }) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (_) {
        return BeadSummarySheet(
          beads: beads,
          controller: controller,
          getBeadColor: getBeadColor,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Obx(() {
        final usedBeads = beads
            .where(
              (bead) => controller.getBeadCount(bead.code) > 0,
        )
            .toList();

        final totalBeads = controller.getTotalBeads();
        final totalCost = controller.getBeadCost();

        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Bead Summary',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              if (usedBeads.isEmpty)
                const Center(
                  child: Text('No beads selected'),
                ),

              ...usedBeads.map((bead) {
                final count = controller.getBeadCount(bead.code);
                final cost = controller.getBeadCostFor(
                  bead.code,
                  bead.price,
                );
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: getBeadColor(bead.colorName),
                          shape: BoxShape.circle,
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${bead.colorName} — ${bead.code}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text('Quantity: $count'),

                            Text(
                              'Unit price: '
                                  '${bead.price.toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                      ),

                      Text(
                        cost.toStringAsFixed(2),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const Divider(),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Beads',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$totalBeads',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Bead Cost',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    totalCost.toStringAsFixed(2),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),
            ],
          ),
        );
      }),
    );
  }
}
