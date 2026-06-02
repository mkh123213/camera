import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../projects/data/models/project_model.dart';
import '../../../projects/data/repos/project_repo.dart';
import '../../../apartments/data/models/apartment_model.dart';
import '../../../apartments/data/repos/apartment_repo.dart';
import '../../../status_updates/data/models/status_update_model.dart';
import '../../../status_updates/data/repos/status_update_repo.dart';

class DashboardState extends Equatable {
  final List<ProjectModel> projects;
  final List<ApartmentModel> apartments;
  final List<StatusUpdateModel> updates;
  final bool isLoading;
  final String? error;

  const DashboardState({
    this.projects = const [],
    this.apartments = const [],
    this.updates = const [],
    this.isLoading = false,
    this.error,
  });

  List<StatusUpdateModel> get pendingUpdates =>
      updates.where((u) => u.approvalStatus == 'pending').toList();

  int get avgProgress => apartments.isEmpty
      ? 0
      : (apartments.fold<int>(0, (s, a) => s + a.progress) ~/
          apartments.length);

  @override
  List<Object?> get props => [projects.length, apartments.length, updates.length, isLoading, error];
}

class DashboardCubit extends Cubit<DashboardState> {
  final ProjectRepo _projectRepo;
  final ApartmentRepo _apartmentRepo;
  final StatusUpdateRepo _statusUpdateRepo;

  DashboardCubit(this._projectRepo, this._apartmentRepo, this._statusUpdateRepo)
      : super(const DashboardState());

  Future<void> load() async {
    emit(const DashboardState(isLoading: true));
    try {
      final results = await Future.wait([
        _projectRepo.getAll(),
        _apartmentRepo.getAll(),
        _statusUpdateRepo.getRecent(limit: 10),
      ]);
      emit(DashboardState(
        projects: results[0] as List<ProjectModel>,
        apartments: results[1] as List<ApartmentModel>,
        updates: results[2] as List<StatusUpdateModel>,
      ));
    } catch (e) {
      emit(DashboardState(error: e.toString()));
    }
  }
}
