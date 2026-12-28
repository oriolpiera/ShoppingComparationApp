import 'dart:io';

import 'package:flutter/material.dart';

class LabelPhotoPreview extends StatelessWidget {
  const LabelPhotoPreview({
    super.key,
    required this.imagePath,
    required this.semanticLabel,
  });

  final String imagePath;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(
        File(imagePath),
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => Container(
          height: 180,
          alignment: Alignment.center,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Icon(Icons.image_not_supported_outlined),
        ),
      ),
    );
  }
}
