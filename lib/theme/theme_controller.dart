import 'package:material_ui/material_ui.dart';

/// Gives the widget tree access to the current [ThemeMode] so the header
/// switch can toggle between light and dark mode.
class ThemeController extends InheritedNotifier<ValueNotifier<ThemeMode>> {
  const ThemeController({super.key, required ValueNotifier<ThemeMode> super.notifier, required super.child});

  static ValueNotifier<ThemeMode> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeController>()!.notifier!;
}
