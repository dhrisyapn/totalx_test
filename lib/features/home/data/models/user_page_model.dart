import 'package:totalx_test/features/home/data/models/user_model.dart';

/// Data-layer model describing one page of contacts.
class UserPageModel {
  const UserPageModel({required this.users, required this.hasMore});

  final List<UserModel> users;

  /// Whether more contacts are available on the server.
  final bool hasMore;
}
