// ignore_for_file: unused_element, unused_field, unused_local_variable, unused_import, deprecated_member_use, use_build_context_synchronously
import 'package:flutter/material.dart';

import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';
import 'shared/journey_tracker.dart';
import 'shared/new_hiring_request_wizard.dart';

/// Enterprise hiring-manager decision surface.
///
/// The workspace contains presentation state only. Scorecard submission is
/// delegated to [DemoStore], preserving the canonical command and audit path.
class EnterpriseManagerWorkspace extends StatefulWidget {
  const EnterpriseManagerWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseManagerWorkspace> createState() =>
      _EnterpriseManagerWorkspaceState();
}

class _EnterpriseManagerWorkspaceState extends State<EnterpriseManagerWorkspace> {
  final _searchController = TextEditingController();
  final Set<String> _selectedCandidates = {};
  String _query = '';
  ApplicationStage? _stage;
  bool _showOnlyActionable = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Candidate> get _assignedCandidates {
    final query = _query.trim().toLowerCase();
    final result = widget.store.candidates
        .where((candidate) {
          final isManagerVisible = candidate.stage.index >= ApplicationStage.shortlisted.index || candidate.stage == ApplicationStage.rejected;
          if (!isManagerVisible) return false;

          final matchesQuery =
              query.isEmpty ||
              '${candidate.name} ${candidate.id} ${candidate.department} ${candidate.skills.join(' ')}'
                  .toLowerCase()
                  .contains(query);
          final matchesStage = _stage == null || candidate.stage == _stage;
          final actionable =
              !_showOnlyActionable ||
              candidate.stage == ApplicationStage.shortlisted ||
              candidate.stage == ApplicationStage.interview;
          return matchesQuery && matchesStage && actionable;
        })
        .toList(growable: false);
    result.sort((a, b) {
      if (a.feedbackLocked != b.feedbackLocked) {
        return a.feedbackLocked ? 1 : -1;
      }
      return b.overallScore.compareTo(a.overallScore);
    });
    return result;
  }

  List<Candidate> get _selected => widget.store.candidates
      .where((candidate) => _selectedCandidates.contains(candidate.id))
      .take(4)
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final candidates = _assignedCandidates;
    final interviews = widget.store.candidates
        .where((candidate) => candidate.stage == ApplicationStage.interview)
        .toList(growable: false);
    final width = MediaQuery.sizeOf(context).width;

