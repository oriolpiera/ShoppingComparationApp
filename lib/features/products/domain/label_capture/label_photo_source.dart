enum LabelPhotoSourceType { camera, gallery }

abstract class LabelPhotoSource {
  bool get isSupported;

  Future<String?> pickPhoto(LabelPhotoSourceType sourceType);

  Future<void> deletePhoto(String imagePath);
}
