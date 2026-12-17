import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Circular user avatar picker showing a silhouette or selected image with a camera overlay.
class AddUserAvatarPicker extends StatelessWidget {
  const AddUserAvatarPicker({
    super.key,
    required this.onTap,
    this.imagePath,
  });

  final VoidCallback onTap;
  final String? imagePath;

  Widget _buildImageContent() {
    final path = imagePath;
    if (path != null && path.isNotEmpty) {
      if (kIsWeb) {
        return Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              const CustomPaint(painter: _AvatarSilhouettePainter()),
        );
      }
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              const CustomPaint(painter: _AvatarSilhouettePainter()),
        );
      }
    }
    return const CustomPaint(painter: _AvatarSilhouettePainter());
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Ink(
          width: AppTheme.addUserAvatarSize,
          height: AppTheme.addUserAvatarSize,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.addUserAvatarTop,
                AppTheme.addUserAvatarBottom,
              ],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: _buildImageContent()),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: AppTheme.addUserAvatarOverlayHeight,
                child: Container(
                  color: AppTheme.addUserAvatarOverlay,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarSilhouettePainter extends CustomPainter {
  const _AvatarSilhouettePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final headPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.92),
          Colors.white.withValues(alpha: 0.78),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.92),
          Colors.white.withValues(alpha: 0.12),
        ],
      ).createShader(
        Rect.fromLTWH(0, size.height * 0.45, size.width, size.height * 0.52),
      );

    final centerX = size.width / 2;
    canvas.drawCircle(
      Offset(centerX, size.height * 0.34),
      size.width * 0.165,
      headPaint,
    );

    final bodyRect = Rect.fromCenter(
      center: Offset(centerX, size.height * 0.80),
      width: size.width * 0.62,
      height: size.height * 0.52,
    );
    canvas.drawOval(bodyRect, bodyPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
