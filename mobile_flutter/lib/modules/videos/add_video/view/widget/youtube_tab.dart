import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/add_video/controller/add_video_bloc.dart';
import 'package:lingua_play/modules/videos/add_video/view/widget/add_progress.dart';
import 'package:lingua_play/modules/videos/add_video/view/widget/draft_card.dart';
import 'package:lingua_play/modules/videos/add_video/view/widget/level_picker.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// Paste a YouTube link, fetch its captions, then add it.
class YoutubeTab extends StatefulWidget {
  const YoutubeTab({super.key, this.initialUrl});
  final String? initialUrl;

  @override
  State<YoutubeTab> createState() => _YoutubeTabState();
}

class _YoutubeTabState extends State<YoutubeTab> {
  late final _url = TextEditingController(text: widget.initialUrl);

  /// Channels worth adding, per language being learned.
  static const _channels = {
    LearningLanguage.en:
        "TED-Ed, BBC Learning English, English with Lucy, Rachel's English, Kurzgesagt, Y Combinator",
    LearningLanguage.fr:
        'Français avec Pierre, innerFrench, Easy French, HugoDécrypte, Le Monde',
    LearningLanguage.es:
        'Dreaming Spanish, Easy Spanish, Español con Juan, BBC Mundo',
    LearningLanguage.de:
        'Easy German, Deutsch für Euch, Nicos Weg (DW), Galileo',
  };

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  void _fetch() {
    FocusScope.of(context).unfocus();
    context.read<AddVideoBloc>().add(AddYoutubeFetched(_url.text));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final note = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);
    final state = context.watch<AddVideoBloc>().state;
    final bloc = context.read<AddVideoBloc>();
    final lang = context.select((AppControllerBloc b) => b.state.settings.lang);
    final draft = state.draft;
    return ListView(padding: const EdgeInsets.all(20), children: [
      TextField(
        controller: _url,
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(
          hintText: 'https://youtube.com/watch?v=…',
          hintTextDirection: TextDirection.ltr,
          prefixIcon: const Icon(AppIcons.link),
          suffixIcon: IconButton(
            tooltip: AppStrings.addPaste.trans,
            icon: const Icon(AppIcons.clipboardText),
            onPressed: () async {
              final data = await Clipboard.getData('text/plain');
              if (data?.text != null) _url.text = data!.text!;
            },
          ),
        ),
        onSubmitted: (_) => _fetch(),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: state.busy ? null : _fetch,
        icon: const Icon(AppIcons.downloadSimple),
        label: Text(AppStrings.addFetch
            .transNamed({'lang': 'lang_name_${lang.code}'.trans})),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(AppStrings.addAiNote.trans, style: note),
      ),
      if (state.busy && draft == null) const AddProgress(),
      if (state.error.isNotEmpty)
        Padding(
            padding: const EdgeInsets.only(top: 16),
            child: ErrorBox(message: state.error)),
      if (draft != null) ...[
        const SizedBox(height: 16),
        DraftCard(draft: draft),
        const SizedBox(height: 12),
        const LevelPicker(),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: state.shared,
          onChanged: (v) => bloc.add(AddSharedToggled(v)),
          title: Text(AppStrings.addShared.trans),
        ),
        FilledButton(
          onPressed:
              state.busy ? null : () => bloc.add(const AddYoutubeSaved()),
          child: Text(AppStrings.addSave.trans),
        ),
      ],
      const SizedBox(height: 24),
      Text(AppStrings.addChannels.trans, style: note),
      const SizedBox(height: 4),
      // Channel names are English: keep them left-to-right.
      Text(_channels[lang] ?? '',
          textDirection: TextDirection.ltr,
          // Same side as the label above it.
          textAlign: Directionality.of(context) == TextDirection.rtl
              ? TextAlign.right
              : TextAlign.left,
          style: note),
    ]);
  }
}
