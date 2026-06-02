import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../apartments/data/models/apartment_model.dart';
import '../../../apartments/data/repos/apartment_repo.dart';
import '../../../audit_log/data/models/audit_log_model.dart';
import '../../../audit_log/data/repos/audit_log_repo.dart';
import '../../data/models/project_model.dart';
import '../../data/repos/project_repo.dart';

class ProjectsState extends Equatable {
  final List<ProjectModel> projects;
  final List<ApartmentModel> apartments;
  final bool isLoading;
  final bool isSaving;
  final String? error;

  const ProjectsState({
    this.projects = const [],
    this.apartments = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.error,
  });

  int apartmentCountFor(String projectId) =>
      apartments.where((a) => a.projectId == projectId).length;

  int avgProgressFor(String projectId) {
    final apts = apartments.where((a) => a.projectId == projectId).toList();
    if (apts.isEmpty) return 0;
    return apts.fold<int>(0, (s, a) => s + a.progress) ~/ apts.length;
  }

  @override
  List<Object?> get props => [projects.length, apartments.length, isLoading, isSaving, error];
}

class ProjectsCubit extends Cubit<ProjectsState> {
  final ProjectRepo _projectRepo;
  final ApartmentRepo _apartmentRepo;
  final AuditLogRepo _auditLogRepo;

  ProjectsCubit(this._projectRepo, this._apartmentRepo, this._auditLogRepo)
      : super(const ProjectsState());

  Future<void> load() async {
    emit(const ProjectsState(isLoading: true));
    try {
      final results = await Future.wait([
        _projectRepo.getAll(),
        _apartmentRepo.getAll(),
      ]);
      emit(ProjectsState(
        projects: results[0] as List<ProjectModel>,
        apartments: results[1] as List<ApartmentModel>,
      ));
    } catch (e) {
      emit(ProjectsState(error: e.toString()));
    }
  }

  Future<void> save(ProjectModel project, {String? userEmail, String? userName}) async {
    emit(ProjectsState(
      projects: state.projects,
      apartments: state.apartments,
      isSaving: true,
    ));
    try {
      if (project.id.isEmpty) {
        await _projectRepo.create(project);
        await _auditLogRepo.create(AuditLogModel(
          id: '',
          actionType: 'project_created',
          userEmail: userEmail,
          userName: userName,
          entityType: 'Project',
          entityName: project.name,
          details: 'Project "${project.name}" created',
        ));
      } else {
        await _projectRepo.update(project.id, project.toJson());
      }
      await load();
    } catch (e) {
      emit(ProjectsState(
        projects: state.projects,
        apartments: state.apartments,
        error: e.toString(),
      ));
    }
  }

  Future<void> delete(String id) async {
    await _projectRepo.delete(id);
    await load();
  }
}
