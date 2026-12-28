import 'package:flutter/material.dart';

import '../../../app/navigation/app_destination.dart';
import '../../../app/navigation/app_navigation_drawer.dart';
import '../../../core/presentation/active_status_filter.dart';
import '../../../l10n/l10n.dart';
import '../../persistence/domain/entities/product_family.dart';
import '../../persistence/domain/repositories/product_family_repository.dart';
import '../domain/entities/dish.dart';
import '../domain/repositories/dish_repository.dart';
import 'dish_form_page.dart';
import 'dish_presentation_helpers.dart';

class DishesPage extends StatefulWidget {
  const DishesPage({
    super.key,
    required this.dishRepository,
    required this.productFamilyRepository,
  });

  final DishRepository dishRepository;
  final ProductFamilyRepository productFamilyRepository;

  @override
  State<DishesPage> createState() => _DishesPageState();
}

class _DishesPageState extends State<DishesPage> {
  late Future<_DishesViewData> _future;
  ActiveStatusFilter _activeFilter = ActiveStatusFilter.active;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_DishesViewData> _load() async {
    final dishes = await widget.dishRepository.getDishes();
    final families = await widget.productFamilyRepository.getProductFamilies(
      onlyActive: false,
    );
    final familyById = {
      for (final family in families)
        if (family.id != null) family.id!: family,
    };
    return _DishesViewData(dishes: dishes, familyById: familyById);
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _openForm(Dish? dish) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DishFormPage(
          dish: dish,
          dishRepository: widget.dishRepository,
          productFamilyRepository: widget.productFamilyRepository,
        ),
      ),
    );
    if (!mounted) return;
    if (saved == true) {
      _refresh();
    }
  }

  String _ingredientSummary(
    AppLocalizations l10n,
    Dish dish,
    Map<int, ProductFamily> familyById,
  ) {
    if (dish.ingredients.isEmpty) return l10n.noIngredients;
    return dish.ingredients
        .map((ingredient) {
          final family = familyById[ingredient.productFamilyId];
          final familyName = family?.name ?? l10n.unknownFamily;
          final unit = formatShoppingUnitLabel(family?.shoppingUnit, l10n);
          return '$familyName ${formatDishQuantity(ingredient.quantity)} $unit';
        })
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      drawer: appNavigationDrawer(
        context,
        currentDestination: AppDestination.dishes,
      ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Navigator.of(context).canPop() ? const BackButton() : null,
        title: Text(l10n.dishes),
        actions: const [AppNavigationMenuButton()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(null),
        tooltip: l10n.addDish,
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
            child: FutureBuilder<_DishesViewData>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(l10n.errorWithMessage('${snapshot.error}')),
                  );
                }

                final data = snapshot.data!;
                final dishes = data.dishes
                    .where((dish) => _activeFilter.matches(dish.isActive))
                    .toList();
                if (dishes.isEmpty) {
                  return Center(child: Text(l10n.noDishesYet));
                }

                return ListView.separated(
                  itemCount: dishes.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final dish = dishes[index];
                    return ListTile(
                      dense: true,
                      title: Text(dish.name),
                      subtitle: Text(
                        l10n.dishSubtitle(
                          dish.baseServings,
                          _ingredientSummary(l10n, dish, data.familyById),
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _openForm(dish),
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

class _DishesViewData {
  const _DishesViewData({required this.dishes, required this.familyById});

  final List<Dish> dishes;
  final Map<int, ProductFamily> familyById;
}
