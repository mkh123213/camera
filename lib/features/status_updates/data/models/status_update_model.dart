import 'package:cloud_firestore/cloud_firestore.dart';

class StatusUpdateModel {
  final String id;
  final String title;
  final String? description;
  final String stage;
  final String apartmentId;
  final String? projectId;
  final String? postedBy;
  final String? postedByName;
  final String approvalStatus;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final List<String> mediaUrls;
  final DateTime? createdDate;

  const StatusUpdateModel({
    required this.id,
    required this.title,
    this.description,
    this.stage = 'foundation',
    required this.apartmentId,
    this.projectId,
    this.postedBy,
    this.postedByName,
    this.approvalStatus = 'pending',
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    this.mediaUrls = const [],
    this.createdDate,
  });

  factory StatusUpdateModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return StatusUpdateModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String?,
      stage: data['stage'] as String? ?? 'foundation',
      apartmentId: data['apartment_id'] as String? ?? '',
      projectId: data['project_id'] as String?,
      postedBy: data['posted_by'] as String?,
      postedByName: data['posted_by_name'] as String?,
      approvalStatus: data['approval_status'] as String? ?? 'pending',
      approvedBy: data['approved_by'] as String?,
      approvedAt: (data['approved_at'] as Timestamp?)?.toDate(),
      rejectionReason: data['rejection_reason'] as String?,
      mediaUrls: List<String>.from(data['media_urls'] ?? []),
      createdDate: (data['created_date'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'stage': stage,
        'apartment_id': apartmentId,
        'project_id': projectId,
        'posted_by': postedBy,
        'posted_by_name': postedByName,
        'approval_status': approvalStatus,
        'approved_by': approvedBy,
        'approved_at':
            approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
        'rejection_reason': rejectionReason,
        'media_urls': mediaUrls,
      };
}
