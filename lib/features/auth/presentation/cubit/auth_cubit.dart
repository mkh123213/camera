import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:corereusablepackage/corereusablepackage.dart';

import '../../data/models/app_user_model.dart';
import '../../data/repos/auth_repo.dart';

class AuthState extends Equatable {
  final AppUserModel? user;
  final bool isLoading;
  final bool isAuthenticated;
  final String? error;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.error,
  });

  AuthState copyWith({
    AppUserModel? user,
    bool? isLoading,
    bool? isAuthenticated,
    String? error,
    bool clearError = false,
    bool clearUser = false,
  }) =>
      AuthState(
        user: clearUser ? null : (user ?? this.user),
        isLoading: isLoading ?? this.isLoading,
        isAuthenticated: isAuthenticated ?? this.isAuthenticated,
        error: clearError ? null : (error ?? this.error),
      );

  bool get isAdmin => user?.role == 'admin' || user?.role == null;
  bool get isManager => user?.role == 'manager';
  bool get isOwner => user?.role == 'owner';

  @override
  List<Object?> get props => [user?.id, isLoading, isAuthenticated, error];
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _repo;

  AuthCubit(this._repo) : super(const AuthState());

  Future<void> checkAuth() async {
    if (!_repo.isLoggedIn) {
      emit(state.copyWith(isAuthenticated: false, isLoading: false));
      return;
    }
    emit(state.copyWith(isLoading: true));
    try {
      final user = await _repo.getCurrentUser();
      emit(state.copyWith(
          user: user, isAuthenticated: true, isLoading: false, clearError: true));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        error: ErrorMapper.fromException(e),
      ));
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final user = await _repo.signInWithEmail(email, password);
      emit(state.copyWith(
          user: user, isAuthenticated: true, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
          isLoading: false, error: ErrorMapper.fromException(e)));
    }
  }

  Future<void> registerWithEmail(
      String email, String password, String? fullName) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final user = await _repo.registerWithEmail(email, password, fullName);
      emit(state.copyWith(
          user: user, isAuthenticated: true, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
          isLoading: false, error: ErrorMapper.fromException(e)));
    }
  }

  Future<void> signInWithGoogle() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final user = await _repo.signInWithGoogle();
      emit(state.copyWith(
          user: user, isAuthenticated: true, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
          isLoading: false, error: ErrorMapper.fromException(e)));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _repo.sendPasswordReset(email);
      emit(state.copyWith(isLoading: false));
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    emit(const AuthState());
  }
}
