/// Domain exception representing a user-facing home/user operation failure.
class UserException implements Exception {
  const UserException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}
