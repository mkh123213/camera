import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/status_badge.dart';
import '../cubit/dashboard_cubit.dart';
import '../widgets/stat_card.dart';

class DashboardBody extends StatelessWidget {
  const DashboardBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state.isLoading) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: List.generate(
                  4, (_) => const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: AppShimmerLoading(height: 80),
                  )),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('dashboard'.tr(),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('overview_all_projects'.tr(),
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                StatCard(
                    icon: Icons.business, label: 'projects'.tr(),
                    value: '${state.projects.length}',
                    sub: '${state.projects.where((p) => p.status == "ongoing").length} ${'ongoing'.tr()}',
                    color: Colors.blue),
                StatCard(
                    icon: Icons.home, label: 'apartments'.tr(),
                    value: '${state.apartments.length}',
                    sub: 'total_units'.tr(), color: Colors.orange),
                StatCard(
                    icon: Icons.access_time, label: 'pending'.tr(),
                    value: '${state.pendingUpdates.length}',
                    sub: 'awaiting_approval'.tr(), color: Colors.amber),
                StatCard(
                    icon: Icons.trending_up, label: 'avg_progress'.tr(),
                    value: '${state.avgProgress}%',
                    sub: 'across_all_units'.tr(), color: Colors.green),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: 'recent_updates'.tr(), action: 'view_all'.tr(),
                onAction: () => context.go(AppRoutes.apartments)),
            if (state.updates.isEmpty)
              _EmptyCard('no_updates_yet'.tr())
            else
              ...state.updates.take(5).map((u) => AppCard(
                    child: Row(
                      children: [
                        Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(u.title,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  StatusBadge(status: u.approvalStatus),
                                  const SizedBox(width: 8),
                                  if (u.createdDate != null)
                                    Text(DateFormat('MMM d').format(u.createdDate!),
                                        style: Theme.of(context).textTheme.bodySmall),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
            const SizedBox(height: 24),
            _SectionHeader(title: 'projects'.tr(), action: 'manage'.tr(),
                onAction: () => context.go(AppRoutes.projects)),
            if (state.projects.isEmpty)
              _EmptyCard('no_projects_yet'.tr())
            else
              ...state.projects.take(5).map((p) {
                final apts = state.apartments
                    .where((a) => a.projectId == p.id)
                    .toList();
                final avg = apts.isEmpty
                    ? 0
                    : apts.fold<int>(0, (s, a) => s + a.progress) ~/
                        apts.length;
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: Theme.of(context).textTheme.bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w600)),
                                Text(
                                    '${p.locationCity ?? ""} · ${apts.length} ${'total_units'.tr()}',
                                    style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                          StatusBadge(status: p.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AppProgressBar(value: avg / 100, height: 6),
                    ],
                  ),
                );
              }),
            if (state.pendingUpdates.isNotEmpty) ...[
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(Icons.warning_amber, color: Colors.amber, size: 18),
                  const SizedBox(width: 8),
                  Text(
                      '${'pending_approvals'.tr()} (${state.pendingUpdates.length})',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 12),
              ...state.pendingUpdates.map((u) => AppCard(
                    onTap: () => context.go('/apartments/${u.apartmentId}'),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(u.title,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600)),
                              Text(u.stage.replaceAll('_', ' '),
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        Text('review'.tr(),
                            style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.primary)),
                      ],
                    ),
                  )),
            ],
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;

  const _SectionHeader(
      {required this.title, required this.action, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          GestureDetector(
            onTap: onAction,
            child: Text(action,
                style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.primary)),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String message;
  const _EmptyCard(this.message);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, style: Theme.of(context).textTheme.bodySmall),
        ),
      ),
    );
  }
}
