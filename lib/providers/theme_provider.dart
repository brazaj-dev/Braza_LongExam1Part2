import 'package:flutter/material.dart';

import '../constants.dart';

extension ThemeColors on BuildContext {
  Color get bg => Theme.of(this).scaffoldBackgroundColor;
  Color get cardBg => Theme.of(this).cardColor;
  Color get textWhite => Theme.of(this).textTheme.bodyLarge!.color!;
  Color get primary => Theme.of(this).primaryColor;
  Color get darkPrimary => Theme.of(this).appBarTheme.backgroundColor!;
  Color get lightPrimary => fbLightPrimary; // Keeping this static or derived
}

class ThemeProvider extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.dark;

  ThemeMode get mode => _mode;

  bool get isDark => _mode == ThemeMode.dark;

  void toggleTheme() {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  ThemeData get darkTheme => ThemeData.dark().copyWith(
        scaffoldBackgroundColor: fbBackground,
        primaryColor: fbPrimary,
        cardColor: fbCardBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: fbDarkPrimary,
          elevation: 0,
        ),
        textTheme: ThemeData.dark().textTheme.apply(
              bodyColor: fbTextColorWhite,
              displayColor: fbTextColorWhite,
            ),
      );

  ThemeData get lightTheme => ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF0F2F5), // Facebook/light bg
        primaryColor: fbPrimary, // Keep primary pink
        cardColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white, // Light app bar
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(color: Colors.black, fontSize: 20),
        ),
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: Colors.black87,
              displayColor: Colors.black87,
            ),
      );
}
