import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../domain/label_ocr/label_ocr_port.dart';
import '../../domain/label_ocr/label_ocr_result.dart';

class MlKitLabelOcrPort implements LabelOcrPort {
  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<LabelOcrResult> recognizeImage(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(inputImage);
      final lines = <RecognizedLabelLine>[];
      for (final block in recognized.blocks) {
        for (final line in block.lines) {
          final box = line.boundingBox;
          lines.add(
            RecognizedLabelLine(
              text: line.text,
              boundingBox: LabelBoundingBox(
                left: box.left.toDouble(),
                top: box.top.toDouble(),
                right: box.right.toDouble(),
                bottom: box.bottom.toDouble(),
              ),
              confidence: line.confidence,
            ),
          );
        }
      }
      return LabelOcrResult(lines: lines);
    } finally {
      await recognizer.close();
    }
  }
}
