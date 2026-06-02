import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/status_badge.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../status_updates/data/models/status_update_model.dart';
import '../cubit/apartment_detail_cubit.dart';
import 'apartment_form_sheet.dart';

class ApartmentDetailBody extends StatelessWidget {
  const ApartmentDetailBody({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    return BlocBuilder<ApartmentDetailCubit, ApartmentDetailState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: AppShimmerLoading(height: 250),
          );
        }
        final apt = state.apartment;
        if (apt == null) {
          return Center(child: Text('apartment_not_found'.tr()));
        }
        final cubit = context.read<ApartmentDetailCubit>();
        final isAdmin = auth.isAdmin;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.go('/apartments')),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('unit'.tr(args: [apt.unitNumber]),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      Text(
                          '${state.project?.name ?? "unknown_project".tr()} · ${'floor_label'.tr()} ${apt.floor ?? "n_a".tr()}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                OutlinedButton(
                    onPressed: () => _editUnit(context, state),
                    child: Text('edit'.tr())),
                if (!auth.isOwner) ...[
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => _postUpdate(context, state),
                    icon: const Icon(Icons.add, size: 16),
                    label: Text('add_update'.tr()),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12, runSpacing: 12,
              children: [
                _InfoTile(context, 'stage'.tr(), StatusBadge(status: apt.status)),
                _InfoTile(context, 'progress'.tr(),
                    Text('${apt.progress}%', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold))),
                _InfoTile(context, 'type'.tr(),
                    Text(apt.apartmentType.toUpperCase(), style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600))),
                _InfoTile(context, 'area'.tr(),
                    Text(apt.totalArea != null ? '${apt.totalArea} m²' : 'n_a'.tr(),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600))),
              ],
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('construction_progress'.tr(),
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  AppProgressBar(value: apt.progress / 100),
                  if (apt.ownerName != null) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text('owner'.tr(), style: Theme.of(context).textTheme.bodySmall),
                    Text(apt.ownerName!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    if (apt.ownerEmail != null)
                      Text(apt.ownerEmail!, style: Theme.of(context).textTheme.bodySmall),
                    if (apt.ownerPhone != null)
                      Text(apt.ownerPhone!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('${'status_updates_title'.tr()} (${state.updates.length})',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            if (state.updates.isEmpty)
              AppEmptyState(message: 'no_updates_posted'.tr(), icon: Icons.update)
            else
              ...state.updates.map((u) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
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
                                    Text(u.title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 6,
                                      children: [
                                        StatusBadge(status: u.approvalStatus),
                                        StatusBadge(status: u.stage),
                                        if (u.createdDate != null)
                                          Text(DateFormat('MMM d, yyyy').format(u.createdDate!),
                                              style: Theme.of(context).textTheme.bodySmall),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (isAdmin && u.approvalStatus == 'pending')
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.check_circle, color: Colors.green),
                                      onPressed: () => cubit.approveUpdate(
                                          u, auth.user?.email ?? '', auth.user?.fullName ?? ''),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.cancel, color: Colors.red),
                                      onPressed: () => _rejectUpdate(context, u),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          if (u.description != null && u.description!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(u.description!, style: Theme.of(context).textTheme.bodySmall),
                          ],
                          if (u.rejectionReason != null && u.rejectionReason!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('rejection_reason_label'.tr(args: [u.rejectionReason!]),
                                  style: const TextStyle(fontSize: 12, color: Colors.red)),
                            ),
                          ],
                          if (u.mediaUrls.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: u.mediaUrls.map((url) => ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: AppNetworkImage(url: url, width: 80, height: 80),
                              )).toList(),
                            ),
                          ],
                          if (u.postedByName != null) ...[
                            const SizedBox(height: 8),
                            Text('posted_by'.tr(args: [u.postedByName!]),
                                style: Theme.of(context).textTheme.bodySmall),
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

  Widget _InfoTile(BuildContext context, String label, Widget value) {
    final w = (MediaQuery.sizeOf(context).width - 44) / 2;
    return SizedBox(
      width: w,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              value,
            ],
          ),
        ),
      ),
    );
  }

  void _editUnit(BuildContext context, ApartmentDetailState state) {
    final cubit = context.read<ApartmentDetailCubit>();
    AppBottomSheet.show(
      context: context,
      title: 'edit_unit'.tr(),
      child: ApartmentFormSheet(
        apartment: state.apartment,
        projects: state.allProjects,
        onSave: (_) => cubit.load(),
      ),
    );
  }

  void _postUpdate(BuildContext context, ApartmentDetailState state) {
    final auth = context.read<AuthCubit>().state;
    final cubit = context.read<ApartmentDetailCubit>();
    final titleC = TextEditingController();
    final descC = TextEditingController();
    String stage = 'foundation';
    final stages = ['foundation', 'structural', 'mep', 'finishing', 'quality_assurance'];

    AppBottomSheet.show(
      context: context,
      title: 'post_status_update'.tr(),
      child: StatefulBuilder(
        builder: (ctx, setSheetState) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppTextField(label: 'title'.tr(), controller: titleC, validator: AppValidators.required),
                      const SizedBox(height: 12),
                      AppDropdownField<String>(
                        label: 'stage'.tr(), value: stage, items: stages,
                        labelBuilder: (s) => s.replaceAll('_', ' '),
                        onChanged: (v) => setSheetState(() => stage = v ?? stage),
                      ),
                      const SizedBox(height: 12),
                      AppTextField(label: 'description'.tr(), controller: descC, maxLines: 3),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(child: AppButton(label: 'cancel'.tr(), gradient: false,
                      onPressed: () => Navigator.pop(ctx))),
                  const SizedBox(width: 12),
                  Expanded(child: AppButton(
                    label: 'post_update'.tr(),
                    onPressed: () {
                      if (titleC.text.trim().isEmpty) return;
                      cubit.postUpdate(StatusUpdateModel(
                        id: '',
                        title: titleC.text.trim(),
                        description: descC.text.trim().isEmpty ? null : descC.text.trim(),
                        stage: stage,
                        apartmentId: state.apartment!.id,
                        projectId: state.apartment!.projectId,
                        postedBy: auth.user?.email,
                        postedByName: auth.user?.fullName,
                      ));
                      Navigator.pop(ctx);
                    },
                  )),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _rejectUpdate(BuildContext context, StatusUpdateModel u) {
    final auth = context.read<AuthCubit>().state;
    final cubit = context.read<ApartmentDetailCubit>();
    final reasonC = TextEditingController();

    AppBottomSheet.show(
      context: context,
      title: 'rejection_reason_prompt'.tr(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(label: 'description'.tr(), controller: reasonC, maxLines: 3),
          const SizedBox(height: 16),
          AppButton(
            label: 'confirm'.tr(),
            onPressed: () {
              cubit.rejectUpdate(u, auth.user?.email ?? '', auth.user?.fullName ?? '', reasonC.text.trim());
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
