import 'package:totalx_test/features/home/domain/entities/user_entity.dart';

/// Contract for persisting user records.
abstract class HomeRepositoryInterface {
  Future<UserEntity> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  });
}
