import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../domain/entities/meal_plan.dart';
import '../domain/entities/meal_slot.dart';
import '../domain/repositories/meal_plan_repository.dart';
import '../domain/validation/meal_plan_validation.dart';
import 'meal_plan_presentation_helpers.dart';

class MealPlanFormPage extends StatefulWidget {
  const MealPlanFormPage({
    super.key,
    required this.mealPlanRepository,
    this.plan,
  });

  final MealPlanRepository mealPlanRepository;
  final MealPlan? plan;

  @override
  State<MealPlanFormPage> createState() => _MealPlanFormPageState();
}

class _MealPlanFormPageState extends State<MealPlanFormPage> {
  late DateTime? _startDate;
  late int _durationDays;
  late final TextEditingController _servingsController;
  final List<_MealSlotDraft> _slots = [];
  List<String> _errors = const [];
  bool _isSaving = false;
  bool _isDeleting = false;
  bool _isActive = true;
  bool _defaultSlotsInitialized = false;

  @override
  void initState() {
    super.initState();
    final plan = widget.plan;
    _isActive = plan?.isActive ?? true;
    _startDate = plan?.startDate == null
        ? null
        : DateTime(
            plan!.startDate!.year,
            plan.startDate!.month,
            plan.startDate!.day,
          );
    _durationDays = plan?.durationDays ?? supportedMealPlanDurations.first;
    _servingsController = TextEditingController(
      text: plan == null ? '' : '${plan.householdServings}',
    );
    if (plan != null && plan.mealSlots.isNotEmpty) {
      for (final slot in plan.mealSlots) {
        _slots.add(
          _MealSlotDraft(id: slot.id, initialName: slot.name),
        );
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_defaultSlotsInitialized) return;
    _defaultSlotsInitialized = true;
    final plan = widget.plan;
    if (plan == null || plan.mealSlots.isEmpty) {
      final l10n = context.l10n;
      _slots.add(_MealSlotDraft(initialName: l10n.defaultLunchSlot));
      _slots.add(_MealSlotDraft(initialName: l10n.defaultDinnerSlot));
    }
  }

  @override
  void dispose() {
    _servingsController.dispose();
    for (final slot in _slots) {
      slot.dispose();
    }
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? today,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _startDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  void _addSlot() {
    setState(() {
      _slots.add(_MealSlotDraft(initialName: ''));
    });
  }

  void _removeSlot(int index) {
    setState(() {
      _slots.removeAt(index).dispose();
    });
  }

  Future<void> _save() async {
    if (_isSaving || _isDeleting) return;

    final householdServings =
        int.tryParse(_servingsController.text.trim()) ?? 0;
    final draft = MealPlan(
      id: widget.plan?.id,
      startDate: _startDate,
      durationDays: _durationDays,
      householdServings: householdServings,
      isActive: _isActive,
      mealSlots: [
        for (var index = 0; index < _slots.length; index++)
          MealSlot(
            id: _slots[index].id,
            name: _slots[index].nameController.text.trim(),
            sortOrder: index,
          ),
      ],
    );
    final l10n = context.l10n;
    final errors = validateMealPlan(draft);
    if (errors.isNotEmpty) {
      setState(() {
        _errors =
            errors.map((error) => localizeAppMessage(l10n, error)).toList();
      });
      return;
    }

    setState(() {
      _isSaving = true;
    });
    try {
      await widget.mealPlanRepository.saveMealPlan(draft);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error, stackTrace) {
      developer.log(
        'Failed to save meal plan',
        name: 'meal_plans',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotSaveMealPlan)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _deletePlan() async {
    if (_isDeleting || _isSaving) return;
    final plan = widget.plan;
    if (plan?.id == null) return;

    setState(() {
      _isDeleting = true;
    });
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.deleteMealPlanTitle),
          content: Text(context.l10n.deleteMealPlanBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.delete),
            ),
          ],
        ),
      );
      if (confirmed != true) return;

      await widget.mealPlanRepository.deleteMealPlan(plan!.id!);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error, stackTrace) {
      developer.log(
        'Failed to delete meal plan',
        name: 'meal_plans',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotDeleteMealPlan)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEditing = widget.plan != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editMealPlan : l10n.addMealPlan),
        actions: [
          TextButton(
            onPressed: _isSaving || _isDeleting ? null : _save,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_errors.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _errors
                    .map(
                      (error) => Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _isSaving || _isDeleting ? null : _pickStartDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                _startDate == null
                    ? l10n.selectStartDate
                    : l10n.startDateWithDate(
                        formatMealPlanDate(_startDate, l10n),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _durationDays,
            decoration: InputDecoration(labelText: l10n.duration),
            items: supportedMealPlanDurations
                .map(
                  (days) => DropdownMenuItem(
                    value: days,
                    child: Text(l10n.daysCount(days)),
                  ),
                )
                .toList(),
            onChanged: _isSaving || _isDeleting
                ? null
                : (value) {
                    if (value == null) return;
                    setState(() {
                      _durationDays = value;
                    });
                  },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _servingsController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.householdServings),
          ),
          if (isEditing) ...[
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.active),
              value: _isActive,
              onChanged: _isSaving || _isDeleting
                  ? null
                  : (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
            ),
          ],
          const SizedBox(height: 20),
          Text(
            l10n.mealSlots,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_slots.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l10n.noMealSlotsYet),
            ),
          for (var index = 0; index < _slots.length; index++)
            _buildSlotDraft(index),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _isSaving || _isDeleting ? null : _addSlot,
              icon: const Icon(Icons.add),
              label: Text(l10n.addSlot),
            ),
          ),
          if (isEditing) ...[
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: _isSaving || _isDeleting ? null : _deletePlan,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.delete),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSlotDraft(int index) {
    final l10n = context.l10n;
    final slot = _slots[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: ValueKey('meal-slot-name-$index'),
              controller: slot.nameController,
              decoration: InputDecoration(labelText: l10n.mealSlotName),
            ),
          ),
          IconButton(
            tooltip: l10n.removeMealSlot,
            onPressed:
                _isSaving || _isDeleting ? null : () => _removeSlot(index),
            icon: const Icon(Icons.remove_circle_outline),
          ),
        ],
      ),
    );
  }
}

class _MealSlotDraft {
  _MealSlotDraft({this.id, String initialName = ''})
      : nameController = TextEditingController(text: initialName);

  final int? id;
  final TextEditingController nameController;

  void dispose() {
    nameController.dispose();
  }
}
