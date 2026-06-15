import 'package:flutter/widgets.dart';

import '../controllers/settings_controller.dart';
import '../controllers/tracker_controller.dart';

class AppControllers extends InheritedWidget {
  const AppControllers({
    super.key,
    required this.trackerController,
    required this.settingsController,
    required super.child,
  });

  final TrackerController trackerController;
  final SettingsController settingsController;

  static AppControllers of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppControllers>();
    assert(scope != null, 'AppControllers not found in widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppControllers oldWidget) {
    return trackerController != oldWidget.trackerController ||
        settingsController != oldWidget.settingsController;
  }
}
