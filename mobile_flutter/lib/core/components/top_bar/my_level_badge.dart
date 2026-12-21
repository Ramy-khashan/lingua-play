import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';
import 'package:lingua_play/core/components/top_bar/cefr_badge.dart';

/// The learner's level in the language being learned. Tests keep the
/// settings' level in step with the saved one.
class MyLevelBadge extends StatelessWidget {
  const MyLevelBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final level =
        context.select((AppControllerBloc b) => b.state.settings.level);
    return CefrBadge(level);
  }
}
