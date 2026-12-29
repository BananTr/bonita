
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gal/gal.dart';

import '../../../models/bracelet/bracelet_pattern.dart';
import '../../../services/bracelet_image_service.dart';

class BraceletPreviewDialog {
  static Future<void> show(
      BuildContext context, {
        required BraceletPattern? pattern,
      }) async {
    if (pattern == null) {
      Get.snackbar(
        'Error',
        'No bracelet design found',
      );
      return;
    }

    try {
      final imageBytes =
      await BraceletImageService().generateImage(pattern);

      if (!context.mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return Dialog(
            insetPadding: const EdgeInsets.all(16),
            child: SizedBox(
              width:
              MediaQuery.of(dialogContext).size.width * 0.9,
              height:
              MediaQuery.of(dialogContext).size.height * 0.8,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Bracelet Preview',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Expanded(
                    child: InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 5,
                      child: Center(
                        child: Image.memory(
                          imageBytes,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          await Gal.putImageBytes(
                            imageBytes,
                            album: 'Bonita',
                            name:
                            'bonita_bracelet_${DateTime.now().millisecondsSinceEpoch}',
                          );

                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }

                          if (context.mounted) {
                            Get.snackbar(
                              'Saved',
                              'Bracelet image saved successfully',
                              snackPosition:
                              SnackPosition.BOTTOM,
                            );
                          }
                        } catch (error) {
                          if (context.mounted) {
                            Get.snackbar(
                              'Save Error',
                              error.toString(),
                              snackPosition:
                              SnackPosition.BOTTOM,
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.save_alt),
                      label: const Text('Save Image'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (error) {
      if (context.mounted) {
        Get.snackbar(
          'Preview Error',
          error.toString(),
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }
}
