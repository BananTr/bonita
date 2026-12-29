
import 'package:flutter/material.dart';

class StitchBottomSheet extends StatelessWidget {
  final String selectedStitch;
  final ValueChanged<String> onSelect;

  const StitchBottomSheet({
    super.key,
    required this.selectedStitch,
    required this.onSelect,
  });

  static Future<void> show(
      BuildContext context, {
        required String selectedStitch,
        required ValueChanged<String> onSelect,
      }) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (_) {
        return StitchBottomSheet(
          selectedStitch: selectedStitch,
          onSelect: onSelect,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Stitch Type',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          ...[
            'Square',
            'Loom',
            'Brick',
            'Peyote',
          ].map((stitch) {
            return ListTile(
              title: Text(stitch),
              trailing: selectedStitch == stitch
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                onSelect(stitch);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }
}
