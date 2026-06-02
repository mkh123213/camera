import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../../core/widgets/status_badge.dart';
import '../cubit/apartments_cubit.dart';
import '../refactor/apartment_form_sheet.dart';

class ApartmentsBody extends StatelessWidget {
  const ApartmentsBody({super.key});

  static const _stages = [
    'not_started', 'foundation', 'structural', 'mep',
    'finishing', 'quality_assurance', 'completed',
  ];

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    return BlocBuilder<ApartmentsCubit, ApartmentsState>(
      builder: (context, state) {
        if (state.isLoading) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: List.generate(6,
                (_) => const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: AppShimmerLoading(height: 120),
                )),
          );
        }

        final cubit = context.read<ApartmentsCubit>();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('apartments'.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    Text('total_projects'.tr(args: ['${state.apartments.length}']),
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                if (authState.isAdmin || authState.isManager)
                  FilledButton.icon(
                    onPressed: () => _addUnit(context, state),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text('add_unit'.tr()),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            AppSearchField(
              onChanged: cubit.setSearch,
              hint: 'search_units_owners'.tr(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppDropdownField<String>(
                    label: '',
                    value: state.filterProject,
                    items: ['all', ...state.projects.map((p) => p.id)],
                    labelBuilder: (v) => v == 'all'
                        ? 'all_projects'.tr()
                        : state.projectName(v),
                    onChanged: (v) => cubit.setFilterProject(v ?? 'all'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppDropdownField<String>(
                    label: '',
                    value: state.filterStatus,
                    items: ['all', ..._stages],
                    labelBuilder: (v) => v == 'all'
                        ? 'all_stages'.tr()
                        : v.replaceAll('_', ' '),
                    onChanged: (v) => cubit.setFilterStatus(v ?? 'all'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (state.filtered.isEmpty)
              AppEmptyState(
                  message: 'no_apartments_found'.tr(), icon: Icons.home)
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: state.filtered.map((apt) {
                  final w = MediaQuery.sizeOf(context).width;
                  final cardWidth = w > 900
                      ? (w - 56) / 3
                      : w > 600
                          ? (w - 44) / 2
                          : w - 32;
                  return SizedBox(
                    width: cardWidth,
                    child: AppCard(
                      onTap: () => context.go('/apartments/${apt.id}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 32, height: 32,
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(Icons.home, size: 16,
                                        color: Theme.of(context).colorScheme.primary),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('unit'.tr(args: [apt.unitNumber]),
                                          style: Theme.of(context).textTheme.bodyMedium
                                              ?.copyWith(fontWeight: FontWeight.w600)),
                                      Text('${'floor_label'.tr()} ${apt.floor ?? "n_a".tr()}',
                                          style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ],
                              ),
                              StatusBadge(status: apt.status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(state.projectName(apt.projectId),
                              style: Theme.of(context).textTheme.bodySmall),
                          if (apt.ownerName != null)
                            Text(apt.ownerName!,
                                style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          AppProgressBar(value: apt.progress / 100, height: 6),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        );
      },
    );
  }

  void _addUnit(BuildContext context, ApartmentsState state) {
    final cubit = context.read<ApartmentsCubit>();
    AppBottomSheet.show(
      context: context,
      title: 'add_apartment_unit'.tr(),
      child: ApartmentFormSheet(
        projects: state.projects,
        onSave: (_) => cubit.load(),
      ),
    );
  }
}
