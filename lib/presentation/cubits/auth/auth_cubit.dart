// ════════════════════════════════════════════════════
//  auth_cubit.dart
//  يدير: تسجيل الدخول، الخروج، التحقق من الجلسة
// ════════════════════════════════════════════════════

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/user_model.dart';
import '../../../domain/repositories/auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit(this._repository) : super(AuthInitial());

  // يُستدعى عند بدء التطبيق للتحقق من الجلسة المحفوظة
  void checkAuth() {
    if (_repository.isLoggedIn) {
      final user = _repository.getCachedUser();
      if (user != null) {
        emit(AuthAuthenticated(user));
        return;
      }
    }
    emit(AuthUnauthenticated());
  }

  // تسجيل الدخول
  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());

    final result = await _repository.login(email: email, password: password);

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  // تسجيل الخروج
  Future<void> logout() async {
    await _repository.logout();
    emit(AuthUnauthenticated());
  }
}
