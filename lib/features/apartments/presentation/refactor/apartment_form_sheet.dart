import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../projects/data/models/project_model.dart';
import '../../data/models/apartment_model.dart';
import '../../data/repos/apartment_repo.dart';

class ApartmentFormSheet extends StatefulWidget {
  final ApartmentModel? apartment;
  final List<ProjectModel> projects;
  final String? initialProjectId;
  final void Function(ApartmentModel) onSave;

  const ApartmentFormSheet({
    super.key,
    this.apartment,
    required this.projects,
    this.initialProjectId,
    required this.onSave,
  });

  @override
  State<ApartmentFormSheet> createState() => _ApartmentFormSheetState();
}

class _ApartmentFormSheetState extends State<ApartmentFormSheet> {
  late final _unitC = TextEditingController(text: widget.apartment?.unitNumber ?? '');
  late final _floorC = TextEditingController(text: widget.apartment?.floor?.toString() ?? '');
  late final _areaC = TextEditingController(text: widget.apartment?.totalArea?.toString() ?? '');
  late final _progressC = TextEditingController(text: '${widget.apartment?.progress ?? 0}');
  late final _ownerNameC = TextEditingController(text: widget.apartment?.ownerName ?? '');
  late final _ownerEmailC = TextEditingController(text: widget.apartment?.ownerEmail ?? '');
  late final _ownerPhoneC = TextEditingController(text: widget.apartment?.ownerPhone ?? '');
  late String _projectId = widget.apartment?.projectId ?? widget.initialProjectId ?? '';
  late String _type = widget.apartment?.apartmentType ?? '1br';
  late String _status = widget.apartment?.status ?? 'not_started';
  late DateTime? _estCompletion = widget.apartment?.estimatedCompletionDate;
  bool _saving = false;

  static const _types = ['studio', '1br', '2br', '3br', '4br', 'penthouse'];
  static const _stages = [
    'not_started', 'foundation', 'structural', 'mep',
    'finishing', 'quality_assurance', 'completed',
  ];

  @override
  void dispose() {
    _unitC.dispose();
    _floorC.dispose();
    _areaC.dispose();
    _progressC.dispose();
    _ownerNameC.dispose();
    _ownerEmailC.dispose();
    _ownerPhoneC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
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
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                          label: 'unit_number'.tr(), controller: _unitC,
                          validator: AppValidators.required),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                          label: 'floor_label'.tr(), controller: _floorC,
                          keyboardType: TextInputType.number),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppDropdownField<String>(
                  label: 'project'.tr(),
                  value: _projectId.isEmpty ? null : _projectId,
                  items: widget.projects.map((p) => p.id).toList(),
                  labelBuilder: (id) =>
                      widget.projects.where((p) => p.id == id).firstOrNull?.name ?? '',
                  onChanged: (v) => setState(() => _projectId = v ?? ''),
                  hint: 'select_project'.tr(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppDropdownField<String>(
                        label: 'type'.tr(), value: _type, items: _types,
                        labelBuilder: (s) => s.toUpperCase(),
                        onChanged: (v) => setState(() => _type = v ?? _type),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                          label: 'area_m2'.tr(), controller: _areaC,
                          keyboardType: TextInputType.number),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppDropdownField<String>(
                  label: 'stage'.tr(), value: _status, items: _stages,
                  labelBuilder: (s) => s.replaceAll('_', ' '),
                  onChanged: (v) => setState(() => _status = v ?? _status),
                ),
                const SizedBox(height: 12),
                AppTextField(
                    label: 'progress_percent'.tr(), controller: _progressC,
                    keyboardType: TextInputType.number),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text('owner_info'.tr(),
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 8),
                AppTextField(label: 'owner_name'.tr(), controller: _ownerNameC),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                          label: 'owner_email'.tr(), controller: _ownerEmailC,
                          keyboardType: TextInputType.emailAddress),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                          label: 'phone'.tr(), controller: _ownerPhoneC,
                          keyboardType: TextInputType.phone),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppDateField(
                  label: 'est_completion'.tr(),
                  value: _estCompletion,
                  onChanged: (d) => setState(() => _estCompletion = d),
                ),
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
                label: 'save_unit'.tr(),
                isLoading: _saving,
                onPressed: _save,
              ),
            ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_unitC.text.trim().isEmpty || _projectId.isEmpty) return;
    setState(() => _saving = true);
    final apt = ApartmentModel(
      id: widget.apartment?.id ?? '',
      unitNumber: _unitC.text.trim(),
      floor: int.tryParse(_floorC.text),
      projectId: _projectId,
      apartmentType: _type,
      totalArea: double.tryParse(_areaC.text),
      ownerName: _ownerNameC.text.trim().isEmpty ? null : _ownerNameC.text.trim(),
      ownerEmail: _ownerEmailC.text.trim().isEmpty ? null : _ownerEmailC.text.trim(),
      ownerPhone: _ownerPhoneC.text.trim().isEmpty ? null : _ownerPhoneC.text.trim(),
      status: _status,
      progress: int.tryParse(_progressC.text) ?? 0,
      estimatedCompletionDate: _estCompletion,
    );
    final repo = GetIt.I<ApartmentRepo>();
    if (apt.id.isEmpty) {
      await repo.create(apt);
    } else {
      await repo.update(apt.id, apt.toJson());
    }
    widget.onSave(apt);
    if (mounted) Navigator.pop(context);
  }
}
