import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:totalx_test/features/home/data/datasource/avatar_storage_service.dart';
import 'package:totalx_test/features/home/data/datasource/contact_remote_data_source.dart';
import 'package:totalx_test/features/home/data/datasource/home_datasource_interface.dart';
import 'package:totalx_test/features/home/data/models/user_model.dart';
import 'package:totalx_test/features/home/data/models/user_page_model.dart';
import 'package:totalx_test/features/home/domain/entities/user_exception.dart';

/// Coordinates the remote contact store and the local avatar cache.
class HomeDataSourceImpl implements HomeDataSourceInterface {
  HomeDataSourceImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
    ContactRemoteDataSource? remote,
    AvatarStorageService? avatars,
  }) : _remote =
           remote ??
           ContactRemoteDataSource(
             firestore: firestore,
             firebaseAuth: firebaseAuth,
           ),
       _avatars = avatars ?? AvatarStorageService();

  final ContactRemoteDataSource _remote;
  final AvatarStorageService _avatars;

  @override
  Stream<UserPageModel> watchUsers() {
    try {
      final initialUid = _remote.requireAuthenticatedUid();

      return Stream<UserPageModel>.multi((multi) {
        StreamSubscription<UserPageModel>? usersSubscription;
        StreamSubscription<User?>? authSubscription;
        String? activeUid = initialUid;

        void subscribeToUsers(String uid) {
          unawaited(usersSubscription?.cancel());
          usersSubscription = _remote.watchFirstPage(uid).listen(
            (page) => multi.add(page),
            onError: (Object error, StackTrace stackTrace) =>
                multi.addError(error, stackTrace),
          );
        }

        subscribeToUsers(initialUid);

        authSubscription = _remote.authStateChanges().listen((user) {
          final nextUid = user?.uid.trim();
          if (nextUid == null || nextUid.isEmpty) {
            if (activeUid == null) return;
            activeUid = null;
            unawaited(usersSubscription?.cancel());
            usersSubscription = null;
            multi.add(const UserPageModel(users: [], hasMore: false));
            return;
          }
          if (nextUid != activeUid) {
            activeUid = nextUid;
            subscribeToUsers(nextUid);
          }
        });

        multi.onCancel = () async {
          await usersSubscription?.cancel();
          await authSubscription?.cancel();
        };
      });
    } on UserException catch (e) {
      return Stream<UserPageModel>.error(e);
    } on FirebaseException catch (e) {
      return Stream<UserPageModel>.error(
        UserException(
          e.message ?? 'Failed to load contacts.',
          code: e.code,
        ),
      );
    } catch (_) {
      return Stream<UserPageModel>.error(
        const UserException('Failed to load contacts. Please try again.'),
      );
    }
  }

  @override
  Future<UserPageModel> loadMoreUsers() async {
    try {
      final uid = _remote.requireAuthenticatedUid();
      return await _remote.fetchNextPage(uid);
    } on UserException {
      rethrow;
    } on FirebaseException catch (e) {
      throw UserException(
        e.message ?? 'Failed to load more contacts.',
        code: e.code,
      );
    } catch (_) {
      throw const UserException(
        'Failed to load more contacts. Please try again.',
      );
    }
  }

  @override
  Future<UserModel> addUser({
    required String name,
    required int age,
    required String phone,
    String? imagePath,
  }) async {
    try {
      final uid = _remote.requireAuthenticatedUid();
      final savedImagePath = await _avatars.persistAvatar(imagePath, uid: uid);
      return await _remote.createUser(
        uid: uid,
        name: name,
        age: age,
        phone: phone,
        imageUrl: savedImagePath,
      );
    } on UserException {
      rethrow;
    } on FirebaseException catch (e) {
      throw UserException(
        e.message ?? 'Failed to save contact.',
        code: e.code,
      );
    } catch (_) {
      throw const UserException('Failed to save contact. Please try again.');
    }
  }
}
