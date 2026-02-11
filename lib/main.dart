import 'package:flutter/material.dart';
import 'app_scope.dart';
import 'screens/home_screen.dart';
import 'services/app_prefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isDark = await AppPrefs.getThemeIsDark();
  final lang = await AppPrefs.getLanguage(); // 'en' or 'fil'
  runApp(MyApp(initialDark: isDark, initialLang: lang));
}

class MyApp extends StatefulWidget {
  final bool initialDark;
  final String initialLang;

  const MyApp({super.key, required this.initialDark, required this.initialLang});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppController controller;

  @override
  void initState() {
    super.initState();
    controller = AppController(
      isDark: widget.initialDark,
      lang: widget.initialLang,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (_, __) {
          return MaterialApp(
            title: 'Persona Chat',
            debugShowCheckedModeBanner: false,
            themeMode: controller.isDark ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(useMaterial3: true, brightness: Brightness.light),
            darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
