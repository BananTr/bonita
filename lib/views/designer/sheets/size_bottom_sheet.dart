
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/bracelet_size.dart';

class SizeBottomSheet extends StatefulWidget {
  final ValueChanged<BraceletSize> onCreate;

  const SizeBottomSheet({
    super.key,
    required this.onCreate,
  });

  static Future<void> show(
      BuildContext context, {
        required ValueChanged<BraceletSize> onCreate,
      }) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (_) {
        return SizeBottomSheet(
          onCreate: onCreate,
        );
      },
    );
  }

  @override
  State<SizeBottomSheet> createState() =>
      _SizeBottomSheetState();
}

class _SizeBottomSheetState extends State<SizeBottomSheet> {
  final TextEditingController rowsController =
  TextEditingController();

  final TextEditingController columnsController =
  TextEditingController();

  @override
  void dispose() {
    rowsController.dispose();
    columnsController.dispose();
    super.dispose();
  }

  void createSize() {
    if (rowsController.text.isEmpty ||
        columnsController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter rows and columns',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final rows = int.tryParse(rowsController.text);
    final columns = int.tryParse(columnsController.text);

    if (rows == null || columns == null) {
      Get.snackbar(
        'Error',
        'Please enter valid rows and columns',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final newSize = BraceletSize(
      rows: rows,
      columns: columns,
    );

    widget.onCreate(newSize);

    Navigator.pop(context);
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Bracelet Size',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: TextField(
              controller: rowsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Rows',
              ),
            ),
          ),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: TextField(
              controller: columnsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Columns',
              ),
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: createSize,
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
