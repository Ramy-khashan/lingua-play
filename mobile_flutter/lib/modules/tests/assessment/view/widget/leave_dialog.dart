import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// Asks before leaving a test in progress; true = leave.
Future<bool> confirmLeaveTest(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(AppStrings.testsLeaveTitle.trans),
      content: Text(AppStrings.testsLeaveBody.trans),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(AppStrings.testsKeepGoing.trans)),
        FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(AppStrings.testsLeave.trans)),
      ],
    ),
  );
  return ok ?? false;
}
