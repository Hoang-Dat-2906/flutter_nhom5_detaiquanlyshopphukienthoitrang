import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum UserRole { guest, user, admin }

class AuthState extends Equatable {
  const AuthState({
    this.displayName,
    this.role = UserRole.guest,
    this.avatar,
    this.email,
  });

  final String? displayName;
  final UserRole role;
  final String? avatar;
  final String? email;

  bool get isAuthenticated => role != UserRole.guest;

  bool get isAdmin => role == UserRole.admin;

  @override
  List<Object?> get props => [displayName, role, avatar, email];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState());

  // Phần phân quyền được giữ đơn giản: chỉ cần tên hiển thị và vai trò.
  void login({
    required String displayName,
    required UserRole role,
    String? avatar,
    String? email,
  }) {
    emit(
      AuthState(
        displayName: displayName,
        role: role,
        avatar: avatar,
        email: email,
      ),
    );
  }

  void logout() => emit(const AuthState());
}
