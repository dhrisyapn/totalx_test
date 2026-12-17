import 'package:totalx_test/features/home/domain/entities/user_entity.dart';
import 'package:totalx_test/features/home/domain/repositories/home_repository_interface.dart';

/// Saves a new user record via the repository.
class AddUserUseCase {
  const AddUserUseCase(this._repository);

  final HomeRepositoryInterface _repository;

  Future<UserEntity> call({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  }) {
    return _repository.addUser(
      name: name,
      age: age,
      phone: phone,
      imagePath: imagePath,
    );
  }
}
