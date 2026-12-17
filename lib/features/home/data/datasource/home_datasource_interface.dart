import 'package:totalx_test/features/home/data/models/user_model.dart';
import 'package:totalx_test/features/home/data/models/user_page_model.dart';

/// Contract for low-level contact persistence and avatar storage operations.
abstract interface class HomeDataSourceInterface {
  /// Streams the first page of contacts for the signed-in user.
  Stream<UserPageModel> watchUsers();

  /// Fetches the page of contacts that follows the current cursor.
  Future<UserPageModel> loadMoreUsers();

  /// Persists a new contact and returns the stored model.
  Future<UserModel> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  });
}
