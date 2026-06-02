import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/status_badge.dart';
import '../../../apartments/presentation/refactor/apartment_form_sheet.dart';
import '../cubit/project_detail_cubit.dart';

class ProjectDetailBody extends StatelessWidget {
  const ProjectDetailBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProjectDetailCubit, ProjectDetailState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: AppShimmerLoading(height: 250),
          );
        }
        final project = state.project;
        if (project == null) {
          return Center(child: Text('project_not_found'.tr()));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.go('/projects'),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.name,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            '${project.locationCity ?? ""}${project.locationCountry != null ? ", ${project.locationCountry}" : ""}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: project.status),
              ],
            ),
            if (project.coverImage != null && project.coverImage!.isNotEmpty) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AppNetworkImage(
                    url: project.coverImage, height: 180, width: double.infinity),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _InfoCard(context, 'start_date'.tr(),
                    project.startDate != null
                        ? DateFormat('MMM d, yyyy').format(project.startDate!)
                        : 'n_a'.tr()),
                _InfoCard(context, 'est_end'.tr(),
                    project.estimatedEndDate != null
                        ? DateFormat('MMM d, yyyy').format(project.estimatedEndDate!)
                        : 'n_a'.tr()),
                _InfoCard(context, 'total_units'.tr(), '${state.apartments.length}'),
                _InfoCard(context, 'avg_progress'.tr(), '${state.avgProgress}%'),
              ],
            ),
            if (project.description != null && project.description!.isNotEmpty) ...[
              const SizedBox(height: 16),
              AppCard(
                child: Text(project.description!,
                    style: Theme.of(context).textTheme.bodyMedium),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${'apartment_units'.tr()} (${state.apartments.length})',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600)),
                FilledButton.icon(
                  onPressed: () => _addUnit(context),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text('add_unit'.tr()),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (state.apartments.isEmpty)
              AppEmptyState(message: 'no_units_added'.tr(), icon: Icons.home)
            else
              ...state.apartments.map((apt) => AppCard(
                    onTap: () => context.go('/apartments/${apt.id}'),
                    child: Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(apt.unitNumber,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${'unit'.tr(args: [apt.unitNumber])}',
                                      style: Theme.of(context).textTheme.bodyMedium
                                          ?.copyWith(fontWeight: FontWeight.w600)),
                                  StatusBadge(status: apt.status),
                                ],
                              ),
                              const SizedBox(height: 4),
                              AppProgressBar(
                                  value: apt.progress / 100, height: 4, showPercent: false),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
          ],
        );
      },
    );
  }

  Widget _InfoCard(BuildContext context, String label, String value) {
    final w = (MediaQuery.sizeOf(context).width - 44) / 2;
    return SizedBox(
      width: w,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  void _addUnit(BuildContext context) {
    final cubit = context.read<ProjectDetailCubit>();
    AppBottomSheet.show(
      context: context,
      title: 'add_apartment_unit'.tr(),
      child: ApartmentFormSheet(
        projects: cubit.state.allProjects,
        initialProjectId: cubit.projectId,
        onSave: (_) => cubit.load(),
      ),
    );
  }
}
