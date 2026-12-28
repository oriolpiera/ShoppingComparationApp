import 'dart:developer' as developer;
import 'dart:io';

Future<void> deleteLabelPhoto(String imagePath) async {
  if (imagePath.trim().isEmpty) return;
  final file = File(imagePath);
  try {
    if (await file.exists()) {
      await file.delete();
    }
  } on FileSystemException catch (error, stackTrace) {
    developer.log(
      'Failed to delete captured label photo',
      name: 'products',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
