import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';
import 'package:totalx_test/features/auth/domain/repositories/auth_repository_interface.dart';

/// Subscribes to authentication state updates from [AuthRepositoryInterface].
class WatchAuthStateUseCase {
  const WatchAuthStateUseCase(this._repository);

  final AuthRepositoryInterface _repository;

  Stream<AuthUser?> call() => _repository.authStateChanges();
}
