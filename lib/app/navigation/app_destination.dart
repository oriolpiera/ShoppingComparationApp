import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// Global top-level destinations reachable from Home and the navigation drawer.
enum AppDestination {
  home,
  shoppingList,
  productItems,
  productFamilies,
  mealPlans,
  dishes,
  supermarkets,
  dataBackup,
}

extension AppDestinationPresentation on AppDestination {
  IconData get icon {
    switch (this) {
      case AppDestination.home:
        return Icons.home_outlined;
      case AppDestination.shoppingList:
        return Icons.list_alt_outlined;
      case AppDestination.productItems:
        return Icons.shopping_bag_outlined;
      case AppDestination.productFamilies:
        return Icons.category_outlined;
      case AppDestination.mealPlans:
        return Icons.calendar_month_outlined;
      case AppDestination.dishes:
        return Icons.restaurant_menu_outlined;
      case AppDestination.supermarkets:
        return Icons.store_outlined;
      case AppDestination.dataBackup:
        return Icons.backup_outlined;
    }
  }

  String label(AppLocalizations l10n) {
    switch (this) {
      case AppDestination.home:
        return l10n.home;
      case AppDestination.shoppingList:
        return l10n.shoppingList;
      case AppDestination.productItems:
        return l10n.productItems;
      case AppDestination.productFamilies:
        return l10n.productFamilies;
      case AppDestination.mealPlans:
        return l10n.mealPlans;
      case AppDestination.dishes:
        return l10n.dishes;
      case AppDestination.supermarkets:
        return l10n.supermarkets;
      case AppDestination.dataBackup:
        return l10n.dataBackup;
    }
  }
}

/// Destinations shown as primary actions on Home and in the drawer.
const primaryDestinations = <AppDestination>[
  AppDestination.shoppingList,
  AppDestination.productItems,
  AppDestination.productFamilies,
  AppDestination.mealPlans,
  AppDestination.dishes,
];

/// Secondary destinations grouped under the More section.
const moreDestinations = <AppDestination>[
  AppDestination.supermarkets,
  AppDestination.dataBackup,
];
