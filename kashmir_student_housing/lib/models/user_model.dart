import 'dart:convert';

enum UserRole { student, owner, admin }

enum OwnerVerificationStatus { notSubmitted, pending, approved, rejected }

class UserModel {
  final String id;
  final String phone;
  final String? name;
  final String? email;
  final UserRole role;
  final String? universityId;
  final bool verified;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.phone,
    required this.role,
    required this.verified,
    required this.createdAt,
    required this.updatedAt,
    this.name,
    this.email,
    this.universityId,
    this.profileImageUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      phone: json['phone'] as String,
      role: _toUserRole(json['role'] as String? ?? 'student'),
      verified: json['verified'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      name: json['name'] as String?,
      email: json['email'] as String?,
      universityId: json['university_id'] as String?,
      profileImageUrl: json['profile_image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'name': name,
      'email': email,
      'role': role.name,
      'university_id': universityId,
      'verified': verified,
      'profile_image_url': profileImageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    UserRole? role,
    String? universityId,
    bool? verified,
    String? profileImageUrl,
  }) {
    return UserModel(
      id: id,
      phone: phone,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      universityId: universityId ?? this.universityId,
      verified: verified ?? this.verified,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  static UserRole _toUserRole(String value) {
    return UserRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UserRole.student,
    );
  }

  @override
  String toString() => jsonEncode(toJson());
}

class OwnerVerification {
  final String userId;
  final String? idDocUrl;
  final OwnerVerificationStatus status;
  final String? reviewNote;

  const OwnerVerification({
    required this.userId,
    required this.status,
    this.idDocUrl,
    this.reviewNote,
  });

  factory OwnerVerification.fromJson(Map<String, dynamic> json) {
    return OwnerVerification(
      userId: json['user_id'] as String,
      status: OwnerVerificationStatus.values.firstWhere(
        (s) => s.name == (json['status'] as String? ?? 'notSubmitted'),
        orElse: () => OwnerVerificationStatus.notSubmitted,
      ),
      idDocUrl: json['id_doc_url'] as String?,
      reviewNote: json['review_note'] as String?,
    );
  }
}
