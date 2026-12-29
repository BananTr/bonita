import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/bracelet/bracelet_pattern.dart';

class BraceletImageService {
  Future<Uint8List> generateImage(
      BraceletPattern pattern, {
        double cellSize = 30,
        double spacing = 4,
        double pixelRatio = 2,
      }) async {
    if (pattern.cells.isEmpty) {
      throw StateError('The bracelet has no cells.');
    }

    const double margin = 12;

    final step = cellSize + spacing;

    double contentWidth = 0;
    double contentHeight = 0;

    // Calculate the complete bracelet dimensions.
    for (final cell in pattern.cells) {
      final x = cell.column * step +
          pattern.getXOffset(
            cell.row,
            cell.column,
            cellSize,
          );

      final y = cell.row * step +
          pattern.getYOffset(
            cell.row,
            cell.column,
            cellSize,
          );

      final right = x + cellSize;
      final bottom = y + cellSize;

      if (right > contentWidth) {
        contentWidth = right;
      }

      if (bottom > contentHeight) {
        contentHeight = bottom;
      }
    }

    final imageWidth = contentWidth + margin * 2;
    final imageHeight = contentHeight + margin * 2;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    canvas.scale(pixelRatio);

    // White background.
    canvas.drawRect(
      Rect.fromLTWH(
        0,
        0,
        imageWidth,
        imageHeight,
      ),
      Paint()..color = Colors.white,
    );

    // Draw every bead.
    for (final cell in pattern.cells) {
      final x = margin +
          cell.column * step +
          pattern.getXOffset(
            cell.row,
            cell.column,
            cellSize,
          );

      final y = margin +
          cell.row * step +
          pattern.getYOffset(
            cell.row,
            cell.column,
            cellSize,
          );

      final beadColor = cell.bead == null
          ? Colors.grey
          : Color(cell.bead!.colorValue);

      canvas.drawRect(
        Rect.fromLTWH(
          x,
          y,
          cellSize,
          cellSize,
        ),
        Paint()
          ..color = beadColor
          ..isAntiAlias = false,
      );
    }

    final picture = recorder.endRecording();

    final image = await picture.toImage(
      (imageWidth * pixelRatio).ceil(),
      (imageHeight * pixelRatio).ceil(),
    );

    final byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    image.dispose();
    picture.dispose();

    if (byteData == null) {
      throw StateError('Could not generate bracelet image.');
    }

    return byteData.buffer.asUint8List();
  }
}