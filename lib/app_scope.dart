import 'package:flutter/material.dart';
import 'services/app_prefs.dart';

class AppController extends ChangeNotifier {
  bool isDark;
  String lang; // 'en' or 'fil'

  AppController({required this.isDark, required this.lang});

  Future<void> toggleTheme() async {
    isDark = !isDark;
    await AppPrefs.setThemeIsDark(isDark);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    lang = value;
    await AppPrefs.setLanguage(lang);
    notifyListeners();
  }

  String t(String en, String fil) => (lang == 'fil') ? fil : en;
}

class AppScope extends InheritedNotifier<AppController> {
  final AppController controller;

  const AppScope({
    super.key,
    required this.controller,
    required Widget child,
  }) : super(notifier: controller, child: child);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    if (scope == null) throw Exception('AppScope not found');
    return scope.controller;
  }
}
