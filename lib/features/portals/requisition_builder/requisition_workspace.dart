// ignore_for_file: unused_element, unused_field, unused_local_variable, unused_import, deprecated_member_use, use_build_context_synchronously
import 'package:flutter/material.dart';

import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';
import '../../../core/ui.dart';
import '../../../store/demo_store.dart';
import '../../../models/domain.dart';
import '../../../store/requisition_draft_store.dart';
import 'steps/step_ai_config.dart';
import 'steps/step_basic_info.dart';
import 'steps/step_compensation.dart';
import 'steps/step_interviews.dart';
import 'steps/step_publishing.dart';
import 'steps/step_recruitment_impact.dart';
import 'steps/step_requirements.dart';
import 'steps/step_review.dart';
import 'steps/step_screening.dart';
import 'steps/step_workflow.dart';
import 'steps/step_workforce_need.dart';

class RequisitionWorkspace extends StatefulWidget {
  const RequisitionWorkspace({super.key, required this.store, this.initialRequest, this.requisition});
  final DemoStore store;
  final HiringRequest? initialRequest;
  final Requisition? requisition;

  @override
  State<RequisitionWorkspace> createState() => _RequisitionWorkspaceState();
}

class _RequisitionWorkspaceState extends State<RequisitionWorkspace> {
  late final RequisitionDraftStore _draftStore;
  final _formKey = GlobalKey<FormState>();
  late int _currentStep;

  @override
  void initState() {
    super.initState();
    _draftStore = RequisitionDraftStore();
    String? draftId = widget.initialRequest?.draftId ?? widget.requisition?.configuration['draftId'];
    if (draftId != null) {
      final existingDraft = widget.store.getRequisitionDraft(draftId);
      if (existingDraft != null) {
        _draftStore.loadDraft(existingDraft);
      }
    }
    
    if (widget.store.role == AppRole.manager) {
      _currentStep = 0;
    } else {
      _currentStep = 2; // Jump to Compensation if HR is picking up the drafted request
    }
  }

  List<_ComposerStep> get _steps {
    if (widget.store.role == AppRole.manager) {
      return const [
        _ComposerStep('Basic information', 'المعلومات الأساسية', Icons.badge_outlined),
        _ComposerStep('Workforce need', 'احتياج القوى العاملة', Icons.groups_outlined),
        _ComposerStep('Candidate requirements', 'متطلبات المرشح', Icons.fact_check_outlined),
        _ComposerStep('Review & submit', 'المراجعة والإرسال', Icons.verified_outlined),
      ];
    }
    return const [
      _ComposerStep('Basic information', 'المعلومات الأساسية', Icons.badge_outlined),
      _ComposerStep('Workforce need', 'احتياج القوى العاملة', Icons.groups_outlined),
      _ComposerStep('Compensation & budget', 'التعويضات والميزانية', Icons.account_balance_wallet_outlined),
      _ComposerStep('Candidate requirements', 'متطلبات المرشح', Icons.fact_check_outlined),
      _ComposerStep('Screening questions', 'أسئلة الفرز', Icons.rule_outlined),
      _ComposerStep('Publishing', 'النشر', Icons.campaign_outlined),
      _ComposerStep('Interviews', 'المقابلات', Icons.calendar_month_outlined),
      _ComposerStep('AI configuration', 'إعدادات الذكاء الاصطناعي', Icons.auto_awesome_outlined),
      _ComposerStep('Approval workflow', 'مسار الموافقات', Icons.account_tree_outlined),
      _ComposerStep('Recruitment impact', 'أثر التوظيف', Icons.analytics_outlined),
      _ComposerStep('Review & submit', 'المراجعة والإرسال', Icons.verified_outlined),
    ];
  }

  @override
  void dispose() {
    _draftStore.dispose();
    super.dispose();
  }

  String _label(BuildContext context, _ComposerStep step) =>
      tx(context, step.en, step.ar);

