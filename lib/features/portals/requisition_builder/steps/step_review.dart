import 'package:flutter/material.dart';

import '../../../../core/design_system/enterprise_tokens.dart';
import '../../../../core/localization.dart';
import '../../../../core/ui.dart';
import '../../../../store/demo_store.dart';
import '../../../../store/requisition_draft_store.dart';

class StepReview extends StatelessWidget {
  const StepReview({super.key, required this.draftStore, this.store});
  final RequisitionDraftStore draftStore;
  final DemoStore? store;

  @override
  Widget build(BuildContext context) {
    if (store == null) return const SizedBox.shrink();
    final draft = draftStore.draft;
    final department = store!.masterData.departments[draft.departmentId]?.name;
    final ready =
        draft.title?.trim().isNotEmpty == true && draft.departmentId != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tx(context, 'Review & submit', 'المراجعة والإرسال'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          tx(
            context,
            'Confirm the request, approval route, and demo integrations before submission.',
            'راجع الطلب ومسار الموافقات والتكاملات التجريبية قبل الإرسال.',
          ),
          style: TextStyle(color: context.tokens.textSecondary),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: ready
                ? context.tokens.success.withValues(alpha: .08)
                : context.tokens.warning.withValues(alpha: .08),
            border: Border.all(
              color: ready ? context.tokens.success : context.tokens.warning,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                ready ? Icons.verified_outlined : Icons.warning_amber_rounded,
                color: ready ? context.tokens.success : context.tokens.warning,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ready
                      ? tx(
                          context,
                          'Core request data is ready for the approval workflow.',
                          'البيانات الأساسية جاهزة للانتقال إلى مسار الموافقات.',
                        )
                      : tx(
                          context,
                          'Return to Basic information and complete the required fields.',
                          'ارجع إلى المعلومات الأساسية وأكمل الحقول المطلوبة.',
                        ),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _ReviewSection(
          title: tx(context, 'Request', 'الطلب'),
          rows: [
            (tx(context, 'Job title', 'المسمى الوظيفي'), draft.title ?? '—'),
            (tx(context, 'Department', 'القسم'), department ?? '—'),
            (tx(context, 'Openings', 'عدد الوظائف'), '${draft.openPositions}'),
            (
              tx(context, 'Priority', 'الأولوية'),
              enterpriseTx(context, draft.priority),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ReviewSection(
          title: tx(context, 'Controls & automation', 'الضوابط والأتمتة'),
          rows: [
            (
              tx(context, 'Budget status', 'حالة الميزانية'),
              enterpriseTx(context, draft.budgetStatus),
            ),
            (
              tx(context, 'Publishing channels', 'قنوات النشر'),
              '${draft.publishingChannels.length}',
            ),
            (
              tx(context, 'Interview rounds', 'مراحل المقابلات'),
              '${draft.interviewRounds.length}',
            ),
            (
              tx(context, 'Minimum match score', 'الحد الأدنى للمطابقة'),
              '${draft.minMatchScore}%',
            ),
            (
              tx(context, 'Education', 'المؤهل التعليمي'),
              enterpriseTx(context, draft.educationRequired ?? 'Not specified'),
            ),
            (
              tx(context, 'Minimum experience', 'الحد الأدنى للخبرة'),
              tx(
                context,
                '${draft.minExperienceYears} years',
                '${draft.minExperienceYears} سنوات',
              ),
            ),
            (
              tx(context, 'AI candidate matching', 'مطابقة المرشحين الذكية'),
              tx(
                context,
                draft.enableResumeMatching ? 'Enabled · Demo' : 'Disabled',
                draft.enableResumeMatching ? 'مفعّلة · تجريبي' : 'غير مفعّلة',
              ),
            ),
            (
              tx(context, 'Additional approvers', 'المعتمدون الإضافيون'),
              '${draft.adHocApprovers.length}',
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.tokens.surfaceSubtle,
            border: Border.all(color: context.tokens.borderSubtle),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    tx(context, 'Approval route', 'مسار الموافقات'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  const DemoBadge(),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tx(
                  context,
                  'Hiring Manager → Department Director (Mock) → Conditional Finance (Mock) → HR approval → Publish',
                  'مدير التوظيف ← مدير القسم (تجريبي) ← المالية عند الحاجة (تجريبي) ← الموارد البشرية ← النشر',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tx(
                  context,
                  'Submission creates an immutable audit and activity event in the demo session.',
                  'ينشئ الإرسال حدث مراجعة ونشاط غير قابل للتعديل داخل جلسة العرض.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({required this.title, required this.rows});
  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      border: Border.all(color: context.tokens.borderSubtle),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 12),
        ...rows.map(
          (row) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    row.$1,
                    style: TextStyle(color: context.tokens.textSecondary),
                  ),
                ),
                const SizedBox(width: 16),
                Flexible(
                  child: Text(
                    row.$2,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
