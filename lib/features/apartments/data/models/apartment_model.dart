import 'package:cloud_firestore/cloud_firestore.dart';

class ApartmentModel {
  final String id;
  final String unitNumber;
  final int? floor;
  final String projectId;
  final String apartmentType;
  final double? totalArea;
  final String? ownerName;
  final String? ownerEmail;
  final String? ownerPhone;
  final String status;
  final int progress;
  final DateTime? estimatedCompletionDate;
  final DateTime? createdDate;

  const ApartmentModel({
    required this.id,
    required this.unitNumber,
    this.floor,
    required this.projectId,
    this.apartmentType = '1br',
    this.totalArea,
    this.ownerName,
    this.ownerEmail,
    this.ownerPhone,
    this.status = 'not_started',
    this.progress = 0,
    this.estimatedCompletionDate,
    this.createdDate,
  });

  factory ApartmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ApartmentModel(
      id: doc.id,
      unitNumber: data['unit_number'] as String? ?? '',
      floor: data['floor'] as int?,
      projectId: data['project_id'] as String? ?? '',
      apartmentType: data['apartment_type'] as String? ?? '1br',
      totalArea: (data['total_area'] as num?)?.toDouble(),
      ownerName: data['owner_name'] as String?,
      ownerEmail: data['owner_email'] as String?,
      ownerPhone: data['owner_phone'] as String?,
      status: data['status'] as String? ?? 'not_started',
      progress: data['progress'] as int? ?? 0,
      estimatedCompletionDate:
          (data['estimated_completion_date'] as Timestamp?)?.toDate(),
      createdDate: (data['created_date'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toJson() => {
        'unit_number': unitNumber,
        'floor': floor,
        'project_id': projectId,
        'apartment_type': apartmentType,
        'total_area': totalArea,
        'owner_name': ownerName,
        'owner_email': ownerEmail,
        'owner_phone': ownerPhone,
        'status': status,
        'progress': progress,
        'estimated_completion_date': estimatedCompletionDate != null
            ? Timestamp.fromDate(estimatedCompletionDate!)
            : null,
      };

  ApartmentModel copyWith({
    String? unitNumber,
    int? floor,
    String? projectId,
    String? apartmentType,
    double? totalArea,
    String? ownerName,
    String? ownerEmail,
    String? ownerPhone,
    String? status,
    int? progress,
    DateTime? estimatedCompletionDate,
  }) =>
      ApartmentModel(
        id: id,
        unitNumber: unitNumber ?? this.unitNumber,
        floor: floor ?? this.floor,
        projectId: projectId ?? this.projectId,
        apartmentType: apartmentType ?? this.apartmentType,
        totalArea: totalArea ?? this.totalArea,
        ownerName: ownerName ?? this.ownerName,
        ownerEmail: ownerEmail ?? this.ownerEmail,
        ownerPhone: ownerPhone ?? this.ownerPhone,
        status: status ?? this.status,
        progress: progress ?? this.progress,
        estimatedCompletionDate:
            estimatedCompletionDate ?? this.estimatedCompletionDate,
        createdDate: createdDate,
      );
}
