import 'package:flutter/material.dart';

/// A short message at the bottom of the screen.
class AppSnack {
  AppSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
