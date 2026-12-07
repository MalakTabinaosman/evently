import 'package:evently_app/core/theme/app_colors.dart';
import 'package:evently_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppConfig extends ChangeNotifier {
  ThemeData get lightAppTheme => AppTheme(LightAppColors()).theme;

  ThemeData get darkAppTheme => AppTheme(DarkAppColors()).theme;
  ThemeMode themeMode;
  String locale;
  bool onboardingSeen;

  AppConfig(this.locale, this.themeMode, {this.onboardingSeen = false});

  Future<void> changeTheme(ThemeMode theme) async {
    themeMode = theme;
    notifyListeners();
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.setBool("theme", theme == ThemeMode.light);
  }

  Future<void> changeLocale(String lang) async {
    locale = lang;
    notifyListeners();
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.setString("locale", lang);
  }

  Future<void> setOnboardingSeen(bool seen) async {
    onboardingSeen = seen;
    notifyListeners();
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setBool("onboardingSeen", seen);
  }

  bool get isDarkMode => themeMode == ThemeMode.dark;
  bool get isEn => locale == "en";
}
