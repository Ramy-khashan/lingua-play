import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/components/app_snack.dart';
import 'package:lingua_play/core/funcations/responsive.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/auth/sign_in/controller/sign_in_bloc.dart';
import 'package:lingua_play/modules/auth/sign_in/view/widget/sign_in_form.dart';
import 'package:lingua_play/modules/auth/sign_in/view/widget/sign_in_header.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignInBloc, SignInState>(
      listenWhen: (previous, current) =>
          (current.notice.isNotEmpty && previous.notice != current.notice) ||
          (current.rawNotice.isNotEmpty &&
              previous.rawNotice != current.rawNotice),
      listener: (context, state) {
        AppSnack(context,
            state.notice.isNotEmpty ? state.notice.trans : state.rawNotice);
        context.read<SignInBloc>().add(const SignInNoticeConsumed());
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: AdaptivePage(
                maxWidth: context.formMaxWidth,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SignInHeader(),
                    SizedBox(height: 32),
                    SignInForm()
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
