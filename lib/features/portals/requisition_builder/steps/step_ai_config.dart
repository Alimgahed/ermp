import 'package:flutter/material.dart';
import '../../../../core/localization.dart';
import '../../../../store/requisition_draft_store.dart';
import '../../../../store/demo_store.dart';

class StepAiConfig extends StatelessWidget {
  const StepAiConfig({super.key, required this.draftStore, this.store});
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
          tx(context, 'AI Configuration', 'إعدادات الذكاء الاصطناعي'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tx(
            context,
            'Enable intelligent features for this requisition to accelerate screening.',
            'فعّل الخصائص الذكية لهذا الطلب لتسريع مراجعة المتقدمين.',
          ),
        ),
        const SizedBox(height: 32),
        SwitchListTile(
          title: Text(
            tx(
              context,
              'AI Candidate Matching',
              'مطابقة المرشحين بالذكاء الاصطناعي',
            ),
          ),
          subtitle: Text(
            tx(
              context,
              'Automatically recommend candidates from the database.',
              'اقتراح مرشحين تلقائيًا من قاعدة البيانات التجريبية.',
            ),
          ),
          value: draft.enableResumeMatching,
          onChanged: (value) => draftStore.updateField(
            (item) => item.enableResumeMatching = value,
          ),
        ),
        SwitchListTile(
          title: Text(
            tx(context, 'Auto-Screening (A/B/C)', 'الفرز الآلي (أ/ب/ج)'),
          ),
          subtitle: Text(
            tx(
              context,
              'Use AI to grade inbound applications.',
              'استخدم الذكاء الاصطناعي لتصنيف طلبات التقديم الواردة.',
            ),
          ),
          value: draft.enableAiRanking,
          onChanged: (value) =>
              draftStore.updateField((item) => item.enableAiRanking = value),
        ),
        const SizedBox(height: 12),
        Text(
          tx(
            context,
            'AI Recommendation (Demo) · settings are stored in this draft only.',
            'توصية الذكاء الاصطناعي (تجريبية) · تُحفظ الإعدادات داخل هذه المسودة فقط.',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
