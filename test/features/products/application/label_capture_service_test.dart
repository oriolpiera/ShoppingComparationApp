import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/products/application/label_capture_service.dart';
import 'package:shopping_comparation_app/features/products/domain/label_capture/label_photo_source.dart';
import 'package:shopping_comparation_app/features/products/domain/label_ocr/label_ocr_port.dart';
import 'package:shopping_comparation_app/features/products/domain/label_ocr/label_ocr_result.dart';

void main() {
  test('returns null when photo capture is cancelled', () async {
    final photoSource = _FakePhotoSource(result: null);
    final ocrPort = _FakeOcrPort(result: const LabelOcrResult.empty());
    final service = LabelCaptureService(
      photoSource: photoSource,
      ocrPort: ocrPort,
    );

    final result = await service.capture(LabelPhotoSourceType.camera);

    expect(result, isNull);
    expect(ocrPort.calls, 0);
  });

  test('recognizes and parses a captured label photo', () async {
    final photoSource = _FakePhotoSource(result: '/tmp/label.jpg');
    final ocrPort = _FakeOcrPort(
      result: const LabelOcrResult(lines: [RecognizedLabelLine(text: 'LECHE')]),
    );
    final service = LabelCaptureService(
      photoSource: photoSource,
      ocrPort: ocrPort,
    );

    final result = await service.capture(LabelPhotoSourceType.camera);

    expect(result, isNotNull);
    expect(result!.imagePath, '/tmp/label.jpg');
    expect(result.draft.name, 'LECHE');
    expect(ocrPort.lastPath, '/tmp/label.jpg');
    expect(photoSource.deletedPaths, isEmpty);
  });

  test('deletes the temp photo when OCR fails', () async {
    final photoSource = _FakePhotoSource(result: '/tmp/label.jpg');
    final ocrPort = _FakeOcrPort(error: StateError('ocr failed'));
    final service = LabelCaptureService(
      photoSource: photoSource,
      ocrPort: ocrPort,
    );

    await expectLater(
      service.capture(LabelPhotoSourceType.camera),
      throwsA(isA<LabelCaptureFailure>()),
    );
    expect(photoSource.deletedPaths, ['/tmp/label.jpg']);
  });

  test('keeps original OCR failure when photo cleanup also fails', () async {
    final photoSource = _FakePhotoSource(
      result: '/tmp/label.jpg',
      deleteError: StateError('delete failed'),
    );
    final ocrPort = _FakeOcrPort(error: StateError('ocr failed'));
    final service = LabelCaptureService(
      photoSource: photoSource,
      ocrPort: ocrPort,
    );

    await expectLater(
      service.capture(LabelPhotoSourceType.camera),
      throwsA(
        isA<LabelCaptureFailure>().having(
          (failure) => failure.cause,
          'cause',
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'ocr failed',
          ),
        ),
      ),
    );
  });

  test(
    'is supported only when both photo source and OCR port support it',
    () async {
      final supported = LabelCaptureService(
        photoSource: _FakePhotoSource(supported: true),
        ocrPort: _FakeOcrPort(supported: true),
      );
      final unsupported = LabelCaptureService(
        photoSource: _FakePhotoSource(supported: true),
        ocrPort: _FakeOcrPort(supported: false),
      );

      expect(supported.isSupported, isTrue);
      expect(unsupported.isSupported, isFalse);
    },
  );
}

class _FakePhotoSource implements LabelPhotoSource {
  _FakePhotoSource({this.result, this.supported = true, this.deleteError});

  final String? result;
  final bool supported;
  final Object? deleteError;
  final List<String> deletedPaths = [];

  @override
  bool get isSupported => supported;

  @override
  Future<String?> pickPhoto(LabelPhotoSourceType sourceType) async => result;

  @override
  Future<void> deletePhoto(String imagePath) async {
    deletedPaths.add(imagePath);
    if (deleteError != null) throw deleteError!;
  }
}

class _FakeOcrPort implements LabelOcrPort {
  _FakeOcrPort({
    this.result = const LabelOcrResult.empty(),
    this.error,
    this.supported = true,
  });

  final LabelOcrResult result;
  final Object? error;
  final bool supported;
  int calls = 0;
  String? lastPath;

  @override
  bool get isSupported => supported;

  @override
  Future<LabelOcrResult> recognizeImage(String imagePath) async {
    calls++;
    lastPath = imagePath;
    if (error != null) throw error!;
    return result;
  }
}
