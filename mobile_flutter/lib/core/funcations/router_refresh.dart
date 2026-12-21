import 'dart:async';

import 'package:flutter/foundation.dart';

/// Tells go_router to re-run its redirect whenever any of [streams] emits
/// (sign-in / sign-out, finishing onboarding).
class RouterRefresh extends ChangeNotifier {
  RouterRefresh(List<Stream<dynamic>> streams) {
    _subs = [for (final s in streams) s.listen((_) => notifyListeners())];
  }

  late final List<StreamSubscription<dynamic>> _subs;

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
