import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../apartments/data/models/apartment_model.dart';
import '../../../apartments/data/repos/apartment_repo.dart';
import '../../data/models/project_model.dart';
import '../../data/repos/project_repo.dart';

class ProjectDetailState extends Equatable {
  final ProjectModel? project;
  final List<ProjectModel> allProjects;
  final List<ApartmentModel> apartments;
  final bool isLoading;

  const ProjectDetailState({
    this.project,
    this.allProjects = const [],
    this.apartments = const [],
    this.isLoading = false,
  });

  int get avgProgress => apartments.isEmpty
      ? 0
      : apartments.fold<int>(0, (s, a) => s + a.progress) ~/ apartments.length;

  @override
  List<Object?> get props => [project?.id, apartments.length, isLoading];
}

class ProjectDetailCubit extends Cubit<ProjectDetailState> {
  final ProjectRepo _projectRepo;
  final ApartmentRepo _apartmentRepo;
  final String projectId;

  ProjectDetailCubit(this._projectRepo, this._apartmentRepo, this.projectId)
      : super(const ProjectDetailState());

  Future<void> load() async {
    emit(const ProjectDetailState(isLoading: true));
    final results = await Future.wait([
      _projectRepo.getAll(),
      _apartmentRepo.getByProjectId(projectId),
    ]);
    final allProjects = results[0] as List<ProjectModel>;
    final project = allProjects.where((p) => p.id == projectId).firstOrNull;
    emit(ProjectDetailState(
      project: project,
      allProjects: allProjects,
      apartments: results[1] as List<ApartmentModel>,
    ));
  }
}
