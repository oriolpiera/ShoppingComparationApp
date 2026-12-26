import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../dishes/domain/entities/dish.dart';
import '../../dishes/domain/repositories/dish_repository.dart';
import '../../persistence/domain/repositories/product_family_repository.dart';
import '../../persistence/domain/repositories/shopping_list_repository.dart';
import '../domain/entities/meal_plan.dart';
import '../domain/entities/meal_slot.dart';
import '../domain/repositories/meal_plan_repository.dart';
import '../domain/scaling/meal_plan_scaling.dart';
import '../domain/shopping_generation/meal_plan_shopping_generator.dart';
import 'meal_plan_actions.dart';
import 'meal_plan_form_page.dart';
import 'meal_plan_presentation_helpers.dart';
import 'meal_plan_shopping_preview_dialog.dart';

class MealPlanDetailPage extends StatefulWidget {
  const MealPlanDetailPage({
    super.key,
    required this.mealPlanId,
    required this.mealPlanRepository,
    required this.dishRepository,
    required this.productFamilyRepository,
    required this.shoppingListRepository,
  });

  final int mealPlanId;
  final MealPlanRepository mealPlanRepository;
  final DishRepository dishRepository;
  final ProductFamilyRepository productFamilyRepository;
  final ShoppingListRepository shoppingListRepository;

  @override
  State<MealPlanDetailPage> createState() => _MealPlanDetailPageState();
}

class _MealPlanDetailPageState extends State<MealPlanDetailPage> {
  late Future<_MealPlanDetailData> _future;
  bool _isMutating = false;
  bool _isPlanActionInProgress = false;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_MealPlanDetailData> _load() async {
    try {
      final plan =
          await widget.mealPlanRepository.getMealPlanById(widget.mealPlanId);
      if (plan == null) {
        return const _MealPlanDetailData(plan: null, dishes: []);
      }
      final dishes = await widget.dishRepository.getDishes();
      final sortedDishes = List<Dish>.of(dishes)
        ..sort((a, b) => a.name.compareTo(b.name));
      return _MealPlanDetailData(plan: plan, dishes: sortedDishes);
    } catch (error, stackTrace) {
      developer.log(
        'Failed to load meal plan',
        name: 'meal_plans',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _editPlan() async {
    try {
      final data = await _future;
      if (!mounted) return;
      final plan = data.plan;
      if (plan == null ||
          _isMutating ||
          _isPlanActionInProgress ||
          _isGenerating) {
        return;
      }
      final changed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => MealPlanFormPage(
            mealPlanRepository: widget.mealPlanRepository,
            plan: plan,
          ),
        ),
      );
      if (!mounted) return;
      if (changed == true) {
        final updated = await widget.mealPlanRepository.getMealPlanById(
          widget.mealPlanId,
        );
        if (!mounted) return;
        if (updated == null) {
          Navigator.of(context).pop(true);
          return;
        }
        _refresh();
      }
    } catch (error, stackTrace) {
      developer.log(
        'Failed to reload meal plan',
        name: 'meal_plans',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update meal plan. Please try again.'),
        ),
      );
    }
  }

