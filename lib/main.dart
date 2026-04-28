import 'package:flutter/material.dart';

import 'package:my_subscriptions_app/presentation/providers/app_state_scope.dart';
import 'package:my_subscriptions_app/presentation/providers/app_controller.dart';
import 'package:my_subscriptions_app/core/themes/app_theme.dart';
import 'package:my_subscriptions_app/presentation/screens/auth/auth_screens.dart';
import 'package:my_subscriptions_app/presentation/router/home_shell.dart';
import 'package:my_subscriptions_app/data/local/local_storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MySubscriptionsApp());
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
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Мои Подписки',
        theme: AppTheme.light(),
        home: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            if (!controller.isReady) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (!controller.seenOnboarding) {
              return const OnboardingScreen();
            }

            if (!controller.isLoggedIn) {
              return const AuthFlowScreen();
            }

            return const HomeShell();
          },
        ),
      ),
    );
  }
}
