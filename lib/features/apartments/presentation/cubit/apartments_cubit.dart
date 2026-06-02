import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../projects/data/models/project_model.dart';
import '../../../projects/data/repos/project_repo.dart';
import '../../data/models/apartment_model.dart';
import '../../data/repos/apartment_repo.dart';

class ApartmentsState extends Equatable {
  final List<ApartmentModel> apartments;
  final List<ProjectModel> projects;
  final String search;
  final String filterProject;
  final String filterStatus;
  final bool isLoading;

  const ApartmentsState({
    this.apartments = const [],
    this.projects = const [],
    this.search = '',
    this.filterProject = 'all',
    this.filterStatus = 'all',
    this.isLoading = false,
  });

  List<ApartmentModel> get filtered => apartments.where((a) {
        final matchSearch = search.isEmpty ||
            a.unitNumber.toLowerCase().contains(search.toLowerCase()) ||
            (a.ownerName?.toLowerCase().contains(search.toLowerCase()) ?? false);
        final matchProject =
            filterProject == 'all' || a.projectId == filterProject;
        final matchStatus = filterStatus == 'all' || a.status == filterStatus;
        return matchSearch && matchProject && matchStatus;
      }).toList();

  String projectName(String projectId) =>
      projects.where((p) => p.id == projectId).firstOrNull?.name ?? '';

  @override
  List<Object?> get props =>
      [apartments.length, projects.length, search, filterProject, filterStatus, isLoading];
}

class ApartmentsCubit extends Cubit<ApartmentsState> {
  final ApartmentRepo _apartmentRepo;
  final ProjectRepo _projectRepo;

  ApartmentsCubit(this._apartmentRepo, this._projectRepo)
      : super(const ApartmentsState());

  Future<void> load() async {
    emit(ApartmentsState(
      search: state.search,
      filterProject: state.filterProject,
      filterStatus: state.filterStatus,
      isLoading: true,
    ));
    final results = await Future.wait([
      _apartmentRepo.getAll(),
      _projectRepo.getAll(),
    ]);
    emit(ApartmentsState(
      apartments: results[0] as List<ApartmentModel>,
      projects: results[1] as List<ProjectModel>,
      search: state.search,
      filterProject: state.filterProject,
      filterStatus: state.filterStatus,
    ));
  }

  void setSearch(String value) =>
      emit(ApartmentsState(
        apartments: state.apartments,
        projects: state.projects,
        search: value,
        filterProject: state.filterProject,
        filterStatus: state.filterStatus,
      ));

  void setFilterProject(String value) =>
      emit(ApartmentsState(
        apartments: state.apartments,
        projects: state.projects,
        search: state.search,
        filterProject: value,
        filterStatus: state.filterStatus,
      ));

  void setFilterStatus(String value) =>
      emit(ApartmentsState(
        apartments: state.apartments,
        projects: state.projects,
        search: state.search,
        filterProject: state.filterProject,
        filterStatus: value,
      ));
}