  Future<void> _copyPlan() async {
    if (_isPlanActionInProgress || _isMutating || _isGenerating) return;
    setState(() {
      _isPlanActionInProgress = true;
    });
    try {
      final data = await _future;
      final plan = data.plan;
      if (plan == null || !mounted) return;
      final copyId = await promptAndCopyMealPlan(
        context: context,
        mealPlanRepository: widget.mealPlanRepository,
        source: plan,
      );
      if (!mounted) return;
      if (copyId == null) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => MealPlanDetailPage(
            mealPlanId: copyId,
            mealPlanRepository: widget.mealPlanRepository,
            dishRepository: widget.dishRepository,
            productFamilyRepository: widget.productFamilyRepository,
            shoppingListRepository: widget.shoppingListRepository,
          ),
        ),
      );
      if (!mounted) return;
      _refresh();
    } catch (error, stackTrace) {
      developer.log(
        'Failed to copy meal plan',
        name: 'meal_plans',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not copy meal plan. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPlanActionInProgress = false;
        });
      }
    }
  }

  Future<void> _extendPlan() async {
    if (_isPlanActionInProgress || _isMutating || _isGenerating) return;
    setState(() {
      _isPlanActionInProgress = true;
    });
    try {
      final data = await _future;
      final plan = data.plan;
      if (plan == null || !mounted) return;
      final extended = await promptAndExtendMealPlan(
        context: context,
        mealPlanRepository: widget.mealPlanRepository,
        source: plan,
      );
      if (!mounted) return;
      if (extended) {
        _refresh();
      }
    } catch (error, stackTrace) {
      developer.log(
        'Failed to extend meal plan',
        name: 'meal_plans',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not extend meal plan. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPlanActionInProgress = false;
        });
      }
    }
  }

  Future<void> _generateShoppingList() async {
    if (_isMutating || _isPlanActionInProgress || _isGenerating) return;
    setState(() {
      _isGenerating = true;
    });
    try {
      final data = await _future;
      final plan = data.plan;
      if (!mounted || plan == null) return;
      final families = await widget.productFamilyRepository.getProductFamilies(
        onlyActive: false,
      );
      if (!mounted) return;
      final preview = buildMealPlanShoppingPreview(
        plan: plan,
        dishes: data.dishes,
        families: families,
      );
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => MealPlanShoppingPreviewDialog(preview: preview),
      );
      if (confirmed != true || !mounted) return;

      await appendMealPlanShoppingNeeds(
        preview: preview,
        shoppingListRepository: widget.shoppingListRepository,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to shopping list')),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Failed to generate shopping list from meal plan',
        name: 'meal_plans',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not generate shopping list. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  Future<void> _pickDish(
    MealPlan plan,
    int dayIndex,
    MealSlot slot,
    List<Dish> dishes,
  ) async {
    if (_isMutating || _isPlanActionInProgress || _isGenerating) return;
    if (dishes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No dishes yet. Add a dish first.')),
      );
      return;
    }

    final current = plan.plannedMealFor(
      dayIndex: dayIndex,
      mealSlotId: slot.id!,
    );
    final selected = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign dish'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final dish in dishes)
                if (dish.id != null)
                  ListTile(
                    title: Text(dish.name),
                    selected: current?.dishId == dish.id,
                    onTap: () => Navigator.pop(context, dish.id),
                  ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (selected == null || !mounted) return;

    await _mutate(
      () => widget.mealPlanRepository.assignPlannedMeal(
        mealPlanId: plan.id!,
        mealSlotId: slot.id!,
        dayIndex: dayIndex,
        dishId: selected,
      ),
    );
  }

  Future<void> _removePlannedMeal(
    MealPlan plan,
    int dayIndex,
    MealSlot slot,
  ) async {
    if (_isMutating || _isPlanActionInProgress || _isGenerating) return;
    await _mutate(
      () => widget.mealPlanRepository.removePlannedMeal(
        mealPlanId: plan.id!,
        mealSlotId: slot.id!,
        dayIndex: dayIndex,
      ),
    );
  }

  Future<void> _mutate(Future<void> Function() operation) async {
    setState(() {
      _isMutating = true;
    });
    try {
      await operation();
      if (!mounted) return;
      _refresh();
    } catch (error, stackTrace) {
      developer.log(
        'Failed to update meal plan',
        name: 'meal_plans',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update meal plan. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isMutating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal plan'),
        actions: [
          IconButton(
            tooltip: 'Copy meal plan',
            onPressed: _isMutating || _isPlanActionInProgress || _isGenerating
                ? null
                : _copyPlan,
            icon: const Icon(Icons.copy_outlined),
          ),
          IconButton(
            tooltip: 'Extend meal plan',
            onPressed: _isMutating || _isPlanActionInProgress || _isGenerating
                ? null
                : _extendPlan,
            icon: const Icon(Icons.add_circle_outline),
          ),
          IconButton(
            tooltip: 'Edit meal plan',
            onPressed: _isMutating || _isPlanActionInProgress || _isGenerating
                ? null
                : _editPlan,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: FutureBuilder<_MealPlanDetailData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load meal plan. Please try again.'),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _refresh,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          final data = snapshot.data!;
          final plan = data.plan;
          if (plan == null) {
            return const Center(child: Text('Meal plan not found'));
          }

          final dishesById = {
            for (final dish in data.dishes)
              if (dish.id != null) dish.id!: dish,
          };
          final slotNames = plan.mealSlots.map((slot) => slot.name).toList();

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mealPlanListTitle(plan.durationDays),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text('Starts ${formatMealPlanDate(plan.startDate)}'),
                      Text(
                        'Household servings: ${plan.householdServings}',
                      ),
                      Text(
                        'Meal slots: ${mealPlanSlotsSummary(slotNames)}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed:
                    _isMutating || _isPlanActionInProgress || _isGenerating
                        ? null
                        : _generateShoppingList,
                icon: const Icon(Icons.shopping_cart_outlined),
                label: const Text('Generate shopping list'),
              ),
              const SizedBox(height: 8),
              for (var dayIndex = 0; dayIndex < plan.durationDays; dayIndex++)
                _DayCard(
                  plan: plan,
                  dayIndex: dayIndex,
                  dishesById: dishesById,
                  enabled: !_isMutating &&
                      !_isPlanActionInProgress &&
                      !_isGenerating,
                  onTapSlot: (slot) =>
                      _pickDish(plan, dayIndex, slot, data.dishes),
                  onRemoveSlot: (slot) =>
                      _removePlannedMeal(plan, dayIndex, slot),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.plan,
    required this.dayIndex,
    required this.dishesById,
    required this.enabled,
    required this.onTapSlot,
    required this.onRemoveSlot,
  });

  final MealPlan plan;
  final int dayIndex;
  final Map<int, Dish> dishesById;
  final bool enabled;
  final void Function(MealSlot slot) onTapSlot;
  final void Function(MealSlot slot) onRemoveSlot;

  @override
  Widget build(BuildContext context) {
    final dayDate = plan.dateForDay(dayIndex);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Text(
                'Day ${dayIndex + 1} · ${formatMealPlanDate(dayDate)}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            for (final slot in plan.mealSlots) _buildSlotRow(slot),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotRow(MealSlot slot) {
    final slotId = slot.id;
    if (slotId == null) return const SizedBox.shrink();
    final plannedMeal = plan.plannedMealFor(
      dayIndex: dayIndex,
      mealSlotId: slotId,
    );
    final dish = plannedMeal == null ? null : dishesById[plannedMeal.dishId];
    String dishLabel;
    if (plannedMeal == null) {
      dishLabel = 'No meal';
    } else if (dish == null) {
      dishLabel = 'Unknown dish';
    } else {
      final scale = calculateMealPlanScaleFactor(
        householdServings: plan.householdServings,
        dishBaseServings: dish.baseServings,
      );
      dishLabel = '${dish.name} · ×${formatScaleFactor(scale)}';
    }

    return ListTile(
      dense: true,
      enabled: enabled,
      title: Text(slot.name),
      subtitle: Text(dishLabel),
      trailing: plannedMeal == null
          ? const Icon(Icons.add)
          : IconButton(
              tooltip: 'Remove dish',
              onPressed: enabled ? () => onRemoveSlot(slot) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
      onTap: enabled ? () => onTapSlot(slot) : null,
    );
  }
}

class _MealPlanDetailData {
  const _MealPlanDetailData({required this.plan, required this.dishes});

  final MealPlan? plan;
  final List<Dish> dishes;
}
