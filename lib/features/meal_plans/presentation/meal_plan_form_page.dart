import 'dart:developer' as developer;

import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    final plan = widget.plan;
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
    } else {
      for (final slotName in defaultMealSlotNames) {
        _slots.add(_MealSlotDraft(initialName: slotName));
      }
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
      mealSlots: [
        for (var index = 0; index < _slots.length; index++)
          MealSlot(
            id: _slots[index].id,
            name: _slots[index].nameController.text.trim(),
            sortOrder: index,
          ),
      ],
    );
    final errors = validateMealPlan(draft);
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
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
        const SnackBar(
          content: Text('Could not save meal plan. Please try again.'),
        ),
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
          title: const Text('Delete meal plan?'),
          content: const Text(
            'This will delete the meal plan, its meal slots, and planned meals.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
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
        const SnackBar(
          content: Text('Could not delete meal plan. Please try again.'),
        ),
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
    final isEditing = widget.plan != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit meal plan' : 'Add meal plan'),
        actions: [
          TextButton(
            onPressed: _isSaving || _isDeleting ? null : _save,
            child: const Text('Save'),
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
                    ? 'Select start date'
                    : 'Start date: ${formatMealPlanDate(_startDate)}',
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _durationDays,
            decoration: const InputDecoration(labelText: 'Duration'),
            items: supportedMealPlanDurations
                .map(
                  (days) => DropdownMenuItem(
                    value: days,
                    child: Text('$days days'),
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
            decoration: const InputDecoration(labelText: 'Household servings'),
          ),
          const SizedBox(height: 20),
          Text(
            'Meal slots',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_slots.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('No meal slots yet. Add at least one meal slot.'),
            ),
          for (var index = 0; index < _slots.length; index++)
            _buildSlotDraft(index),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _isSaving || _isDeleting ? null : _addSlot,
              icon: const Icon(Icons.add),
              label: const Text('Add slot'),
            ),
          ),
          if (isEditing) ...[
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: _isSaving || _isDeleting ? null : _deletePlan,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSlotDraft(int index) {
    final slot = _slots[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: ValueKey('meal-slot-name-$index'),
              controller: slot.nameController,
              decoration: const InputDecoration(labelText: 'Meal slot name'),
            ),
          ),
          IconButton(
            tooltip: 'Remove meal slot',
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
