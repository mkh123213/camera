import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/audit_log_model.dart';
import '../../data/repos/audit_log_repo.dart';

class AuditLogState extends Equatable {
  final List<AuditLogModel> logs;
  final String filterType;
  final bool isLoading;

  const AuditLogState({
    this.logs = const [],
    this.filterType = 'all',
    this.isLoading = false,
  });

  List<AuditLogModel> get filtered => filterType == 'all'
      ? logs
      : logs.where((l) => l.actionType == filterType).toList();

  @override
  List<Object?> get props => [logs.length, filterType, isLoading];
}

class AuditLogCubit extends Cubit<AuditLogState> {
  final AuditLogRepo _repo;

  AuditLogCubit(this._repo) : super(const AuditLogState());

  Future<void> load() async {
    emit(const AuditLogState(isLoading: true));
    final logs = await _repo.getAll();
    emit(AuditLogState(logs: logs));
  }

  void setFilter(String type) =>
      emit(AuditLogState(logs: state.logs, filterType: type));
}
