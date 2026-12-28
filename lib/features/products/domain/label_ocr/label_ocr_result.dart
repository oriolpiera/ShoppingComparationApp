class LabelBoundingBox {
  const LabelBoundingBox({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get width => (right - left).abs();
  double get height => (bottom - top).abs();
}

class RecognizedLabelLine {
  const RecognizedLabelLine({
    required this.text,
    this.boundingBox,
    this.confidence,
  });

  final String text;
  final LabelBoundingBox? boundingBox;
  final double? confidence;
}

class LabelOcrResult {
  const LabelOcrResult({required this.lines});

  const LabelOcrResult.empty() : lines = const [];

  final List<RecognizedLabelLine> lines;

  String get rawText => lines.map((line) => line.text).join('\n');
}
