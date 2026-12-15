import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';

/// Purple header with the logo and the light/dark mode switch.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.of(context);
    final (height, pattern) = switch (size) {
      ScreenSize.mobile => (136.0, 'assets/mobile/bg-pattern-header.svg'),
      ScreenSize.tablet => (160.0, 'assets/tablet/bg-pattern-header.svg'),
      ScreenSize.desktop => (160.0, 'assets/desktop/bg-pattern-header.svg'),
    };

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: SvgPicture.asset(pattern, fit: BoxFit.cover, alignment: Alignment.bottomLeft),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(size.pagePadding, size == ScreenSize.mobile ? 32 : 44, size.pagePadding, 0),
            child: Align(
              alignment: Alignment.topCenter,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    button: true,
                    label: 'devjobs home',
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
                        child: SvgPicture.asset('assets/desktop/logo.svg'),
                      ),
                    ),
                  ),
                  const ThemeSwitch(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sun / switch / moon row that toggles dark mode.
class ThemeSwitch extends StatelessWidget {
  const ThemeSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset('assets/desktop/icon-sun.svg'),
        const SizedBox(width: 12),
        Switch(value: isDark, onChanged: (dark) => controller.value = dark ? ThemeMode.dark : ThemeMode.light),
        const SizedBox(width: 12),
        SvgPicture.asset('assets/desktop/icon-moon.svg'),
      ],
    );
  }
}
