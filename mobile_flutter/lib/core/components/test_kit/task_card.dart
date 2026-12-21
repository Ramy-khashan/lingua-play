import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/test_kit/ltr_text.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// A writing or speaking task, with a short summary in the learner's
/// language when there is one.
class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task});
  final ProductionTask task;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final key = task.hintKey;
    final hint = key != null
        ? key.trans
        : locale(context).languageCode == 'ar'
            ? task.instructionsAr ?? ''
            : '';
    return Card(
      color: task.skill.color.withValues(alpha: 0.07),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LtrText(task.instructions,
              style: const TextStyle(
                  fontFamily: Brand.readingFont,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  height: 1.5)),
          if (hint.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(hint, style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
        ]),
      ),
    );
  }
}
