import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_icons.dart';

/// One of today's tasks, struck through once done.
class PlanTask extends StatelessWidget {
  const PlanTask({
    super.key,
    required this.done,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool done;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              decoration: done ? TextDecoration.lineThrough : null,
            )),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12.5)),
        trailing: Icon(
          done ? AppIcons.checkCircleFill : AppIcons.circle,
          color: done ? AppColors.good : Theme.of(context).colorScheme.outline,
        ),
      );
}
