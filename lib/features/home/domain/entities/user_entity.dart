/// Domain entity representing a user stored in Firestore.
class UserEntity {
  const UserEntity({
    required this.id,
    required this.name,
    required this.age,
    required this.phone,
    this.imageUrl,
    this.createdAt,
  });

  final String id;
  final String name;
  final int age;
  final String phone;
  final String? imageUrl;
  final DateTime? createdAt;
}