    return Semantics(
      container: true,
      label: tx(
        context,
        'Hiring manager decision workspace',
        'مساحة قرارات مدير التوظيف',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            eyebrow: tx(
              context,
              'Manager decision center',
              'مركز قرارات المدير',
            ),
            contextLabel: tx(
              context,
              'Hiring Manager / My work',
              'مدير التوظيف / مهامي',
            ),
            title: tx(context, 'Decisions waiting for you', 'قرارات بانتظارك'),
            subtitle: tx(
              context,
              'Prioritize candidate evidence, panel feedback, and requisition approvals that are blocking hiring.',
              'رتّب أولويات أدلة المرشحين وتقييمات اللجان وموافقات طلبات التوظيف التي تعيق التعيين.',
            ),
            trailing: const DemoBadge(),
          ),
          _buildDecisionsTab(candidates, interviews, width, context),
        ],
      ),
    );
  }

  Widget _buildDecisionsTab(List<Candidate> candidates, List<Candidate> interviews, double width, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ManagerCommandBar(
            controller: _searchController,
            stage: _stage,
            actionableOnly: _showOnlyActionable,
            resultCount: candidates.length,
            onSearch: (value) => setState(() => _query = value),
            onStageChanged: (value) => setState(() => _stage = value),
            onActionableChanged: (value) =>
                setState(() => _showOnlyActionable = value),
            onClear: () => setState(() {
              _query = '';
              _searchController.clear();
              _stage = null;
              _showOnlyActionable = false;
            }),
          ),
          const SizedBox(height: 14),
          _ManagerKpiStrip(store: widget.store),
          const SizedBox(height: 16),
          if (width >= 1000)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 8,
                  child: _DecisionWorklist(
                    candidates: candidates,
                    onOpenScorecard: _openScorecard,
                    onOpenAi: _openAiInsights,
                    onRequestOffer: _requestOffer,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      _ManagerSlaPanel(items: widget.store.sla),
                      const SizedBox(height: 16),
                      _PanelReadinessPanel(candidates: interviews),
                    ],
                  ),
                ),
              ],
            )
          else ...[
            _DecisionWorklist(
              candidates: candidates,
              onOpenScorecard: _openScorecard,
              onOpenAi: _openAiInsights,
              onRequestOffer: _requestOffer,
            ),
            const SizedBox(height: 16),
            _ManagerSlaPanel(items: widget.store.sla),
            const SizedBox(height: 16),
            _PanelReadinessPanel(candidates: interviews),
          ],
          const SizedBox(height: 16),
          _RequisitionApprovalPanel(requisitions: widget.store.requisitions),
          const SizedBox(height: 16),
          if (_selectedCandidates.isNotEmpty) ...[
            _ManagerSelectionBar(
              count: _selectedCandidates.length,
              canCompare: _selectedCandidates.length >= 2,
              onCompare: _openComparison,
              onClear: () => setState(_selectedCandidates.clear),
            ),
            const SizedBox(height: 12),
          ],
          _AssignedCandidateTable(
            candidates: candidates,
            selectedIds: _selectedCandidates,
            onSelectionChanged: _toggleCandidate,
            onSelectAll: _toggleAll,
            onOpenScorecard: _openScorecard,
            onOpenAi: _openAiInsights,
          ),
          const SizedBox(height: 16),
          _InterviewAssignmentPanel(
            candidates: interviews,
            onOpenScorecard: _openScorecard,
          ),
          const SizedBox(height: 12),
          Text(
            tx(
              context,
              'Operational evidence, assignment details, and integrations are seeded for demonstration · DEMO / MOCK',
              'أدلة التشغيل وتفاصيل التكليف والتكاملات بيانات تجريبية للعرض · تجريبي',
            ),
            style: TextStyle(fontSize: 11, color: context.tokens.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanningTab(BuildContext context) {
    final requests = widget.store.hiringRequests;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tx(context, 'Hiring Requests', 'طلبات التوظيف'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              FilledButton.icon(
                onPressed: _createNewRequest,
                icon: const Icon(Icons.add),
                label: Text(tx(context, 'New Request', 'طلب جديد')),
                style: FilledButton.styleFrom(
                  backgroundColor: context.tokens.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...requests.map((r) => _buildRequestCard(r)),
        ],
      ),
    );
  }

  Widget _buildRequestCard(HiringRequest req) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: context.tokens.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  req.title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                StatusPill(req.stage.label, _stageColor(req.stage)),
              ],
            ),
            const SizedBox(height: 8),
            Text('${req.department} • Budget: ${req.budget} • Submitted: ${req.createdAt.toString().split(' ')[0]}'),
            const SizedBox(height: 16),
            JourneyTracker(
              entityName: req.title,
              stages: const ['Draft', 'Dept Approval', 'Finance', 'HR Review', 'Approved'],
              currentStageIndex: _stageIndex(req.stage),
            ),
          ],
        ),
      ),
    );
  }

  int _stageIndex(RequestStage stage) {
    switch (stage) {
      case RequestStage.draft: return 0;
      case RequestStage.submitted:
      case RequestStage.recruiterReview:
      case RequestStage.returnedForRevision:
        return 1;
      case RequestStage.recruitmentConfiguration:
      case RequestStage.pendingPublish:
        return 2;
      case RequestStage.published:
      case RequestStage.closed:
        return 3;
    }
  }

  Color _stageColor(RequestStage stage) {
    switch (stage) {
      case RequestStage.draft: return Colors.grey;
      case RequestStage.submitted:
      case RequestStage.recruiterReview:
      case RequestStage.recruitmentConfiguration:
      case RequestStage.pendingPublish: return Colors.blue;
      case RequestStage.returnedForRevision: return Colors.orange;
      case RequestStage.published: return Colors.green;
      case RequestStage.closed: return Colors.grey.shade700;
    }
  }

  void _createNewRequest() {
    showDialog<void>(
      context: context,
      builder: (_) => NewHiringRequestWizard(store: widget.store),
    );
  }

  void _toggleCandidate(Candidate candidate, bool selected) => setState(() {
    if (selected) {
      _selectedCandidates.add(candidate.id);
    } else {
      _selectedCandidates.remove(candidate.id);
    }
  });

  void _toggleAll(List<Candidate> candidates, bool selected) => setState(() {
    if (selected) {
      _selectedCandidates.addAll(candidates.map((item) => item.id));
    } else {
      _selectedCandidates.removeAll(candidates.map((item) => item.id));
    }
  });

  Future<void> _openScorecard(Candidate candidate) async {
    await showDialog<void>(
      context: context,
      builder: (context) =>
          _ManagerScorecardDialog(store: widget.store, candidate: candidate),
    );
    if (mounted) setState(() {});
  }

  void _openAiInsights(Candidate candidate) => showDialog<void>(
    context: context,
    builder: (context) => _ManagerAiDialog(candidate: candidate),
  );

  void _openComparison() {
    final candidates = _selected;
    if (candidates.length < 2) return;
    showDialog<void>(
      context: context,
      builder: (context) => _ManagerComparisonDialog(candidates: candidates),
    );
  }

  void _requestOffer(Candidate candidate) {
    widget.store.requestOffer(candidate);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tx(
            context,
            'Offer draft approved and routed to HR for final review · DEMO / MOCK',
            'تمت الموافقة على مسودة العرض وتحويلها للموارد البشرية للمراجعة النهائية · تجريبي / محاكاة',
          ),
        ),
      ),
    );
    setState(() {});
  }
}

class _ManagerCommandBar extends StatelessWidget {
  const _ManagerCommandBar({
    required this.controller,
    required this.stage,
    required this.actionableOnly,
    required this.resultCount,
    required this.onSearch,
    required this.onStageChanged,
    required this.onActionableChanged,
    required this.onClear,
  });
  final TextEditingController controller;
  final ApplicationStage? stage;
  final bool actionableOnly;
  final int resultCount;
  final ValueChanged<String> onSearch;
  final ValueChanged<ApplicationStage?> onStageChanged;
  final ValueChanged<bool> onActionableChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          final search = TextField(
            controller: controller,
            onChanged: onSearch,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search, size: 20),
              hintText: tx(
                context,
                'Search assigned candidates, roles, or skills',
                'ابحث في المرشحين أو الأدوار أو المهارات المكلّفة',
              ),
            ),
          );
          final controls = Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DropdownButtonHideUnderline(
                child: DropdownButton<ApplicationStage?>(
                  value: stage,
                  hint: Text(tx(context, 'All stages', 'جميع المراحل')),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(tx(context, 'All stages', 'جميع المراحل')),
                    ),
                    ...ApplicationStage.values.map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(_managerStageLabel(context, value)),
                      ),
                    ),
                  ],
                  onChanged: onStageChanged,
                ),
              ),
              FilterChip(
                selected: actionableOnly,
                onSelected: onActionableChanged,
                avatar: const Icon(Icons.priority_high, size: 17),
                label: Text(tx(context, 'Actionable only', 'يتطلب إجراء فقط')),
              ),
              TextButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                label: Text(tx(context, 'Clear', 'مسح')),
              ),
              Text(
                tx(context, '$resultCount records', '$resultCount سجل'),
                style: TextStyle(
                  fontSize: 12,
                  color: context.tokens.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          );
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [search, const SizedBox(height: 10), controls],
            );
          }
          return Row(
            children: [
              Expanded(child: search),
              const SizedBox(width: 12),
              controls,
            ],
          );
        },
      ),
    ),
  );
}

