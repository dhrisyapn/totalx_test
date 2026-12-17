import 'package:totalx_test/features/home/data/datasource/home_datasource_interface.dart';
import 'package:totalx_test/features/home/data/models/user_page_model.dart';
import 'package:totalx_test/features/home/domain/entities/user_entity.dart';
import 'package:totalx_test/features/home/domain/entities/user_page.dart';
import 'package:totalx_test/features/home/domain/repositories/home_repository_interface.dart';

/// Repository implementation delegating user operations to [HomeDataSourceInterface].
class HomeRepositoryImpl implements HomeRepositoryInterface {
  const HomeRepositoryImpl(this._dataSource);

  final HomeDataSourceInterface _dataSource;

  @override
  Stream<UserPage> watchUsers() {
    return _dataSource.watchUsers().map(_toPage);
  }

  @override
  Future<UserPage> loadMoreUsers() async {
    return _toPage(await _dataSource.loadMoreUsers());
  }

  @override
  Future<UserEntity> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  }) async {
    final model = await _dataSource.addUser(
      name: name,
      age: age,
      phone: phone,
      imagePath: imagePath,
    );
    return model.toEntity();
  }

  UserPage _toPage(UserPageModel page) {
    return UserPage(
      users: page.users.map((model) => model.toEntity()).toList(),
      hasMore: page.hasMore,
    );
  }
}
