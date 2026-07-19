import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicine_reminder/features/auth/domain/usecases/check_auth_usecase.dart';
import 'package:medicine_reminder/features/auth/domain/usecases/login_usecase.dart';
import 'package:medicine_reminder/features/auth/domain/usecases/register_usecase.dart';
import 'package:medicine_reminder/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:medicine_reminder/core/usecases/usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final SignOutUseCase signOutUseCase;
  final CheckAuthUseCase checkAuthUseCase;

  AuthCubit({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.signOutUseCase,
    required this.checkAuthUseCase,
  }) : super(const AuthState.initial());

  Future<void> checkAuth() async {
    emit(const AuthState.loading());
    final result = await checkAuthUseCase(NoParams());
    result.fold(
      (failure) => emit(AuthState.error(failure.message)),
      (user) {
        if (user != null) {
          emit(AuthState.authenticated(user));
        } else {
          emit(const AuthState.unauthenticated());
        }
      },
    );
  }

  Future<void> login({required String email, required String password}) async {
    emit(const AuthState.loading());
    final result = await loginUseCase(
      LoginParams(email: email, password: password),
    );
    result.fold(
      (failure) => emit(AuthState.error(failure.message)),
      (user) => emit(AuthState.authenticated(user)),
    );
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
    DateTime? dateOfBirth,
  }) async {
    emit(const AuthState.loading());
    final result = await registerUseCase(
      RegisterParams(
        email: email,
        password: password,
        name: name,
        dateOfBirth: dateOfBirth,
      ),
    );
    result.fold(
      (failure) => emit(AuthState.error(failure.message)),
      (user) => emit(AuthState.authenticated(user)),
    );
  }

  Future<void> signOut() async {
    final result = await signOutUseCase(NoParams());
    result.fold(
      (failure) => emit(AuthState.error(failure.message)),
      (_) => emit(const AuthState.unauthenticated()),
    );
  }

  void clearError() {
    if (state.isError) {
      emit(state.copyWith(status: AuthStatus.unauthenticated, error: null));
    }
  }

  Future<void> refreshUser() async {
    final result = await checkAuthUseCase(NoParams());
    result.fold(
      (failure) {},
      (user) {
        if (user != null) {
          emit(AuthState.authenticated(user));
        }
      },
    );
  }
}