  Widget _buildActiveStep() {
    if (widget.store.role == AppRole.manager) {
      final step = switch (_currentStep) {
        0 => StepBasicInfo(draftStore: _draftStore, store: widget.store),
        1 => StepWorkforceNeed(draftStore: _draftStore, store: widget.store),
        2 => StepRequirements(draftStore: _draftStore, store: widget.store),
        3 => StepReview(draftStore: _draftStore, store: widget.store),
        _ => const SizedBox.shrink(),
      };
      
      if (widget.initialRequest?.stage == RequestStage.returnedForRevision && widget.initialRequest?.comments.isNotEmpty == true) {
        final comment = widget.initialRequest!.comments.last;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.assignment_return, color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx(
                            context,
                            'Returned for Revision',
                            'تمت الإعادة للمراجعة',
                          ),
                          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          comment.message,
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            step, 
          ],
        );
      }
      return step;
    }
    
    final step = switch (_currentStep) {
      0 => StepBasicInfo(draftStore: _draftStore, store: widget.store),
      1 => StepWorkforceNeed(draftStore: _draftStore, store: widget.store),
      2 => StepCompensation(draftStore: _draftStore, store: widget.store),
      3 => StepRequirements(draftStore: _draftStore, store: widget.store),
      4 => StepScreening(draftStore: _draftStore, store: widget.store),
      5 => StepPublishing(draftStore: _draftStore, store: widget.store),
      6 => StepInterviews(draftStore: _draftStore, store: widget.store),
      7 => StepAiConfig(draftStore: _draftStore, store: widget.store),
      8 => StepWorkflow(draftStore: _draftStore, store: widget.store),
      9 => StepRecruitmentImpact(draftStore: _draftStore, store: widget.store),
      10 => StepReview(draftStore: _draftStore, store: widget.store),
      _ => const SizedBox.shrink(),
    };

    if (_currentStep == 0 || _currentStep == 1 || _currentStep == 3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tx(
                      context,
                      'This section was completed by the Hiring Manager and is read-only.',
                      'تم إكمال هذا القسم بواسطة مدير التوظيف ولا يمكن تعديله.',
                    ),
                    style: const TextStyle(color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),
          IgnorePointer(
            ignoring: true,
            child: Opacity(opacity: 0.7, child: step),
          ),
        ],
      );
    }
    return step;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final showSummary = width >= 1420;
    final compactNavigation = width < 1160;
    final progress = (_currentStep + 1) / _steps.length;

    return Scaffold(
      backgroundColor: context.tokens.canvas,
      appBar: AppBar(
        toolbarHeight: 68,
        leading: IconButton(
          tooltip: tx(context, 'Close composer', 'إغلاق إنشاء الطلب'),
          onPressed: () => Navigator.of(context).pop(),
          icon: Directionality.of(context) == TextDirection.rtl
              ? const Icon(Icons.arrow_forward)
              : const Icon(Icons.arrow_back),
        ),
        titleSpacing: 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tx(context, 'Create hiring request', 'إنشاء طلب توظيف'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              '${tx(context, 'Draft', 'مسودة')} · ${tx(context, 'Step', 'الخطوة')} ${_currentStep + 1} ${tx(context, 'of', 'من')} ${_steps.length}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.tokens.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () {
              _draftStore.loadTemplate('TMP-1');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    tx(
                      context,
                      'Smart suggestions applied · AI Recommendation (Demo)',
                      'تم تطبيق الاقتراحات الذكية · توصية ذكاء اصطناعي (تجريبي)',
                    ),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.auto_awesome_outlined, size: 18),
            label: Text(tx(context, 'Smart suggestions', 'اقتراحات ذكية')),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  tx(
                    context,
                    'Draft saved for this demo session',
                    'تم حفظ المسودة لجلسة العرض الحالية',
                  ),
                ),
              ),
            ),
            icon: const Icon(Icons.save_outlined, size: 18),
            label: Text(tx(context, 'Save draft', 'حفظ المسودة')),
          ),
          const SizedBox(width: 16),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 3,
            backgroundColor: context.tokens.surfaceStrong,
          ),
        ),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: compactNavigation ? 84 : 252,
            child: _ComposerNavigation(
              steps: _steps,
              currentStep: _currentStep,
              compact: compactNavigation,
              labelFor: (step) => _label(context, step),
              onSelect: (index) {
                if (index <= _currentStep) {
                  setState(() => _currentStep = index);
                }
              },
            ),
          ),
          VerticalDivider(width: 1, color: context.tokens.borderSubtle),
          Expanded(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: width >= 1280 ? 36 : 24,
                        vertical: 28,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: context.tokens.surfaceBase,
                              border: Border.all(
                                color: context.tokens.borderSubtle,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(width < 1160 ? 22 : 30),
                              child: ListenableBuilder(
                                listenable: _draftStore,
                                builder: (context, child) => _buildActiveStep(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _ComposerFooter(
                    currentStep: _currentStep,
                    totalSteps: _steps.length,
                    onBack: _currentStep == 0
                        ? null
                        : () => setState(() => _currentStep--),
                    onContinue: _continue,
                    onSummary: () => _showSummary(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _continue() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
      return;
    }
    _submit();
  }

  void _submit() {
    final draft = _draftStore.draft;
    final department =
        widget.store.masterData.departments[draft.departmentId]?.name;
    final currency = draft.currencyCode ?? 'EGP';
    final salary = draft.minSalary == null && draft.maxSalary == null
        ? '$currency —'
        : '$currency ${_formatNum(draft.minSalary)} – ${_formatNum(draft.maxSalary)}';
        
    if (widget.store.role == AppRole.manager) {
      final req = HiringRequest(
        id: widget.initialRequest?.id ?? 'REQ-${DateTime.now().millisecondsSinceEpoch}',
        title: draft.title?.trim().isNotEmpty == true ? draft.title!.trim() : 'New role',
        department: department ?? 'Clinical Services',
        budget: salary,
        stage: RequestStage.submitted,
        createdAt: widget.initialRequest?.createdAt ?? DateTime.now(),
        priority: RequestPriority.high,
        draftId: draft.id,
        stageHistory: [
          ...(widget.initialRequest?.stageHistory ?? []),
          StageHistory(
            stage: RequestStage.submitted,
            ownerId: 'Current Manager',
            startedAt: DateTime.now(),
            completedAt: DateTime.now(),
            slaTargetHours: 24,
            isOverdue: false,
          ),
          StageHistory(
            stage: RequestStage.recruiterReview,
            ownerId: 'POOL',
            startedAt: DateTime.now(),
            slaTargetHours: 24,
            isOverdue: false,
          )
        ],
        timeline: [
          ...(widget.initialRequest?.timeline ?? [ApprovalTimelineEvent(action: 'Created', actor: 'Current Manager', time: DateTime.now())]),
          ApprovalTimelineEvent(action: 'Submitted', actor: 'Current Manager', time: DateTime.now()),
        ],
        comments: widget.initialRequest?.comments ?? const [],
      );
      widget.store.submitHiringRequest(req, draft);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tx(
              context,
              'Hiring Request submitted to Recruitment Inbox',
              'تم إرسال طلب التوظيف إلى صندوق بريد التوظيف',
            ),
          ),
        ),
      );
    } else {
      if (widget.requisition != null) {
        widget.store.updateAndPublishRequisition(widget.requisition!, draft);
      } else {
        widget.store.createRequisition(
          draft.title?.trim().isNotEmpty == true ? draft.title!.trim() : 'New role',
          department ?? 'Clinical Services',
          salary,
          draft.budgetCode ?? draft.budgetStatus,
          skills: draft.skills
              .map(
                (skill) => skill.customName?.trim().isNotEmpty == true
                    ? skill.customName!.trim()
                    : widget.store.masterData.enterpriseSkills[skill.skillId]?.name,
              )
              .whereType<String>()
              .toList(growable: false),
          expiry: draft.expiryDate,
          publishingChannels: draft.publishingChannels,
          configuration: {
            'education': draft.educationRequired ?? 'Not specified',
            'minimumExperienceYears': '${draft.minExperienceYears}',
            'resumeMatching': '${draft.enableResumeMatching}',
            'aiRanking': '${draft.enableAiRanking}',
            'minimumMatchScore': '${draft.minMatchScore}',
            'interviewRounds': '${draft.interviewRounds.length}',
            'adHocApprovers': draft.adHocApprovers.join(', '),
          },
        );
      }
      
      if (widget.initialRequest != null) {
        widget.store.closeRequest(widget.initialRequest!.id);
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tx(
              context,
              'Requisition published successfully',
              'تم نشر طلب التوظيف بنجاح',
            ),
          ),
        ),
      );
    }
    
    Navigator.of(context).pop();
  }

  void _showSummary(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .72,
        child: _LiveSummary(store: widget.store, draftStore: _draftStore),
      ),
    ),
  );
}

