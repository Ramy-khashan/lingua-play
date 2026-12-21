import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/models.dart';

/// Where a word is in its reviews: new, learning, due or mastered.
class WordStatusChip extends StatelessWidget {
  const WordStatusChip({super.key, required this.word});
  final SavedWord word;

  @override
  Widget build(BuildContext context) {
    final (key, color) = word.isMastered
        ? (AppStrings.wordsStateMastered, AppColors.good)
        : word.isDue
            ? (AppStrings.wordsStateDue, AppColors.streak)
            : word.isNew
                ? (
                    AppStrings.wordsStateNew,
                    Theme.of(context).colorScheme.primary
                  )
                : (AppStrings.wordsStateLearning, AppColors.warn);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(key.trans,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
