import '../data_source/auth_remote_data_source.dart';
import '../models/app_user_model.dart';

class AuthRepo {
  final AuthRemoteDataSource _dataSource;

  AuthRepo(this._dataSource);

  bool get isLoggedIn => _dataSource.isLoggedIn;

  Future<AppUserModel> signInWithEmail(String email, String password) =>
      _dataSource.signInWithEmail(email, password);

  Future<AppUserModel> registerWithEmail(
          String email, String password, String? fullName) =>
      _dataSource.registerWithEmail(email, password, fullName);

  Future<AppUserModel> signInWithGoogle() => _dataSource.signInWithGoogle();

  Future<void> sendPasswordReset(String email) =>
      _dataSource.sendPasswordReset(email);

  Future<void> signOut() => _dataSource.signOut();

  Future<AppUserModel> getCurrentUser() => _dataSource.getCurrentUser();
}
