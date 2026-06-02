import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../apartments/data/repos/apartment_repo.dart';
import '../../../projects/data/repos/project_repo.dart';
import '../../../status_updates/data/repos/status_update_repo.dart';
import '../cubit/dashboard_cubit.dart';
import '../refactor/dashboard_body.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardCubit(
        GetIt.I<ProjectRepo>(),
        GetIt.I<ApartmentRepo>(),
        GetIt.I<StatusUpdateRepo>(),
      )..load(),
      child: const DashboardBody(),
    );
  }
}
