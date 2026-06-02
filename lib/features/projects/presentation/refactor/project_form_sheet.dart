import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../data/models/project_model.dart';

class ProjectFormSheet extends StatefulWidget {
  final ProjectModel? project;
  final void Function(ProjectModel) onSave;

  const ProjectFormSheet({super.key, this.project, required this.onSave});

  @override
  State<ProjectFormSheet> createState() => _ProjectFormSheetState();
}

class _ProjectFormSheetState extends State<ProjectFormSheet> {
  late final _nameC = TextEditingController(text: widget.project?.name ?? '');
  late final _descC = TextEditingController(text: widget.project?.description ?? '');
  late final _cityC = TextEditingController(text: widget.project?.locationCity ?? '');
  late final _countryC = TextEditingController(text: widget.project?.locationCountry ?? '');
  late final _imageC = TextEditingController(text: widget.project?.coverImage ?? '');
  late String _status = widget.project?.status ?? 'planning';
  late DateTime? _startDate = widget.project?.startDate;
  late DateTime? _endDate = widget.project?.estimatedEndDate;

  static const _statuses = ['planning', 'ongoing', 'paused', 'delayed', 'completed'];

  @override
  void dispose() {
    _nameC.dispose();
    _descC.dispose();
    _cityC.dispose();
    _countryC.dispose();
    _imageC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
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
                AppTextField(
                    label: 'project_name'.tr(), controller: _nameC,
                    validator: AppValidators.required),
                const SizedBox(height: 12),
                AppTextField(
                    label: 'description'.tr(), controller: _descC, maxLines: 3),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: AppTextField(label: 'city'.tr(), controller: _cityC)),
                    const SizedBox(width: 12),
                    Expanded(child: AppTextField(label: 'country'.tr(), controller: _countryC)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppDateField(
                          label: 'start_date'.tr(),
                          value: _startDate,
                          onChanged: (d) => setState(() => _startDate = d)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppDateField(
                          label: 'est_end_date'.tr(),
                          value: _endDate,
                          onChanged: (d) => setState(() => _endDate = d)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppDropdownField<String>(
                  label: 'status'.tr(),
                  value: _status,
                  items: _statuses,
                  labelBuilder: (s) => s[0].toUpperCase() + s.substring(1),
                  onChanged: (v) => setState(() => _status = v ?? _status),
                ),
                const SizedBox(height: 12),
                AppTextField(
                    label: 'cover_image_url'.tr(), controller: _imageC,
                    keyboardType: TextInputType.url),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'cancel'.tr(), gradient: false,
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                label: 'save_project'.tr(),
                onPressed: () {
                  if (_nameC.text.trim().isEmpty) return;
                  widget.onSave(ProjectModel(
                    id: widget.project?.id ?? '',
                    name: _nameC.text.trim(),
                    description: _descC.text.trim().isEmpty ? null : _descC.text.trim(),
                    locationCity: _cityC.text.trim().isEmpty ? null : _cityC.text.trim(),
                    locationCountry: _countryC.text.trim().isEmpty ? null : _countryC.text.trim(),
                    startDate: _startDate,
                    estimatedEndDate: _endDate,
                    status: _status,
                    coverImage: _imageC.text.trim().isEmpty ? null : _imageC.text.trim(),
                    createdDate: widget.project?.createdDate,
                  ));
                  Navigator.pop(context);
                },
              ),
            ),
            ],
          ),
        ],
      ),
    );
  }
}
