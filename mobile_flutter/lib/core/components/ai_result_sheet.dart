import 'package:flutter/material.dart';

import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';

/// Shows a bottom sheet that runs [task] and displays the text result.
Future<void> showAiResultSheet(
  BuildContext context, {
  required String title,
  required Future<String> Function() task,
  bool ltr = false,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AiResultSheet(title: title, task: task, ltr: ltr),
  );
}

class _AiResultSheet extends StatefulWidget {
  const _AiResultSheet(
      {required this.title, required this.task, required this.ltr});
  final String title;
  final Future<String> Function() task;
  final bool ltr;

  @override
  State<_AiResultSheet> createState() => _AiResultSheetState();
}

class _AiResultSheetState extends State<_AiResultSheet> {
  late Future<String> _f = widget.task();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Flexible(
              child: FutureBuilder<String>(
                future: _f,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: BrandLoader(size: 52)),
                    );
                  }
                  if (snap.hasError) {
                    return ErrorBox(
                      message: snap.error.toString(),
                      onRetry: () => setState(() => _f = widget.task()),
                    );
                  }
                  return SingleChildScrollView(
                    child: Directionality(
                      // Explanations come in the learner's own language.
                      textDirection: widget.ltr ||
                              !sl<SettingsRepository>().current.native.isRtl
                          ? TextDirection.ltr
                          : TextDirection.rtl,
                      child: SelectableText(snap.data!,
                          style: const TextStyle(fontSize: 16, height: 1.6)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
