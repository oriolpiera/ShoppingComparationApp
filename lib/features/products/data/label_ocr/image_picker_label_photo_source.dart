import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/label_capture/label_photo_source.dart';
import 'label_photo_cleanup.dart';

class ImagePickerLabelPhotoSource implements LabelPhotoSource {
  ImagePickerLabelPhotoSource({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<String?> pickPhoto(LabelPhotoSourceType sourceType) async {
    final image = await _imagePicker.pickImage(
      source: sourceType == LabelPhotoSourceType.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      preferredCameraDevice: CameraDevice.rear,
    );
    return image?.path;
  }

  @override
  Future<void> deletePhoto(String imagePath) => deleteLabelPhoto(imagePath);
}
