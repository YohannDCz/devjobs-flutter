import 'package:material_ui/material_ui.dart';

/// Colour palette from the Frontend Mentor style guide.
abstract final class AppColors {
  static const violet = Color(0xFF5964E0);
  static const lightViolet = Color(0xFF939BF4);
  static const veryDarkBlue = Color(0xFF19202D);
  static const midnight = Color(0xFF121721);
  static const white = Color(0xFFFFFFFF);
  static const lightGrey = Color(0xFFF4F6F8);
  static const grey = Color(0xFF9DAEC2);
  static const darkGrey = Color(0xFF6E8098);
  static const paleViolet = Color(0xFFEEEFFC);
}

/// Screen size classes used across the app.
enum ScreenSize {
  mobile,
  tablet,
  desktop;

  static const tabletBreakpoint = 820.0;
  static const desktopBreakpoint = 1220.0;

  static ScreenSize of(BuildContext context) => fromWidth(MediaQuery.sizeOf(context).width);

  static ScreenSize fromWidth(double width) {
    if (width <= tabletBreakpoint) return mobile;
    if (width <= desktopBreakpoint) return tablet;
    return desktop;
  }

  /// Horizontal page margin for this screen size.
  double get pagePadding => switch (this) {
    mobile => 24,
    tablet => 40,
    desktop => 165,
  };
}

/// Extra colours that change between light and dark mode.
@immutable
class DevjobsColors extends ThemeExtension<DevjobsColors> {
  const DevjobsColors({
    required this.background,
    required this.surface,
    required this.title,
    required this.body,
    required this.divider,
    required this.secondaryButton,
    required this.secondaryButtonText,
  });

  final Color background;
  final Color surface;
  final Color title;
  final Color body;
  final Color divider;
  final Color secondaryButton;
  final Color secondaryButtonText;

  static const light = DevjobsColors(
    background: AppColors.lightGrey,
    surface: AppColors.white,
    title: AppColors.veryDarkBlue,
    body: AppColors.darkGrey,
    divider: Color(0x206E8098),
    secondaryButton: AppColors.paleViolet,
    secondaryButtonText: AppColors.violet,
  );

  static const dark = DevjobsColors(
    background: AppColors.midnight,
    surface: AppColors.veryDarkBlue,
    title: AppColors.white,
    body: AppColors.grey,
    divider: Color(0x336E8098),
    secondaryButton: Color(0x1AFFFFFF),
    secondaryButtonText: AppColors.white,
  );

  static DevjobsColors of(BuildContext context) => Theme.of(context).extension<DevjobsColors>()!;

  @override
  DevjobsColors copyWith({
    Color? background,
    Color? surface,
    Color? title,
    Color? body,
    Color? divider,
    Color? secondaryButton,
    Color? secondaryButtonText,
  }) => DevjobsColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    title: title ?? this.title,
    body: body ?? this.body,
    divider: divider ?? this.divider,
    secondaryButton: secondaryButton ?? this.secondaryButton,
    secondaryButtonText: secondaryButtonText ?? this.secondaryButtonText,
  );

  @override
  DevjobsColors lerp(DevjobsColors? other, double t) {
    if (other == null) return this;
    return DevjobsColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      title: Color.lerp(title, other.title, t)!,
      body: Color.lerp(body, other.body, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      secondaryButton: Color.lerp(secondaryButton, other.secondaryButton, t)!,
      secondaryButtonText: Color.lerp(secondaryButtonText, other.secondaryButtonText, t)!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light, DevjobsColors.light);
  static ThemeData dark() => _build(Brightness.dark, DevjobsColors.dark);

  static ThemeData _build(Brightness brightness, DevjobsColors colors) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.violet,
      brightness: brightness,
      primary: AppColors.violet,
      surface: colors.surface,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      extensions: [colors],
      textTheme: TextTheme(
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colors.title),
        bodyLarge: TextStyle(fontSize: 16, height: 1.6, color: colors.body),
        bodyMedium: TextStyle(fontSize: 16, color: colors.body),
        labelLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: colors.body.withValues(alpha: 0.8)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: AppColors.violet,
              foregroundColor: AppColors.white,
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ).copyWith(
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.hovered) ? AppColors.lightViolet : AppColors.violet,
              ),
            ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        side: BorderSide(color: colors.body.withValues(alpha: 0.4)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(AppColors.violet),
        trackColor: const WidgetStatePropertyAll(AppColors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}
