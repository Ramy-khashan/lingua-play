import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';

/// A call or leaving the app pauses the song, so the take and the music
/// stay together and the mic doesn't record in the background.
class PauseWhenHidden extends StatefulWidget {
  const PauseWhenHidden({super.key, required this.child});
  final Widget child;

  @override
  State<PauseWhenHidden> createState() => _PauseWhenHiddenState();
}

class _PauseWhenHiddenState extends State<PauseWhenHidden> {
  late final AppLifecycleListener _listener = AppLifecycleListener(
    onHide: () => context.read<KaraokeBloc>().add(const KaraokePausePressed()),
  );

  @override
  void initState() {
    super.initState();
    _listener; // start listening
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
