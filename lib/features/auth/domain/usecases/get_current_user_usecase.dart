import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';
import 'package:totalx_test/features/auth/domain/repositories/auth_repository_interface.dart';

/// Retrieves the currently persisted [AuthUser], if any.
class GetCurrentUserUseCase {
  const GetCurrentUserUseCase(this._repository);

  final AuthRepositoryInterface _repository;

  AuthUser? call() => _repository.getCurrentUser();
}
