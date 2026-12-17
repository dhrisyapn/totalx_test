import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:totalx_test/features/home/data/datasource/home_datasource_interface.dart';
import 'package:totalx_test/features/home/data/models/user_model.dart';
import 'package:totalx_test/features/home/domain/entities/user_exception.dart';

/// Firestore + local app-data storage implementation of [HomeDataSourceInterface].
class HomeDataSourceImpl implements HomeDataSourceInterface {
  HomeDataSourceImpl({
    this._firestore,
    this._firebaseAuth,
    Future<Directory> Function()? appDocumentsDirectory,
  }) : _appDocumentsDirectory =
           appDocumentsDirectory ?? getApplicationDocumentsDirectory;

  static const String _usersCollection = 'users';
  static const String _savedUsersCollection = 'saved_users';
  static const String _imagesFolder = 'user_images';

  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _firebaseAuth;
  final Future<Directory> Function() _appDocumentsDirectory;

  FirebaseFirestore _resolveFirestore() {
    if (_firestore != null) return _firestore;
    if (Firebase.apps.isEmpty) {
      throw const UserException('Firebase is not initialized.');
    }
    return FirebaseFirestore.instance;
  }

  FirebaseAuth _resolveAuth() {
    if (_firebaseAuth != null) return _firebaseAuth;
    if (Firebase.apps.isEmpty) {
      throw const UserException('Firebase is not initialized.');
    }
    return FirebaseAuth.instance;
  }

  String _requireAuthenticatedUid(FirebaseAuth auth) {
    final uid = auth.currentUser?.uid.trim();
    if (uid == null || uid.isEmpty) {
      throw const UserException('Please sign in to access your data.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _savedUsersRef(
    FirebaseFirestore db,
    String uid,
  ) {
    return db
        .collection(_usersCollection)
        .doc(uid)
        .collection(_savedUsersCollection);
  }

  @override
  Stream<List<UserModel>> watchUsers() {
    try {
      final db = _resolveFirestore();
      final auth = _resolveAuth();
      final initialUid = _requireAuthenticatedUid(auth);

      late final StreamController<List<UserModel>> controller;
      StreamSubscription<List<UserModel>>? usersSubscription;
      StreamSubscription<User?>? authSubscription;
      String? activeUid = initialUid;

      void subscribeToUsers(String uid) {
        usersSubscription?.cancel();
        usersSubscription = _watchUserCollection(db, uid).listen(
          (users) {
            if (!controller.isClosed) {
              controller.add(users);
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed) {
              controller.addError(error, stackTrace);
            }
          },
        );
      }

      controller = StreamController<List<UserModel>>(
        onListen: () {
          subscribeToUsers(initialUid);
          authSubscription = auth.authStateChanges().listen((user) {
            final nextUid = user?.uid.trim();
            if (nextUid == null || nextUid.isEmpty) {
              if (activeUid == null) return;
              activeUid = null;
              usersSubscription?.cancel();
              usersSubscription = null;
              if (!controller.isClosed) {
                controller.add(const <UserModel>[]);
              }
              return;
            }
            if (nextUid != activeUid) {
              activeUid = nextUid;
              subscribeToUsers(nextUid);
            }
          });
        },
        onCancel: () async {
          await usersSubscription?.cancel();
          await authSubscription?.cancel();
        },
      );

      return controller.stream;
    } on UserException catch (e) {
      return Stream.error(e);
    } on FirebaseException catch (e) {
      return Stream.error(
        UserException(
          e.message ?? 'Failed to load users (${e.code}).',
          code: e.code,
        ),
      );
    } catch (e) {
      return Stream.error(UserException('Failed to load users: $e'));
    }
  }

  Stream<List<UserModel>> _watchUserCollection(
    FirebaseFirestore db,
    String uid,
  ) {
    return _savedUsersRef(db, uid)
        .snapshots()
        .map((snapshot) {
          final users = snapshot.docs
              .map(UserModel.fromFirestore)
              .where((user) => user.ownerId == null || user.ownerId == uid)
              .toList();
          users.sort((a, b) {
            final aTime = a.createdAt;
            final bTime = b.createdAt;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime);
          });
          return users;
        })
        .handleError((Object error, StackTrace stackTrace) {
          if (error is UserException) throw error;
          if (error is FirebaseException) {
            throw UserException(
              error.message ?? 'Failed to load users (${error.code}).',
              code: error.code,
            );
          }
          throw UserException('Failed to load users: $error');
        });
  }

  @override
  Future<UserModel> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  }) async {
    try {
      final db = _resolveFirestore();
      final auth = _resolveAuth();
      final uid = _requireAuthenticatedUid(auth);
      final savedImagePath = await _copyImageToAppData(imagePath, uid: uid);

      final docRef = _savedUsersRef(db, uid).doc();
      final model = UserModel(
        id: docRef.id,
        ownerId: uid,
        name: name.trim(),
        age: age,
        phone: phone.trim(),
        imageUrl: savedImagePath,
      );

      await docRef.set(model.toFirestoreMap());

      return UserModel(
        id: model.id,
        ownerId: model.ownerId,
        name: model.name,
        age: model.age,
        phone: model.phone,
        imageUrl: model.imageUrl,
        createdAt: DateTime.now(),
      );
    } on UserException {
      rethrow;
    } on FirebaseException catch (e) {
      throw UserException(
        e.message ?? 'Failed to save user (${e.code}).',
        code: e.code,
      );
    } catch (e) {
      throw UserException('Failed to save user: $e');
    }
  }

  Future<String?> _copyImageToAppData(
    String? sourcePath, {
    required String uid,
  }) async {
    final trimmed = sourcePath?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (kIsWeb) return trimmed;

    final sourceFile = File(trimmed);
    if (!await sourceFile.exists()) {
      throw const UserException('Selected image file could not be found.');
    }

    final appDir = await _appDocumentsDirectory();
    final imagesDir = Directory(
      '${appDir.path}${Platform.pathSeparator}$_imagesFolder${Platform.pathSeparator}$uid',
    );
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final rawName = trimmed.split(RegExp(r'[/\\]')).last;
    final sanitizedName = rawName.isEmpty ? 'avatar.jpg' : rawName;
    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}_$sanitizedName';
    final destinationPath =
        '${imagesDir.path}${Platform.pathSeparator}$fileName';

    final copiedFile = await sourceFile.copy(destinationPath);
    return copiedFile.path;
  }
}
