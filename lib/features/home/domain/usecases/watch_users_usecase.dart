import 'package:totalx_test/features/home/domain/entities/user_page.dart';
import 'package:totalx_test/features/home/domain/repositories/home_repository_interface.dart';

/// Streams the first page of contacts from the repository.
class WatchUsersUseCase {
  const WatchUsersUseCase(this._repository);

  final HomeRepositoryInterface _repository;

  Stream<UserPage> call() => _repository.watchUsers();
}
