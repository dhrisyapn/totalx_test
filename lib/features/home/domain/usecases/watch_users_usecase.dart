import 'package:totalx_test/features/home/domain/entities/user_entity.dart';
import 'package:totalx_test/features/home/domain/repositories/home_repository_interface.dart';

/// Streams the list of users from the repository.
class WatchUsersUseCase {
  const WatchUsersUseCase(this._repository);

  final HomeRepositoryInterface _repository;

  Stream<List<UserEntity>> call() => _repository.watchUsers();
}
