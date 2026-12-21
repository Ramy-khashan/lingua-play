import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingua_play/core/constants/app_icons.dart';

import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/auth/sign_in/controller/sign_in_bloc.dart';

class SignInForm extends StatelessWidget {
  const SignInForm({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SignInBloc>();
    return BlocBuilder<SignInBloc, SignInState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isSignUp) ...[
            TextField(
              controller: bloc.nameController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                  labelText: AppStrings.yourName.trans,
                  prefixIcon: const Icon(AppIcons.user)),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: bloc.emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            textDirection: TextDirection.ltr,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
                labelText: AppStrings.email.trans,
                prefixIcon: const Icon(AppIcons.envelopeSimple)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: bloc.passwordController,
            obscureText: state.obscure,
            textDirection: TextDirection.ltr,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => bloc.add(const SignInSubmitted()),
            decoration: InputDecoration(
              labelText: AppStrings.password.trans,
              prefixIcon: const Icon(AppIcons.lockSimple),
              suffixIcon: IconButton(
                onPressed: () => bloc.add(const SignInObscureToggled()),
                icon: Icon(state.obscure ? AppIcons.eyeSlash : AppIcons.eye),
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed:
                state.busy ? null : () => bloc.add(const SignInSubmitted()),
            child: state.busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(state.isSignUp
                    ? AppStrings.createAccount.trans
                    : AppStrings.signIn.trans),
          ),
          TextButton(
            onPressed: () => bloc.add(const SignInModeToggled()),
            child: Text(state.isSignUp
                ? AppStrings.haveAccount.trans
                : AppStrings.newHere.trans),
          ),
        ],
      ),
    );
  }
}
