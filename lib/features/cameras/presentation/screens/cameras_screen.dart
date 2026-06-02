import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../audit_log/data/repos/audit_log_repo.dart';
import '../../../projects/data/repos/project_repo.dart';
import '../../data/repos/camera_repo.dart';
import '../cubit/cameras_cubit.dart';
import '../refactor/cameras_body.dart';

class CamerasScreen extends StatelessWidget {
  const CamerasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CamerasCubit(
        GetIt.I<CameraRepo>(),
        GetIt.I<ProjectRepo>(),
        GetIt.I<AuditLogRepo>(),
      )..load(),
      child: const CamerasBody(),
    );
  }
}
