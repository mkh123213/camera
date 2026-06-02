import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../apartments/data/repos/apartment_repo.dart';
import '../../data/repos/project_repo.dart';
import '../cubit/project_detail_cubit.dart';
import '../refactor/project_detail_body.dart';

class ProjectDetailScreen extends StatelessWidget {
  final String projectId;
  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProjectDetailCubit(
        GetIt.I<ProjectRepo>(),
        GetIt.I<ApartmentRepo>(),
        projectId,
      )..load(),
      child: const ProjectDetailBody(),
    );
  }
}
