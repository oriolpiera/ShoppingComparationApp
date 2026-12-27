import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

enum ActiveStatusFilter { active, inactive, all }

extension ActiveStatusFilterMatching on ActiveStatusFilter {
  bool matches(bool isActive) {
    switch (this) {
      case ActiveStatusFilter.active:
        return isActive;
      case ActiveStatusFilter.inactive:
        return !isActive;
      case ActiveStatusFilter.all:
        return true;
    }
  }
}

class ActiveStatusFilterBar extends StatelessWidget {
  const ActiveStatusFilterBar({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ActiveStatusFilter value;
  final ValueChanged<ActiveStatusFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: SegmentedButton<ActiveStatusFilter>(
        showSelectedIcon: false,
        style: const ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        segments: [
          ButtonSegment(
            value: ActiveStatusFilter.active,
            label: Text(l10n.active),
          ),
          ButtonSegment(
            value: ActiveStatusFilter.inactive,
            label: Text(l10n.inactive),
          ),
          ButtonSegment(
            value: ActiveStatusFilter.all,
            label: Text(l10n.all),
          ),
        ],
        selected: {value},
        onSelectionChanged: (selection) {
          if (selection.isNotEmpty) {
            onChanged(selection.first);
          }
        },
      ),
    );
  }
}
