import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/settings/controller/settings_bloc.dart';

/// Signs out; the router then shows the sign-in screen.
class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context) {
    final busy = context.select((SettingsBloc b) => b.state.signingOut);
    final error = Theme.of(context).colorScheme.error;
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
          foregroundColor: error, side: BorderSide(color: error)),
      onPressed: busy
          ? null
          : () =>
              context.read<SettingsBloc>().add(const SettingsSignOutPressed()),
      icon: const Icon(AppIcons.signOut),
      label: Text(AppStrings.settingsSignOut.trans),
    );
  }
}
