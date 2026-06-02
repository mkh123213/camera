import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../audit_log/data/models/audit_log_model.dart';
import '../../../audit_log/data/repos/audit_log_repo.dart';
import '../../../projects/data/models/project_model.dart';
import '../../../projects/data/repos/project_repo.dart';
import '../../../status_updates/data/models/status_update_model.dart';
import '../../../status_updates/data/repos/status_update_repo.dart';
import '../../data/models/apartment_model.dart';
import '../../data/repos/apartment_repo.dart';

class ApartmentDetailState extends Equatable {
  final ApartmentModel? apartment;
  final ProjectModel? project;
  final List<ProjectModel> allProjects;
  final List<StatusUpdateModel> updates;
  final bool isLoading;
  final bool isSaving;

  const ApartmentDetailState({
    this.apartment,
    this.project,
    this.allProjects = const [],
    this.updates = const [],
    this.isLoading = false,
    this.isSaving = false,
  });

  @override
  List<Object?> get props =>
      [apartment?.id, updates.length, isLoading, isSaving];
}

class ApartmentDetailCubit extends Cubit<ApartmentDetailState> {
  final ApartmentRepo _apartmentRepo;
  final ProjectRepo _projectRepo;
  final StatusUpdateRepo _statusUpdateRepo;
  final AuditLogRepo _auditLogRepo;
  final String apartmentId;

  ApartmentDetailCubit(
    this._apartmentRepo,
    this._projectRepo,
    this._statusUpdateRepo,
    this._auditLogRepo,
    this.apartmentId,
  ) : super(const ApartmentDetailState());

  Future<void> load() async {
    emit(const ApartmentDetailState(isLoading: true));
    final results = await Future.wait([
      _apartmentRepo.getById(apartmentId),
      _statusUpdateRepo.getByApartmentId(apartmentId),
      _projectRepo.getAll(),
    ]);
    final apt = results[0] as ApartmentModel?;
    final allProjects = results[2] as List<ProjectModel>;
    emit(ApartmentDetailState(
      apartment: apt,
      project: apt != null
          ? allProjects.where((p) => p.id == apt.projectId).firstOrNull
          : null,
      allProjects: allProjects,
      updates: results[1] as List<StatusUpdateModel>,
    ));
  }

  Future<void> postUpdate(StatusUpdateModel update) async {
    emit(ApartmentDetailState(
      apartment: state.apartment,
      project: state.project,
      allProjects: state.allProjects,
      updates: state.updates,
      isSaving: true,
    ));
    await _statusUpdateRepo.create(update);
    await _auditLogRepo.create(AuditLogModel(
      id: '',
      actionType: 'status_update_posted',
      userEmail: update.postedBy,
      userName: update.postedByName,
      entityType: 'StatusUpdate',
      entityName: update.title,
      details: 'Update posted for unit ${state.apartment?.unitNumber}',
    ));
    await load();
  }

  Future<void> approveUpdate(StatusUpdateModel u, String userEmail, String userName) async {
    await _statusUpdateRepo.update(u.id, {
      'approval_status': 'approved',
      'approved_by': userEmail,
      'approved_at': Timestamp.now(),
    });
    await _auditLogRepo.create(AuditLogModel(
      id: '',
      actionType: 'status_update_approved',
      userEmail: userEmail,
      userName: userName,
      entityType: 'StatusUpdate',
      entityName: u.title,
      details: 'Update approved for unit ${state.apartment?.unitNumber}',
    ));
    await load();
  }

  Future<void> rejectUpdate(
      StatusUpdateModel u, String userEmail, String userName, String? reason) async {
    await _statusUpdateRepo.update(u.id, {
      'approval_status': 'rejected',
      'approved_by': userEmail,
      'approved_at': Timestamp.now(),
      'rejection_reason': reason ?? '',
    });
    await _auditLogRepo.create(AuditLogModel(
      id: '',
      actionType: 'status_update_rejected',
      userEmail: userEmail,
      userName: userName,
      entityType: 'StatusUpdate',
      entityName: u.title,
    ));
    await load();
  }

  Future<void> saveApartment(ApartmentModel apt) async {
    if (apt.id.isEmpty) {
      await _apartmentRepo.create(apt);
    } else {
      await _apartmentRepo.update(apt.id, apt.toJson());
    }
    await load();
  }
}
