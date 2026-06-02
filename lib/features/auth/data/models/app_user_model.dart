import 'package:cloud_firestore/cloud_firestore.dart';

class AppUserModel {
  final String id;
  final String email;
  final String? fullName;
  final String role;
  final String? photoUrl;
  final DateTime? createdDate;

  const AppUserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.role = 'admin',
    this.photoUrl,
    this.createdDate,
  });

  factory AppUserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AppUserModel(
      id: doc.id,
      email: data['email'] as String? ?? '',
      fullName: data['full_name'] as String?,
      role: data['role'] as String? ?? 'admin',
      photoUrl: data['photo_url'] as String?,
      createdDate: (data['created_date'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email,
        'full_name': fullName,
        'role': role,
        'photo_url': photoUrl,
      };

  String get displayInitial =>
      (fullName?.isNotEmpty == true ? fullName! : email)[0].toUpperCase();

  AppUserModel copyWith({
    String? fullName,
    String? role,
    String? photoUrl,
  }) =>
      AppUserModel(
        id: id,
        email: email,
        fullName: fullName ?? this.fullName,
        role: role ?? this.role,
        photoUrl: photoUrl ?? this.photoUrl,
        createdDate: createdDate,
      );
}
