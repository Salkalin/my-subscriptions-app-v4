import 'package:flutter/material.dart';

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
  Widget build(BuildContext context) {
    return AppStateScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller.appShellListenable,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Мои Подписки',
            theme: AppTheme.light(
              accentColor: controller.accentColor,
              backgroundColor: controller.backgroundColor,
            ),
            darkTheme: AppTheme.dark(
              accentColor: controller.accentColor,
              backgroundColor: controller.backgroundColor,
            ),
            themeMode: controller.themeMode,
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
