import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../data/repos/audit_log_repo.dart';
import '../cubit/audit_log_cubit.dart';
import '../refactor/audit_log_body.dart';

class AuditLogScreen extends StatelessWidget {
  const AuditLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuditLogCubit(GetIt.I<AuditLogRepo>())..load(),
      child: const AuditLogBody(),
    );
  }
}
