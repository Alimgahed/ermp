import 'package:ermp/domain/models/draft_models.dart';
import 'package:flutter/material.dart';
import '../../../../core/localization.dart';
import '../../../../store/requisition_draft_store.dart';
import '../../../../store/demo_store.dart';

class StepBasicInfo extends StatelessWidget {
  const StepBasicInfo({super.key, required this.draftStore, this.store});
  final RequisitionDraftStore draftStore;
  final DemoStore? store;

  @override
  Widget build(BuildContext context) {
    if (store == null) return const SizedBox.shrink();

    final draft = draftStore.draft;
    final ms = store!.masterData;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tx(context, 'Basic Information', 'المعلومات الأساسية'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tx(
            context,
            'Provide the foundational details for this hiring request. This information will determine initial approval routing.',
            'أدخل البيانات الأساسية لطلب التوظيف؛ ستحدد هذه المعلومات مسار الموافقات الأولي.',
          ),
        ),
        const SizedBox(height: 32),

        _ResponsiveFields(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: draft.title,
                validator: (val) => val == null || val.isEmpty
                    ? tx(context, 'This field is required', 'هذا الحقل مطلوب')
                    : null,
                decoration: InputDecoration(
                  labelText: tx(context, 'Job Title', 'المسمى الوظيفي'),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.title = val),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                initialValue: draft.id ?? 'REQ-AUTO-GEN',
                enabled: false,
                decoration: InputDecoration(
                  labelText: tx(context, 'Requisition ID', 'معرّف طلب التوظيف'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        _ResponsiveFields(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.departmentId,
                validator: (val) => val == null
                    ? tx(context, 'This field is required', 'هذا الحقل مطلوب')
                    : null,
                decoration: InputDecoration(
                  labelText: tx(context, 'Department', 'القسم'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.departments.values
                    .map(
                      (d) => DropdownMenuItem(
                        value: d.id,
                        child: Text(enterpriseTx(context, d.name)),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.departmentId = val),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.positionId,
                decoration: InputDecoration(
                  labelText: tx(context, 'Position', 'الوظيفة'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.positions.values
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.id,
                        child: Text(enterpriseTx(context, p.title)),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.positionId = val),
              ),
            ),
          ],
        ),
        if (draft.positionId != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primaryContainer.withValues(alpha: .28),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: .25),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx(
                          context,
                          'Position availability verified',
                          'تم التحقق من توفر الوظيفة',
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tx(
                          context,
                          'Oracle workforce plan shows 1 approved opening and no active duplicate requisition.',
                          'تُظهر خطة القوى العاملة في Oracle شاغرًا واحدًا معتمدًا ولا يوجد طلب توظيف نشط مكرر.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Chip(label: Text('DEMO / MOCK')),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),

        _ResponsiveFields(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.businessUnitId,
                validator: (val) => val == null
                    ? tx(context, 'This field is required', 'هذا الحقل مطلوب')
                    : null,
                decoration: InputDecoration(
                  labelText: tx(context, 'Business Unit', 'وحدة الأعمال'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.businessUnits.values
                    .map(
                      (bu) => DropdownMenuItem(
                        value: bu.id,
                        child: Text(enterpriseTx(context, bu.name)),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.businessUnitId = val),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.jobFamilyId,
                validator: (val) => val == null
                    ? tx(context, 'This field is required', 'هذا الحقل مطلوب')
                    : null,
                decoration: InputDecoration(
                  labelText: tx(context, 'Job Family', 'العائلة الوظيفية'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.jobFamilies.values
                    .map(
                      (jf) => DropdownMenuItem(
                        value: jf.id,
                        child: Text(enterpriseTx(context, jf.name)),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  draftStore.updateField((d) {
                    d.jobFamilyId = val;
                    // Smart load skills
                    d.skills.clear();
                    if (val != null) {
                      final mapping = ms.jobFamilyConfigurations[val];
                      if (mapping != null) {
                        for (final skillId in mapping.suggestedSkillIds) {
                          d.skills.add(
                            DraftSkill(skillId: skillId, isRequired: true),
                          );
                        }
                      }
                    }
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        _ResponsiveFields(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.locationId,
                decoration: InputDecoration(
                  labelText: tx(context, 'Location', 'الموقع'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.locations.values
                    .map(
                      (l) => DropdownMenuItem(
                        value: l.id,
                        child: Text(
                          '${enterpriseTx(context, l.name)} '
                          '(${enterpriseTx(context, l.city)})',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.locationId = val),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.priority,
                decoration: InputDecoration(
                  labelText: tx(context, 'Priority', 'الأولوية'),
                  border: const OutlineInputBorder(),
                ),
                items: ['Low', 'Normal', 'High', 'Critical']
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(_priorityText(context, p)),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.priority = val ?? 'Normal'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        _ResponsiveFields(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.employmentTypeId,
                decoration: InputDecoration(
                  labelText: tx(context, 'Employment Type', 'نوع التوظيف'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.employmentTypes.values
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.id,
                        child: Text(enterpriseTx(context, e.name)),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.employmentTypeId = val),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.workModeId,
                decoration: InputDecoration(
                  labelText: tx(context, 'Work Mode', 'نمط العمل'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.workModes.values
                    .map(
                      (w) => DropdownMenuItem(
                        value: w.id,
                        child: Text(enterpriseTx(context, w.name)),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.workModeId = val),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        _ResponsiveFields(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.hiringManagerId,
                decoration: InputDecoration(
                  labelText: tx(context, 'Hiring Manager', 'مدير التوظيف'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.users.values
                    .where((u) => u.role.name == 'manager')
                    .map(
                      (u) => DropdownMenuItem(
                        value: u.id,
                        child: Text(_userNameText(context, u.name)),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.hiringManagerId = val),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.recruiterId,
                decoration: InputDecoration(
                  labelText: tx(
                    context,
                    'Assigned Recruiter',
                    'مسؤول التوظيف المعيّن',
                  ),
                  border: const OutlineInputBorder(),
                ),
                items: ms.users.values
                    .where((u) => u.role.name == 'hr')
                    .map(
                      (u) => DropdownMenuItem(
                        value: u.id,
                        child: Text(_userNameText(context, u.name)),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.recruiterId = val),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

String _priorityText(BuildContext context, String value) => switch (value) {
  'Low' => tx(context, 'Low', 'منخفضة'),
  'Normal' => tx(context, 'Normal', 'عادية'),
  'High' => tx(context, 'High', 'مرتفعة'),
  'Critical' => tx(context, 'Critical', 'حرجة'),
  _ => value,
};

String _userNameText(BuildContext context, String value) {
  if (Directionality.of(context) != TextDirection.rtl) return value;
  return value
      .replaceFirst('(Manager)', '(مدير توظيف)')
      .replaceFirst('(HR)', '(موارد بشرية)');
}

class _ResponsiveFields extends StatelessWidget {
  const _ResponsiveFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 760) return Row(children: children);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children.map((child) {
          if (child is Expanded) return child.child;
          if (child is SizedBox && child.width != null) {
            return SizedBox(height: child.width);
          }
          return child;
        }).toList(),
      );
    },
  );
}
