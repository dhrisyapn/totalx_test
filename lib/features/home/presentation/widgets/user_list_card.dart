import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/home/presentation/widgets/user_avatar.dart';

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
      child: Icon(Icons.person, size: 32, color: AppTheme.homeAvatarIconColor),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    return UserAvatar(
      size: AppTheme.homeAvatarSize,
      imagePath: imageUrl,
      fallback: _buildFallbackAvatar(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppTheme.homeCardHeight),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
          _buildAvatar(context),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: AppTheme.homeUserNameStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text('Age: $age', style: AppTheme.homeUserAgeStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
