import 'package:flutter/material.dart';

/// Shows a floating snackbar. Takes a [ScaffoldMessengerState] (captured
/// before any `await`) so it is safe to call after async gaps.
void showAppMessage(
  ScaffoldMessengerState messenger,
  String message, {
  bool isError = false,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? const Color(0xFFB3261E) : null,
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                onPressed: onAction ?? () {},
              ),
      ),
    );
}
