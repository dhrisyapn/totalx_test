import 'package:totalx_test/features/home/domain/entities/user_entity.dart';

/// Contract for fetching and persisting user records.
abstract class HomeRepositoryInterface {
  Stream<List<UserEntity>> watchUsers();

  Future<UserEntity> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  });
}
