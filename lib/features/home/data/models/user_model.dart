import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:totalx_test/features/home/domain/entities/user_entity.dart';

/// Data-layer model representing a contact document stored in Firestore.
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.age,
    required this.phone,
    this.imageUrl,
    this.createdAt,
    this.ownerId,
  });

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return UserModel.fromMap(doc.id, data);
  }

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    final rawAge = map['age'];
    final parsedAge = rawAge is int
        ? rawAge
        : rawAge is num
        ? rawAge.toInt()
        : int.tryParse(rawAge?.toString() ?? '') ?? 0;

    final rawCreatedAt = map['createdAt'];
    final createdAt = rawCreatedAt is Timestamp
        ? rawCreatedAt.toDate()
        : rawCreatedAt is DateTime
        ? rawCreatedAt
        : null;

    final rawImageUrl = (map['imageUrl'] as String?)?.trim();
    final rawOwnerId = (map['ownerId'] as String?)?.trim();

    return UserModel(
      id: id,
      name: (map['name'] as String?)?.trim() ?? '',
      age: parsedAge,
      phone: ((map['phone'] ?? map['contactNumber']) as String?)?.trim() ?? '',
      imageUrl: (rawImageUrl == null || rawImageUrl.isEmpty)
          ? null
          : rawImageUrl,
      createdAt: createdAt,
      ownerId: (rawOwnerId == null || rawOwnerId.isEmpty) ? null : rawOwnerId,
    );
  }

  final String id;
  final String name;
  final int age;
  final String phone;
  final String? imageUrl;
  final DateTime? createdAt;
  final String? ownerId;

  /// Converts this wire model into the domain [UserEntity] entity.
  UserEntity toEntity() {
    return UserEntity(
      id: id,
      name: name,
      age: age,
      phone: phone,
      imageUrl: imageUrl,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      if (ownerId != null && ownerId!.isNotEmpty) 'ownerId': ownerId,
      'name': name,
      'age': age,
      'phone': phone,
      'imageUrl': imageUrl ?? '',
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
