import 'package:totalx_test/features/home/domain/entities/user_page.dart';
import 'package:totalx_test/features/home/domain/repositories/home_repository_interface.dart';

/// Fetches the next page of contacts from the repository.
class LoadMoreUsersUseCase {
  const LoadMoreUsersUseCase(this._repository);

  final HomeRepositoryInterface _repository;

  Future<UserPage> call() => _repository.loadMoreUsers();
}
