import 'label_ocr_result.dart';

abstract class LabelOcrPort {
  bool get isSupported;

  Future<LabelOcrResult> recognizeImage(String imagePath);
}
