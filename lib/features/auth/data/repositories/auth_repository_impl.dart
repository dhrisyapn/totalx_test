import 'package:totalx_test/features/auth/data/datasource/auth_datasource_interface.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';
import 'package:totalx_test/features/auth/domain/repositories/auth_repository_interface.dart';

/// Repository implementation delegating authentication to [AuthDataSourceInterface].
class AuthRepositoryImpl implements AuthRepositoryInterface {
  const AuthRepositoryImpl(this._dataSource);

  final AuthDataSourceInterface _dataSource;

  @override
  Future<AuthUser> signInWithGoogle() async {
    final model = await _dataSource.signInWithGoogle();
    return model.toEntity();
  }

  @override
  AuthUser? getCurrentUser() {
    final model = _dataSource.getCurrentUser();
    return model?.toEntity();
  }

  @override
  Stream<AuthUser?> authStateChanges() {
    return _dataSource.authStateChanges().map((model) => model?.toEntity());
  }

  @override
  Future<void> signOut() => _dataSource.signOut();
}
