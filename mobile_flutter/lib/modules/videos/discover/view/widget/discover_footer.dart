import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/discover/controller/discover_bloc.dart';
import 'package:lingua_play/core/components/brand_loader.dart';

/// A loader while there is more, or "that's everything here".
class DiscoverFooter extends StatefulWidget {
  const DiscoverFooter({super.key, required this.hasMore});
  final bool hasMore;

  @override
  State<DiscoverFooter> createState() => _DiscoverFooterState();
}

class _DiscoverFooterState extends State<DiscoverFooter> {
  @override
  void initState() {
    super.initState();
    // Short lists can't scroll: ask for more as soon as this shows.
    if (widget.hasMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<DiscoverBloc>().add(const DiscoverMoreRequested());
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: widget.hasMore
              ? const BrandLoader(size: 44)
              : Text(AppStrings.discoverEnd.trans, textAlign: TextAlign.center),
        ),
      );
}
