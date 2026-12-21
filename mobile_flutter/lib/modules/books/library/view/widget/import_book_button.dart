import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/library/controller/library_bloc.dart';

/// Opens a .txt file from the phone as a book.
class ImportBookButton extends StatelessWidget {
  const ImportBookButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppStrings.booksImportTxt.trans,
      icon: const Icon(AppIcons.uploadSimple),
      onPressed: () async {
        final bloc = context.read<LibraryBloc>();
        final res = await FilePicker.platform
            .pickFiles(type: FileType.custom, allowedExtensions: ['txt']);
        final path = res?.files.single.path;
        if (path != null) bloc.add(LibraryImportPicked(path));
      },
    );
  }
}
