import 'package:flutter/material.dart';

class Nav {
  static GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  static BuildContext? get context => key.currentContext;

  static Future<T?> to<T>(Widget page) {
    if (key.currentState == null) return Future.value(null);
    return key.currentState!.push<T>(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  static Future<T?> off<T, TO>(Widget page) {
    if (key.currentState == null) return Future.value(null);
    return key.currentState!.pushReplacement<T, TO>(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  static Future<T?> offAll<T>(Widget page) {
    if (key.currentState == null) return Future.value(null);
    return key.currentState!.pushAndRemoveUntil<T>(
      MaterialPageRoute(builder: (_) => page),
      (route) => false,
    );
  }

  static void back<T>([T? result]) {
    if (key.currentState == null) return;
    key.currentState!.pop<T>(result);
  }

  /// Pops routes until [predicate] returns true.
  /// Useful for dismissing all stacked instances of the same screen.
  static void backUntil(bool Function(Route<dynamic>) predicate) {
    if (key.currentState == null) return;
    key.currentState!.popUntil(predicate);
  }
}