class _ComposerStep {
  const _ComposerStep(this.en, this.ar, this.icon);
  final String en;
  final String ar;
  final IconData icon;
}

class _ComposerNavigation extends StatelessWidget {
  const _ComposerNavigation({
    required this.steps,
    required this.currentStep,
    required this.compact,
    required this.labelFor,
    required this.onSelect,
  });
  final List<_ComposerStep> steps;
  final int currentStep;
  final bool compact;
  final String Function(_ComposerStep step) labelFor;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.tokens.surfaceSubtle,
    child: ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: 18,
      ),
      itemCount: steps.length,
      itemBuilder: (context, index) {
        final step = steps[index];
        final active = index == currentStep;
        final complete = index < currentStep;
        final enabled = index <= currentStep;
        final label = labelFor(step);
        return Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Tooltip(
            message: label,
            child: Semantics(
              button: enabled,
              selected: active,
              label:
                  '$label, ${complete
                      ? tx(context, 'completed', 'مكتملة')
                      : active
                      ? tx(context, 'current step', 'الخطوة الحالية')
                      : tx(context, 'not started', 'لم تبدأ')}',
              child: InkWell(
                onTap: enabled ? () => onSelect(index) : null,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 46),
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 0 : 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? context.tokens.navSelected.withValues(alpha: .10)
                        : null,
                    border: Border.all(
                      color: active
                          ? context.tokens.focusRing
                          : Colors.transparent,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: compact
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: complete
                              ? context.tokens.success
                              : active
                              ? context.tokens.info
                              : context.tokens.surfaceStrong,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          complete ? Icons.check : step.icon,
                          size: 15,
                          color: complete || active
                              ? Theme.of(context).colorScheme.onPrimary
                              : context.tokens.textSecondary,
                        ),
                      ),
                      if (!compact) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 2,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: enabled
                                  ? context.tokens.textPrimary
                                  : context.tokens.textTertiary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _ComposerFooter extends StatelessWidget {
  const _ComposerFooter({
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
    required this.onContinue,
    required this.onSummary,
  });
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBack;
  final VoidCallback onContinue;
  final VoidCallback? onSummary;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    decoration: BoxDecoration(
      color: context.tokens.surfaceRaised,
      border: Border(top: BorderSide(color: context.tokens.borderSubtle)),
    ),
    child: Row(
      children: [
        if (onSummary != null)
          TextButton.icon(
            onPressed: onSummary,
            icon: const Icon(Icons.summarize_outlined),
            label: Text(tx(context, 'View summary', 'عرض الملخص')),
          ),
        const Spacer(),
        if (onBack != null) ...[
          OutlinedButton(
            onPressed: onBack,
            child: Text(tx(context, 'Back', 'السابق')),
          ),
          const SizedBox(width: 10),
        ],
        FilledButton.icon(
          onPressed: onContinue,
          icon: Icon(
            currentStep == totalSteps - 1
                ? Icons.send_outlined
                : Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_back
                : Icons.arrow_forward,
          ),
          label: Text(
            currentStep == totalSteps - 1
                ? tx(context, 'Submit requisition', 'إرسال طلب التوظيف')
                : tx(context, 'Continue', 'متابعة'),
          ),
        ),
      ],
    ),
  );
}

