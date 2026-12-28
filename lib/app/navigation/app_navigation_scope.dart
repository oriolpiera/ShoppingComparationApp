import 'package:flutter/widgets.dart';

import 'app_navigation.dart';

/// Makes the global navigation controller available to every route.
class AppNavigationScope extends InheritedWidget {
  const AppNavigationScope({
    super.key,
    required this.navigation,
    required super.child,
  });

  final AppNavigation navigation;

  static AppNavigation? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppNavigationScope>()
        ?.navigation;
  }

  @override
  bool updateShouldNotify(covariant AppNavigationScope oldWidget) {
    return oldWidget.navigation != navigation;
  }
}
