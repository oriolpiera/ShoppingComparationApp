import '../../../l10n/l10n.dart';

String formatMealPlanDate(DateTime? date, AppLocalizations l10n) {
  if (date == null) return l10n.notSet;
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

String mealPlanListTitle(int durationDays, AppLocalizations l10n) =>
    l10n.mealPlanListTitle(durationDays);

String mealPlanSlotsSummary(List<String> slotNames, AppLocalizations l10n) {
  if (slotNames.isEmpty) return l10n.noMealSlotsSummary;
  return slotNames.join(', ');
}
