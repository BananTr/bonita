
import 'package:flutter/material.dart';

class DesignerToolbar extends StatelessWidget {
  final String selectedStitch;

  final VoidCallback onSizePressed;
  final VoidCallback onStitchPressed;
  final VoidCallback onInstructionsPressed;
  final VoidCallback onSummaryPressed;
  final VoidCallback onPreviewPressed;

  const DesignerToolbar({
    super.key,
    required this.selectedStitch,
    required this.onSizePressed,
    required this.onStitchPressed,
    required this.onInstructionsPressed,
    required this.onSummaryPressed,
    required this.onPreviewPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(
            child: IconButton.filledTonal(
              tooltip: 'Bracelet Size',
              onPressed: onSizePressed,
              icon: const Icon(Icons.straighten),
            ),
          ),
          Expanded(
            child: IconButton.filledTonal(
              tooltip: 'Stitch: $selectedStitch',
              onPressed: onStitchPressed,
              icon: const Icon(Icons.grid_view),
            ),
          ),
          Expanded(
            child: IconButton.filledTonal(
              tooltip: 'Written Instructions',
              onPressed: onInstructionsPressed,
              icon: const Icon(Icons.menu_book),
            ),
          ),
          Expanded(
            child: IconButton.filledTonal(
              tooltip: 'Bead Summary',
              onPressed: onSummaryPressed,
              icon: const Icon(Icons.summarize),
            ),
          ),
          Expanded(
            child: IconButton.filledTonal(
              tooltip: 'Bracelet Preview',
              onPressed: onPreviewPressed,
              icon: const Icon(Icons.image_outlined),
            ),
          ),
        ],
      ),
    );
  }
}
