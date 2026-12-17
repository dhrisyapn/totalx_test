import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/core/widgets/app_snackbar.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';
import 'package:totalx_test/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:totalx_test/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/watch_auth_state_usecase.dart';
import 'package:totalx_test/features/auth/presentation/provider/auth_session_provider.dart';
import 'package:totalx_test/features/home/data/datasource/avatar_storage_service.dart';
import 'package:totalx_test/features/home/data/datasource/contact_remote_data_source.dart';
import 'package:totalx_test/features/home/data/datasource/home_datasource_impl.dart';
import 'package:totalx_test/features/home/data/models/user_model.dart';
import 'package:totalx_test/features/home/domain/entities/user_entity.dart';
import 'package:totalx_test/features/home/domain/entities/user_exception.dart';
import 'package:totalx_test/features/home/domain/entities/user_page.dart';
import 'package:totalx_test/features/home/domain/repositories/home_repository_interface.dart';
import 'package:totalx_test/features/home/domain/usecases/add_user_usecase.dart';
import 'package:totalx_test/features/home/domain/usecases/load_more_users_usecase.dart';
import 'package:totalx_test/features/home/domain/usecases/watch_users_usecase.dart';
import 'package:totalx_test/features/home/presentation/pages/home_page.dart';
import 'package:totalx_test/features/home/presentation/provider/home_provider.dart';
import 'package:totalx_test/features/home/presentation/states/home_state.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_avatar_picker.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_list_card.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_list_shimmer.dart';

/// A valid 1x1 PNG used as a stand-in for a picked avatar.
const String _onePixelPng =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

class _FakeHomeRepository implements HomeRepositoryInterface {
  _FakeHomeRepository({
    Stream<UserPage>? usersStream,
    this._onAddUser,
    this._onLoadMore,
  }) : _usersStream = usersStream ?? const Stream.empty();

  final Stream<UserPage> _usersStream;
  final Future<UserEntity> Function({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  })? _onAddUser;
  final Future<UserPage> Function()? _onLoadMore;

  @override
  Stream<UserPage> watchUsers() => _usersStream;

  @override
  Future<UserPage> loadMoreUsers() async {
    final handler = _onLoadMore;
    if (handler != null) return handler();
    return const UserPage(users: [], hasMore: false);
  }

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

class _FakeAuthRepository implements AuthRepositoryInterface {
  _FakeAuthRepository({this.currentUser});

  final AuthUser? currentUser;

  int signOutCount = 0;

  @override
  Stream<AuthUser?> authStateChanges() => const Stream.empty();

  @override
  AuthUser? getCurrentUser() => currentUser;

  @override
  Future<AuthUser> signInWithGoogle() => throw UnimplementedError();

  @override
  Future<void> signOut() async {
    signOutCount++;
  }
}

class _FakeAuthUser extends Fake implements User {
  _FakeAuthUser(this._uid);

  final String _uid;

  @override
  String get uid => _uid;
}

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {
  _FakeFirebaseAuth({this._currentUser});

  final StreamController<User?> _authController =
      StreamController<User?>.broadcast();
  User? _currentUser;

  @override
  User? get currentUser => _currentUser;

  @override
  Stream<User?> authStateChanges() => _authController.stream;

  void setCurrentUser(User? user) {
    _currentUser = user;
    _authController.add(user);
  }

  Future<void> dispose() => _authController.close();
}

// ignore: subtype_of_sealed_class
class _FakeQueryDocumentSnapshot extends Fake
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _FakeQueryDocumentSnapshot(this._id, this._data);

  final String _id;
  final Map<String, dynamic> _data;

  @override
  String get id => _id;

  @override
  Map<String, dynamic> data() => Map<String, dynamic>.from(_data);
}

class _FakeQuerySnapshot extends Fake
    implements QuerySnapshot<Map<String, dynamic>> {
  _FakeQuerySnapshot(this._docs);

  final List<QueryDocumentSnapshot<Map<String, dynamic>>> _docs;

  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs => _docs;
}

// ignore: subtype_of_sealed_class
class _FakeDocumentReference extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _FakeDocumentReference(this._store, this._path, this._id);

  final _InMemoryFirestore _store;
  final String _path;
  final String _id;

  @override
  String get id => _id;

  @override
  String get path => _path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) {
    return _FakeCollectionReference(_store, '$_path/$collectionPath');
  }

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    _store.writeDocument(_path, _id, data);
  }
}

