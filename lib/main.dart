import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/themes/app_theme.dart';
import 'data/local/local_storage_service.dart';
import 'data/local/notification_service.dart';
import 'data/models/app_models.dart';
import 'presentation/providers/app_controller.dart';
import 'presentation/providers/app_state_scope.dart';
import 'presentation/router/home_shell.dart';
import 'presentation/screens/auth/auth_screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.init(
    initialTimezone: UserSettings.defaults.timezone,
  );

  runApp(const MySubscriptionsApp());
}

class MySubscriptionsApp extends StatefulWidget {
  const MySubscriptionsApp({super.key});

  @override
  State<MySubscriptionsApp> createState() => _MySubscriptionsAppState();
}

class _MySubscriptionsAppState extends State<MySubscriptionsApp> {
  late final AppController controller;

  @override
  void initState() {
    super.initState();
    controller = AppController(LocalStorageService());
    controller.load();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller.appShellListenable,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Мои Подписки',
            locale: const Locale('ru', 'RU'),
            supportedLocales: const [
              Locale('ru', 'RU'),
              Locale('en', 'US'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light(
              accentColor: controller.accentColor,
              backgroundColor: controller.backgroundColor,
            ),
            darkTheme: AppTheme.dark(
              accentColor: controller.accentColor,
              backgroundColor: controller.backgroundColor,
            ),
            themeMode: controller.themeMode,
            themeAnimationDuration: const Duration(milliseconds: 650),
            themeAnimationCurve: Curves.easeInOutCubic,
            builder: (context, child) {
              return _SystemBarsTheme(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeInOutCubic,
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: !controller.isReady
                ? const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  )
                : !controller.seenOnboarding
                    ? const OnboardingScreen()
                    : !controller.isLoggedIn
                        ? const AuthFlowScreen()
                        : const HomeShell(),
          );
        },
      ),
    );
  }
}


class _SystemBarsTheme extends StatelessWidget {
  const _SystemBarsTheme({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: theme.scaffoldBackgroundColor,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: child,
    );
  }
}
