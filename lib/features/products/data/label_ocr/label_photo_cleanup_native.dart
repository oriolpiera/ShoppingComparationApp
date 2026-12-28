import 'dart:io';

Future<void> deleteLabelPhoto(String imagePath) async {
  if (imagePath.trim().isEmpty) return;
  final file = File(imagePath);
  try {
    if (await file.exists()) {
      await file.delete();
    }
  } on FileSystemException {
    // The photo is temporary; failing cleanup should not break capture.
  }
}
