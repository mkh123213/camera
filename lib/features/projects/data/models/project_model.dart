import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectModel {
  final String id;
  final String name;
  final String? description;
  final String? locationAddress;
  final String? locationCity;
  final String? locationCountry;
  final DateTime? startDate;
  final DateTime? estimatedEndDate;
  final String status;
  final double? budgetTotal;
  final String budgetCurrency;
  final String? coverImage;
  final DateTime? createdDate;

  const ProjectModel({
    required this.id,
    required this.name,
    this.description,
    this.locationAddress,
    this.locationCity,
    this.locationCountry,
    this.startDate,
    this.estimatedEndDate,
    this.status = 'planning',
    this.budgetTotal,
    this.budgetCurrency = 'SAR',
    this.coverImage,
    this.createdDate,
  });

  factory ProjectModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ProjectModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String?,
      locationAddress: data['location_address'] as String?,
      locationCity: data['location_city'] as String?,
      locationCountry: data['location_country'] as String?,
      startDate: (data['start_date'] as Timestamp?)?.toDate(),
      estimatedEndDate: (data['estimated_end_date'] as Timestamp?)?.toDate(),
      status: data['status'] as String? ?? 'planning',
      budgetTotal: (data['budget_total'] as num?)?.toDouble(),
      budgetCurrency: data['budget_currency'] as String? ?? 'SAR',
      coverImage: data['cover_image'] as String?,
      createdDate: (data['created_date'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'location_address': locationAddress,
        'location_city': locationCity,
        'location_country': locationCountry,
        'start_date': startDate != null ? Timestamp.fromDate(startDate!) : null,
        'estimated_end_date':
            estimatedEndDate != null ? Timestamp.fromDate(estimatedEndDate!) : null,
        'status': status,
        'budget_total': budgetTotal,
        'budget_currency': budgetCurrency,
        'cover_image': coverImage,
      };

  ProjectModel copyWith({
    String? name,
    String? description,
    String? locationAddress,
    String? locationCity,
    String? locationCountry,
    DateTime? startDate,
    DateTime? estimatedEndDate,
    String? status,
    double? budgetTotal,
    String? budgetCurrency,
    String? coverImage,
  }) =>
      ProjectModel(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        locationAddress: locationAddress ?? this.locationAddress,
        locationCity: locationCity ?? this.locationCity,
        locationCountry: locationCountry ?? this.locationCountry,
        startDate: startDate ?? this.startDate,
        estimatedEndDate: estimatedEndDate ?? this.estimatedEndDate,
        status: status ?? this.status,
        budgetTotal: budgetTotal ?? this.budgetTotal,
        budgetCurrency: budgetCurrency ?? this.budgetCurrency,
        coverImage: coverImage ?? this.coverImage,
        createdDate: createdDate,
      );
}
