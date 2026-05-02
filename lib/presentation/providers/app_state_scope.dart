import 'package:flutter/widgets.dart';

import 'package:my_subscriptions_app/presentation/providers/app_controller.dart';

class AppStateScope extends InheritedNotifier<AppController> {
  const AppStateScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context, {bool listen = true}) {
    final AppStateScope? scope;

    if (listen) {
      scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    } else {
      scope = context
          .getElementForInheritedWidgetOfExactType<AppStateScope>()
          ?.widget as AppStateScope?;
    }

    assert(scope != null, 'AppStateScope not found');
    return scope!.notifier!;
  }
}

