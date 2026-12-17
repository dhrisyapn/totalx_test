import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:totalx_test/features/home/domain/entities/user_exception.dart';

/// Owns the on-device copies of contact avatars.
///
/// The copies live under the app documents directory, namespaced per user so
/// that each account keeps its own images. They are kept across sign-outs and
/// are only replaced by a newer pick for the same user.
class AvatarStorageService {
  AvatarStorageService({Future<Directory> Function()? appDocumentsDirectory})
    : _appDocumentsDirectory =
          appDocumentsDirectory ?? getApplicationDocumentsDirectory;

  static const String imagesFolder = 'user_images';

  final Future<Directory> Function() _appDocumentsDirectory;

  /// Copies [sourcePath] into the user-scoped avatar folder and returns the
  /// stored path, or `null` when no image was picked.
  Future<String?> persistAvatar(String? sourcePath, {required String uid}) async {
    final trimmed = sourcePath?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (kIsWeb) return trimmed;

    final sourceFile = File(trimmed);
    if (!await sourceFile.exists()) {
      throw const UserException('Selected image file could not be found.');
    }

    final imagesDir = await _userImagesDir(uid);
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

  Future<Directory> _userImagesDir(String uid) async {
    final appDir = await _appDocumentsDirectory();
    return Directory(
      '${appDir.path}${Platform.pathSeparator}$imagesFolder${Platform.pathSeparator}$uid',
    );
  }
}
