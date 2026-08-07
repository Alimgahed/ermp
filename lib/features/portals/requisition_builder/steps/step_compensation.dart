import 'package:flutter/material.dart';
import '../../../../core/localization.dart';
import '../../../../store/requisition_draft_store.dart';
import '../../../../store/demo_store.dart';
import 'thousands_formatter.dart';

class StepCompensation extends StatelessWidget {
  const StepCompensation({super.key, required this.draftStore, this.store});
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
          tx(context, 'Compensation & Budget', 'التعويضات والميزانية'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tx(
            context,
            'Define the budget and salary limits. High salary ranges may require additional Finance approval.',
            'حدد الميزانية ونطاق الراتب. قد تتطلب الرواتب المرتفعة موافقة إضافية من الإدارة المالية.',
          ),
        ),
        const SizedBox(height: 32),

        _CompensationFields(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: draft.minSalary?.toString().replaceAllMapped(
                  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                  (Match m) => '${m[1]},',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsSeparatorInputFormatter()],
                validator: (val) => val == null || val.isEmpty
                    ? tx(context, 'This field is required', 'هذا الحقل مطلوب')
                    : null,
                decoration: InputDecoration(
                  labelText: tx(
                    context,
                    'Minimum Salary',
                    'الحد الأدنى للراتب',
                  ),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (val) {
                  final v = double.tryParse(val.replaceAll(',', ''));
                  if (v != null) {
                    draftStore.updateField((d) {
                      d.minSalary = v;
                      if (v > 100000) {
                        d.budgetStatus = 'Requires Finance Approval';
                      } else {
                        d.budgetStatus = 'Within Pre-Approved Budget';
                      }
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                initialValue: draft.maxSalary?.toString().replaceAllMapped(
                  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                  (Match m) => '${m[1]},',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsSeparatorInputFormatter()],
                validator: (val) => val == null || val.isEmpty
                    ? tx(context, 'This field is required', 'هذا الحقل مطلوب')
                    : null,
                decoration: InputDecoration(
                  labelText: tx(
                    context,
                    'Maximum Salary',
                    'الحد الأقصى للراتب',
                  ),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (val) {
                  final v = double.tryParse(val.replaceAll(',', ''));
                  if (v != null) {
                    draftStore.updateField((d) => d.maxSalary = v);
                  }
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.currencyCode,
                validator: (val) => val == null
                    ? tx(context, 'This field is required', 'هذا الحقل مطلوب')
                    : null,
                decoration: InputDecoration(
                  labelText: tx(context, 'Currency', 'العملة'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.currencies.values
                    .map(
                      (c) =>
                          DropdownMenuItem(value: c.code, child: Text(c.code)),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.currencyCode = val),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        _CompensationFields(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.budgetCode,
                decoration: InputDecoration(
                  labelText: tx(context, 'Budget Code', 'رمز الميزانية'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.budgetCodes.values
                    .map(
                      (b) =>
                          DropdownMenuItem(value: b.code, child: Text(b.name)),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.budgetCode = val),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.costCenterCode,
                decoration: InputDecoration(
                  labelText: tx(context, 'Cost Center', 'مركز التكلفة'),
                  border: const OutlineInputBorder(),
                ),
                items: ms.costCenters.values
                    .map(
                      (c) =>
                          DropdownMenuItem(value: c.code, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (val) =>
                    draftStore.updateField((d) => d.costCenterCode = val),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CompensationFields extends StatelessWidget {
  const _CompensationFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 860) return Row(children: children);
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
