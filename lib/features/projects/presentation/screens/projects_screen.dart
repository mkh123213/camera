import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../apartments/data/repos/apartment_repo.dart';
import '../../../audit_log/data/repos/audit_log_repo.dart';
import '../../data/repos/project_repo.dart';
import '../cubit/projects_cubit.dart';
import '../refactor/projects_body.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProjectsCubit(
        GetIt.I<ProjectRepo>(),
        GetIt.I<ApartmentRepo>(),
        GetIt.I<AuditLogRepo>(),
      )..load(),
      child: const ProjectsBody(),
    );
  }
}
