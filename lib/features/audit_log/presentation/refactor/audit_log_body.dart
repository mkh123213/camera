import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/audit_log_cubit.dart';

class AuditLogBody extends StatelessWidget {
  const AuditLogBody({super.key});

  static const _actionConfig = <String, ({IconData icon, Color color, String key})>{
    'project_created': (icon: Icons.business, color: Colors.blue, key: 'project_created'),
    'project_updated': (icon: Icons.business, color: Colors.blue, key: 'project_updated'),
    'apartment_created': (icon: Icons.home, color: Colors.orange, key: 'unit_added'),
    'apartment_updated': (icon: Icons.home, color: Colors.orange, key: 'unit_updated'),
    'status_update_posted': (icon: Icons.add_circle, color: Colors.purple, key: 'update_posted'),
    'status_update_approved': (icon: Icons.check_circle, color: Colors.green, key: 'update_approved'),
    'status_update_rejected': (icon: Icons.cancel, color: Colors.red, key: 'update_rejected'),
    'camera_added': (icon: Icons.videocam, color: Colors.cyan, key: 'camera_added_log'),
    'camera_updated': (icon: Icons.videocam, color: Colors.cyan, key: 'camera_updated_log'),
    'camera_removed': (icon: Icons.videocam_off, color: Colors.red, key: 'camera_removed_log'),
    'user_invited': (icon: Icons.person_add, color: Colors.amber, key: 'user_invited'),
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuditLogCubit, AuditLogState>(
      builder: (context, state) {
        if (state.isLoading) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: List.generate(8,
                  (_) => const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: AppShimmerLoading(height: 60),
                  )),
          );
        }

        final cubit = context.read<AuditLogCubit>();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('audit_log'.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    Text('events_count'.tr(args: ['${state.filtered.length}']),
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                AppDropdownField<String>(
                  label: '',
                  value: state.filterType,
                  items: [
                    'all',
                    ..._actionConfig.keys,
                  ],
                  labelBuilder: (v) => v == 'all'
                      ? 'all_actions'.tr()
                      : (_actionConfig[v]?.key ?? v).tr(),
                  onChanged: (v) => cubit.setFilter(v ?? 'all'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (state.filtered.isEmpty)
              AppEmptyState(
                  message: 'actions_appear_here'.tr(), icon: Icons.description)
            else
              Card(
                child: Column(
                  children: state.filtered.map((log) {
                    final cfg = _actionConfig[log.actionType] ??
                        (icon: Icons.description, color: Colors.grey, key: log.actionType);
                    return ListTile(
                      leading: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: cfg.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(cfg.icon, size: 18, color: cfg.color),
                      ),
                      title: Row(
                        children: [
                          Text(cfg.key.tr(),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                          if (log.entityName != null) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text('· ${log.entityName}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (log.details != null)
                            Text(log.details!,
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(
                            '${log.userName ?? log.userEmail ?? ""}${log.createdDate != null ? " · ${DateFormat('MMM d, yyyy HH:mm').format(log.createdDate!)}" : ""}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6)),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        );
      },
    );
  }
}
