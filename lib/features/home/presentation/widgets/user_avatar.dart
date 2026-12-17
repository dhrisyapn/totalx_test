import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Circular avatar that shows a contact photo without distorting it.
///
/// The photo is decoded at the size the avatar is drawn at while keeping the
/// original proportions, then cropped so it fills the circle.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.size,
    this.imagePath,
    this.fallback,
  });

  /// Diameter of the avatar in logical pixels.
  final double size;

  /// Local file path or remote URL of the avatar photo.
  final String? imagePath;

  /// Shown when there is no photo or the photo cannot be loaded.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final path = imagePath?.trim();
    final content = (path == null || path.isEmpty)
        ? _buildFallback()
        : _buildPhoto(context, path);

    return ClipOval(
      child: SizedBox(width: size, height: size, child: content),
    );
  }

  Widget _buildFallback() {
    final child = fallback;
    if (child == null) return const SizedBox.shrink();
    return SizedBox.expand(child: child);
  }

  Widget _buildPhoto(BuildContext context, String path) {
    // Only the width is handed to the decoder, so the bitmap keeps the aspect
    // ratio of the photo. Passing both sides squashes it into a square.
    final decodeSize = (size * MediaQuery.devicePixelRatioOf(context)).round();

    final isNetwork =
        path.startsWith('http://') || path.startsWith('https://');
    if (isNetwork || kIsWeb) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        cacheWidth: decodeSize,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    }

    return Image.file(
      File(path),
      fit: BoxFit.cover,
      cacheWidth: decodeSize,
      errorBuilder: (_, _, _) => _buildFallback(),
    );
  }
}
