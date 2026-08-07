import 'package:flutter/material.dart';

import '../../../../core/design_system/enterprise_tokens.dart';
import '../../../../core/localization.dart';
import '../../../../store/demo_store.dart';
import '../../../../store/requisition_draft_store.dart';

class StepWorkforceNeed extends StatelessWidget {
  const StepWorkforceNeed({super.key, required this.draftStore, this.store});
  final RequisitionDraftStore draftStore;
  final DemoStore? store;

  @override
  Widget build(BuildContext context) {
    if (store == null) return const SizedBox.shrink();
    final draft = draftStore.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tx(context, 'Workforce need', 'احتياج القوى العاملة'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          tx(
            context,
            'Document the staffing need, requested timing, and business justification used by approvers.',
            'وثّق احتياج التوظيف والتوقيت المطلوب والمبرر الذي سيظهر للموافقين.',
          ),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: context.tokens.textSecondary),
        ),
        const SizedBox(height: 26),
        LayoutBuilder(
          builder: (context, box) {
            final stack = box.maxWidth < 700;
            final reason = DropdownButtonFormField<String>(
              initialValue: draft.reason,
              decoration: InputDecoration(
                labelText: tx(context, 'Reason for hire', 'سبب التوظيف'),
                helperText: tx(
                  context,
                  'Controls approval evidence and reporting',
                  'يحدد أدلة الموافقة والتقارير',
                ),
              ),
              validator: (value) => value == null
                  ? tx(context, 'Select a reason', 'اختر سببًا')
                  : null,
              items:
                  [
                        ('New position', 'وظيفة جديدة'),
                        ('Replacement', 'إحلال موظف'),
                        ('Expansion', 'توسع'),
                        ('Seasonal / temporary', 'موسمي / مؤقت'),
                      ]
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.$1,
                          child: Text(tx(context, item.$1, item.$2)),
                        ),
                      )
                      .toList(growable: false),
              onChanged: (value) =>
                  draftStore.updateField((draft) => draft.reason = value),
            );
            final openings = TextFormField(
              initialValue: '${draft.openPositions}',
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: tx(context, 'Number of openings', 'عدد الوظائف'),
                helperText: tx(
                  context,
                  'Approved headcount requested',
                  'العدد المطلوب اعتماده',
                ),
              ),
              validator: (value) {
                final count = int.tryParse(value ?? '');
                if (count == null || count < 1) {
                  return tx(
                    context,
                    'Enter at least one opening',
                    'أدخل وظيفة واحدة على الأقل',
                  );
                }
                return null;
              },
              onChanged: (value) {
                final count = int.tryParse(value);
                if (count != null) {
                  draftStore.updateField(
                    (draft) => draft.openPositions = count,
                  );
                }
              },
            );
            return stack
                ? Column(
                    children: [reason, const SizedBox(height: 16), openings],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: reason),
                      const SizedBox(width: 16),
                      Expanded(child: openings),
                    ],
                  );
          },
        ),
        if (draft.reason == 'Replacement') ...[
          const SizedBox(height: 18),
          TextFormField(
            initialValue: draft.employeeBeingReplaced,
            decoration: InputDecoration(
              labelText: tx(
                context,
                'Employee or position being replaced',
                'الموظف أو الوظيفة المطلوب إحلالها',
              ),
            ),
            onChanged: (value) => draftStore.updateField(
              (draft) => draft.employeeBeingReplaced = value,
            ),
          ),
        ],
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, box) {
            final startDate = _DateField(
              label: tx(context, 'Expected start date', 'تاريخ بدء العمل'),
              value: draft.expectedStartDate,
              onSelected: (value) => draftStore.updateField(
                (draft) => draft.expectedStartDate = value,
              ),
            );
            final deadline = _DateField(
              label: tx(context, 'Hiring deadline', 'الموعد النهائي للتعيين'),
              value: draft.hiringDeadline,
              onSelected: (value) => draftStore.updateField(
                (draft) => draft.hiringDeadline = value,
              ),
            );
            return box.maxWidth < 700
                ? Column(
                    children: [startDate, const SizedBox(height: 16), deadline],
                  )
                : Row(
                    children: [
                      Expanded(child: startDate),
                      const SizedBox(width: 16),
                      Expanded(child: deadline),
                    ],
                  );
          },
        ),
        const SizedBox(height: 22),
        TextFormField(
          initialValue: draft.businessJustification,
          minLines: 4,
          maxLines: 7,
          validator: (value) => (value?.trim().length ?? 0) < 20
              ? tx(
                  context,
                  'Provide at least 20 characters for approvers',
                  'أدخل مبررًا لا يقل عن 20 حرفًا للموافقين',
                )
              : null,
          decoration: InputDecoration(
            labelText: tx(
              context,
              'Business justification',
              'مبرر احتياج التوظيف',
            ),
            alignLabelWithHint: true,
            helperText: tx(
              context,
              'Describe operational impact, vacancy risk, and required outcome.',
              'اشرح الأثر التشغيلي ومخاطر الشاغر والنتيجة المطلوبة.',
            ),
          ),
          onChanged: (value) => draftStore.updateField(
            (draft) => draft.businessJustification = value,
          ),
        ),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onSelected,
  });
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () async {
      final selected = await showDatePicker(
        context: context,
        initialDate: value ?? DateTime(2026, 9, 1),
        firstDate: DateTime(2026, 8, 7),
        lastDate: DateTime(2028),
      );
      if (selected != null) onSelected(selected);
    },
    borderRadius: BorderRadius.circular(8),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
      ),
      child: Text(
        value == null
            ? tx(context, 'Select date', 'اختر التاريخ')
            : '${value!.day.toString().padLeft(2, '0')}/${value!.month.toString().padLeft(2, '0')}/${value!.year}',
      ),
    ),
  );
}
