import 'package:flutter/widgets.dart';
import 'app_controller.dart';

class AppStateScope extends InheritedNotifier<AppController> {
  const AppStateScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context, {bool listen = true}) {
    if (listen) {
      final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
      assert(scope != null, 'AppStateScope not found');
      return scope!.notifier!;
    }

    final element = context.getElementForInheritedWidgetOfExactType<AppStateScope>();
    final scope = element?.widget as AppStateScope?;

    assert(scope != null, 'AppStateScope not found');
    return scope!.notifier!;
  }
}