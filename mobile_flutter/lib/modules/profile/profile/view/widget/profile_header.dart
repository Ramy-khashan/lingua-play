import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/edit_name_dialog.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/streak_badge.dart';

/// Initial, name (editable), email and the current streak.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final (name, email, streak) = context.select(
        (ProfileBloc b) => (b.state.name, b.state.email, b.state.stats.streak));
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
        child: Row(children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: scheme.primaryContainer,
            foregroundColor: scheme.onPrimaryContainer,
            child: Text(name.isEmpty ? '?' : name.characters.first,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Flexible(
                    child: Text(name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 18)),
                  ),
                  IconButton(
                    tooltip: AppStrings.profileEditName.trans,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(AppIcons.pencilSimple, size: 18),
                    onPressed: () async {
                      final bloc = context.read<ProfileBloc>();
                      final v = await showDialog<String>(
                        context: context,
                        builder: (_) => EditNameDialog(current: name),
                      );
                      if (v != null) bloc.add(ProfileNameChanged(v));
                    },
                  ),
                ]),
                Text(email,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12.5, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          StreakBadge(streak: streak),
        ]),
      ),
    );
  }
}
