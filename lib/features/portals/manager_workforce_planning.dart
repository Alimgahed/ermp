import 'package:flutter/material.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';
import 'requisition_builder/requisition_workspace.dart';
import 'shared/journey_tracker.dart';

class ManagerWorkforcePlanning extends StatefulWidget {
  const ManagerWorkforcePlanning({super.key, required this.store});
  final DemoStore store;

  @override
  State<ManagerWorkforcePlanning> createState() =>
      _ManagerWorkforcePlanningState();
}

class _ManagerWorkforcePlanningState extends State<ManagerWorkforcePlanning> {
  @override
  Widget build(BuildContext context) {
    final requests = widget.store.hiringRequests;
    return Material(
      color: context.tokens.canvas,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              eyebrow: tx(
                context,
                'Workforce Management',
                'إدارة القوى العاملة',
              ),
              contextLabel: tx(
                context,
                'Hiring Manager / Workforce Planning',
                'مدير التوظيف / تخطيط القوى العاملة',
              ),
              title: tx(context, 'My Hiring Dashboard', 'لوحة معلومات التوظيف الخاصة بي'),
              subtitle: tx(
                context,
                'Track the status of your requisitions, upcoming interviews, and pending decisions.',
                'تتبع حالة طلبات التوظيف، والمقابلات القادمة، والقرارات المعلقة.',
              ),
              trailing: const DemoBadge(),
            ),
            const SizedBox(height: 24),
            _buildAnalyticsHeader(context),
            const SizedBox(height: 32),
            _buildUrgentDecisions(context),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tx(context, 'Active Requests', 'الطلبات النشطة'),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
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
            if (requests.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text('No hiring requests found.'),
                ),
              )
            else
              ...requests.map((r) => _buildRequestCard(r)),
          ],
        ),
    ));
  }

  Widget _buildAnalyticsHeader(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        MetricTile(
          label: tx(context, 'Open Requisitions', 'الطلبات المفتوحة'),
          value: '${widget.store.managerOpenRequisitions}',
          icon: Icons.work_outline,
          color: context.tokens.info,
          delta: '+1 this week',
        ),
        MetricTile(
          label: tx(context, 'Decision Ready', 'جاهزون للقرار'),
          value: '${widget.store.managerDecisionReadyCandidates}',
          icon: Icons.how_to_reg,
          color: context.tokens.success,
          delta: 'Candidates awaiting feedback',
        ),
        MetricTile(
          label: tx(context, 'Upcoming Interviews', 'المقابلات القادمة'),
          value: '${widget.store.managerUpcomingInterviews}',
          icon: Icons.event,
          color: context.tokens.warning,
          delta: 'Scheduled for this week',
        ),
      ],
    );
  }

  Widget _buildUrgentDecisions(BuildContext context) {
    final decisionCandidates = widget.store.candidates.where((c) =>
        c.stage == ApplicationStage.interview ||
        c.stage == ApplicationStage.shortlisted);
        
    if (decisionCandidates.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tx(context, 'Interview Decisions Waiting', 'قرارات المقابلات المعلقة'),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.tokens.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.tokens.warning.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: decisionCandidates.take(2).map((c) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: context.tokens.warning.withValues(alpha: 0.2),
                  child: Icon(Icons.person, color: context.tokens.warning),
                ),
                title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${c.department} • Requires feedback'),
                trailing: OutlinedButton(
                  onPressed: () {},
                  child: Text(tx(context, 'Review', 'مراجعة')),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildRequestCard(HiringRequest req) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: context.tokens.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      req.title,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${req.department} • Budget: ${req.budget} • Submitted: ${req.createdAt.toString().split(' ')[0]}',
                      style: TextStyle(color: context.tokens.textSecondary),
                    ),
                  ],
                ),
                StatusPill(req.stage.label, _stageColor(req.stage)),
              ],
            ),
            const SizedBox(height: 20),
            JourneyTracker(
              entityName: req.title,
              stages: const [
                'Draft',
                'Submitted',
                'HR Review',
                'Published',
                'Interviews',
                'Offer',
                'Closed'
              ],
              currentStageIndex: _stageIndex(req.stage),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.tokens.surfaceBase,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: context.tokens.borderSubtle),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildMeta(
                      context,
                      Icons.person_outline,
                      'Owner',
                      req.stage == RequestStage.draft ? 'You (Hiring Manager)' : 'HR / Recruitment',
                    ),
                  ),
                  Expanded(
                    child: _buildMeta(
                      context,
                      Icons.timer_outlined,
                      'SLA Status',
                      'On Track (2 days left)',
                      color: Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _buildMeta(
                      context,
                      Icons.arrow_forward,
                      'Next Action',
                      req.stage == RequestStage.draft ? 'Submit Request' : 'HR Configuration',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeta(BuildContext context, IconData icon, String label, String value, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color ?? context.tokens.textSecondary),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: context.tokens.textTertiary)),
            Text(value, style: TextStyle(fontSize: 13, color: color ?? context.tokens.textPrimary, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  int _stageIndex(RequestStage stage) {
    switch (stage) {
      case RequestStage.draft:
        return 0;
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
      case RequestStage.draft:
        return Colors.grey;
      case RequestStage.submitted:
      case RequestStage.recruiterReview:
      case RequestStage.recruitmentConfiguration:
      case RequestStage.pendingPublish:
        return Colors.blue;
      case RequestStage.returnedForRevision:
        return Colors.orange;
      case RequestStage.published:
        return Colors.green;
      case RequestStage.closed:
        return Colors.grey.shade700;
    }
  }

  void _createNewRequest() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RequisitionWorkspace(store: widget.store),
      ),
    );
  }
}
