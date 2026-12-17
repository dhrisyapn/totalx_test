import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/core/widgets/app_snackbar.dart';
import 'package:totalx_test/features/home/data/models/user_model.dart';
import 'package:totalx_test/features/home/domain/entities/user_entity.dart';
import 'package:totalx_test/features/home/domain/entities/user_exception.dart';
import 'package:totalx_test/features/home/domain/repositories/home_repository_interface.dart';
import 'package:totalx_test/features/home/domain/usecases/add_user_usecase.dart';
import 'package:totalx_test/features/home/domain/usecases/watch_users_usecase.dart';
import 'package:totalx_test/features/home/presentation/pages/home_page.dart';
import 'package:totalx_test/features/home/presentation/provider/home_provider.dart';
import 'package:totalx_test/features/home/presentation/states/home_state.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_avatar_picker.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_list_card.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_list_shimmer.dart';

class _FakeHomeRepository implements HomeRepositoryInterface {
  _FakeHomeRepository({
    Stream<List<UserEntity>>? usersStream,
    this._onAddUser,
  }) : _usersStream = usersStream ?? const Stream.empty();

  final Stream<List<UserEntity>> _usersStream;
  final Future<UserEntity> Function({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  })? _onAddUser;

  @override
  Stream<List<UserEntity>> watchUsers() => _usersStream;

  @override
  Future<UserEntity> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  }) {
    final handler = _onAddUser;
    if (handler != null) {
      return handler(name: name, age: age, phone: phone, imagePath: imagePath);
    }
    return Future.value(
      UserEntity(
        id: 'generated-1',
        name: name,
        age: age,
        phone: phone,
        imageUrl: imagePath,
      ),
    );
  }
}

HomeNotifier _createNotifier(_FakeHomeRepository repo) {
  return HomeNotifier(
    watchUsersUseCase: WatchUsersUseCase(repo),
    addUserUseCase: AddUserUseCase(repo),
  );
}

Widget _wrapHomePage(
  HomeNotifier notifier, {
  Future<String?> Function()? onPickImage,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    scaffoldMessengerKey: scaffoldMessengerKey,
    home: HomePage(
      homeNotifier: notifier,
      onPickImage: onPickImage,
    ),
  );
}

