String formatMealPlanDate(DateTime? date) {
  if (date == null) return 'Not set';
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String formatMealPlanQuantity(double quantity) {
  final normalized = (quantity * 1000000).round() / 1000000;
  if (normalized == normalized.truncateToDouble()) {
    return normalized.toInt().toString();
  }
  return normalized
      .toStringAsFixed(6)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

String formatScaleFactor(double scale) {
  if (scale == scale.truncateToDouble()) {
    return scale.toInt().toString();
  }
  return scale.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(
        RegExp(r'\.$'),
        '',
      );
}

String mealPlanListTitle(int durationDays) => '$durationDays-day meal plan';

String mealPlanSlotsSummary(List<String> slotNames) {
  if (slotNames.isEmpty) return 'No meal slots';
  return slotNames.join(', ');
}
