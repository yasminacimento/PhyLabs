import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/settings/app_settings_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/forgot_password_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/register_screen.dart';
import 'features/home/presentation/home_screen.dart';

void main() {
  runApp(const PhyLabsApp());
}

class PhyLabsApp extends StatefulWidget {
  const PhyLabsApp({super.key});

  @override
  State<PhyLabsApp> createState() => _PhyLabsAppState();
}

class _PhyLabsAppState extends State<PhyLabsApp> {
  late final Future<AppSettingsController> _settingsFuture;

  @override
  void initState() {
    super.initState();
    _settingsFuture = SharedPreferences.getInstance().then(
      AppSettingsController.new,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppSettingsController>(
      future: _settingsFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
            theme: AppTheme.dark,
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Não foi possível carregar as configurações locais: ${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        }
        final settings = snapshot.data;
        if (settings == null) {
          return MaterialApp(
            theme: AppTheme.dark,
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        return AnimatedBuilder(
          animation: settings,
          builder: (context, _) => MaterialApp(
            title: 'PhyLabs',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: TextScaler.linear(settings.textScale),
                ),
                child: child!,
              );
            },
            initialRoute: LoginScreen.routeName,
            routes: {
              LoginScreen.routeName: (context) => const LoginScreen(),
              RegisterScreen.routeName: (context) => const RegisterScreen(),
              ForgotPasswordScreen.routeName: (context) =>
                  const ForgotPasswordScreen(),
              HomeScreen.routeName: (context) => HomeScreen(settings: settings),
            },
          ),
        );
      },
    );
  }
}
