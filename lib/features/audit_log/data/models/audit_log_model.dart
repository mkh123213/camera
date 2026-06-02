import 'package:cloud_firestore/cloud_firestore.dart';

class AuditLogModel {
  final String id;
  final String actionType;
  final String? userEmail;
  final String? userName;
  final String? entityType;
  final String? entityName;
  final String? details;
  final DateTime? createdDate;

  const AuditLogModel({
    required this.id,
    required this.actionType,
    this.userEmail,
    this.userName,
    this.entityType,
    this.entityName,
    this.details,
    this.createdDate,
  });

  factory AuditLogModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AuditLogModel(
      id: doc.id,
      actionType: data['action_type'] as String? ?? '',
      userEmail: data['user_email'] as String?,
      userName: data['user_name'] as String?,
      entityType: data['entity_type'] as String?,
      entityName: data['entity_name'] as String?,
      details: data['details'] as String?,
      createdDate: (data['created_date'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toJson() => {
        'action_type': actionType,
        'user_email': userEmail,
        'user_name': userName,
        'entity_type': entityType,
        'entity_name': entityName,
        'details': details,
      };
}
