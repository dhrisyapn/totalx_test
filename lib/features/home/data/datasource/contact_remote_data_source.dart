import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:totalx_test/features/home/data/models/user_model.dart';
import 'package:totalx_test/features/home/data/models/user_page_model.dart';
import 'package:totalx_test/features/home/domain/entities/user_exception.dart';

/// Firestore-only gateway for the saved contacts collection.
///
/// Owns the server-side ordering, the page size and the pagination cursor so
/// that no caller has to know how the collection is laid out.
class ContactRemoteDataSource {
  ContactRemoteDataSource({
    this._firestore,
    this._firebaseAuth,
    this.pageSize = defaultPageSize,
  });

  static const int defaultPageSize = 50;

  static const String usersCollection = 'users';
  static const String savedUsersCollection = 'saved_users';

  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _firebaseAuth;
  final int pageSize;

  DocumentSnapshot<Map<String, dynamic>>? _cursor;
  String? _cursorUid;

  FirebaseFirestore _resolveFirestore() {
    final firestore = _firestore;
    if (firestore != null) return firestore;
    if (Firebase.apps.isEmpty) {
      throw const UserException('Firebase is not initialized.');
    }
    return FirebaseFirestore.instance;
  }

  FirebaseAuth _resolveAuth() {
    final auth = _firebaseAuth;
    if (auth != null) return auth;
    if (Firebase.apps.isEmpty) {
      throw const UserException('Firebase is not initialized.');
    }
    return FirebaseAuth.instance;
  }

  /// Returns the uid of the signed-in user, or throws when signed out.
  String requireAuthenticatedUid() {
    final uid = _resolveAuth().currentUser?.uid.trim();
    if (uid == null || uid.isEmpty) {
      throw const UserException('Please sign in to access your data.');
    }
    return uid;
  }

  /// Emits the signed-in user whenever the Firebase session changes.
  Stream<User?> authStateChanges() => _resolveAuth().authStateChanges();

  CollectionReference<Map<String, dynamic>> savedUsersRef(
    FirebaseFirestore db,
    String uid,
  ) {
    return db
        .collection(usersCollection)
        .doc(uid)
        .collection(savedUsersCollection);
  }

  Query<Map<String, dynamic>> _orderedQuery(FirebaseFirestore db, String uid) {
    return savedUsersRef(db, uid).orderBy('createdAt', descending: true);
  }

  /// Streams the first page of contacts for [uid], newest first.
  Stream<UserPageModel> watchFirstPage(String uid) {
    _resetCursor(uid);
    final db = _resolveFirestore();
    return _orderedQuery(db, uid)
        .limit(pageSize)
        .snapshots()
        .map((snapshot) {
          // The cursor follows the last document of the first page, so the
          // next page starts right after it.
          if (snapshot.docs.isNotEmpty) {
            _cursor = snapshot.docs.last;
            _cursorUid = uid;
          }
          return _toPageModel(snapshot.docs, uid);
        })
        .handleError((Object error, StackTrace stackTrace) {
          if (error is UserException) throw error;
          if (error is FirebaseException) {
            throw UserException(
              error.message ?? 'Failed to load contacts.',
              code: error.code,
            );
          }
          throw const UserException('Failed to load contacts. Please try again.');
        });
  }

  /// Fetches the page that follows the current cursor.
  Future<UserPageModel> fetchNextPage(String uid) async {
    final db = _resolveFirestore();
    final base = _orderedQuery(db, uid).limit(pageSize + 1);
    final cursor = _cursorUid == uid ? _cursor : null;
    final snapshot = await (cursor == null
        ? base.get()
        : base.startAfterDocument(cursor).get());

    final docs = snapshot.docs;
    final hasMore = docs.length > pageSize;
    final page = hasMore ? docs.sublist(0, pageSize) : docs;

    if (page.isNotEmpty) {
      _cursor = page.last;
      _cursorUid = uid;
    }

    return _toPageModel(page, uid, hasMore: hasMore);
  }

  /// Creates a contact document for [uid] and returns the stored model.
  Future<UserModel> createUser({
    required String uid,
    required String name,
    required int age,
    required String phone,
    String? imageUrl,
  }) async {
    final db = _resolveFirestore();
    final docRef = savedUsersRef(db, uid).doc();
    final model = UserModel(
      id: docRef.id,
      ownerId: uid,
      name: name.trim(),
      age: age,
      phone: phone.trim(),
      imageUrl: imageUrl,
    );
    await docRef.set(model.toFirestoreMap());
    return model;
  }

  void _resetCursor(String uid) {
    if (_cursorUid == uid) return;
    _cursor = null;
    _cursorUid = uid;
  }

  UserPageModel _toPageModel(
    List<DocumentSnapshot<Map<String, dynamic>>> docs,
    String uid, {
    bool? hasMore,
  }) {
    final users = docs
        .map(UserModel.fromFirestore)
        .where((user) => user.ownerId == null || user.ownerId == uid)
        .toList();

    return UserPageModel(
      users: users,
      hasMore: hasMore ?? docs.length >= pageSize,
    );
  }
}
