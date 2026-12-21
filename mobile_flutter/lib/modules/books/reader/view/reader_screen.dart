import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/reader_palette.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/reader/controller/reader_bloc.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_dimmer.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_footer.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_page.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_top_bar.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// A book, set like a printed page in the learner's reading mode.
class ReaderScreen extends StatelessWidget {
  const ReaderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = ReaderPalette.current(context);
    return Theme(
      data: palette.theme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: (palette.isDark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark)
            .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: palette.page),
        child: Stack(children: [
          Scaffold(
            appBar: const ReaderTopBar(),
            body: BlocBuilder<ReaderBloc, ReaderState>(
              buildWhen: (previous, current) =>
                  previous.status != current.status,
              builder: (context, state) => switch (state.status) {
                RequestStatus.failed => ErrorBox(
                    message: state.error,
                    onRetry: () =>
                        context.read<ReaderBloc>().add(const ReaderStarted()),
                  ),
                RequestStatus.success when state.paragraphs.isEmpty =>
                  EmptyState(
                      icon: AppIcons.bookOpenText,
                      title: AppStrings.readerEmpty.trans),
                RequestStatus.success => Column(children: [
                    Expanded(child: ReaderPage(palette: palette)),
                    ReaderFooter(palette: palette),
                  ]),
                _ => LoadingView(label: AppStrings.readerLoading.trans),
              },
            ),
          ),
          const ReaderDimmer(),
        ]),
      ),
    );
  }
}
