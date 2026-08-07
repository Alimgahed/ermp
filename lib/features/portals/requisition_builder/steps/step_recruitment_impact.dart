import 'package:flutter/material.dart';
import '../../../../core/design_system/enterprise_tokens.dart';
import '../../../../core/localization.dart';
import '../../../../store/requisition_draft_store.dart';
import '../../../../store/demo_store.dart';

class StepRecruitmentImpact extends StatelessWidget {
  const StepRecruitmentImpact({
    super.key,
    required this.draftStore,
    this.store,
  });
  final RequisitionDraftStore draftStore;
  final DemoStore? store;

  @override
  Widget build(BuildContext context) {
    if (store == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tx(context, 'Recruitment Impact', 'أثر التوظيف'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tx(
            context,
            'Summary of SLA and capacity impact for this hire.',
            'ملخص أثر هذا التعيين على مستوى الخدمة والقدرة التشغيلية.',
          ),
        ),
        const SizedBox(height: 32),
        LayoutBuilder(
          builder: (context, constraints) {
            final timeCard = _ImpactCard(
              label: tx(
                context,
                'Estimated Time to Fill',
                'المدة المتوقعة لشغل الوظيفة',
              ),
              value: tx(context, '45 days', '45 يومًا'),
            );
            final readinessCard = _ImpactCard(
              label: tx(context, 'Readiness Score', 'درجة الجاهزية'),
              value: '85%',
              valueColor: context.tokens.success,
            );
            if (constraints.maxWidth < 620) {
              return Column(
                children: [timeCard, const SizedBox(height: 16), readinessCard],
              );
            }
            return Row(
              children: [
                Expanded(child: timeCard),
                const SizedBox(width: 16),
                Expanded(child: readinessCard),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ImpactCard extends StatelessWidget {
  const _ImpactCard({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.tokens.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: valueColor),
          ),
        ],
      ),
    ),
  );
}