void main() {
  test('HomeState.filteredUsers matches name and phone number', () {
    const users = [
      UserEntity(
        id: '1',
        name: 'Alice Johnson',
        age: 28,
        phone: '91 9876543210',
      ),
      UserEntity(
        id: '2',
        name: 'Bob Smith',
        age: 35,
        phone: '91 8123456789',
      ),
    ];

    const state = HomeState(status: HomeStatus.loaded, users: users);
    expect(state.filteredUsers, hasLength(2));

    expect(
      state.copyWith(searchQuery: 'alice').filteredUsers.map((u) => u.id),
      ['1'],
    );
    expect(
      state.copyWith(searchQuery: '81234').filteredUsers.map((u) => u.id),
      ['2'],
    );
    expect(
      state.copyWith(searchQuery: '919876').filteredUsers.map((u) => u.id),
      ['1'],
    );
  });

  test('UserModel.fromMap parses Firestore map fields safely', () {
    final model = UserModel.fromMap('u1', {
      'name': 'Sam Curren',
      'age': '43',
      'phone': '91 9876543210',
      'imageUrl': '/data/user_images/avatar.png',
    });

    expect(model.id, 'u1');
    expect(model.name, 'Sam Curren');
    expect(model.age, 43);
    expect(model.phone, '91 9876543210');
    expect(model.imageUrl, '/data/user_images/avatar.png');
  });

  test('HomeNotifier handles stream updates and addUser error', () async {
    final controller = StreamController<List<UserEntity>>.broadcast();
    addTearDown(controller.close);

    final notifier = _createNotifier(
      _FakeHomeRepository(
        usersStream: controller.stream,
        onAddUser: ({
          required String name,
          required int age,
          required String phone,
          String? imagePath,
        }) async {
          throw const UserException('Firestore write failed.');
        },
      ),
    );
    addTearDown(notifier.dispose);

    expect(notifier.state.isLoading, isTrue);

    controller.add(const [
      UserEntity(id: '1', name: 'Martin Dokidis', age: 34, phone: '9876543210'),
    ]);
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.status, HomeStatus.loaded);
    expect(notifier.state.users, hasLength(1));

    final added = await notifier.addUser(
      name: 'Fail User',
      age: 22,
      phone: '9999999999',
    );
    expect(added, isFalse);
    expect(notifier.state.addUserErrorMessage, 'Firestore write failed.');
  });

  testWidgets('HomePage shows shimmer while loading then renders and filters users', (
    tester,
  ) async {
    final controller = StreamController<List<UserEntity>>.broadcast();
    addTearDown(controller.close);

    final notifier = _createNotifier(
      _FakeHomeRepository(usersStream: controller.stream),
    );
    addTearDown(notifier.dispose);

    await tester.pumpWidget(_wrapHomePage(notifier));
    await tester.pump();

    expect(find.byType(UserListShimmer), findsOneWidget);

    controller.add(const [
      UserEntity(
        id: '1',
        name: 'Martin Dokidis',
        age: 34,
        phone: '91 9876543210',
      ),
      UserEntity(
        id: '2',
        name: 'Anika Saris',
        age: 27,
        phone: '91 8000111222',
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.byType(UserListShimmer), findsNothing);
    expect(find.byType(UserListCard), findsNWidgets(2));
    expect(find.text('Martin Dokidis'), findsOneWidget);
    expect(find.text('Anika Saris'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '800011');
    await tester.pump();

    expect(find.byType(UserListCard), findsOneWidget);
    expect(find.text('Anika Saris'), findsOneWidget);
    expect(find.text('Martin Dokidis'), findsNothing);
  });

  testWidgets('AddUserBottomSheet picks image, validates, and saves user', (
    tester,
  ) async {
    final tempDir = await Directory.systemTemp.createTemp('totalx_test_');
    addTearDown(() => tempDir.delete(recursive: true));
    final fakeImage = File('${tempDir.path}/picked.png')
      ..writeAsBytesSync([0, 1, 2, 3]);

    final controller = StreamController<List<UserEntity>>.broadcast();
    addTearDown(controller.close);

    String? savedImagePath;
    final notifier = _createNotifier(
      _FakeHomeRepository(
        usersStream: controller.stream,
        onAddUser: ({
          required String name,
          required int age,
          required String phone,
          String? imagePath,
        }) async {
          savedImagePath = imagePath;
          final created = UserEntity(
            id: 'new-1',
            name: name,
            age: age,
            phone: phone,
            imageUrl: imagePath,
          );
          controller.add([created]);
          return created;
        },
      ),
    );
    addTearDown(notifier.dispose);

    await tester.pumpWidget(
      _wrapHomePage(
        notifier,
        onPickImage: () async => fakeImage.path,
      ),
    );
    controller.add(const []);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Add A New User'), findsOneWidget);

    // Validation when empty.
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Please enter a name'), findsOneWidget);
    expect(find.text('Please enter a valid age'), findsOneWidget);
    expect(find.text('Please enter a contact number'), findsOneWidget);

    // Pick image from gallery callback.
    await tester.tap(find.byType(AddUserAvatarPicker));
    await tester.pump();

    // Fill fields and save.
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(1), 'Sam Curren');
    await tester.enterText(fields.at(2), '43');
    await tester.enterText(fields.at(3), '91 9876543210');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(savedImagePath, fakeImage.path);
    expect(find.text('Add A New User'), findsNothing);
    expect(find.text('Sam Curren'), findsOneWidget);
    expect(find.text('Age: 43'), findsOneWidget);
    expect(find.text('91 9876543210'), findsNothing);
  });
}
