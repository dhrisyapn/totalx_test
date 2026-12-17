import 'package:totalx_test/features/home/domain/entities/user_entity.dart';

/// Domain entity describing one page of contacts.
class UserPage {
  const UserPage({required this.users, required this.hasMore});

  final List<UserEntity> users;

  /// Whether more contacts are available on the server.
  final bool hasMore;
}
