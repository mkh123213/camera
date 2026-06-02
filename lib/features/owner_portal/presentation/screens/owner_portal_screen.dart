import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../apartments/data/repos/apartment_repo.dart';
import '../../../auth/data/repos/auth_repo.dart';
import '../../../projects/data/repos/project_repo.dart';
import '../../../status_updates/data/repos/status_update_repo.dart';
import '../cubit/owner_portal_cubit.dart';
import '../refactor/owner_portal_body.dart';

class OwnerPortalScreen extends StatelessWidget {
  const OwnerPortalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OwnerPortalCubit(
        GetIt.I<AuthRepo>(),
        GetIt.I<ApartmentRepo>(),
        GetIt.I<ProjectRepo>(),
        GetIt.I<StatusUpdateRepo>(),
      )..load(),
      child: const OwnerPortalBody(),
    );
  }
}
