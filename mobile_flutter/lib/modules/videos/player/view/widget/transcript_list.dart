import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';
import 'package:lingua_play/modules/videos/player/view/widget/transcript_row.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// Every sentence with its time; follows playback unless the learner is
/// scrolling.
class TranscriptList extends StatefulWidget {
  const TranscriptList({super.key});

  @override
  State<TranscriptList> createState() => _TranscriptListState();
}

class _TranscriptListState extends State<TranscriptList> {
  final _scroll = ItemScrollController();
  DateTime _followAfter = DateTime(0);

  @override
  Widget build(BuildContext context) {
    final (hidden, count) = context.select((PlayerBloc b) =>
        (b.state.mode == SubtitleMode.hidden, b.state.cues.length));
    if (hidden) {
      return EmptyState(
        icon: AppIcons.ear,
        title: AppStrings.playerHiddenTitle.trans,
        subtitle: AppStrings.playerHiddenBody.trans,
      );
    }
    final start = context.read<PlayerBloc>().state.current;
    return BlocListener<PlayerBloc, PlayerState>(
      listenWhen: (previous, current) => previous.current != current.current,
      listener: (context, state) {
        if (state.current >= 0 &&
            _scroll.isAttached &&
            DateTime.now().isAfter(_followAfter)) {
          _scroll.scrollTo(
            index: state.current,
            duration: const Duration(milliseconds: 300),
            alignment: 0.25,
          );
        }
      },
      child: NotificationListener<UserScrollNotification>(
        // The learner scrolled: stop following for a few seconds.
        onNotification: (_) {
          _followAfter = DateTime.now().add(const Duration(seconds: 6));
          return false;
        },
        child: ScrollablePositionedList.builder(
          itemScrollController: _scroll,
          initialScrollIndex: start > 0 ? start : 0,
          padding: const EdgeInsets.only(bottom: 40),
          itemCount: count,
          itemBuilder: (_, i) => TranscriptRow(index: i),
        ),
      ),
    );
  }
}
