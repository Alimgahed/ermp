import 'package:flutter/material.dart';
import '../../../../core/design_system/enterprise_tokens.dart';
import '../../../../core/localization.dart';
import '../../../../store/requisition_draft_store.dart';
import '../../../../store/demo_store.dart';

class StepWorkflow extends StatelessWidget {
  const StepWorkflow({super.key, required this.draftStore, this.store});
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
          tx(context, 'Approval Workflow', 'مسار الموافقات'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tx(
            context,
            'The required approvals before this requisition can be published.',
            'الموافقات المطلوبة قبل نشر طلب التوظيف.',
          ),
        ),
        const SizedBox(height: 32),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx(
                    context,
                    '1. Line Manager Approval (automatic)',
                    '1. موافقة المدير المباشر (تلقائية)',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tx(
                    context,
                    '2. HR Business Partner',
                    '2. شريك أعمال الموارد البشرية',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tx(
                    context,
                    '3. Finance (budget verification)',
                    '3. الإدارة المالية (التحقق من الميزانية)',
                  ),
                  style: TextStyle(color: context.tokens.warning),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (draft.adHocApprovers.isNotEmpty) ...[
          Text(
            tx(context, 'Additional approvers', 'معتمدون إضافيون'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: draft.adHocApprovers
                .map(
                  (approver) => InputChip(
                    label: Text(enterpriseTx(context, approver)),
                    onDeleted: () => draftStore.updateField(
                      (item) => item.adHocApprovers.remove(approver),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: 16),
        ],
        OutlinedButton.icon(
          onPressed: () {
            final sequence = draft.adHocApprovers.length + 1;
            draftStore.updateField(
              (item) => item.adHocApprovers.add(
                'Department Delegate $sequence (Mock)',
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: Text(
            tx(context, 'Add Ad-hoc Approver', 'إضافة معتمد استثنائي'),
          ),
        ),
      ],
    );
  }
}
