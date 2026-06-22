part of 'auth_cubit.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

// الحالة الأولى عند بدء التطبيق
class AuthInitial extends AuthState {}

// جاري تسجيل الدخول
class AuthLoading extends AuthState {}

// تم تسجيل الدخول بنجاح
class AuthAuthenticated extends AuthState {
  final UserModel user;
  const AuthAuthenticated(this.user);
  @override
  List<Object?> get props => [user];
}

// المستخدم غير مسجل دخول
class AuthUnauthenticated extends AuthState {}

// حدث خطأ
class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object?> get props => [message];
}
