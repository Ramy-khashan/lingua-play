import 'package:flutter/material.dart';

import 'package:lingua_play/modules/videos/discover/view/widget/discover_feed.dart';
import 'package:lingua_play/modules/videos/discover/view/widget/discover_search_field.dart';
import 'package:lingua_play/modules/videos/discover/view/widget/level_chips.dart';
import 'package:lingua_play/modules/videos/discover/view/widget/shelf_chips.dart';

/// Ready-made videos: search YouTube, pick a shelf or a level, scroll.
class DiscoverView extends StatelessWidget {
  const DiscoverView({super.key});

  @override
  Widget build(BuildContext context) => const Column(children: [
        DiscoverSearchField(),
        ShelfChips(),
        LevelChips(),
        Expanded(child: DiscoverFeed()),
      ]);
}
