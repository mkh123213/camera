import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../projects/data/repos/project_repo.dart';
import '../../data/repos/apartment_repo.dart';
import '../cubit/apartments_cubit.dart';
import '../refactor/apartments_body.dart';

class ApartmentsScreen extends StatelessWidget {
  const ApartmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApartmentsCubit(
        GetIt.I<ApartmentRepo>(),
        GetIt.I<ProjectRepo>(),
      )..load(),
      child: const ApartmentsBody(),
    );
  }
}
