import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:totalx_test/features/home/domain/entities/user_entity.dart';

/// Data-layer model mapping Firestore user documents to [UserEntity].
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.age,
    required super.phone,
    super.imageUrl,
    super.createdAt,
    this.ownerId,
  });

  final String? ownerId;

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
