import 'package:totalx_test/features/home/data/models/user_model.dart';

/// Contract for low-level Firestore and local image persistence operations.
abstract class HomeDataSourceInterface {
  Stream<List<UserModel>> watchUsers();

  Future<UserModel> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  });
}
