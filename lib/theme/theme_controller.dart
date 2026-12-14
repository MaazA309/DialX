import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

/// Remembers whether the app is in dark or light mode.
class ThemeController extends ChangeNotifier {
  static const _key = 'dialx_dark_mode';
  bool _dark = true;

  bool get isDark => _dark;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _dark = prefs.getBool(_key) ?? true;
    AppColors.setDark(_dark);
    notifyListeners();
  }

  Future<void> toggle() async {
    _dark = !_dark;
    AppColors.setDark(_dark);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, _dark);
  }
}

/// One shared instance used by the whole app.
final ThemeController themeController = ThemeController();