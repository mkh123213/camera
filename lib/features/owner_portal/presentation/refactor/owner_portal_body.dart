import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/status_badge.dart';
import '../cubit/owner_portal_cubit.dart';
import '../widgets/stage_timeline.dart';

class OwnerPortalBody extends StatelessWidget {
  const OwnerPortalBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OwnerPortalCubit, OwnerPortalState>(
      builder: (context, state) {
        if (state.isLoading) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: List.generate(3,
                  (_) => const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: AppShimmerLoading(height: 120),
                  )),
          );
        }

        if (state.apartment == null) {
          return Center(
            child: AppEmptyState(
                message: 'apartment_will_appear'.tr(), icon: Icons.home),
          );
        }

        final apt = state.apartment!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('welcome_back_name'.tr(),
                              style: Theme.of(context).textTheme.bodySmall),
                          Text(state.user?.fullName ?? 'owner'.tr(),
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          Text(
                              '${state.project?.name ?? ""} · ${'unit'.tr(args: [apt.unitNumber])} · ${'floor_label'.tr()} ${apt.floor ?? "n_a".tr()}',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      StatusBadge(status: apt.status),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12, runSpacing: 12,
              children: [
                _StatTile(context, 'progress'.tr(), '${apt.progress}%',
                    child: AppProgressBar(value: apt.progress / 100, height: 6, showPercent: false)),
                _StatTile(context, 'current_stage'.tr(), null,
                    child: StatusBadge(status: apt.status)),
                if (apt.estimatedCompletionDate != null)
                  _StatTile(context, 'est_completion'.tr(),
                      DateFormat('MMMM yyyy').format(apt.estimatedCompletionDate!)),
              ],
            ),
            const SizedBox(height: 24),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('construction_stages'.tr(),
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  StageTimeline(currentIndex: state.currentStageIndex),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('${'progress_updates'.tr()} (${state.updates.length})',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            if (state.updates.isEmpty)
              AppEmptyState(message: 'no_approved_updates'.tr(), icon: Icons.update)
            else
              ...state.updates.map((u) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 8, height: 8, margin: const EdgeInsets.only(top: 6),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(u.title,
                                        style: Theme.of(context).textTheme.bodyMedium
                                            ?.copyWith(fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 6,
                                      children: [
                                        StatusBadge(status: u.stage),
                                        if (u.createdDate != null)
                                          Text(DateFormat('MMM d, yyyy').format(u.createdDate!),
                                              style: Theme.of(context).textTheme.bodySmall),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (u.description != null && u.description!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsetsDirectional.only(start: 20),
                              child: Text(u.description!, style: Theme.of(context).textTheme.bodySmall),
                            ),
                          ],
                          if (u.mediaUrls.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsetsDirectional.only(start: 20),
                              child: Wrap(
                                spacing: 8,
                                children: u.mediaUrls.map((url) => ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: AppNetworkImage(url: url, width: 96, height: 96),
                                )).toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )),
          ],
        );
      },
    );
  }

  Widget _StatTile(BuildContext context, String label, String? value, {Widget? child}) {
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
              if (value != null)
                Text(value, style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
              if (child != null) child,
            ],
          ),
        ),
      ),
    );
  }
}
