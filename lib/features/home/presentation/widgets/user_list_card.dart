import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Card displaying a user's circular avatar, name, and age.
class UserListCard extends StatelessWidget {
  const UserListCard({
    super.key,
    required this.name,
    required this.age,
    this.imageUrl,
  });

  final String name;
  final int age;
  final String? imageUrl;

  Widget _buildFallbackAvatar() {
    return const CircleAvatar(
      radius: AppTheme.homeAvatarSize / 2,
      backgroundColor: AppTheme.homeAvatarBackground,
      child: Icon(
        Icons.person,
        size: 32,
        color: AppTheme.homeAvatarIconColor,
      ),
    );
  }

  Widget _buildAvatar() {
    final path = imageUrl?.trim();
    if (path == null || path.isEmpty) {
      return _buildFallbackAvatar();
    }

    final isNetwork = path.startsWith('http://') || path.startsWith('https://');
    if (isNetwork || kIsWeb) {
      return ClipOval(
        child: Image.network(
          path,
          width: AppTheme.homeAvatarSize,
          height: AppTheme.homeAvatarSize,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildFallbackAvatar(),
        ),
      );
    }

    final file = File(path);
    if (!file.existsSync()) {
      return _buildFallbackAvatar();
    }

    return ClipOval(
      child: Image.file(
        file,
        width: AppTheme.homeAvatarSize,
        height: AppTheme.homeAvatarSize,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallbackAvatar(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppTheme.homeCardHeight,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.homeCardBackground,
        borderRadius: BorderRadius.circular(AppTheme.homeCardRadius),
        boxShadow: const [
          BoxShadow(
            color: AppTheme.homeCardShadow,
            blurRadius: 4,
            offset: Offset.zero,
          ),
        ],
      ),
      child: Row(
        children: [
          _buildAvatar(),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTheme.homeUserNameStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  'Age: $age',
                  style: AppTheme.homeUserAgeStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