// ignore: subtype_of_sealed_class
class _FakeCollectionReference extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _FakeCollectionReference(this._store, this._path);

  final _InMemoryFirestore _store;
  final String _path;

  @override
  String get path => _path;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) {
    final docId = path ?? _store.nextDocId();
    return _FakeDocumentReference(_store, '$_path/$docId', docId);
  }

  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) {
    return _FakeQuery(
      _store,
      _path,
      orderField: field as String,
      descending: descending,
    );
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    return _store.watchCollection(_path);
  }
}

// Supports the subset of the Firestore query API used by the data layer.
// ignore: subtype_of_sealed_class
class _FakeQuery extends Fake implements Query<Map<String, dynamic>> {
  _FakeQuery(
    this._store,
    this._path, {
    this.orderField,
    this.descending = false,
    this.limitCount,
    this.startAfterId,
  });

  final _InMemoryFirestore _store;
  final String _path;
  final String? orderField;
  final bool descending;
  final int? limitCount;
  final String? startAfterId;

  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) {
    return _FakeQuery(
      _store,
      _path,
      orderField: field as String,
      descending: descending,
      limitCount: limitCount,
      startAfterId: startAfterId,
    );
  }

  @override
  Query<Map<String, dynamic>> limit(int limit) {
    return _FakeQuery(
      _store,
      _path,
      orderField: orderField,
      descending: descending,
      limitCount: limit,
      startAfterId: startAfterId,
    );
  }

  @override
  Query<Map<String, dynamic>> startAfterDocument(
    DocumentSnapshot<Object?> snapshot,
  ) {
    return _FakeQuery(
      _store,
      _path,
      orderField: orderField,
      descending: descending,
      limitCount: limitCount,
      startAfterId: snapshot.id,
    );
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _docs() {
    final entries = _store.documents(_path).entries.toList();

    final field = orderField;
    if (field != null) {
      entries.sort((a, b) {
        final left = a.value[field];
        final right = b.value[field];
        final comparison = switch ((left, right)) {
          (DateTime l, DateTime r) => l.compareTo(r),
          _ => (left?.toString() ?? '').compareTo(right?.toString() ?? ''),
        };
        return descending ? -comparison : comparison;
      });
    }

    var visible = entries;
    final afterId = startAfterId;
    if (afterId != null) {
      final index = visible.indexWhere((entry) => entry.key == afterId);
      visible = index >= 0
          ? visible.sublist(index + 1)
          : <MapEntry<String, Map<String, dynamic>>>[];
    }

    final cap = limitCount;
    if (cap != null && visible.length > cap) {
      visible = visible.sublist(0, cap);
    }

    return visible
        .map((entry) => _FakeQueryDocumentSnapshot(entry.key, entry.value))
        .toList();
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    return _store.watchCollection(_path, _docs);
  }

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    return _FakeQuerySnapshot(_docs());
  }
}

class _InMemoryFirestore extends Fake implements FirebaseFirestore {
  int _counter = 0;
  final Map<String, Map<String, Map<String, dynamic>>> _collections = {};
  final Map<String, StreamController<QuerySnapshot<Map<String, dynamic>>>>
  _controllers = {};

  String nextDocId() => 'doc-${++_counter}';

  Map<String, Map<String, dynamic>> documents(String collectionPath) {
    return _collections[collectionPath] ?? <String, Map<String, dynamic>>{};
  }

