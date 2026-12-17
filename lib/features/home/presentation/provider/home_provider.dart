import 'package:flutter/foundation.dart';
import 'package:totalx_test/features/home/data/datasource/home_datasource_impl.dart';
import 'package:totalx_test/features/home/data/repositories/home_repository_impl.dart';
import 'package:totalx_test/features/home/domain/entities/user_exception.dart';
import 'package:totalx_test/features/home/domain/usecases/add_user_usecase.dart';
import 'package:totalx_test/features/home/presentation/states/home_state.dart';

/// Manages user creation state and Firestore persistence.
class HomeNotifier extends ChangeNotifier {
  HomeNotifier({
    required AddUserUseCase addUserUseCase,
  }) : _addUserUseCase = addUserUseCase;

  factory HomeNotifier.create() {
    final repository = HomeRepositoryImpl(HomeDataSourceImpl());
    return HomeNotifier(
      addUserUseCase: AddUserUseCase(repository),
    );
  }

  final AddUserUseCase _addUserUseCase;

  HomeState _state = const HomeState();
  HomeState get state => _state;

  /// Clears any pending add-user error message.
  void clearAddUserError() {
    if (_state.addUserErrorMessage == null) return;
    _state = _state.copyWith(clearAddUserError: true);
    notifyListeners();
  }

  /// Saves a new user and returns `true` if persistence succeeds.
  Future<bool> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  }) async {
    if (_state.isAddingUser) return false;

    _state = _state.copyWith(isAddingUser: true, clearAddUserError: true);
    notifyListeners();

    try {
      await _addUserUseCase(
        name: name,
        age: age,
        phone: phone,
        imagePath: imagePath,
      );

      _state = _state.copyWith(
        isAddingUser: false,
        clearAddUserError: true,
      );
      notifyListeners();
      return true;
    } on UserException catch (e) {
      _state = _state.copyWith(
        isAddingUser: false,
        addUserErrorMessage: e.message,
      );
      notifyListeners();
      return false;
    } catch (e) {
      _state = _state.copyWith(
        isAddingUser: false,
        addUserErrorMessage: 'Failed to save user: $e',
      );
      notifyListeners();
      return false;
    }
  }
}
