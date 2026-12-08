
import 'package:evently_app/core/config/app_config.dart';
import 'package:evently_app/core/l10n/app_localizations.dart';
import 'package:evently_app/models/event.dart';
import 'package:evently_app/ui/event_details/screens/event_details_screen.dart';
import 'package:evently_app/ui/event_managment/event_managment_screen.dart';
import 'package:evently_app/ui/forget_password/forget_password_screen.dart';
import 'package:evently_app/ui/home/home_screen.dart';
import 'package:evently_app/ui/login/login_screen.dart';
import 'package:evently_app/ui/onboarding/onboarding_screen.dart';
import 'package:evently_app/ui/setup/setup_screen.dart';
import 'package:evently_app/ui/signup/signup_screen.dart';
import 'package:evently_app/ui/splash/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  var theme = sharedPreferences.getBool("theme") ?? true
      ? ThemeMode.light
      : ThemeMode.dark;
  var locale = sharedPreferences.getString("locale") ?? "en";
  var onboardingSeen = sharedPreferences.getBool("onboardingSeen") ?? false;
  runApp(
    ChangeNotifierProvider(
      create: (context) =>
          AppConfig(locale, theme, onboardingSeen: onboardingSeen),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppConfig>(
      builder: (context, provider, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: provider.lightAppTheme,
        darkTheme: provider.darkAppTheme,
        themeMode: provider.themeMode,
        localizationsDelegates: [
          AppLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(provider.locale),
        routes: {
          SplashScreen.routeName: (_) => SplashScreen(),
          SetupScreen.routeName: (_) => SetupScreen(),
          OnboardingScreen.routeName: (_) => OnboardingScreen(),
          LoginScreen.routeName: (_) => LoginScreen(),
          SignupScreen.routeName: (_) => SignupScreen(),
          HomeScreen.routeName: (_) => HomeScreen(),
          ForgetPasswordScreen.routeName: (_) => ForgetPasswordScreen(),
          EventManagementScreen.routeName: (context) {
            final event = ModalRoute.of(context)?.settings.arguments as Event?;
            return EventManagementScreen(event: event);
          },
          EventDetailsScreen.routeName: (context) {
            final event = ModalRoute.of(context)?.settings.arguments as Event;
            return EventDetailsScreen(event: event);
          },
        },
        initialRoute: SplashScreen.routeName,
      ),
    );
  }
}