class _ManagerKpiStrip extends StatelessWidget {
  const _ManagerKpiStrip({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final pendingFeedback = store.candidates
        .where(
          (candidate) =>
              candidate.stage == ApplicationStage.interview &&
              !candidate.feedbackLocked,
        )
        .length;
    final confirmed = store.candidates
        .where(
          (candidate) =>
              candidate.stage == ApplicationStage.interview &&
              candidate.confirmed,
        )
        .length;
    final items = [
      (
        tx(context, 'My open requisitions', 'طلبات التوظيف المفتوحة لدي'),
        '${store.managerOpenRequisitions}',
        Icons.assignment_outlined,
        context.tokens.info,
        tx(
          context,
          'Live requisition selector',
          'من محدد طلبات التوظيف الفعلي',
        ),
      ),
      (
        tx(context, 'Decision-ready candidates', 'مرشحون جاهزون للقرار'),
        '${store.managerDecisionReadyCandidates}',
        Icons.fact_check_outlined,
        context.tokens.success,
        tx(context, 'Review and interview stages', 'مرحلتا المراجعة والمقابلة'),
      ),
      (
        tx(context, 'Feedback due', 'تقييمات مستحقة'),
        '$pendingFeedback',
        Icons.rate_review_outlined,
        pendingFeedback > 0 ? context.tokens.warning : context.tokens.success,
        tx(context, 'Unlocked panel records', 'سجلات لجنة غير مقفلة'),
      ),
      (
        tx(context, 'Confirmed interviews', 'مقابلات مؤكدة'),
        '$confirmed',
        Icons.event_available_outlined,
        context.tokens.info,
        tx(context, 'Candidate confirmations', 'تأكيدات المرشحين'),
      ),
    ];
    return Card(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 700 ? 2 : 4;
          final width = constraints.maxWidth / columns;
          return Wrap(
            children: items
                .map(
                  (item) => SizedBox(
                    width: width,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: item.$4.withValues(alpha: .1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(item.$3, color: item.$4, size: 19),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.$2,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  item.$1,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  item.$5,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: context.tokens.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(growable: false),
          );
        },
      ),
    );
  }
}

class _DecisionWorklist extends StatelessWidget {
  const _DecisionWorklist({
    required this.candidates,
    required this.onOpenScorecard,
    required this.onOpenAi,
    required this.onRequestOffer,
  });
  final List<Candidate> candidates;
  final ValueChanged<Candidate> onOpenScorecard, onOpenAi, onRequestOffer;

  @override
  Widget build(BuildContext context) {
    final prioritized = candidates
        .where(
          (candidate) =>
              candidate.stage == ApplicationStage.hrReview ||
              candidate.stage == ApplicationStage.interview,
        )
        .take(5)
        .toList(growable: false);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tx(context, 'My decisions due', 'قراراتي المستحقة'),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 3),
            Text(
              tx(
                context,
                'Ranked by hiring impact, feedback state, and workflow stage.',
                'مرتبة حسب أثر التوظيف وحالة التقييم ومرحلة سير العمل.',
              ),
              style: TextStyle(
                color: context.tokens.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            if (prioritized.isEmpty)
              EmptyState(
                title: tx(context, 'No decisions due', 'لا توجد قرارات مستحقة'),
                message: tx(
                  context,
                  'Your manager queue is currently clear.',
                  'قائمة مهام المدير خالية حاليًا.',
                ),
                icon: Icons.task_alt,
              )
            else
              ...prioritized.map(
                (candidate) => _DecisionRow(
                  candidate: candidate,
                  onOpenScorecard: () => onOpenScorecard(candidate),
                  onOpenAi: () => onOpenAi(candidate),
                  onRequestOffer: () => onRequestOffer(candidate),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DecisionRow extends StatelessWidget {
  const _DecisionRow({
    required this.candidate,
    required this.onOpenScorecard,
    required this.onOpenAi,
    required this.onRequestOffer,
  });
  final Candidate candidate;
  final VoidCallback onOpenScorecard, onOpenAi, onRequestOffer;

  @override
  Widget build(BuildContext context) {
    final needsFeedback =
        candidate.stage == ApplicationStage.interview &&
        !candidate.feedbackLocked;
    return Semantics(
      container: true,
      label: tx(
        context,
        '${candidate.name}, ${needsFeedback ? 'feedback required' : 'candidate review'}',
        '${candidate.name}، ${needsFeedback ? 'التقييم مطلوب' : 'مراجعة المرشح'}',
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: context.tokens.borderSubtle),
          ),
        ),
        child: Row(
          children: [
            CandidateAvatar(name: candidate.name, size: 38),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    candidate.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${candidate.department} · ${candidate.experience} · ${candidate.matchScore}% ${tx(context, 'match', 'مطابقة')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: context.tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusPill(
              needsFeedback
                  ? tx(context, 'Feedback due', 'التقييم مستحق')
                  : _managerStageLabel(context, candidate.stage),
              needsFeedback ? context.tokens.warning : context.tokens.info,
            ),
            const SizedBox(width: 6),
            IconButton(
              tooltip: tx(
                context,
                'AI Insights (Demo)',
                'رؤى الذكاء الاصطناعي (تجريبي)',
              ),
              onPressed: onOpenAi,
              icon: Icon(
                Icons.auto_awesome_outlined,
                color: context.tokens.warning,
                size: 19,
              ),
            ),
            FilledButton.tonal(
              onPressed: candidate.feedbackLocked
                  ? onRequestOffer
                  : onOpenScorecard,
              style: candidate.feedbackLocked
                  ? FilledButton.styleFrom(
                      backgroundColor: context.tokens.success.withValues(
                        alpha: .14,
                      ),
                      foregroundColor: context.tokens.success,
                    )
                  : null,
              child: Text(
                candidate.feedbackLocked
                    ? tx(context, 'Approve offer draft', 'اعتماد مسودة العرض')
                    : tx(context, 'Review', 'مراجعة'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagerSlaPanel extends StatelessWidget {
  const _ManagerSlaPanel({required this.items});
  final List<SlaItem> items;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tx(context, 'SLA watchlist', 'قائمة مراقبة SLA'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(Icons.timer_outlined, color: context.tokens.info, size: 20),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            tx(
              context,
              'Targets and remaining time from the shared SLA engine.',
              'الأهداف والوقت المتبقي من محرك SLA المشترك.',
            ),
            style: TextStyle(color: context.tokens.textSecondary, fontSize: 11),
          ),
          const SizedBox(height: 8),
          ...items.take(4).map((item) => _CompactSlaRow(item: item)),
        ],
      ),
    ),
  );
}

class _CompactSlaRow extends StatelessWidget {
  const _CompactSlaRow({required this.item});
  final SlaItem item;
  @override
  Widget build(BuildContext context) {
    final color = switch (item.state) {
      SlaState.healthy => context.tokens.success,
      SlaState.attention => context.tokens.warning,
      SlaState.critical || SlaState.overdue => context.tokens.danger,
    };
    final value = item.remainingHours < 0
        ? tx(
            context,
            '${item.remainingHours.abs()}h overdue',
            'متأخر ${item.remainingHours.abs()} ساعة',
          )
        : tx(
            context,
            '${item.remainingHours}h remaining',
            'متبقي ${item.remainingHours} ساعة',
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(Icons.circle, size: 9, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              enterpriseTx(context, item.label),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelReadinessPanel extends StatelessWidget {
  const _PanelReadinessPanel({required this.candidates});
  final List<Candidate> candidates;
  @override
  Widget build(BuildContext context) {
    final locked = candidates
        .where((candidate) => candidate.feedbackLocked)
        .length;
    final waiting = candidates.length - locked;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tx(context, 'Panel readiness', 'جاهزية اللجنة'),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              tx(
                context,
                'Independent scorecards and candidate confirmations.',
                'بطاقات تقييم مستقلة وتأكيدات المرشحين.',
              ),
              style: TextStyle(
                fontSize: 11,
                color: context.tokens.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            _PanelMetric(
              icon: Icons.lock_outline,
              label: tx(context, 'Submitted and locked', 'تم الإرسال والقفل'),
              value: '$locked',
              color: context.tokens.success,
            ),
            const SizedBox(height: 10),
            _PanelMetric(
              icon: Icons.pending_actions_outlined,
              label: tx(context, 'Feedback outstanding', 'تقييمات معلّقة'),
              value: '$waiting',
              color: waiting > 0
                  ? context.tokens.warning
                  : context.tokens.success,
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelMetric extends StatelessWidget {
  const _PanelMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String label, value;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 19, color: color),
      const SizedBox(width: 9),
      Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
      Text(
        value,
        style: TextStyle(fontWeight: FontWeight.w900, color: color),
      ),
    ],
  );
}

class _RequisitionApprovalPanel extends StatelessWidget {
  const _RequisitionApprovalPanel({required this.requisitions});
  final List<Requisition> requisitions;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tx(
              context,
              'My requisitions · approval and SLA context',
              'طلبات التوظيف الخاصة بي · سياق الموافقة وSLA',
            ),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          Text(
            tx(
              context,
              'Current approval stage, budget context, expiry, and accountable owner.',
              'مرحلة الموافقة الحالية وسياق الميزانية والانتهاء والمسؤول.',
            ),
            style: TextStyle(fontSize: 12, color: context.tokens.textSecondary),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 980),
              child: DataTable(
                dataRowMinHeight: 60,
                dataRowMaxHeight: 60,
                headingRowColor: WidgetStatePropertyAll(
                  context.tokens.surfaceSubtle,
                ),
                columns: [
                  DataColumn(
                    label: Text(tx(context, 'REQUISITION', 'طلب التوظيف')),
                  ),
                  DataColumn(label: Text(tx(context, 'APPROVAL', 'الموافقة'))),
                  DataColumn(label: Text(tx(context, 'BUDGET', 'الميزانية'))),
                  DataColumn(label: Text(tx(context, 'EXPIRY', 'الانتهاء'))),
                  DataColumn(
                    label: Text(
                      tx(context, 'OWNER / NEXT', 'المسؤول / التالي'),
                    ),
                  ),
                ],
                rows: requisitions
                    .take(6)
                    .map((item) {
                      final pending = item.approvals
                          .where((step) => step.status != 'Approved')
                          .firstOrNull;
                      final days = item.expiry
                          .difference(DateTime.now())
                          .inDays;
                      return DataRow(
                        cells: [
                          DataCell(
                            SizedBox(
                              width: 260,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${item.id} · ${item.department}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: context.tokens.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          DataCell(
                            StatusPill(
                              _requisitionStageLabel(context, item.stage),
                              requisitionColor(item.stage),
                            ),
                          ),
                          DataCell(Text(item.budget)),
                          DataCell(
                            Text(
                              days < 0
                                  ? tx(context, 'Expired', 'منتهي')
                                  : tx(context, '$days days', '$days يوم'),
                            ),
                          ),
                          DataCell(
                            Text(
                              pending == null
                                  ? tx(
                                      context,
                                      'Approval complete',
                                      'اكتملت الموافقة',
                                    )
                                  : '${pending.owner} · ${pending.label}',
                            ),
                          ),
                        ],
                      );
                    })
                    .toList(growable: false),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ManagerSelectionBar extends StatelessWidget {
  const _ManagerSelectionBar({
    required this.count,
    required this.canCompare,
    required this.onCompare,
    required this.onClear,
  });
  final int count;
  final bool canCompare;
  final VoidCallback onCompare, onClear;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: context.tokens.navCanvas,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      ),
      child: Wrap(
        spacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            tx(context, '$count selected', 'تم تحديد $count'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          FilledButton.tonalIcon(
            onPressed: canCompare ? onCompare : null,
            icon: const Icon(Icons.compare_arrows, size: 18),
            label: Text(tx(context, 'Compare selected', 'مقارنة المحدد')),
          ),
          TextButton(
            onPressed: onClear,
            child: Text(
              tx(context, 'Clear selection', 'مسح التحديد'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
}

class _AssignedCandidateTable extends StatelessWidget {
  const _AssignedCandidateTable({
    required this.candidates,
    required this.selectedIds,
    required this.onSelectionChanged,
    required this.onSelectAll,
    required this.onOpenScorecard,
    required this.onOpenAi,
  });
  final List<Candidate> candidates;
  final Set<String> selectedIds;
  final void Function(Candidate, bool) onSelectionChanged;
  final void Function(List<Candidate>, bool) onSelectAll;
  final ValueChanged<Candidate> onOpenScorecard, onOpenAi;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Text(
            tx(context, 'Assigned candidates', 'المرشحون المكلّفون'),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        Divider(height: 1, color: context.tokens.borderSubtle),
        if (candidates.isEmpty)
          EmptyState(
            title: tx(
              context,
              'No assigned candidates',
              'لا يوجد مرشحون مكلّفون',
            ),
            message: tx(
              context,
              'Clear filters to return to your complete assignment list.',
              'امسح عوامل التصفية للعودة إلى قائمة التكليف الكاملة.',
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 1120),
              child: DataTable(
                showCheckboxColumn: true,
                dataRowMinHeight: 64,
                dataRowMaxHeight: 70,
                headingRowColor: WidgetStatePropertyAll(
                  context.tokens.surfaceSubtle,
                ),
                onSelectAll: (value) => onSelectAll(candidates, value ?? false),
                columns: [
                  DataColumn(label: Text(tx(context, 'CANDIDATE', 'المرشح'))),
                  DataColumn(label: Text(tx(context, 'STAGE', 'المرحلة'))),
                  DataColumn(label: Text(tx(context, 'MATCH', 'المطابقة'))),
                  DataColumn(label: Text(tx(context, 'ASSESSMENT', 'التقييم'))),
                  DataColumn(
                    label: Text(tx(context, 'PANEL STATUS', 'حالة اللجنة')),
                  ),
                  DataColumn(
                    label: Text(tx(context, 'RECOMMENDATION', 'التوصية')),
                  ),
                  DataColumn(label: Text(tx(context, 'ACTION', 'إجراء'))),
                ],
                rows: candidates
                    .map((candidate) {
                      final locked = candidate.feedbackLocked;
                      return DataRow(
                        selected: selectedIds.contains(candidate.id),
                        onSelectChanged: (value) =>
                            onSelectionChanged(candidate, value ?? false),
                        cells: [
                          DataCell(
                            SizedBox(
                              width: 250,
                              child: Row(
                                children: [
                                  CandidateAvatar(
                                    name: candidate.name,
                                    size: 38,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          candidate.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          '${candidate.department} · ${candidate.experience}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: context.tokens.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          DataCell(
                            StatusPill(
                              _managerStageLabel(context, candidate.stage),
                              applicationColor(candidate.stage),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${candidate.matchScore}%',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: _managerScoreColor(
                                  context,
                                  candidate.matchScore,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              candidate.assessmentScore == 0
                                  ? '—'
                                  : '${candidate.assessmentScore}%',
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  locked
                                      ? Icons.lock_outline
                                      : Icons.pending_actions_outlined,
                                  size: 17,
                                  color: locked
                                      ? context.tokens.success
                                      : context.tokens.warning,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  locked
                                      ? tx(
                                          context,
                                          'Submitted · locked',
                                          'تم الإرسال · مقفل',
                                        )
                                      : tx(
                                          context,
                                          'Feedback pending',
                                          'التقييم معلّق',
                                        ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Text(
                              candidate.interviewScore == 0
                                  ? tx(context, 'Pending', 'قيد الانتظار')
                                  : candidate.interviewScore >= 70
                                  ? tx(context, 'Proceed', 'متابعة')
                                  : tx(context, 'Hold', 'تعليق'),
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: tx(
                                    context,
                                    'AI Insights (Demo)',
                                    'رؤى الذكاء الاصطناعي (تجريبي)',
                                  ),
                                  onPressed: () => onOpenAi(candidate),
                                  icon: Icon(
                                    Icons.auto_awesome_outlined,
                                    color: context.tokens.warning,
                                    size: 19,
                                  ),
                                ),
                                OutlinedButton(
                                  onPressed: () => onOpenScorecard(candidate),
                                  child: Text(
                                    locked
                                        ? tx(context, 'View', 'عرض')
                                        : tx(
                                            context,
                                            'Scorecard',
                                            'بطاقة التقييم',
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    })
                    .toList(growable: false),
              ),
            ),
          ),
      ],
    ),
  );
}

class _InterviewAssignmentPanel extends StatelessWidget {
  const _InterviewAssignmentPanel({
    required this.candidates,
    required this.onOpenScorecard,
  });
  final List<Candidate> candidates;
  final ValueChanged<Candidate> onOpenScorecard;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tx(
                    context,
                    'Interview and assessment assignments',
                    'تكليفات المقابلات والتقييمات',
                  ),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const DemoBadge(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            tx(
              context,
              'Microsoft Teams and assessment integrations are simulated for this demonstration.',
              'تكاملات Microsoft Teams والتقييمات محاكاة لهذا العرض التجريبي.',
            ),
            style: TextStyle(fontSize: 12, color: context.tokens.textSecondary),
          ),
          const SizedBox(height: 12),
          if (candidates.isEmpty)
            EmptyState(
              title: tx(
                context,
                'No active assignments',
                'لا توجد تكليفات نشطة',
              ),
              message: tx(
                context,
                'Interview assignments will appear here.',
                'ستظهر تكليفات المقابلات هنا.',
              ),
              icon: Icons.event_busy_outlined,
            )
          else
            ...candidates.map(
              (candidate) => Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: context.tokens.borderSubtle),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: context.tokens.info.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.video_camera_front_outlined,
                        size: 20,
                        color: context.tokens.info,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            candidate.name,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            tx(
                              context,
                              'Microsoft Teams · Mock · Panel of 3',
                              'Microsoft Teams · تجريبي · لجنة من 3',
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              color: context.tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(
                      candidate.confirmed
                          ? tx(context, 'Candidate confirmed', 'أكّد المرشح')
                          : tx(context, 'Awaiting candidate', 'بانتظار المرشح'),
                      candidate.confirmed
                          ? context.tokens.success
                          : context.tokens.warning,
                    ),
                    const SizedBox(width: 8),
                    StatusPill(
                      candidate.feedbackLocked
                          ? tx(context, 'Locked scorecard', 'بطاقة تقييم مقفلة')
                          : tx(context, 'Feedback due', 'التقييم مستحق'),
                      candidate.feedbackLocked
                          ? context.tokens.success
                          : context.tokens.warning,
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => onOpenScorecard(candidate),
                      child: Text(
                        candidate.feedbackLocked
                            ? tx(context, 'View', 'عرض')
                            : tx(context, 'Complete', 'استكمال'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _ManagerScorecardDialog extends StatefulWidget {
  const _ManagerScorecardDialog({required this.store, required this.candidate});
  final DemoStore store;
  final Candidate candidate;
  @override
  State<_ManagerScorecardDialog> createState() =>
      _ManagerScorecardDialogState();
}

class _ManagerScorecardDialogState extends State<_ManagerScorecardDialog> {
  static const _criteria = [
    ('Technical / Clinical Skills', 'المهارات التقنية / السريرية'),
    ('Communication', 'التواصل'),
    ('Problem Solving', 'حل المشكلات'),
    ('Experience', 'الخبرة'),
    ('Role Fit', 'الملاءمة للدور'),
    ('Culture & Values Fit', 'الملاءمة للثقافة والقيم'),
  ];
  late final List<double> _ratings;
  late final List<TextEditingController> _comments;
  String _recommendation = 'Proceed';
  bool _showValidation = false;

  bool get _locked => widget.candidate.feedbackLocked;

  @override
  void initState() {
    super.initState();
    final seededRating = widget.candidate.interviewScore == 0
        ? 3.0
        : (widget.candidate.interviewScore / 20).clamp(1, 5).toDouble();
    _ratings = List.filled(_criteria.length, seededRating);
    _comments = List.generate(
      _criteria.length,
      (index) => TextEditingController(
        text: _locked ? 'Submitted panel evidence · DEMO / MOCK' : '',
      ),
    );
    if (widget.candidate.interviewScore > 0 &&
        widget.candidate.interviewScore < 70) {
      _recommendation = 'Hold';
    }
  }

  @override
  void dispose() {
    for (final controller in _comments) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final average = _ratings.reduce((a, b) => a + b) / _ratings.length;
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: tx(context, 'Close scorecard', 'إغلاق بطاقة التقييم'),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tx(
                  context,
                  'Structured panel scorecard',
                  'بطاقة تقييم اللجنة المنظمة',
                ),
              ),
              Text(
                '${widget.candidate.name} · ${widget.candidate.id}',
                style: TextStyle(
                  fontSize: 12,
                  color: context.tokens.textSecondary,
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Center(
                child: StatusPill(
                  _locked
                      ? tx(
                          context,
                          'Submitted · read only',
                          'تم الإرسال · للقراءة فقط',
                        )
                      : tx(context, 'Draft feedback', 'تقييم مسودة'),
                  _locked ? context.tokens.success : context.tokens.warning,
                ),
              ),
            ),
          ],
        ),
        body: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (_locked)
                  StateNotice(
                    title: tx(context, 'Feedback is locked', 'التقييم مقفل'),
                    message: tx(
                      context,
                      'Submitted feedback is read-only. HR may explicitly unlock it; every unlock is audited.',
                      'التقييم المرسل للقراءة فقط. يمكن للموارد البشرية فتحه صراحةً، وتُسجّل كل عملية فتح.',
                    ),
                    tone: StateNoticeTone.info,
                  )
                else
                  StateNotice(
                    title: tx(
                      context,
                      'Evidence is mandatory',
                      'الأدلة إلزامية',
                    ),
                    message: tx(
                      context,
                      'Rate every criterion from 1–5 and record specific evidence before submission.',
                      'قيّم كل معيار من 1 إلى 5 وسجّل دليلًا محددًا قبل الإرسال.',
                    ),
                  ),
                const SizedBox(height: 16),
                ...List.generate(_criteria.length, (index) {
                  final criterion = _criteria[index];
                  final invalid =
                      _showValidation && _comments[index].text.trim().isEmpty;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tx(context, criterion.$1, criterion.$2),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                '${_ratings[index].round()} / 5',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: _managerScoreColor(
                                    context,
                                    (_ratings[index] * 20).round(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: _ratings[index],
                            min: 1,
                            max: 5,
                            divisions: 4,
                            label: '${_ratings[index].round()}',
                            onChanged: _locked
                                ? null
                                : (value) =>
                                      setState(() => _ratings[index] = value),
                          ),
                          TextField(
                            controller: _comments[index],
                            enabled: !_locked,
                            minLines: 2,
                            maxLines: 3,
                            onChanged: (_) {
                              if (_showValidation) setState(() {});
                            },
                            decoration: InputDecoration(
                              labelText: tx(
                                context,
                                'Evidence / comment (required)',
                                'الدليل / الملاحظة (مطلوب)',
                              ),
                              errorText: invalid
                                  ? tx(
                                      context,
                                      'Evidence is required',
                                      'الدليل مطلوب',
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx(
                            context,
                            'Final recommendation',
                            'التوصية النهائية',
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 10),
                        SegmentedButton<String>(
                          segments: [
                            ButtonSegment(
                              value: 'Proceed',
                              label: Text(tx(context, 'Proceed', 'متابعة')),
                              icon: const Icon(Icons.check_circle_outline),
                            ),
                            ButtonSegment(
                              value: 'Hold',
                              label: Text(tx(context, 'Hold', 'تعليق')),
                              icon: const Icon(Icons.pause_circle_outline),
                            ),
                            ButtonSegment(
                              value: 'Reject',
                              label: Text(tx(context, 'Reject', 'رفض')),
                              icon: const Icon(Icons.cancel_outlined),
                            ),
                          ],
                          selected: {_recommendation},
                          onSelectionChanged: _locked
                              ? null
                              : (value) => setState(
                                  () => _recommendation = value.first,
                                ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tx(context, 'Panel score', 'درجة اللجنة'),
                              ),
                            ),
                            Text(
                              '${(average * 20).round()} / 100',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(tx(context, 'Close', 'إغلاق')),
                    ),
                    if (!_locked) ...[
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: () => _submit(average),
                        icon: const Icon(Icons.lock_outline),
                        label: Text(
                          tx(
                            context,
                            'Submit and lock scorecard',
                            'إرسال وقفل بطاقة التقييم',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit(double average) {
    final valid = _comments.every(
      (controller) => controller.text.trim().isNotEmpty,
    );
    if (!valid) {
      setState(() => _showValidation = true);
      return;
    }
    try {
      widget.store.submitFeedback(widget.candidate, (average * 20).round());
      Navigator.pop(context);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tx(context, 'Unable to submit: $error', 'تعذر الإرسال: $error'),
          ),
        ),
      );
    }
  }
}

class _ManagerComparisonDialog extends StatelessWidget {
  const _ManagerComparisonDialog({required this.candidates});
  final List<Candidate> candidates;
  @override
  Widget build(BuildContext context) {
    final rows = <(String, String Function(Candidate))>[
      (
        tx(context, 'Overall hiring score', 'درجة التوظيف الإجمالية'),
        (item) => '${item.overallScore}%',
      ),
      (
        tx(context, 'CV match', 'مطابقة السيرة الذاتية'),
        (item) => '${item.matchScore}%',
      ),
      (tx(context, 'Experience', 'الخبرة'), (item) => item.experience),
      (tx(context, 'Education', 'التعليم'), (item) => item.education),
      (tx(context, 'Skills', 'المهارات'), (item) => item.skills.join(', ')),
      (
        tx(context, 'Assessment', 'التقييم'),
        (item) => item.assessmentScore == 0 ? '—' : '${item.assessmentScore}%',
      ),
      (
        tx(context, 'Panel score', 'درجة اللجنة'),
        (item) => item.interviewScore == 0 ? '—' : '${item.interviewScore}%',
      ),
      (
        tx(context, 'Panel state', 'حالة اللجنة'),
        (item) => item.feedbackLocked
            ? tx(context, 'Submitted · locked', 'تم الإرسال · مقفل')
            : tx(context, 'Feedback pending', 'التقييم معلّق'),
      ),
    ];
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: tx(context, 'Close comparison', 'إغلاق المقارنة'),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
          title: Text(
            tx(
              context,
              'Manager candidate comparison',
              'مقارنة المرشحين للمدير',
            ),
          ),
          actions: const [
            Padding(
              padding: EdgeInsetsDirectional.only(end: 16),
              child: Center(child: DemoBadge()),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const FixedColumnWidth(250),
            border: TableBorder.all(color: context.tokens.borderSubtle),
            children: [
              TableRow(
                decoration: BoxDecoration(color: context.tokens.surfaceSubtle),
                children: [
                  _managerComparisonCell(
                    context,
                    tx(context, 'Evidence', 'الأدلة'),
                    true,
                  ),
                  ...candidates.map(
                    (item) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CandidateAvatar(name: item.name),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              ...rows.map(
                (row) => TableRow(
                  children: [
                    _managerComparisonCell(context, row.$1, true),
                    ...candidates.map(
                      (item) =>
                          _managerComparisonCell(context, row.$2(item), false),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _managerComparisonCell(
    BuildContext context,
    String value,
    bool heading,
  ) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(
      value,
      style: TextStyle(
        fontSize: 13,
        fontWeight: heading ? FontWeight.w800 : FontWeight.w500,
        color: heading
            ? context.tokens.textPrimary
            : context.tokens.textSecondary,
      ),
    ),
  );
}

class _ManagerAiDialog extends StatelessWidget {
  const _ManagerAiDialog({required this.candidate});
  final Candidate candidate;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Row(
      children: [
        Icon(Icons.auto_awesome, color: context.tokens.warning),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            tx(
              context,
              'AI Recommendation (Demo)',
              'توصية الذكاء الاصطناعي (تجريبية)',
            ),
          ),
        ),
        const DemoBadge(),
      ],
    ),
    content: SizedBox(
      width: 600,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StateNotice(
            title: tx(
              context,
              'Explainable demo insight',
              'رؤية تجريبية قابلة للتفسير',
            ),
            message: tx(
              context,
              'Generated from seeded evidence. No external AI service is called.',
              'تم إنشاؤها من أدلة تجريبية. لا يتم استدعاء أي خدمة ذكاء اصطناعي خارجية.',
            ),
          ),
          const SizedBox(height: 16),
          _ManagerInsight(
            title: tx(context, 'Strengths', 'نقاط القوة'),
            value:
                '${candidate.skills.take(3).join(', ')} · ${candidate.experience}',
          ),
          _ManagerInsight(
            title: tx(context, 'Evidence gap', 'فجوة الأدلة'),
            value: tx(
              context,
              'Validate recent role-specific practice and cross-functional communication.',
              'تحقق من الممارسة الحديثة الخاصة بالدور والتواصل متعدد الوظائف.',
            ),
          ),
          _ManagerInsight(
            title: tx(
              context,
              'Suggested interview question',
              'سؤال مقابلة مقترح',
            ),
            value: tx(
              context,
              'Describe a high-pressure decision and the evidence used to protect patient outcomes.',
              'صف قرارًا عالي الضغط والأدلة المستخدمة لحماية نتائج المرضى.',
            ),
          ),
          _ManagerInsight(
            title: tx(context, 'Recommendation', 'التوصية'),
            value: candidate.matchScore >= 70
                ? tx(
                    context,
                    'Proceed to structured panel review.',
                    'المتابعة إلى مراجعة لجنة منظمة.',
                  )
                : tx(
                    context,
                    'Hold for additional evidence.',
                    'تعليق لحين الحصول على أدلة إضافية.',
                  ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(tx(context, 'Close', 'إغلاق')),
      ),
    ],
  );
}

class _ManagerInsight extends StatelessWidget {
  const _ManagerInsight({required this.title, required this.value});
  final String title, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(value, style: TextStyle(color: context.tokens.textSecondary)),
      ],
    ),
  );
}

String _managerStageLabel(BuildContext context, ApplicationStage stage) =>
    switch (stage) {
      ApplicationStage.applied => tx(context, 'Applied', 'تم التقديم'),
      ApplicationStage.hrReview => tx(
        context,
        'HR review',
        'مراجعة الموارد البشرية',
      ),
      ApplicationStage.shortlisted => tx(
        context,
        'Shortlisted',
        'القائمة المختصرة',
      ),
      ApplicationStage.interview => tx(context, 'Interview', 'مقابلة'),
      ApplicationStage.offer => tx(context, 'Offer', 'عرض'),
      ApplicationStage.hired => tx(context, 'Hired', 'تم التعيين'),
      ApplicationStage.rejected => tx(context, 'Rejected', 'مرفوض'),
    };

String _requisitionStageLabel(BuildContext context, RequisitionStage stage) =>
    switch (stage) {
      RequisitionStage.draft => tx(context, 'Draft', 'مسودة'),
      RequisitionStage.pendingApproval => tx(
        context,
        'Pending approval',
        'بانتظار الموافقة',
      ),
      RequisitionStage.directorReview => tx(
        context,
        'Director review',
        'مراجعة المدير',
      ),
      RequisitionStage.financeReview => tx(
        context,
        'Finance review',
        'مراجعة المالية',
      ),
      RequisitionStage.hrReview => tx(
        context,
        'HR review',
        'مراجعة الموارد البشرية',
      ),
      RequisitionStage.published => tx(context, 'Published', 'تم النشر'),
      RequisitionStage.expired => tx(context, 'Expired', 'منتهي'),
      RequisitionStage.closed => tx(context, 'Closed', 'مغلق'),
    };

Color _managerScoreColor(BuildContext context, int score) {
  if (score >= 80) return context.tokens.success;
  if (score >= 65) return context.tokens.warning;
  return context.tokens.danger;
}
