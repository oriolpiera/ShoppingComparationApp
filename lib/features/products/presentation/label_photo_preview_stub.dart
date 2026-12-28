import 'package:flutter/widgets.dart';

class LabelPhotoPreview extends StatelessWidget {
  const LabelPhotoPreview({
    super.key,
    required this.imagePath,
    required this.semanticLabel,
  });

  final String imagePath;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
