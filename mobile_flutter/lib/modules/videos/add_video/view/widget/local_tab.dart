import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/add_video/controller/add_video_bloc.dart';
import 'package:lingua_play/modules/videos/add_video/view/widget/add_progress.dart';
import 'package:lingua_play/modules/videos/add_video/view/widget/level_picker.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// A video from the phone, with an optional .srt/.vtt; without one the AI
/// writes the subtitles.
class LocalTab extends StatefulWidget {
  const LocalTab({super.key});

  @override
  State<LocalTab> createState() => _LocalTabState();
}

class _LocalTabState extends State<LocalTab> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    final bloc = context.read<AddVideoBloc>();
    final res = await FilePicker.platform.pickFiles(type: FileType.video);
    final path = res?.files.single.path;
    if (path != null) bloc.add(AddVideoPicked(path));
  }

  Future<void> _pickSubs() async {
    final bloc = context.read<AddVideoBloc>();
    final res = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['srt', 'vtt']);
    final f = res?.files.single;
    if (f?.path != null) bloc.add(AddSubsPicked(name: f!.name, path: f.path!));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final state = context.watch<AddVideoBloc>().state;
    final bloc = context.read<AddVideoBloc>();
    return BlocListener<AddVideoBloc, AddVideoState>(
      // Name the video after its file unless the learner typed a name.
      listenWhen: (previous, current) =>
          previous.suggestedTitle != current.suggestedTitle,
      listener: (_, s) {
        if (_title.text.isEmpty) _title.text = s.suggestedTitle;
      },
      child: ListView(padding: const EdgeInsets.all(20), children: [
        _PickTile(
          icon: AppIcons.filmSlate,
          title: state.videoPath.isEmpty
              ? AppStrings.addPickVideo.trans
              : state.videoPath.split('/').last,
          onTap: state.busy ? null : _pickVideo,
        ),
        const SizedBox(height: 10),
        _PickTile(
          icon: AppIcons.subtitles,
          title: state.subsName.isEmpty
              ? AppStrings.addSubsFile.trans
              : state.subsName,
          subtitle: state.localCues == null
              ? AppStrings.addSubsHint.trans
              : AppStrings.videosSentences
                  .transNamed({'count': '${state.localCues!.length}'}),
          onTap: state.busy ? null : _pickSubs,
        ),
        const SizedBox(height: 12),
        TextField(
            controller: _title,
            decoration:
                InputDecoration(labelText: AppStrings.addTitleLabel.trans)),
        const SizedBox(height: 12),
        const LevelPicker(),
        const SizedBox(height: 8),
        Text(AppStrings.addLocalNote.trans,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
        if (state.error.isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ErrorBox(message: state.error)),
        if (state.busy) const AddProgress(),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: state.busy || state.videoPath.isEmpty
              ? null
              : () => bloc.add(AddLocalSaved(_title.text)),
          icon: Icon(state.hasSubs ? AppIcons.checkCircle : AppIcons.sparkle),
          label: Text(state.hasSubs
              ? AppStrings.addSave.trans
              : AppStrings.addSaveAi.trans),
        ),
      ]),
    );
  }
}

class _PickTile extends StatelessWidget {
  const _PickTile(
      {required this.icon, required this.title, this.subtitle, this.onTap});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      tileColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Icon(icon),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Icon(Directionality.of(context) == TextDirection.rtl
          ? AppIcons.caretLeft
          : AppIcons.caretRight),
      onTap: onTap,
    );
  }
}