class _LiveSummary extends StatelessWidget {
  const _LiveSummary({required this.store, required this.draftStore});
  final DemoStore store;
  final RequisitionDraftStore draftStore;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draftStore,
    builder: (context, _) {
      final draft = draftStore.draft;
      final department = store.masterData.departments[draft.departmentId]?.name;
      return ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Row(
            children: [
              Icon(Icons.summarize_outlined, color: context.tokens.info),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  tx(context, 'Request summary', 'ملخص الطلب'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const DemoBadge(),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            tx(
              context,
              'Updates as you complete the request.',
              'يتحدث الملخص أثناء استكمال الطلب.',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 22),
          _SummaryItem(
            tx(context, 'Job title', 'المسمى الوظيفي'),
            draft.title ?? '—',
          ),
          _SummaryItem(tx(context, 'Department', 'القسم'), department ?? '—'),
          _SummaryItem(
            tx(context, 'Salary range', 'نطاق الراتب'),
            draft.minSalary == null && draft.maxSalary == null
                ? '—'
                : '${draft.currencyCode ?? 'EGP'} ${_formatNum(draft.minSalary)} – ${_formatNum(draft.maxSalary)}',
          ),
          _SummaryItem(
            tx(context, 'Budget status', 'حالة الميزانية'),
            enterpriseTx(context, draft.budgetStatus),
            color: draft.budgetStatus == 'Approved'
                ? context.tokens.success
                : context.tokens.warning,
          ),
          _SummaryItem(
            tx(context, 'Required skills', 'المهارات المطلوبة'),
            '${draft.skills.length}',
          ),
          _SummaryItem(
            tx(context, 'Screening questions', 'أسئلة الفرز'),
            '${draft.screeningQuestions.length}',
          ),
          _SummaryItem(
            tx(context, 'Resume matching', 'مطابقة السيرة الذاتية'),
            draft.enableResumeMatching
                ? tx(
                    context,
                    'Enabled · AI Demo',
                    'مفعلة · ذكاء اصطناعي تجريبي',
                  )
                : tx(context, 'Disabled', 'غير مفعلة'),
          ),
          const Divider(height: 28),
          Text(
            tx(context, 'Approval preview', 'معاينة مسار الموافقات'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            tx(
              context,
              'Hiring Manager → Department Director (Mock) → HR approval',
              'مدير التوظيف ← مدير القسم (تجريبي) ← موافقة الموارد البشرية',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );
    },
  );
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem(this.label, this.value, {this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.tokens.textSecondary),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.w600, color: color),
        ),
      ],
    ),
  );
}

String _formatNum(num? value) {
  if (value == null) return '—';
  final digits = value.toStringAsFixed(0);
  return digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
}
