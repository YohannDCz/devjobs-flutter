import 'package:material_ui/material_ui.dart';

import 'data/job_repository.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

class DevjobsApp extends StatefulWidget {
  DevjobsApp({super.key, JobRepository? repository, this.initialThemeMode = ThemeMode.system})
    : repository = repository ?? JobRepository();

  final JobRepository repository;
  final ThemeMode initialThemeMode;

  @override
  State<DevjobsApp> createState() => _DevjobsAppState();
}

class _DevjobsAppState extends State<DevjobsApp> {
  late final _themeMode = ValueNotifier(widget.initialThemeMode);

  @override
  void dispose() {
    _themeMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeController(
      notifier: _themeMode,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: _themeMode,
        builder: (context, mode, _) => MaterialApp(
          title: 'Devjobs',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
          home: HomeScreen(repository: widget.repository),
        ),
      ),
    );
  }
}
