import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_litert/flutter_litert.dart';

class ImagePreprocessor {
  const ImagePreprocessor();

  Future<List<List<List<List<double>>>>> preprocessImage({
    required String imagePath,
    required int inputSize,
  }) async {
    final file = File(imagePath);

    if (!await file.exists()) {
      throw FileSystemException('Image file not found.', imagePath);
    }

    final bytes = await file.readAsBytes();

    if (bytes.isEmpty) {
      throw StateError('Image file is empty: $imagePath');
    }

    // The archived desktop pipeline explicitly performs:
    // RGB conversion -> resize to 224x224 -> divide by 255.0.
    // Pillow's exact resize kernel was not specified there, so this migration
    // uses Flutter codec scaling for the resize step and keeps the other steps exact.
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: inputSize,
      targetHeight: inputSize,
    );

    try {
      final frame = await codec.getNextFrame();
      final image = frame.image;

      try {
        final byteData = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );

        if (byteData == null) {
          throw StateError('Unable to decode image bytes for preprocessing.');
        }

        return _rgbaToNormalizedNhwcTensor(
          rgbaBytes: byteData.buffer.asUint8List(),
          inputSize: inputSize,
        );
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  List<List<List<List<double>>>> _rgbaToNormalizedNhwcTensor({
    required Uint8List rgbaBytes,
    required int inputSize,
  }) {
    final Float32List flatRgbValues = Float32List(inputSize * inputSize * 3);
    var outputIndex = 0;

    for (var i = 0; i < rgbaBytes.length; i += 4) {
      flatRgbValues[outputIndex++] = rgbaBytes[i] / 255.0;
      flatRgbValues[outputIndex++] = rgbaBytes[i + 1] / 255.0;
      flatRgbValues[outputIndex++] = rgbaBytes[i + 2] / 255.0;
    }

    return flatRgbValues
            .toList(growable: false)
            .reshape<double>([1, inputSize, inputSize, 3])
        as List<List<List<List<double>>>>;
  }
}
