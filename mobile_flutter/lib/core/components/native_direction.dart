import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';

/// Direction of text in the learner's own language (meanings, translations).
extension NativeDirection on BuildContext {
  TextDirection get nativeDirection =>
      select((AppControllerBloc b) => b.state.settings.native.isRtl)
          ? TextDirection.rtl
          : TextDirection.ltr;
}

/// Lines in the learned language are laid out left to right but should sit
/// on the page's starting side (the right in an Arabic interface).
extension StartAlign on BuildContext {
  TextAlign get startAlign => Directionality.of(this) == TextDirection.rtl
      ? TextAlign.right
      : TextAlign.left;
}
