import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Card displaying a user's circular avatar, name, and age.
class UserListCard extends StatelessWidget {
  const UserListCard({
    super.key,
    required this.name,
    required this.age,
  });

  final String name;
  final int age;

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
          const CircleAvatar(
            radius: AppTheme.homeAvatarSize / 2,
            backgroundColor: AppTheme.homeAvatarBackground,
            child: Icon(
              Icons.person,
              size: 32,
              color: AppTheme.homeAvatarIconColor,
            ),
          ),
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
