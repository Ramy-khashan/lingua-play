import 'package:flutter/material.dart';

import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// While the AI listens to the take.
class JudgingView extends StatelessWidget {
  const JudgingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          BrandLoader(label: AppStrings.songsJudging.trans),
          const SizedBox(height: 8),
          Text(AppStrings.songsJudgingHint.trans,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
    );
  }
}
