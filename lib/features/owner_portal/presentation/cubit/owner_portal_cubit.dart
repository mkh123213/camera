import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../apartments/data/models/apartment_model.dart';
import '../../../apartments/data/repos/apartment_repo.dart';
import '../../../auth/data/models/app_user_model.dart';
import '../../../auth/data/repos/auth_repo.dart';
import '../../../projects/data/models/project_model.dart';
import '../../../projects/data/repos/project_repo.dart';
import '../../../status_updates/data/models/status_update_model.dart';
import '../../../status_updates/data/repos/status_update_repo.dart';

class OwnerPortalState extends Equatable {
  final AppUserModel? user;
  final ApartmentModel? apartment;
  final ProjectModel? project;
  final List<StatusUpdateModel> updates;
  final bool isLoading;

  const OwnerPortalState({
    this.user,
    this.apartment,
    this.project,
    this.updates = const [],
    this.isLoading = false,
  });

  static const stages = [
    'not_started',
    'foundation',
    'structural',
    'mep',
    'finishing',
    'quality_assurance',
    'completed',
  ];

  int get currentStageIndex => stages.indexOf(apartment?.status ?? 'not_started');

  @override
  List<Object?> get props => [apartment?.id, updates.length, isLoading];
}

class OwnerPortalCubit extends Cubit<OwnerPortalState> {
  final AuthRepo _authRepo;
  final ApartmentRepo _apartmentRepo;
  final ProjectRepo _projectRepo;
  final StatusUpdateRepo _statusUpdateRepo;

  OwnerPortalCubit(
    this._authRepo,
    this._apartmentRepo,
    this._projectRepo,
    this._statusUpdateRepo,
  ) : super(const OwnerPortalState());

  Future<void> load() async {
    emit(const OwnerPortalState(isLoading: true));
    final user = await _authRepo.getCurrentUser();
    final apts = await _apartmentRepo.getByOwnerEmail(user.email);
    if (apts.isEmpty) {
      emit(OwnerPortalState(user: user));
      return;
    }
    final apt = apts.first;
    final results = await Future.wait([
      _projectRepo.getById(apt.projectId),
      _statusUpdateRepo.getByApartmentId(apt.id, approvalStatus: 'approved'),
    ]);
    emit(OwnerPortalState(
      user: user,
      apartment: apt,
      project: results[0] as ProjectModel?,
      updates: results[1] as List<StatusUpdateModel>,
    ));
  }
}
