import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';
import 'package:totalx_test/features/auth/domain/repositories/auth_repository_interface.dart';

/// Executes the Google sign-in flow through [AuthRepositoryInterface].
class SignInWithGoogleUseCase {
  const SignInWithGoogleUseCase(this._repository);

  final AuthRepositoryInterface _repository;

  Future<AuthUser> call() => _repository.signInWithGoogle();
}
