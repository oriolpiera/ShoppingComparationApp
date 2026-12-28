import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'app_destination.dart';
import 'app_navigation.dart';
import 'app_navigation_scope.dart';

/// Returns a navigation drawer when the app navigation scope is available.
///
/// Pages rendered in isolation by widget tests do not install the scope, so
/// they keep their previous scaffold without an empty drawer.
Widget? appNavigationDrawer(
  BuildContext context, {
  AppDestination? currentDestination,
}) {
  if (AppNavigationScope.maybeOf(context) == null) return null;
  return AppNavigationDrawer(currentDestination: currentDestination);
}

/// Global navigation menu button for inner-screen app bars.
class AppNavigationMenuButton extends StatelessWidget {
  const AppNavigationMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (AppNavigationScope.maybeOf(context) == null) {
      return const SizedBox.shrink();
    }
    return Builder(
      builder: (context) {
        return IconButton(
          icon: const Icon(Icons.menu),
          tooltip: context.l10n.openNavigationMenu,
          onPressed: () => Scaffold.of(context).openDrawer(),
        );
      },
    );
  }
}

class AppNavigationDrawer extends StatelessWidget {
  const AppNavigationDrawer({super.key, this.currentDestination});

  final AppDestination? currentDestination;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final navigation = AppNavigationScope.maybeOf(context);
    if (navigation == null) return const Drawer();

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                l10n.shoppingComparator,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            _buildDestinationTile(
              context,
              navigation: navigation,
              destination: AppDestination.home,
              l10n: l10n,
            ),
            const Divider(),
            for (final destination in primaryDestinations)
              _buildDestinationTile(
                context,
                navigation: navigation,
                destination: destination,
                l10n: l10n,
              ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                l10n.moreSection,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            for (final destination in moreDestinations)
              _buildDestinationTile(
                context,
                navigation: navigation,
                destination: destination,
                l10n: l10n,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDestinationTile(
    BuildContext context, {
    required AppNavigation navigation,
    required AppDestination destination,
    required AppLocalizations l10n,
  }) {
    final isSelected = destination == currentDestination;
    return ListTile(
      selected: isSelected,
      leading: Icon(destination.icon),
      title: Text(destination.label(l10n)),
      onTap: () => navigation.openDestination(
        context,
        destination,
        currentDestination: currentDestination,
      ),
    );
  }
}
