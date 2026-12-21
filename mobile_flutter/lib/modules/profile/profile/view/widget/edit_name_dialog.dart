import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// Asks for a new display name; pops it (or nothing on cancel).
class EditNameDialog extends StatefulWidget {
  const EditNameDialog({super.key, required this.current});
  final String current;

  @override
  State<EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<EditNameDialog> {
  late final _c = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void save() => Navigator.pop(context, _c.text.trim());
    return AlertDialog(
      title: Text(AppStrings.profileYourName.trans),
      content: TextField(
        controller: _c,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => save(),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel.trans)),
        FilledButton(onPressed: save, child: Text(AppStrings.save.trans)),
      ],
    );
  }
}
