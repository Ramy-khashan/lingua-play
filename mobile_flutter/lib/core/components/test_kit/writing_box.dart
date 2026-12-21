import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/test_kit/task_card.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// The task, a writing field with a live word count, and Submit.
class WritingBox extends StatefulWidget {
  const WritingBox(
      {super.key,
      required this.task,
      required this.onSubmit,
      this.busy = false});
  final ProductionTask task;
  final void Function(String text) onSubmit;
  final bool busy;

  @override
  State<WritingBox> createState() => _WritingBoxState();
}

class _WritingBoxState extends State<WritingBox> {
  final _c = TextEditingController();
  int _words = 0;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final target = widget.task.minWords;
    final least = (target * 0.5).round();
    final enough = _words >= least;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TaskCard(task: widget.task),
      const SizedBox(height: 12),
      TextField(
        controller: _c,
        minLines: 8,
        maxLines: 16,
        enabled: !widget.busy,
        textDirection: TextDirection.ltr,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(
            fontFamily: Brand.readingFont, fontSize: 16, height: 1.5),
        decoration: InputDecoration(hintText: AppStrings.testsWriteHint.trans),
        onChanged: (v) => setState(() => _words =
            v.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length),
      ),
      const SizedBox(height: 6),
      Text(
        AppStrings.testsWordsCount
            .transNamed({'words': '$_words', 'target': '$target'}),
        style: TextStyle(
            color: _words >= target ? AppColors.good : scheme.onSurfaceVariant,
            fontSize: 12),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: widget.busy || !enough
            ? null
            : () => widget.onSubmit(_c.text.trim()),
        icon: widget.busy
            ? const SizedBox.square(
                dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(AppIcons.paperPlaneRight),
        label: Text(widget.busy
            ? AppStrings.testsAiGrading.trans
            : AppStrings.testsSubmit.trans),
      ),
      if (!enough)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(AppStrings.testsMinWords.transNamed({'n': '$least'}),
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
        ),
    ]);
  }
}
