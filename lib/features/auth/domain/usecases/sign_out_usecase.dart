import 'package:totalx_test/features/auth/domain/repositories/auth_repository_interface.dart';

/// Terminates the active session through [AuthRepositoryInterface].
class SignOutUseCase {
  const SignOutUseCase(this._repository);

  final AuthRepositoryInterface _repository;

  Future<void> call() => _repository.signOut();
}
