import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_shell.dart';
import 'services/contact_repository.dart';
import 'services/history_repository.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load the saved theme first so the app never flashes the wrong colors.
  await themeController.load();
  runApp(const DialXApp());
}

class DialXApp extends StatefulWidget {
  const DialXApp({super.key});

  @override
  State<DialXApp> createState() => _DialXAppState();
}

class _DialXAppState extends State<DialXApp> {
  final ContactRepository _repo = ContactRepository();
  final HistoryRepository _history = HistoryRepository();

  @override
  void initState() {
    super.initState();
    _repo.load();
    _history.load();
  }

  @override
  void dispose() {
    _repo.dispose();
    _history.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final dark = themeController.isDark;
        final iconBrightness = dark ? Brightness.light : Brightness.dark;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: iconBrightness,
            systemNavigationBarColor: AppColors.surface,
            systemNavigationBarIconBrightness: iconBrightness,
          ),
          child: MaterialApp(
            title: 'DialX',
            debugShowCheckedModeBanner: false,
            theme: dark ? AppTheme.dark : AppTheme.light,
            home: HomeShell(repository: _repo, history: _history),
          ),
        );
      },
    );
  }
}