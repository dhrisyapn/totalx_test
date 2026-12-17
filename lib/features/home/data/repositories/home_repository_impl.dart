import 'package:totalx_test/features/home/data/datasource/home_datasource_interface.dart';
import 'package:totalx_test/features/home/domain/entities/user_entity.dart';
import 'package:totalx_test/features/home/domain/repositories/home_repository_interface.dart';

/// Repository implementation delegating user operations to [HomeDataSourceInterface].
class HomeRepositoryImpl implements HomeRepositoryInterface {
  const HomeRepositoryImpl(this._dataSource);

  final HomeDataSourceInterface _dataSource;

  @override
  Stream<List<UserEntity>> watchUsers() => _dataSource.watchUsers();

  @override
  Future<UserEntity> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  }) {
    return _dataSource.addUser(
      name: name,
      age: age,
      phone: phone,
      imagePath: imagePath,
    );
  }
}
