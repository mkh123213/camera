import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../data/models/project_model.dart';
import '../cubit/projects_cubit.dart';
import '../refactor/project_form_sheet.dart';
import '../widgets/project_card.dart';

class ProjectsBody extends StatelessWidget {
  const ProjectsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    return BlocBuilder<ProjectsCubit, ProjectsState>(
      builder: (context, state) {
        if (state.isLoading) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: List.generate(3,
                  (_) => const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: AppShimmerLoading(height: 200),
                  )),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('projects'.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    Text('total_projects'.tr(args: ['${state.projects.length}']),
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                if (authState.isAdmin || authState.isManager)
                  FilledButton.icon(
                    onPressed: () => _openForm(context, null),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text('new_project'.tr()),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (state.projects.isEmpty)
              AppEmptyState(
                  message: 'create_first_project'.tr(),
                  icon: Icons.business)
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: state.projects.map((p) {
                  return ProjectCard(
                    project: p,
                    unitCount: state.apartmentCountFor(p.id),
                    avgProgress: state.avgProgressFor(p.id),
                    isAdmin: authState.isAdmin,
                    onTap: () => context.go('/projects/${p.id}'),
                    onEdit: () => _openForm(context, p),
                    onDelete: () async {
                      final cubit = context.read<ProjectsCubit>();
                      final confirmed = await AppConfirmDialog.show(
                        context: context,
                        title: 'delete'.tr(),
                        message: 'delete_confirm'.tr(args: [p.name]),
                        confirmColor: Colors.red,
                      );
                      if (confirmed) cubit.delete(p.id);
                    },
                  );
                }).toList(),
              ),
          ],
        );
      },
    );
  }

  void _openForm(BuildContext context, ProjectModel? project) {
    AppBottomSheet.show(
      context: context,
      title: project != null ? 'edit_project'.tr() : 'new_project'.tr(),
      child: ProjectFormSheet(
        project: project,
        onSave: (p) {
          final auth = context.read<AuthCubit>().state;
          context.read<ProjectsCubit>().save(
                p,
                userEmail: auth.user?.email,
                userName: auth.user?.fullName,
              );
        },
      ),
    );
  }
}
