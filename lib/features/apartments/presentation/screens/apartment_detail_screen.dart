import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../audit_log/data/repos/audit_log_repo.dart';
import '../../../projects/data/repos/project_repo.dart';
import '../../../status_updates/data/repos/status_update_repo.dart';
import '../../data/repos/apartment_repo.dart';
import '../cubit/apartment_detail_cubit.dart';
import '../refactor/apartment_detail_body.dart';

class ApartmentDetailScreen extends StatelessWidget {
  final String apartmentId;
  const ApartmentDetailScreen({super.key, required this.apartmentId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApartmentDetailCubit(
        GetIt.I<ApartmentRepo>(),
        GetIt.I<ProjectRepo>(),
        GetIt.I<StatusUpdateRepo>(),
        GetIt.I<AuditLogRepo>(),
        apartmentId,
      )..load(),
      child: const ApartmentDetailBody(),
    );
  }
}
