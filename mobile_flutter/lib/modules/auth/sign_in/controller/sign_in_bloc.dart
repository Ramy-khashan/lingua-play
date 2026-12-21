import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/repository/auth_repository.dart';

part 'sign_in_event.dart';
part 'sign_in_state.dart';

class SignInBloc extends Bloc<SignInEvent, SignInState> {
  SignInBloc(this._auth) : super(const SignInState()) {
    on<SignInModeToggled>(
        (event, emit) => emit(state.copyWith(isSignUp: !state.isSignUp)));
    on<SignInObscureToggled>(
        (event, emit) => emit(state.copyWith(obscure: !state.obscure)));
    on<SignInSubmitted>(_onSubmit);
    on<SignInNoticeConsumed>(
        (event, emit) => emit(state.copyWith(notice: '', rawNotice: '')));
  }

  final AuthRepository _auth;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> _onSubmit(
      SignInSubmitted event, Emitter<SignInState> emit) async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      emit(state.copyWith(notice: AppStrings.fillEmailPassword));
      return;
    }
    emit(state.copyWith(status: RequestStatus.loading));
    try {
      if (state.isSignUp) {
        final needsConfirm =
            await _auth.signUp(email, password, nameController.text.trim());
        emit(state.copyWith(
            status: RequestStatus.success,
            notice: needsConfirm ? AppStrings.confirmEmailHint : ''));
      } else {
        await _auth.signIn(email, password);
        // The router moves on when the session starts.
        emit(state.copyWith(status: RequestStatus.success));
      }
    } on AuthException catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, rawNotice: e.message));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failed, rawNotice: '$e'));
    }
  }

  @override
  Future<void> close() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
