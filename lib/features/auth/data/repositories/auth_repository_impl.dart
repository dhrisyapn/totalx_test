import 'package:totalx_test/features/auth/data/datasource/auth_datasource_interface.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';
import 'package:totalx_test/features/auth/domain/repositories/auth_repository_interface.dart';

/// Repository implementation delegating authentication to [AuthDataSourceInterface].
class AuthRepositoryImpl implements AuthRepositoryInterface {
  const AuthRepositoryImpl(this._dataSource);

  final AuthDataSourceInterface _dataSource;

  @override
  Future<AuthUser> signInWithGoogle() => _dataSource.signInWithGoogle();

  @override
  AuthUser? getCurrentUser() => _dataSource.getCurrentUser();

  @override
  Stream<AuthUser?> authStateChanges() => _dataSource.authStateChanges();
}
