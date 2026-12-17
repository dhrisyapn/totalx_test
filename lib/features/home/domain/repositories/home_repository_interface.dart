import 'package:totalx_test/features/home/domain/entities/user_entity.dart';
import 'package:totalx_test/features/home/domain/entities/user_page.dart';

/// Contract for fetching and persisting user records.
abstract interface class HomeRepositoryInterface {
  /// Streams the first page of contacts for the signed-in user.
  Stream<UserPage> watchUsers();

  /// Fetches the page of contacts that follows the current cursor.
  Future<UserPage> loadMoreUsers();

  /// Saves a new contact and returns the stored entity.
  Future<UserEntity> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  });
}
