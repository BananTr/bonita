
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/bracelet_size.dart';
import '../../../models/bead.dart';
import '../../../controllers/designer_controller.dart';

class DesignerInfoSection extends StatelessWidget {
  final BraceletSize braceletSize;
  final DesignerController controller;
  final Rx<Bead?> selectedBeadForCell;
  final Color Function(String) getBeadColor;

  const DesignerInfoSection({
    super.key,
    required this.braceletSize,
    required this.controller,
    required this.selectedBeadForCell,
    required this.getBeadColor,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedBead = selectedBeadForCell.value;
      final totalBeads = controller.getTotalBeads();

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Expanded(
              child: _InfoItem(
                tooltip: 'Selected Color',
                leading: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: selectedBead == null
                        ? Colors.grey.shade300
                        : getBeadColor(selectedBead.colorName),
                    shape: BoxShape.circle,
                  ),
                ),
                label: selectedBead?.colorName ?? 'None',
              ),
            ),

            Expanded(
              child: _InfoItem(
                tooltip: 'Bracelet Size',
                leading: const Icon(
                  Icons.straighten,
                  size: 16,
                ),
                label:
                '${braceletSize.columns} × ${braceletSize.rows}',
              ),
            ),

            Expanded(
              child: _InfoItem(
                tooltip: 'Total Beads',
                leading: const Icon(
                  Icons.grain,
                  size: 16,
                ),
                label: '$totalBeads',
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _InfoItem extends StatelessWidget {
  final Widget leading;
  final String label;
  final String tooltip;

  const _InfoItem({
    required this.leading,
    required this.label,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          leading,
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
