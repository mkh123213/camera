import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../data/models/camera_model.dart';
import '../widgets/camera_stream_widget.dart';
import '../cubit/cameras_cubit.dart';

class CamerasBody extends StatelessWidget {
  const CamerasBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CamerasCubit, CamerasState>(
      builder: (context, state) {
        if (state.isLoading) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: List.generate(3,
                (_) => const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: AppShimmerLoading(height: 250),
                )),
          );
        }

        final cubit = context.read<CamerasCubit>();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('live_cameras'.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    Text('active_feeds'.tr(args: ['${state.activeCount}']),
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                FilledButton.icon(
                  onPressed: () => _openForm(context, null),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text('add_camera'.tr()),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: state.serverConnected
                    ? Colors.green.withValues(alpha: 0.08)
                    : Colors.orange.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    state.serverConnected ? Icons.cloud_done : Icons.cloud_off,
                    size: 16,
                    color: state.serverConnected ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    state.serverConnected ? 'server_connected'.tr() : 'server_disconnected'.tr(),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  if (state.serverConnected)
                    TextButton(
                      onPressed: () => cubit.refreshHealth(),
                      child: Text('refresh_health'.tr(), style: const TextStyle(fontSize: 12)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (state.cameras.isEmpty)
              AppEmptyState(message: 'add_first_camera'.tr(), icon: Icons.videocam)
            else
              Wrap(
                spacing: 12, runSpacing: 12,
                children: state.cameras.map((cam) {
                  final w = MediaQuery.sizeOf(context).width;
                  final cardWidth = w > 900 ? (w - 56) / 3 : w > 600 ? (w - 44) / 2 : w - 32;
                  return SizedBox(
                    width: cardWidth,
                    child: Opacity(
                      opacity: cam.isActive ? 1.0 : 0.5,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            SizedBox(
                              height: 200,
                              width: double.infinity,
                              child: (cam.embedUrl != null && cam.embedUrl!.isNotEmpty)
                                  ? CameraStreamWidget(
                                      cameraUrl: cam.embedUrl!,
                                      serverCameraId: cam.serverCameraId,
                                      isActive: cam.isActive,
                                    )
                                  : Container(
                                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                      child: Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.videocam_off, size: 40, color: Colors.grey),
                                            const SizedBox(height: 4),
                                            Text(
                                              cam.isActive ? 'no_feed_url'.tr() : 'camera_offline'.tr(),
                                              style: Theme.of(context).textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(cam.name,
                                                style: Theme.of(context).textTheme.bodyMedium
                                                    ?.copyWith(fontWeight: FontWeight.w600),
                                                maxLines: 1, overflow: TextOverflow.ellipsis),
                                            Text(cam.location ?? state.projectName(cam.projectId),
                                                style: Theme.of(context).textTheme.bodySmall,
                                                maxLines: 1, overflow: TextOverflow.ellipsis),
                                          ],
                                        ),
                                      ),
                                      if (cam.serverCameraId != null) ...[
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: state.isOnline(cam.serverCameraId)
                                                ? Colors.green.withValues(alpha: 0.1)
                                                : Colors.grey.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 6, height: 6,
                                                decoration: BoxDecoration(
                                                  color: state.isOnline(cam.serverCameraId)
                                                      ? Colors.green
                                                      : Colors.grey,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                state.isOnline(cam.serverCameraId) ? 'online'.tr() : 'offline'.tr(),
                                                style: Theme.of(context).textTheme.labelSmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                      ],
                                      Switch(
                                        value: cam.isActive,
                                        onChanged: (_) => cubit.toggleActive(cam),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      if (cam.serverCameraId != null) ...[
                                        IconButton(
                                          icon: Icon(
                                            state.isRecording(cam.id) ? Icons.stop_circle : Icons.fiber_manual_record,
                                            size: 18,
                                            color: state.isRecording(cam.id) ? Colors.red : null,
                                          ),
                                          tooltip: state.isRecording(cam.id) ? 'stop_recording'.tr() : 'start_recording'.tr(),
                                          onPressed: () => state.isRecording(cam.id)
                                              ? cubit.stopRecording(cam)
                                              : cubit.startRecording(cam),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.monitor_heart_outlined, size: 18),
                                          tooltip: 'check_health'.tr(),
                                          onPressed: () => cubit.checkHealth(cam.serverCameraId!),
                                        ),
                                      ],
                                      const Spacer(),
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 18),
                                        onPressed: () => _openForm(context, cam),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                                        onPressed: () async {
                                          final confirmed = await AppConfirmDialog.show(
                                            context: context,
                                            title: 'delete'.tr(),
                                            message: 'delete_confirm'.tr(args: [cam.name]),
                                            confirmColor: Colors.red,
                                          );
                                          if (confirmed) cubit.delete(cam.id);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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

  void _openForm(BuildContext context, CameraModel? camera) {
    final cubit = context.read<CamerasCubit>();
    final auth = context.read<AuthCubit>().state;
    final nameC = TextEditingController(text: camera?.name ?? '');
    final locC = TextEditingController(text: camera?.location ?? '');
    final urlC = TextEditingController(text: camera?.embedUrl ?? '');
    String projectId = camera?.projectId ?? '';
    bool isActive = camera?.isActive ?? true;

    AppBottomSheet.show(
      context: context,
      title: camera != null ? 'edit_camera'.tr() : 'add_camera'.tr(),
      child: StatefulBuilder(
        builder: (ctx, setSheetState) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.75,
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
                    AppTextField(label: 'camera_name'.tr(), controller: nameC, validator: AppValidators.required),
                    const SizedBox(height: 12),
                    AppDropdownField<String>(
                      label: 'project'.tr(),
                      value: projectId.isEmpty ? null : projectId,
                      items: cubit.state.projects.map((p) => p.id).toList(),
                      labelBuilder: (id) => cubit.state.projectName(id),
                      onChanged: (v) => setSheetState(() => projectId = v ?? ''),
                      hint: 'select_project'.tr(),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(label: 'location_description'.tr(), controller: locC),
                    const SizedBox(height: 12),
                    AppTextField(label: 'feed_url'.tr(), controller: urlC,
                        keyboardType: TextInputType.url, hint: 'feed_url_hint'.tr()),
                    const SizedBox(height: 12),
                    AppSwitchField(label: 'active'.tr(), value: isActive,
                        onChanged: (v) => setSheetState(() => isActive = v)),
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
                  label: 'save_camera'.tr(),
                  onPressed: () {
                    if (nameC.text.trim().isEmpty || urlC.text.trim().isEmpty) return;
                    cubit.save(
                      CameraModel(
                        id: camera?.id ?? '',
                        name: nameC.text.trim(),
                        projectId: projectId.isEmpty ? null : projectId,
                        location: locC.text.trim().isEmpty ? null : locC.text.trim(),
                        embedUrl: urlC.text.trim(),
                        isActive: isActive,
                      ),
                      userEmail: auth.user?.email,
                      userName: auth.user?.fullName,
                    );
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
}