  void writeDocument(
    String fullDocPath,
    String docId,
    Map<String, dynamic> data,
  ) {
    final lastSlash = fullDocPath.lastIndexOf('/');
    final collectionPath = fullDocPath.substring(0, lastSlash);
    final docs = _collections.putIfAbsent(collectionPath, () => {});
    docs[docId] = {
      ...data,
      if (data['createdAt'] is FieldValue) 'createdAt': DateTime.now(),
    };
    _emitCollection(collectionPath);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchCollection(
    String collectionPath, [
    List<QueryDocumentSnapshot<Map<String, dynamic>>> Function()? docsBuilder,
  ]) {
    // The controllers are closed by dispose(), which the lint cannot see.
    // ignore: close_sinks
    final controller = _controllers.putIfAbsent(
      collectionPath,
      () => StreamController<QuerySnapshot<Map<String, dynamic>>>.broadcast(),
    );
    return Stream<QuerySnapshot<Map<String, dynamic>>>.multi((multi) {
      multi.add(_buildSnapshot(collectionPath, docsBuilder));
      final sub = controller.stream.listen(
        multi.add,
        onError: multi.addError,
        onDone: multi.close,
      );
      multi.onCancel = sub.cancel;
    });
  }

  void _emitCollection(String collectionPath) {
    // The controllers are closed by dispose(), which the lint cannot see.
    // ignore: close_sinks
    final controller = _controllers[collectionPath];
    if (controller != null && !controller.isClosed) {
      controller.add(_buildSnapshot(collectionPath, null));
    }
  }

  QuerySnapshot<Map<String, dynamic>> _buildSnapshot(
    String collectionPath,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> Function()? docsBuilder,
  ) {
    final docsMap = documents(collectionPath);
    final docs = docsBuilder != null
        ? docsBuilder()
        : docsMap.entries
              .map((entry) => _FakeQueryDocumentSnapshot(entry.key, entry.value))
              .toList();
    return _FakeQuerySnapshot(docs);
  }

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) {
    return _FakeCollectionReference(this, collectionPath);
  }

  @override
  Query<Map<String, dynamic>> collectionGroup(String collectionPath) {
    return _FakeQuery(this, collectionPath);
  }

  Future<void> dispose() async {
    for (final controller in _controllers.values) {
      await controller.close();
    }
  }
}

HomeNotifier _createNotifier(_FakeHomeRepository repo) {
  return HomeNotifier(
    watchUsersUseCase: WatchUsersUseCase(repo),
    addUserUseCase: AddUserUseCase(repo),
    loadMoreUsersUseCase: LoadMoreUsersUseCase(repo),
  );
}

