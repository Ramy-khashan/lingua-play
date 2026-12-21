import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';

/// Darkens the whole reader by the learner's page brightness, so it can go
/// dimmer than the phone's own lowest setting at night. Touches pass
/// through.
class ReaderDimmer extends StatelessWidget {
  const ReaderDimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = context
        .select((AppControllerBloc b) => b.state.settings.readerBrightness);
    final shade = ((1 - brightness) * 0.75).clamp(0.0, 0.6);
    if (shade == 0) return const SizedBox.shrink();
    return Positioned.fill(
      child: IgnorePointer(
        child: ColoredBox(color: Colors.black.withValues(alpha: shade)),
      ),
    );
  }
}
