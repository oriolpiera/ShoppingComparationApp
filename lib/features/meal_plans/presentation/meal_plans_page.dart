import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../app/navigation/app_destination.dart';
import '../../../app/navigation/app_navigation_drawer.dart';
import '../../../core/presentation/active_status_filter.dart';
import '../../../l10n/l10n.dart';
import '../../dishes/domain/repositories/dish_repository.dart';
import '../../persistence/domain/repositories/product_family_repository.dart';
import '../../persistence/domain/repositories/shopping_list_repository.dart';
import '../domain/entities/meal_plan.dart';
import '../domain/repositories/meal_plan_repository.dart';
import 'meal_plan_actions.dart';
import 'meal_plan_detail_page.dart';
import 'meal_plan_form_page.dart';
import 'meal_plan_presentation_helpers.dart';

class MealPlansPage extends StatefulWidget {
  const MealPlansPage({
    super.key,
    required this.mealPlanRepository,
    required this.dishRepository,
    required this.productFamilyRepository,
    required this.shoppingListRepository,
  });

  final MealPlanRepository mealPlanRepository;
  final DishRepository dishRepository;
  final ProductFamilyRepository productFamilyRepository;
  final ShoppingListRepository shoppingListRepository;

  @override
  State<MealPlansPage> createState() => _MealPlansPageState();
}

class _MealPlansPageState extends State<MealPlansPage> {
  late Future<List<MealPlan>> _future;
  ActiveStatusFilter _activeFilter = ActiveStatusFilter.active;
  bool _isPlanActionInProgress = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<MealPlan>> _load() async {
    try {
      return await widget.mealPlanRepository.getMealPlans();
    } catch (error, stackTrace) {
      developer.log(
        'Failed to load meal plans',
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

  Future<void> _openForm(MealPlan? plan) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MealPlanFormPage(
          mealPlanRepository: widget.mealPlanRepository,
          plan: plan,
        ),
      ),
    );
    if (!mounted) return;
    if (saved == true) {
      _refresh();
    }
  }

  Future<void> _copyPlan(MealPlan plan) async {
    if (_isPlanActionInProgress) return;
    setState(() {
      _isPlanActionInProgress = true;
    });
    try {
      final copyId = await promptAndCopyMealPlan(
        context: context,
        mealPlanRepository: widget.mealPlanRepository,
        source: plan,
      );
      if (!mounted) return;
      if (copyId != null) {
        _refresh();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPlanActionInProgress = false;
        });
      }
    }
  }

  Future<void> _extendPlan(MealPlan plan) async {
    if (_isPlanActionInProgress) return;
    setState(() {
      _isPlanActionInProgress = true;
    });
    try {
      final extended = await promptAndExtendMealPlan(
        context: context,
        mealPlanRepository: widget.mealPlanRepository,
        source: plan,
      );
      if (!mounted) return;
      if (extended) {
        _refresh();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPlanActionInProgress = false;
        });
      }
    }
  }

  Future<void> _openDetail(MealPlan plan) async {
    final planId = plan.id;
    if (planId == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MealPlanDetailPage(
          mealPlanId: planId,
          mealPlanRepository: widget.mealPlanRepository,
          dishRepository: widget.dishRepository,
          productFamilyRepository: widget.productFamilyRepository,
          shoppingListRepository: widget.shoppingListRepository,
        ),
      ),
    );
    if (!mounted) return;
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      drawer: appNavigationDrawer(
        context,
        currentDestination: AppDestination.mealPlans,
      ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Navigator.of(context).canPop() ? const BackButton() : null,
        title: Text(l10n.mealPlans),
        actions: const [AppNavigationMenuButton()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(null),
        tooltip: l10n.addMealPlan,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          ActiveStatusFilterBar(
            value: _activeFilter,
            onChanged: (value) {
              setState(() {
                _activeFilter = value;
              });
            },
          ),
          Expanded(
            child: FutureBuilder<List<MealPlan>>(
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
                        Text(l10n.couldNotLoadMealPlans),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _refresh,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  );
                }

                final plans = (snapshot.data ?? const <MealPlan>[])
                    .where((plan) => _activeFilter.matches(plan.isActive))
                    .toList();
                if (plans.isEmpty) {
                  return Center(child: Text(l10n.noMealPlansYet));
                }

                return ListView.separated(
                  itemCount: plans.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final plan = plans[index];
                    final slots = plan.mealSlots
                        .map((slot) => slot.name)
                        .toList();
                    return ListTile(
                      title: Text(mealPlanListTitle(plan.durationDays, l10n)),
                      subtitle: Text(
                        l10n.mealPlanListSubtitle(
                          formatMealPlanDate(plan.startDate, l10n),
                          plan.householdServings,
                          mealPlanSlotsSummary(slots, l10n),
                        ),
                      ),
                      trailing: PopupMenuButton<_MealPlanListAction>(
                        tooltip: l10n.mealPlanActions,
                        onSelected: (action) {
                          switch (action) {
                            case _MealPlanListAction.copy:
                              _copyPlan(plan);
                            case _MealPlanListAction.extend:
                              _extendPlan(plan);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: _MealPlanListAction.copy,
                            child: Text(l10n.copyPlan),
                          ),
                          PopupMenuItem(
                            value: _MealPlanListAction.extend,
                            child: Text(l10n.extendPlan),
                          ),
                        ],
                      ),
                      onTap: () => _openDetail(plan),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

enum _MealPlanListAction { copy, extend }
