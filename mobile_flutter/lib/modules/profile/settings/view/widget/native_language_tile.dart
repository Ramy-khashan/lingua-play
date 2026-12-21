import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/settings/controller/settings_bloc.dart';

/// The learner's own language: meanings and translations come in it.
class NativeLanguageTile extends StatelessWidget {
  const NativeLanguageTile({super.key});

  @override
  Widget build(BuildContext context) {
    final native = context.select((SettingsBloc b) => b.state.settings.native);
    return Card(
      child: ListTile(
        leading: const Icon(AppIcons.translate),
        title: Text(native.nativeName,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(AppStrings.settingsNativeHint.trans),
        trailing: Icon(Directionality.of(context) == TextDirection.rtl
            ? AppIcons.caretLeft
            : AppIcons.caretRight),
        onTap: () async {
          final bloc = context.read<SettingsBloc>();
          final picked = await showModalBottomSheet<NativeLanguage>(
            context: context,
            showDragHandle: true,
            isScrollControlled: true,
            builder: (_) => _NativePicker(current: native),
          );
          if (picked != null) bloc.add(SettingsNativeChanged(picked));
        },
      ),
    );
  }
}

class _NativePicker extends StatelessWidget {
  const _NativePicker({required this.current});
  final NativeLanguage current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final l in NativeLanguage.values)
            ListTile(
              title: Text(l.nativeName),
              subtitle: Text(l.englishName),
              trailing: l == current
                  ? Icon(AppIcons.checkCircleFill, color: scheme.primary)
                  : null,
              onTap: () => Navigator.pop(context, l),
            ),
        ],
      ),
    );
  }
}
