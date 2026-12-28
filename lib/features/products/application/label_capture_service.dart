import 'dart:developer' as developer;

import '../domain/label_capture/label_photo_source.dart';
import '../domain/label_ocr/label_extraction.dart';
import '../domain/label_ocr/label_ocr_port.dart';
import '../domain/label_ocr/label_ocr_result.dart';
import '../domain/label_ocr/shelf_label_parser.dart';

class LabelCaptureResult {
  const LabelCaptureResult({
    required this.imagePath,
    required this.recognized,
    required this.draft,
  });

  final String imagePath;
  final LabelOcrResult recognized;
  final LabelExtractionDraft draft;
}

class LabelCaptureFailure implements Exception {
  const LabelCaptureFailure(this.cause);

  final Object cause;

  @override
  String toString() => 'LabelCaptureFailure($cause)';
}

class LabelCaptureService {
  LabelCaptureService({
    required this.photoSource,
    required this.ocrPort,
    this.parser = const ShelfLabelParser(),
  });

  final LabelPhotoSource photoSource;
  final LabelOcrPort ocrPort;
  final ShelfLabelParser parser;

  bool get isSupported => photoSource.isSupported && ocrPort.isSupported;

  Future<LabelCaptureResult?> capture(LabelPhotoSourceType sourceType) async {
    final String? imagePath;
    try {
      imagePath = await photoSource.pickPhoto(sourceType);
    } catch (error) {
      throw LabelCaptureFailure(error);
    }
    if (imagePath == null || imagePath.trim().isEmpty) return null;

    try {
      final recognized = await ocrPort.recognizeImage(imagePath);
      final draft = parser.parse(recognized.lines);
      return LabelCaptureResult(
        imagePath: imagePath,
        recognized: recognized,
        draft: draft,
      );
    } catch (error) {
      try {
        await photoSource.deletePhoto(imagePath);
      } catch (cleanupError, cleanupStackTrace) {
        developer.log(
          'Failed to delete captured label photo after OCR failure',
          name: 'products',
          error: cleanupError,
          stackTrace: cleanupStackTrace,
        );
      }
      throw LabelCaptureFailure(error);
    }
  }

  Future<void> deletePhoto(String imagePath) =>
      photoSource.deletePhoto(imagePath);
}