Widget _wrapHomePage(
  HomeNotifier notifier, {
  Future<String?> Function()? onPickImage,
  AuthSessionNotifier? sessionNotifier,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    scaffoldMessengerKey: scaffoldMessengerKey,
    home: HomePage(
      homeNotifier: notifier,
      onPickImage: onPickImage,
      sessionNotifier: sessionNotifier,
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

  test('HomeState.filteredUsers filters by AgeFilter and combines with search', () {
    const users = [
      UserEntity(id: '1', name: 'Alice Young', age: 28, phone: '9000000001'),
      UserEntity(id: '2', name: 'Bob Sixty', age: 60, phone: '9000000002'),
      UserEntity(id: '3', name: 'Carol Senior', age: 65, phone: '9000000003'),
      UserEntity(id: '4', name: 'Alice Senior', age: 72, phone: '9000000004'),
    ];

    const state = HomeState(status: HomeStatus.loaded, users: users);
    expect(state.filteredUsers.map((u) => u.id), ['1', '2', '3', '4']);

    expect(
      state.copyWith(ageFilter: AgeFilter.below60).filteredUsers.map((u) => u.id),
      ['1'],
    );
    expect(
      state.copyWith(ageFilter: AgeFilter.above60).filteredUsers.map((u) => u.id),
      ['2', '3', '4'],
    );
    expect(
      state
          .copyWith(ageFilter: AgeFilter.above60, searchQuery: 'alice')
          .filteredUsers
          .map((u) => u.id),
      ['4'],
    );
  });

  test('HomeState.copyWith can clear nullable fields', () {
    const state = HomeState(
      status: HomeStatus.error,
      errorMessage: 'boom',
      addUserErrorMessage: 'bang',
    );

    expect(state.copyWith(errorMessage: null).errorMessage, isNull);
    expect(state.copyWith(addUserErrorMessage: null).addUserErrorMessage, isNull);
    expect(state.copyWith(status: HomeStatus.loaded).errorMessage, 'boom');
  });

  test('UserModel.fromMap parses Firestore map fields safely', () {
    final model = UserModel.fromMap('u1', {
      'ownerId': 'auth-123',
      'name': 'Sam Curren',
      'age': '43',
      'phone': '91 9876543210',
      'imageUrl': '/data/user_images/avatar.png',
    });

    expect(model.id, 'u1');
    expect(model.ownerId, 'auth-123');
    expect(model.name, 'Sam Curren');
    expect(model.age, 43);
    expect(model.phone, '91 9876543210');
    expect(model.imageUrl, '/data/user_images/avatar.png');
    expect(model.toFirestoreMap()['ownerId'], 'auth-123');
    expect(model.toEntity().name, 'Sam Curren');
  });

  test('HomeDataSourceImpl isolates saved data per authenticated user', () async {
    final store = _InMemoryFirestore();
    addTearDown(store.dispose);

    final authA = _FakeFirebaseAuth(currentUser: _FakeAuthUser('uid-a'));
    final authB = _FakeFirebaseAuth(currentUser: _FakeAuthUser('uid-b'));
    addTearDown(authA.dispose);
    addTearDown(authB.dispose);

    final dataSourceA = HomeDataSourceImpl(
      firestore: store,
      firebaseAuth: authA,
    );
    final dataSourceB = HomeDataSourceImpl(
      firestore: store,
      firebaseAuth: authB,
    );

    final createdByA = await dataSourceA.addUser(
      name: 'User A Contact',
      age: 30,
      phone: '9000000001',
    );
    await dataSourceB.addUser(
      name: 'User B Contact',
      age: 40,
      phone: '9000000002',
    );

    expect(createdByA.ownerId, 'uid-a');

    final pageForA = await dataSourceA.watchUsers().first;
    final pageForB = await dataSourceB.watchUsers().first;

    expect(pageForA.users.map((u) => u.name), ['User A Contact']);
    expect(pageForB.users.map((u) => u.name), ['User B Contact']);

    // Even if a mismatched ownerId document exists under uid-a's path, it is
    // filtered out.
    store.writeDocument('users/uid-a/saved_users/spoofed', 'spoofed', {
      'ownerId': 'uid-b',
      'name': 'Leaked Contact',
      'age': 25,
      'phone': '9000000099',
    });

    final filteredForA = await dataSourceA.watchUsers().first;
    expect(filteredForA.users.map((u) => u.name), ['User A Contact']);
  });

  test('HomeDataSourceImpl rejects unauthenticated reads/writes and clears on sign-out', () async {
    final store = _InMemoryFirestore();
    addTearDown(store.dispose);

    final unauth = _FakeFirebaseAuth();
    addTearDown(unauth.dispose);

    final unauthDataSource = HomeDataSourceImpl(
      firestore: store,
      firebaseAuth: unauth,
    );

    await expectLater(
      unauthDataSource.addUser(name: 'No Auth', age: 20, phone: '9000000000'),
      throwsA(isA<UserException>()),
    );
    await expectLater(
      unauthDataSource.watchUsers().first,
      throwsA(isA<UserException>()),
    );

    final auth = _FakeFirebaseAuth(currentUser: _FakeAuthUser('uid-1'));
    addTearDown(auth.dispose);
    final dataSource = HomeDataSourceImpl(
      firestore: store,
      firebaseAuth: auth,
    );

    await dataSource.addUser(name: 'Private Contact', age: 28, phone: '9111111111');

    final emissions = <List<String>>[];
    final sub = dataSource.watchUsers().listen(
      (page) => emissions.add(page.users.map((u) => u.name).toList()),
    );
    addTearDown(sub.cancel);

    await Future<void>.delayed(Duration.zero);
    expect(emissions.last, ['Private Contact']);

    auth.setCurrentUser(null);
    await Future<void>.delayed(Duration.zero);
    expect(emissions.last, isEmpty);
  });

  test('HomeDataSourceImpl paginates with a cursor', () async {
    final store = _InMemoryFirestore();
    addTearDown(store.dispose);

    final auth = _FakeFirebaseAuth(currentUser: _FakeAuthUser('uid-1'));
    addTearDown(auth.dispose);

    final dataSource = HomeDataSourceImpl(
      firestore: store,
      firebaseAuth: auth,
      remote: ContactRemoteDataSource(
        firestore: store,
        firebaseAuth: auth,
        pageSize: 2,
      ),
    );

    for (var i = 0; i < 5; i++) {
      await dataSource.addUser(name: 'Contact $i', age: 20 + i, phone: '900000000$i');
    }

    final firstPage = await dataSource.watchUsers().first;
    expect(firstPage.users, hasLength(2));
    expect(firstPage.hasMore, isTrue);

    final secondPage = await dataSource.loadMoreUsers();
    expect(secondPage.users, hasLength(2));
    expect(secondPage.hasMore, isTrue);

    final names = [
      ...firstPage.users.map((u) => u.name),
      ...secondPage.users.map((u) => u.name),
    ];
    expect(names.toSet().length, 4);
  });

  test('HomeNotifier handles stream updates and addUser error', () async {
    final controller = StreamController<UserPage>.broadcast();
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

    controller.add(
      const UserPage(
        users: [
          UserEntity(id: '1', name: 'Martin Dokidis', age: 34, phone: '9876543210'),
        ],
        hasMore: true,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.status, HomeStatus.loaded);
    expect(notifier.state.users, hasLength(1));
    expect(notifier.state.hasMore, isTrue);

    final added = await notifier.addUser(
      name: 'Fail User',
      age: 22,
      phone: '9999999999',
    );
    expect(added, isFalse);
    expect(notifier.state.addUserErrorMessage, 'Firestore write failed.');
  });

  test('HomeNotifier.loadMore appends the next page', () async {
    final controller = StreamController<UserPage>.broadcast();
    addTearDown(controller.close);

    final notifier = _createNotifier(
      _FakeHomeRepository(
        usersStream: controller.stream,
        onLoadMore: () async => const UserPage(
          users: [
            UserEntity(id: '2', name: 'Second Contact', age: 30, phone: '9000000002'),
          ],
          hasMore: false,
        ),
      ),
    );
    addTearDown(notifier.dispose);

    controller.add(
      const UserPage(
        users: [
          UserEntity(id: '1', name: 'First Contact', age: 30, phone: '9000000001'),
        ],
        hasMore: true,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    await notifier.loadMore();

    expect(notifier.state.users.map((u) => u.id), ['1', '2']);
    expect(notifier.state.hasMore, isFalse);
  });

  testWidgets('HomePage shows shimmer while loading then renders and filters users', (
    tester,
  ) async {
    final controller = StreamController<UserPage>.broadcast();
    addTearDown(controller.close);

    final notifier = _createNotifier(_FakeHomeRepository(usersStream: controller.stream));
    addTearDown(notifier.dispose);

    await tester.pumpWidget(_wrapHomePage(notifier));
    await tester.pump();

    expect(find.byType(UserListShimmer), findsOneWidget);

    controller.add(
      const UserPage(
        users: [
          UserEntity(id: '1', name: 'Martin Dokidis', age: 34, phone: '91 9876543210'),
          UserEntity(id: '2', name: 'Anika Saris', age: 27, phone: '91 8000111222'),
        ],
        hasMore: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(UserListShimmer), findsNothing);
    expect(find.byType(UserListCard), findsNWidgets(2));
    expect(find.text('Martin Dokidis'), findsOneWidget);
    expect(find.text('Anika Saris'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '800011');
    // The search query is debounced.
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byType(UserListCard), findsOneWidget);
    expect(find.text('Anika Saris'), findsOneWidget);
    expect(find.text('Martin Dokidis'), findsNothing);
  });

  testWidgets('AddUserBottomSheet picks image, validates, and saves user', (
    tester,
  ) async {
    // Real file I/O must stay synchronous: a widget test body runs in a
    // fake-async zone where an awaited real I/O future never completes.
    final tempDir = Directory.systemTemp.createTempSync('totalx_test_');
    addTearDown(() => tempDir.deleteSync(recursive: true));
    final fakeImage = File('${tempDir.path}/picked.png')
      ..writeAsBytesSync(base64Decode(_onePixelPng));

    final controller = StreamController<UserPage>.broadcast();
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
          controller.add(UserPage(users: [created], hasMore: false));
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
    controller.add(const UserPage(users: [], hasMore: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Add A New Contact'), findsOneWidget);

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
    // Bounded pumps: the sheet dismissal and the snackbar both animate, and
    // an unbounded settle can wait forever on an infinite animation.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 4));

    expect(savedImagePath, fakeImage.path);
    expect(find.text('Add A New Contact'), findsNothing);
    expect(find.text('Sam Curren'), findsOneWidget);
    expect(find.text('Age: 43'), findsOneWidget);
  });

  testWidgets('UserFilterBottomSheet filters users by below 60, above 60, and all', (
    tester,
  ) async {
    final controller = StreamController<UserPage>.broadcast();
    addTearDown(controller.close);

    final notifier = _createNotifier(_FakeHomeRepository(usersStream: controller.stream));
    addTearDown(notifier.dispose);

    await tester.pumpWidget(_wrapHomePage(notifier));
    controller.add(
      const UserPage(
        users: [
          UserEntity(id: '1', name: 'Young User', age: 28, phone: '91 9000000001'),
          UserEntity(id: '2', name: 'Senior User', age: 68, phone: '91 9000000002'),
        ],
        hasMore: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Young User'), findsOneWidget);
    expect(find.text('Senior User'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.filter_list));
    await tester.pumpAndSettle();

    expect(find.text('Sort'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Age: Below 60'), findsOneWidget);
    expect(find.text('Age: Above 60'), findsOneWidget);

    await tester.tap(find.text('Age: Below 60'));
    await tester.pumpAndSettle();

    expect(find.text('Sort'), findsNothing);
    expect(find.text('Young User'), findsOneWidget);
    expect(find.text('Senior User'), findsNothing);

    await tester.tap(find.byIcon(Icons.filter_list));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Age: Above 60'));
    await tester.pumpAndSettle();

    expect(find.text('Young User'), findsNothing);
    expect(find.text('Senior User'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.filter_list));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('Young User'), findsOneWidget);
    expect(find.text('Senior User'), findsOneWidget);
  });

  testWidgets('Home app bar offers a sign out option that ends the session', (
    tester,
  ) async {
    final controller = StreamController<UserPage>.broadcast();
    addTearDown(controller.close);

    final notifier = _createNotifier(_FakeHomeRepository(usersStream: controller.stream));
    addTearDown(notifier.dispose);

    final authRepo = _FakeAuthRepository(currentUser: const AuthUser(uid: 'uid-1'));
    final session = AuthSessionNotifier(
      getCurrentUserUseCase: GetCurrentUserUseCase(authRepo),
      watchAuthStateUseCase: WatchAuthStateUseCase(authRepo),
      signOutUseCase: SignOutUseCase(authRepo),
    );
    addTearDown(session.dispose);

    await tester.pumpWidget(
      _wrapHomePage(notifier, sessionNotifier: session),
    );
    controller.add(const UserPage(users: [], hasMore: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    expect(find.text('Sign out'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(authRepo.signOutCount, 1);
  });

  testWidgets('Sign out keeps the locally stored avatars', (tester) async {
    final tempDir = Directory.systemTemp.createTempSync('totalx_signout_');
    addTearDown(() => tempDir.deleteSync(recursive: true));
    final sourceImage = File('${tempDir.path}/picked.png')
      ..writeAsBytesSync(base64Decode(_onePixelPng));

    final storage = AvatarStorageService(
      appDocumentsDirectory: () async => tempDir,
    );

    // Real file I/O has to run outside the fake-async zone of the test body.
    late final String storedPath;
    await tester.runAsync(() async {
      storedPath = (await storage.persistAvatar(sourceImage.path, uid: 'uid-1'))!;
    });
    expect(File(storedPath).existsSync(), isTrue);

    final controller = StreamController<UserPage>.broadcast();
    addTearDown(controller.close);

    final notifier = _createNotifier(
      _FakeHomeRepository(usersStream: controller.stream),
    );
    addTearDown(notifier.dispose);

    final authRepo = _FakeAuthRepository(currentUser: const AuthUser(uid: 'uid-1'));
    final session = AuthSessionNotifier(
      getCurrentUserUseCase: GetCurrentUserUseCase(authRepo),
      watchAuthStateUseCase: WatchAuthStateUseCase(authRepo),
      signOutUseCase: SignOutUseCase(authRepo),
    );
    addTearDown(session.dispose);

    await tester.pumpWidget(
      _wrapHomePage(notifier, sessionNotifier: session),
    );
    controller.add(const UserPage(users: [], hasMore: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    // Only the remote session ends, the stored image stays on the device.
    expect(authRepo.signOutCount, 1);
    expect(File(storedPath).existsSync(), isTrue);
  });
}
