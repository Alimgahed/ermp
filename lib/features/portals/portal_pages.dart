// ignore_for_file: sort_child_properties_last, curly_braces_in_flow_control_structures, unused_element, use_key_in_widget_constructors, unnecessary_underscores

import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';
import 'administration/administration_workspace.dart';
import 'candidate_experience.dart';
import 'candidate_intelligence_workspace.dart';
import 'candidate_overview_dark.dart';
import 'enterprise_workspaces.dart';
import 'executive_board_workspace.dart';
import 'interviewer_workspace.dart';
import 'manager_overview_page.dart';
import 'manager_workforce_planning.dart';
import 'manager_workspace.dart';
import 'requisition_builder/requisition_workspace.dart';
import 'requisition_control_center.dart';
import 'specialist_experience.dart';

class PortalPage extends StatelessWidget {
  const PortalPage({super.key, required this.store, required this.page});
  final DemoStore store;
  final String page;

  @override
  Widget build(BuildContext context) {
    switch (page) {
      case 'overview':
        return OverviewPage(store: store);

      case 'requisitions':
        return EnterpriseRequisitionControlCenter(store: store);
      case 'publishing':
        return EnterprisePublishingWorkspace(store: store);
      case 'candidates':
        return store.role == AppRole.manager
            ? EnterpriseManagerWorkspace(store: store)
            : EnterpriseCandidateIntelligenceWorkspace(store: store);
      case 'interviews':
        return store.role == AppRole.candidate
            ? CandidateInterviewWorkspace(store: store)
            : store.role == AppRole.manager
            ? EnterpriseManagerWorkspace(store: store)
            : EnterpriseInterviewsWorkspace(store: store);
      case 'my_interviews':
        return MyInterviewsWorkspace(store: store);
      case 'offers':
        return store.role == AppRole.candidate
            ? CandidateOfferWorkspace(store: store)
            : EnterpriseOffersWorkspace(store: store);
      case 'talent':
        return EnterpriseTalentWorkspace(store: store);
      case 'messages':
        return store.role == AppRole.candidate
            ? CandidateMessagesWorkspace(store: store)
            : EnterpriseMessagesWorkspace(store: store);
      case 'analytics':
        return EnterpriseExecutiveBoardWorkspace(store: store);
      case 'workflow':
        return EnterpriseWorkflowWorkspace(store: store);
      case 'administration':
        return EnterpriseAdministrationWorkspace(store: store);
      case 'audit':
        return EnterpriseAuditWorkspace(store: store);
      case 'jobs':
        return CandidateJobsWorkspace(store: store);
      case 'applications':
        return CandidateApplicationsWorkspace(store: store);
      case 'profile':
        return CandidateProfileWorkspace(store: store);
      case 'workforce':
        return ManagerWorkforcePlanning(store: store);
      default:
        return OverviewPage(store: store);
    }
  }
}

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key, required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    if (store.role == AppRole.executive) {
      return EnterpriseExecutiveBoardWorkspace(store: store);
    }
    if (store.role == AppRole.candidate)
      return CandidateOverviewDark(store: store);
    if (store.role == AppRole.manager)
      return ManagerOverviewPage(store: store);
    return EnterpriseHrDashboard(store: store);
  }

  Widget _hr(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PageHeader(
        eyebrow: 'Operations command center',
        contextLabel: 'Talent Acquisition / Overview',
        title: tx(context, 'Good morning, Sarah', 'صباح الخير، سارة'),
        subtitle: tx(
          context,
          'Here is the recruitment pulse across CCHF 57357.',
          'هذه هي نبضة التوظيف في مستشفى 57357.',
        ),
        trailing: const DemoBadge(),
      ),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          MetricTile(
            label: tx(context, 'Open positions', 'الوظائف المفتوحة'),
            value: '${store.publishedRequisitions}',
            icon: Icons.work_outline,
            color: Brand.blue,
            delta: '+2 this month',
          ),
          MetricTile(
            label: tx(context, 'Active candidates', 'المرشحون النشطون'),
            value: '${store.activeCandidates}',
            icon: Icons.groups_outlined,
            color: Brand.teal,
            delta: 'Across six departments',
          ),
          MetricTile(
            label: tx(context, 'Pending feedback', 'تقييمات معلقة'),
            value: '${store.pendingFeedback}',
            icon: Icons.rate_review_outlined,
            color: Brand.warning,
            delta: 'Requires action today',
          ),
          MetricTile(
            label: tx(context, 'SLA at risk', 'SLA بحاجة للانتباه'),
            value:
                '${store.sla.where((item) => item.state != SlaState.healthy).length}',
            icon: Icons.timer_outlined,
            color: Brand.danger,
            delta: 'Review critical items',
          ),
        ],
      ),
      const SizedBox(height: 18),
      SectionCard(
        title: tx(context, 'Needs attention today', 'يتطلب اهتمامًا اليوم'),
        subtitle: 'Priority queue · SLA and approval exceptions',
        action: OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.tune_outlined),
          label: const Text('View all work'),
        ),
        child: Column(
          children: [
            _PriorityRow(
              icon: Icons.timer_outlined,
              color: Brand.danger,
              title: 'Feedback overdue · Omar Farouk',
              meta:
                  'Clinical Data Analyst · 2h beyond SLA · Owner: Dr. Karim Nassar',
              action: 'Open scorecard',
            ),
            const Divider(),
            _PriorityRow(
              icon: Icons.approval_outlined,
              color: Brand.warning,
              title: '${store.pendingApprovals} requisitions awaiting approval',
              meta: 'Finance and HR review queues · Approval matrix monitoring',
              action: 'Review approvals',
            ),
            const Divider(),
            _PriorityRow(
              icon: Icons.description_outlined,
              color: Brand.blue,
              title: 'Offers awaiting response',
              meta: 'Candidate action window closes within 5 days',
              action: 'Open offers',
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, box) => Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: box.maxWidth > 1000 ? box.maxWidth * .58 : box.maxWidth,
              child: PipelineCard(),
            ),
            SizedBox(
              width: box.maxWidth > 1000 ? box.maxWidth * .39 : box.maxWidth,
              child: SectionCard(
                title: tx(context, 'SLA command center', 'مركز متابعة SLA'),
                child: Column(
                  children: store.sla.map((item) => SlaChip(item)).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: tx(context, 'Today’s interview schedule', 'جدول مقابلات اليوم'),
        child: const Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.videocam_outlined, color: Brand.blue),
              title: Text('10:00 · Omar Farouk'),
              subtitle: Text('Clinical Data Analyst · Microsoft Teams (Mock)'),
              trailing: StatusPill('Confirmed', Brand.success),
            ),
            Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.groups_outlined, color: Brand.teal),
              title: Text('13:30 · Mariam Hassan'),
              subtitle: Text('Senior Oncology Nurse · Panel interview'),
              trailing: StatusPill('Reminder sent', Brand.blue),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _manager(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PageHeader(
        title: tx(
          context,
          'My hiring workspace',
          'مساحة عمل التوظيف الخاصة بي',
        ),
        subtitle: tx(
          context,
          'Decisions, requisitions, and panel feedback in one place.',
          'القرارات وطلبات التوظيف وتقييمات اللجنة في مكان واحد.',
        ),
      ),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          MetricTile(
            label: tx(context, 'My open requests', 'طلباتي المفتوحة'),
            value: '${store.managerOpenRequisitions}',
            icon: Icons.assignment_outlined,
            color: Brand.blue,
          ),
          MetricTile(
            label: tx(context, 'Candidates to review', 'مرشحون للمراجعة'),
            value: '${store.managerDecisionReadyCandidates}',
            icon: Icons.groups_outlined,
            color: Brand.teal,
          ),
          MetricTile(
            label: tx(context, 'Feedback due', 'تقييمات مطلوبة'),
            value: '${store.pendingFeedback}',
            icon: Icons.rate_review_outlined,
            color: Brand.warning,
          ),
        ],
      ),
      const SizedBox(height: 18),
      SectionCard(
        title: tx(context, 'Priority decision', 'قرار ذو أولوية'),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(
            Icons.priority_high_rounded,
            color: Brand.warning,
          ),
          title: const Text('Clinical Data Analyst · Omar Farouk'),
          subtitle: Text(
            tx(
              context,
              'Your panel feedback is due today.',
              'تقييم اللجنة مطلوب اليوم.',
            ),
          ),
          trailing: FilledButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) =>
                  ScorecardDialog(store: store, candidate: store.candidates[1]),
            ),
            child: Text(tx(context, 'Score candidate', 'تقييم المرشح')),
          ),
        ),
      ),
    ],
  );

  Widget _candidate(BuildContext context) {
    return CandidateOverviewDark(store: store);
  }
}

class PipelineCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SectionCard(
    title: tx(context, 'Recruitment pipeline', 'مسار التوظيف'),
    subtitle: tx(
      context,
      'Live conversion across current vacancies',
      'التحول المباشر عبر الوظائف الحالية',
    ),
    child: const Column(
      children: [
        FunnelRow('Applied', 86, Brand.blue),
        FunnelRow('HR review', 64, Brand.teal),
        FunnelRow('Interview', 43, Color(0xff7756ad)),
        FunnelRow('Offer', 23, Brand.gold),
        FunnelRow('Hired', 15, Brand.success),
      ],
    ),
  );
}

class _PriorityRow extends StatelessWidget {
  const _PriorityRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.meta,
    required this.action,
  });
  final IconData icon;
  final Color color;
  final String title, meta, action;
  @override
  Widget build(BuildContext context) => ListTile(
    minVerticalPadding: 8,
    contentPadding: EdgeInsets.zero,
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(meta),
    trailing: TextButton(onPressed: () {}, child: Text(action)),
  );
}

class RequisitionsPage extends StatelessWidget {
  const RequisitionsPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PageHeader(
        eyebrow: 'Workforce planning',
        contextLabel: 'Talent Acquisition / Requisitions',
        title: tx(
          context,
          'Requisition control center',
          'مركز التحكم في طلبات التوظيف',
        ),
        subtitle: tx(
          context,
          'Configurable approvals, budgets, requirements and publishing readiness.',
          'موافقات وميزانيات ومتطلبات وجاهزية للنشر.',
        ),
        trailing: FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RequisitionWorkspace(store: store),
            ),
          ),
          icon: const Icon(Icons.add),
          label: Text(tx(context, 'New requisition', 'طلب جديد')),
        ),
      ),
      EnterpriseToolbar(
        label: '${store.requisitions.length} requisitions',
        child: const SizedBox(
          width: 280,
          child: TextField(
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: Icon(Icons.search),
              hintText: 'Search requisitions',
            ),
          ),
        ),
        trailing: Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.filter_list_outlined),
              label: const Text('Filters'),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.view_column_outlined),
              label: const Text('Columns'),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.view_kanban_outlined),
              label: const Text('Board view'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: 'Requisition work queue',
        subtitle:
            'Sorted by approval risk and vacancy expiry · Last refreshed now · DEMO / MOCK',
        action: StatusPill(
          '${store.pendingApprovals} pending approval',
          Brand.warning,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            dataRowMinHeight: 84,
            dataRowMaxHeight: 84,
            columns: const [
              DataColumn(label: Text('REQUISITION')),
              DataColumn(label: Text('OWNER / DEPARTMENT')),
              DataColumn(label: Text('APPROVAL')),
              DataColumn(label: Text('BUDGET')),
              DataColumn(label: Text('EXPIRY')),
              DataColumn(label: Text('STATUS')),
              DataColumn(label: Text('')),
            ],
            rows: store.requisitions
                .take(18)
                .map(
                  (item) => DataRow(
                    cells: [
                      DataCell(
                        SizedBox(
                          width: 220,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                item.id,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Brand.slate,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      DataCell(
                        SizedBox(
                          width: 180,
                          child: Text(
                            '${item.department}\n${item.location}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          item.approvals.any((step) => step.status == 'Pending')
                              ? 'Action required'
                              : 'Complete',
                          style: TextStyle(
                            color:
                                item.approvals.any(
                                  (step) => step.status == 'Pending',
                                )
                                ? Brand.warning
                                : Brand.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      DataCell(Text(item.budget)),
                      DataCell(Text(dateLabel(item.expiry))),
                      DataCell(
                        StatusPill(
                          item.stage.label,
                          requisitionColor(item.stage),
                        ),
                      ),
                      DataCell(
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'publish')
                              store.approveAndPublish(item);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'view',
                              child: Text('Open workspace'),
                            ),
                            PopupMenuItem(
                              value: 'publish',
                              child: Text('Approve & publish'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
      const SizedBox(height: 16),
      RequisitionBoard(store: store),
    ],
  );
}

class RequisitionBoard extends StatelessWidget {
  const RequisitionBoard({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) {
    final stages = [
      RequisitionStage.draft,
      RequisitionStage.pendingApproval,
      RequisitionStage.hrReview,
      RequisitionStage.published,
      RequisitionStage.closed,
    ];
    return SizedBox(
      height: 235,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: stages.map((stage) {
          final list = store.requisitions.where((item) => item.stage == stage);
          return Container(
            width: 210,
            margin: const EdgeInsetsDirectional.only(end: 12),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: requisitionColor(stage).withValues(alpha: .07),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusPill(stage.label, requisitionColor(stage)),
                const SizedBox(height: 10),
                ...list
                    .take(2)
                    .map(
                      (item) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                if (list.length > 2)
                  Text(
                    '+ ${list.length - 2} more',
                    style: TextStyle(
                      color: requisitionColor(stage),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class RequisitionCard extends StatelessWidget {
  const RequisitionCard({super.key, required this.store, required this.item});
  final DemoStore store;
  final Requisition item;
  @override
  Widget build(BuildContext context) => SectionCard(
    title: '${item.id} · ${item.title}',
    subtitle: '${item.department} · ${item.location} · ${item.salary}',
    action: StatusPill(item.stage.label, requisitionColor(item.stage)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: item.skills
              .map((skill) => Chip(label: Text(skill)))
              .toList(),
        ),
        const SizedBox(height: 12),
        Text(
          '${tx(context, 'Budget', 'الميزانية')}: ${item.budget} · ${tx(context, 'Expires', 'ينتهي في')}: ${dateLabel(item.expiry)}',
        ),
        const SizedBox(height: 14),
        Text(
          tx(context, 'Approval matrix', 'مصفوفة الموافقات'),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        ...item.approvals.map(
          (step) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              step.status == 'Approved' ? Icons.check_circle : Icons.schedule,
              color: step.status == 'Approved' ? Brand.success : Brand.warning,
            ),
            title: Text('${step.label} · ${step.status}'),
            subtitle: Text(
              '${step.owner}${step.comment.isEmpty ? '' : ' · ${step.comment}'}',
            ),
          ),
        ),
        if (store.role == AppRole.hr &&
            item.stage != RequisitionStage.published)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.icon(
              onPressed: () => store.approveAndPublish(item),
              icon: const Icon(Icons.publish_outlined),
              label: Text(tx(context, 'Approve & publish', 'اعتماد ونشر')),
            ),
          ),
      ],
    ),
  );
}

class PublishingPage extends StatelessWidget {
  const PublishingPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) {
    final item = store.requisitions.firstWhere(
      (x) => x.stage == RequisitionStage.published,
      orElse: () => store.requisitions.first,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: tx(context, 'Publishing studio', 'استوديو النشر'),
          subtitle: tx(
            context,
            'Channel-native vacancy previews and source attribution.',
            'معاينات وظائف مناسبة للقنوات وتحديد مصدر التقديم.',
          ),
          trailing: const DemoBadge(),
        ),
        SectionCard(
          title: item.title,
          subtitle: '${item.department} · ${item.salary}',
          child: DefaultTabController(
            length: 4,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'Career Site'),
                    Tab(text: 'LinkedIn'),
                    Tab(text: 'Facebook'),
                    Tab(text: 'Instagram'),
                  ],
                ),
                SizedBox(
                  height: 260,
                  child: TabBarView(
                    children:
                        ['Career Site', 'LinkedIn', 'Facebook', 'Instagram']
                            .map(
                              (channel) =>
                                  PostPreview(channel: channel, item: item),
                            )
                            .toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: tx(context, 'Publishing analytics', 'تحليلات النشر'),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Channel')),
                DataColumn(label: Text('Views')),
                DataColumn(label: Text('Clicks')),
                DataColumn(label: Text('Applications')),
                DataColumn(label: Text('Conversion')),
              ],
              rows: store.channels
                  .map(
                    (metric) => DataRow(
                      cells: [
                        DataCell(Text(metric.channel)),
                        DataCell(Text('${metric.views}')),
                        DataCell(Text('${metric.clicks}')),
                        DataCell(Text('${metric.applications}')),
                        DataCell(
                          Text(
                            '${(metric.conversion * 100).toStringAsFixed(1)}%',
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class PostPreview extends StatelessWidget {
  const PostPreview({super.key, required this.channel, required this.item});
  final String channel;
  final Requisition item;
  @override
  Widget build(BuildContext context) {
    final color = {
      'Career Site': Brand.teal,
      'LinkedIn': const Color(0xff0a66c2),
      'Facebook': const Color(0xff1877f2),
      'Instagram': const Color(0xffc13584),
    }[channel]!;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: .18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: const Icon(
                  Icons.health_and_safety_outlined,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '57357 · $channel',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              const DemoBadge(),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            item.title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          Text('${item.department} · ${item.location} · ${item.salary}'),
          const Spacer(),
          Row(
            children: [
              FilledButton(onPressed: () {}, child: const Text('Apply now')),
              const SizedBox(width: 12),
              Text(
                '#57357 #Healthcare #Hiring',
                style: TextStyle(color: color, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CandidatesPage extends StatefulWidget {
  const CandidatesPage({super.key, required this.store});
  final DemoStore store;
  @override
  State<CandidatesPage> createState() => _CandidatesPageState();
}

class _CandidatesPageState extends State<CandidatesPage> {
  String query = '';
  ApplicationStage? stageFilter;
  int page = 0;
  bool sortByMatch = true;
  final Set<String> selected = {};
  @override
  Widget build(BuildContext context) {
    final filtered = widget.store.candidates
        .where(
          (c) =>
              query.isEmpty ||
              c.name.toLowerCase().contains(query.toLowerCase()) ||
              c.skills.join(' ').toLowerCase().contains(query.toLowerCase()) ||
              c.department.toLowerCase().contains(query.toLowerCase()) ||
              c.source.toLowerCase().contains(query.toLowerCase()),
        )
        .where(
          (candidate) => stageFilter == null || candidate.stage == stageFilter,
        )
        .toList();
    filtered.sort(
      (a, b) => sortByMatch
          ? b.matchScore.compareTo(a.matchScore)
          : a.name.compareTo(b.name),
    );
    final maxPage = (filtered.length / 10).ceil().clamp(1, 999);
    if (page >= maxPage) page = maxPage - 1;
    final visible = filtered.skip(page * 10).take(10).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          eyebrow: 'Talent acquisition',
          contextLabel: 'Talent Acquisition / Candidate Directory',
          title: tx(context, 'Candidate intelligence', 'ذكاء المرشحين'),
          subtitle: tx(
            context,
            'Search, compare, assess, and make informed recruitment decisions.',
            'ابحث وقارن وقيّم واتخذ قرارات توظيف واعية.',
          ),
        ),
        EnterpriseToolbar(
          label: '${filtered.length} candidates',
          child: SizedBox(
            width: 330,
            child: TextField(
              onChanged: (value) => setState(() {
                query = value;
                page = 0;
              }),
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search),
                hintText: tx(
                  context,
                  'Search people, skills, departments or source',
                  'ابحث بالاسم أو المهارات أو القسم أو المصدر',
                ),
              ),
            ),
          ),
          trailing: Wrap(
            spacing: 8,
            children: [
              DropdownButtonHideUnderline(
                child: DropdownButton<ApplicationStage?>(
                  value: stageFilter,
                  hint: const Text('All stages'),
                  items: [
                    const DropdownMenuItem<ApplicationStage?>(
                      value: null,
                      child: Text('All stages'),
                    ),
                    ...ApplicationStage.values.map(
                      (stage) => DropdownMenuItem(
                        value: stage,
                        child: Text(stage.label),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() {
                    stageFilter = value;
                    page = 0;
                  }),
                ),
              ),
              IconButton(
                tooltip: 'Sort by ${sortByMatch ? 'name' : 'match score'}',
                onPressed: () => setState(() => sortByMatch = !sortByMatch),
                icon: Icon(
                  sortByMatch
                      ? Icons.sort_by_alpha
                      : Icons.leaderboard_outlined,
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(
                  () => widget.store.savedSearches.add(
                    'Search ${widget.store.savedSearches.length + 1}',
                  ),
                ),
                icon: const Icon(Icons.bookmark_add_outlined),
                label: Text(tx(context, 'Save search', 'حفظ البحث')),
              ),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.view_column_outlined),
                label: const Text('Columns'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (selected.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Brand.navy,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${selected.length} selected',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Compare',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Assign recruiter',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Send notification',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(selected.clear),
                  child: const Text(
                    'Clear selection',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        CandidateBoard(store: widget.store),
        const SizedBox(height: 16),
        SectionCard(
          title: tx(context, 'Candidate directory', 'دليل المرشحين'),
          subtitle: tx(
            context,
            'Select candidates for comparison, then use the quick action menu.',
            'اختر المرشحين للمقارنة ثم استخدم قائمة الإجراءات السريعة.',
          ),
          action: selected.isEmpty
              ? null
              : StatusPill('${selected.length} selected', Brand.teal),
          child: filtered.isEmpty
              ? const EmptyState(
                  title: 'No candidates found',
                  message: 'Try another search or clear the applied filters.',
                )
              : Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStatePropertyAll(Brand.mist),
                        dataRowMinHeight: 58,
                        dataRowMaxHeight: 66,
                        columns: const [
                          DataColumn(label: SizedBox(width: 28)),
                          DataColumn(label: Text('Candidate')),
                          DataColumn(label: Text('Pipeline')),
                          DataColumn(label: Text('Match')),
                          DataColumn(label: Text('Scores')),
                          DataColumn(label: Text('Source')),
                          DataColumn(label: Text('Actions')),
                        ],
                        rows: visible
                            .map(
                              (candidate) => DataRow(
                                selected: selected.contains(candidate.id),
                                onSelectChanged: (value) => setState(
                                  () => value == true
                                      ? selected.add(candidate.id)
                                      : selected.remove(candidate.id),
                                ),
                                cells: [
                                  DataCell(
                                    CandidateAvatar(name: candidate.name),
                                  ),
                                  DataCell(
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          candidate.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          '${candidate.department} · ${candidate.experience}',
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  DataCell(
                                    StatusPill(
                                      candidate.stage.label,
                                      applicationColor(candidate.stage),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      '${candidate.matchScore}%',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      'A ${candidate.assessmentScore == 0 ? '—' : candidate.assessmentScore} · I ${candidate.interviewScore == 0 ? '—' : candidate.interviewScore}',
                                    ),
                                  ),
                                  DataCell(Text(candidate.source)),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'AI insights',
                                          onPressed: () => showDialog(
                                            context: context,
                                            builder: (_) =>
                                                AiDialog(candidate: candidate),
                                          ),
                                          icon: const Icon(
                                            Icons.auto_awesome_outlined,
                                            size: 19,
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (value) => CandidateCard(
                                            store: widget.store,
                                            candidate: candidate,
                                          ).act(context, value),
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(
                                              value: 'shortlist',
                                              child: Text('Shortlist'),
                                            ),
                                            PopupMenuItem(
                                              value: 'interview',
                                              child: Text('Schedule interview'),
                                            ),
                                            PopupMenuItem(
                                              value: 'assessment',
                                              child: Text('Assign assessment'),
                                            ),
                                            PopupMenuItem(
                                              value: 'offer',
                                              child: Text('Send offer'),
                                            ),
                                            PopupMenuItem(
                                              value: 'reject',
                                              child: Text(
                                                'Reject + Talent Pool',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const Divider(height: 28),
                    Row(
                      children: [
                        Text(
                          'Showing ${page * 10 + 1}–${(page * 10 + visible.length)} of ${filtered.length}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: page == 0
                              ? null
                              : () => setState(() => page--),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Text(
                          '${page + 1} / $maxPage',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        IconButton(
                          onPressed: page >= maxPage - 1
                              ? null
                              : () => setState(() => page++),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class CandidateBoard extends StatelessWidget {
  const CandidateBoard({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 150,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: ApplicationStage.values.map((stage) {
        final candidates = store.candidates.where((c) => c.stage == stage);
        return DragTarget<Candidate>(
          onAcceptWithDetails: (details) =>
              store.moveCandidate(details.data, stage),
          builder: (context, _, __) => Container(
            width: 155,
            margin: const EdgeInsetsDirectional.only(end: 10),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: applicationColor(stage).withValues(alpha: .07),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusPill(stage.label, applicationColor(stage)),
                const SizedBox(height: 8),
                ...candidates
                    .take(3)
                    .map(
                      (candidate) => Draggable<Candidate>(
                        data: candidate,
                        feedback: Material(
                          child: Chip(label: Text(candidate.name)),
                        ),
                        childWhenDragging: const SizedBox(),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            candidate.name,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                if (candidates.length > 3)
                  Text(
                    '+ ${candidates.length - 3} more',
                    style: TextStyle(
                      color: applicationColor(stage),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    ),
  );
}

class CandidateCard extends StatelessWidget {
  const CandidateCard({
    super.key,
    required this.store,
    required this.candidate,
  });
  final DemoStore store;
  final Candidate candidate;
  @override
  Widget build(BuildContext context) => SectionCard(
    title: candidate.name,
    subtitle:
        '${candidate.department} · ${candidate.experience} · ${candidate.source}',
    action: StatusPill(
      '${candidate.matchScore}% match',
      candidate.matchScore >= 70 ? Brand.success : Brand.warning,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: candidate.skills
                    .map((skill) => Chip(label: Text(skill)))
                    .toList(),
              ),
              const SizedBox(height: 12),
              Text(
                'CV ${candidate.matchScore}% · Assessment ${candidate.assessmentScore}% · Interview ${candidate.interviewScore == 0 ? 'Pending' : '${candidate.interviewScore}%'} · Overall ${candidate.overallScore}',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              if (candidate.matchScore < 70)
                const Padding(
                  padding: EdgeInsets.only(top: 7),
                  child: Text(
                    'Needs HR review: mandatory experience not found.',
                    style: TextStyle(color: Brand.warning),
                  ),
                ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          onSelected: (value) => act(context, value),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'shortlist', child: Text('Shortlist')),
            PopupMenuItem(
              value: 'interview',
              child: Text('Schedule Teams interview'),
            ),
            PopupMenuItem(
              value: 'assessment',
              child: Text('Assign assessment'),
            ),
            PopupMenuItem(value: 'offer', child: Text('Send offer')),
            PopupMenuItem(value: 'reject', child: Text('Reject + Talent Pool')),
            PopupMenuItem(value: 'ai', child: Text('AI Insights (Demo)')),
          ],
        ),
      ],
    ),
  );
  void act(BuildContext context, String value) {
    if (value == 'shortlist')
      store.moveCandidate(candidate, ApplicationStage.shortlisted);
    if (value == 'interview') store.scheduleInterview(candidate);
    if (value == 'assessment')
      store.scheduleInterview(candidate, assessment: true);
    if (value == 'offer') store.sendOffer(candidate);
    if (value == 'reject')
      store.moveCandidate(
        candidate,
        ApplicationStage.rejected,
        reason: 'Role-fit review',
      );
    if (value == 'ai')
      showDialog(
        context: context,
        builder: (_) => AiDialog(candidate: candidate),
      );
  }
}

class AiDialog extends StatelessWidget {
  const AiDialog({super.key, required this.candidate});
  final Candidate candidate;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Row(
      children: [
        Icon(Icons.auto_awesome, color: Brand.gold),
        SizedBox(width: 8),
        Text('AI Insights'),
        Spacer(),
        DemoBadge(),
      ],
    ),
    content: SizedBox(
      width: 470,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AI Recommendation (Demo)',
            style: TextStyle(fontWeight: FontWeight.w900, color: Brand.navy),
          ),
          const SizedBox(height: 12),
          Text(
            'Strengths · ${candidate.skills.take(2).join(', ')} with ${candidate.experience} experience.',
          ),
          const SizedBox(height: 8),
          const Text(
            'Gap · Validate role-specific exposure in the structured interview.',
          ),
          const SizedBox(height: 8),
          const Text(
            'Suggested question · Describe a high-pressure patient-care case.',
          ),
          const SizedBox(height: 8),
          Text(
            'Recommendation · ${candidate.matchScore >= 70 ? 'Proceed to interview.' : 'HR review required.'}',
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  );
}

class InterviewsPage extends StatelessWidget {
  const InterviewsPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) {
    final list = store.candidates
        .where((c) => c.stage == ApplicationStage.interview)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: tx(
            context,
            'Interview command center',
            'مركز التحكم في المقابلات',
          ),
          subtitle: tx(
            context,
            'Calendar, panels, assessments, and feedback in one view.',
            'التقويم واللجان والاختبارات والتقييمات في عرض واحد.',
          ),
          trailing: const DemoBadge(),
        ),
        DefaultTabController(
          length: 3,
          child: SectionCard(
            title: tx(context, 'Availability calendar', 'تقويم الإتاحة'),
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'Month'),
                    Tab(text: 'Week'),
                    Tab(text: 'Day'),
                  ],
                ),
                SizedBox(
                  height: 230,
                  child: TabBarView(
                    children: const [
                      CalendarGrid(mode: CalendarMode.month),
                      CalendarGrid(mode: CalendarMode.week),
                      CalendarGrid(mode: CalendarMode.day),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: tx(
            context,
            'Meetings and assessment assignments',
            'الاجتماعات وتكليفات الاختبارات',
          ),
          child: Column(
            children: list
                .map(
                  (candidate) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.videocam_outlined,
                      color: Brand.blue,
                    ),
                    title: Text('${candidate.name} · Microsoft Teams (Mock)'),
                    subtitle: Text(
                      'Meeting ID 882 410 772 · Passcode CCHF · ${candidate.confirmed ? 'Confirmed' : 'Awaiting confirmation'}',
                    ),
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () => store.confirm(candidate),
                          child: const Text('Confirm'),
                        ),
                        FilledButton(
                          onPressed: candidate.feedbackLocked
                              ? null
                              : () => showDialog(
                                  context: context,
                                  builder: (_) => ScorecardDialog(
                                    store: store,
                                    candidate: candidate,
                                  ),
                                ),
                          child: Text(
                            candidate.feedbackLocked ? 'Locked' : 'Scorecard',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

enum CalendarMode { month, week, day }

class CalendarGrid extends StatelessWidget {
  const CalendarGrid({super.key, required this.mode});
  final CalendarMode mode;
  @override
  Widget build(BuildContext context) {
    if (mode == CalendarMode.week) return _week(context);
    if (mode == CalendarMode.day) return _day(context);
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text(
                'September 2026',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Spacer(),
              Icon(Icons.chevron_left, size: 18),
              Icon(Icons.chevron_right, size: 18),
              SizedBox(width: 8),
              StatusPill('Teams interview', Brand.blue),
              SizedBox(width: 6),
              StatusPill('Holiday', Brand.danger),
            ],
          ),
        ),
        Expanded(
          child: GridView.count(
            crossAxisCount: 7,
            childAspectRatio: 1.55,
            children: List.generate(28, (index) {
              final interview = index == 11 || index == 17;
              final holiday = index == 8;
              return Container(
                margin: const EdgeInsets.all(2),
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  border: Border.all(color: Brand.border),
                  color: holiday
                      ? Brand.danger.withValues(alpha: .08)
                      : Colors.transparent,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (interview)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.all(3),
                        color: Brand.blue.withValues(alpha: .14),
                        child: const Text(
                          '10:00 Teams',
                          style: TextStyle(fontSize: 9, color: Brand.blue),
                        ),
                      ),
                    if (holiday)
                      const Text(
                        'Holiday',
                        style: TextStyle(fontSize: 9, color: Brand.danger),
                      ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _week(BuildContext context) => Row(
    children: [
      const SizedBox(width: 52),
      ...['Mon 14', 'Tue 15', 'Wed 16', 'Thu 17', 'Fri 18'].map(
        (day) => Expanded(
          child: Column(
            children: [
              Text(
                day,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    border: Border.all(color: Brand.border),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 26),
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.all(5),
                        color: Brand.teal.withValues(alpha: .12),
                        child: const Text(
                          'Panel availability',
                          style: TextStyle(fontSize: 9),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.all(5),
                        color: Brand.blue.withValues(alpha: .14),
                        child: const Text(
                          '10:00 · Omar Farouk',
                          style: TextStyle(fontSize: 9),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
  Widget _day(BuildContext context) => ListView(
    children: const [
      ListTile(
        leading: Text('09:30', style: TextStyle(fontWeight: FontWeight.w700)),
        title: Text('Interviewer availability'),
        subtitle: Text('Dr. Karim Nassar · Clinical Services'),
        trailing: StatusPill('Available', Brand.success),
      ),
      Divider(),
      ListTile(
        leading: Text('10:00', style: TextStyle(fontWeight: FontWeight.w700)),
        title: Text('Omar Farouk · Clinical Data Analyst'),
        subtitle: Text('Microsoft Teams (Mock) · 45 min · Panel assigned'),
        trailing: StatusPill('Confirmed', Brand.blue),
      ),
      Divider(),
      ListTile(
        leading: Text('13:30', style: TextStyle(fontWeight: FontWeight.w700)),
        title: Text('Mariam Hassan · Panel interview'),
        subtitle: Text('Onsite · Room B-204 · Reminder sent'),
        trailing: StatusPill('Upcoming', Brand.warning),
      ),
    ],
  );
}

class ScorecardDialog extends StatefulWidget {
  const ScorecardDialog({
    super.key,
    required this.store,
    required this.candidate,
  });
  final DemoStore store;
  final Candidate candidate;
  @override
  State<ScorecardDialog> createState() => _ScorecardDialogState();
}

class _ScorecardDialogState extends State<ScorecardDialog> {
  double score = 4;
  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(24),
    child: SizedBox(
      width: 780,
      height: 680,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Brand.navy,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(10),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Panel scorecard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${widget.candidate.name} · ${widget.candidate.department} · Evidence is required for every rating',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                const LinearProgressIndicator(value: .33, color: Brand.gold),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Structured evaluation',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Rate each criterion using the anchored scale. This feedback becomes read-only after submission.',
                ),
                const SizedBox(height: 18),
                ...[
                  'Technical / Clinical Skills',
                  'Communication',
                  'Problem Solving',
                  'Experience',
                  'Role Fit',
                  'Culture & Values Fit',
                ].map(
                  (label) => Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Brand.border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            DropdownButton<double>(
                              value: score,
                              items: [1, 2, 3, 4, 5]
                                  .map(
                                    (value) => DropdownMenuItem(
                                      value: value.toDouble(),
                                      child: Text(
                                        '$value · ${['Needs evidence', 'Developing', 'Meets expectations', 'Strong', 'Exceptional'][value - 1]}',
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) =>
                                  setState(() => score = value!),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const TextField(
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Evidence and interview observations *',
                            hintText:
                                'Reference a specific answer, achievement, or behavior',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Text(
                  'Final recommendation',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: 'Proceed', label: Text('Proceed')),
                    ButtonSegment(value: 'Hold', label: Text('Hold')),
                    ButtonSegment(value: 'Reject', label: Text('Reject')),
                  ],
                  selected: {'Proceed'},
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Submitting locks this independent panel assessment and records it in the audit log.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () {
                    widget.store.submitFeedback(
                      widget.candidate,
                      (score * 20).round(),
                    );
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.lock_outline),
                  label: const Text('Submit & lock'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class OffersPage extends StatelessWidget {
  const OffersPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) {
    final c = store.candidates.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: tx(context, 'Offers & onboarding', 'العروض وبدء العمل'),
          subtitle: tx(
            context,
            'Offer preview, acceptance, and document completion.',
            'معاينة العرض والقبول واكتمال المستندات.',
          ),
          trailing: const DemoBadge(),
        ),
        SectionCard(
          title: tx(context, 'Offer Letter Preview', 'معاينة خطاب العرض'),
          subtitle: 'Senior Oncology Nurse · Mock PDF',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandLogo(size: 52),
              const SizedBox(height: 10),
              const Text(
                'Employment Offer',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Brand.navy,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Monthly salary: EGP 52,000 · Start date: 01 September 2026',
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  FilledButton(
                    onPressed: () => store.sendOffer(c),
                    child: const Text('Send mock offer'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('PDF mock'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: tx(context, 'Onboarding checklist', 'قائمة بدء العمل'),
          subtitle: '${c.documents.where((v) => v).length}/4 complete',
          child: Column(
            children:
                ['National ID', 'Certificates', 'Licenses', 'Other documents']
                    .asMap()
                    .entries
                    .map(
                      (entry) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: c.documents[entry.key],
                        title: Text(entry.value),
                        subtitle: const Text('Mock document storage'),
                        onChanged: (_) => store.toggleDocument(c, entry.key),
                      ),
                    )
                    .toList(),
          ),
        ),
      ],
    );
  }
}

class TalentPoolPage extends StatelessWidget {
  const TalentPoolPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) {
    final list = store.candidates.where((c) => c.talentPool);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: tx(context, 'Talent rediscovery', 'إعادة اكتشاف المواهب'),
          subtitle: tx(
            context,
            'High-quality candidates from previous vacancies are matched automatically.',
            'يتم مطابقة المرشحين المميزين من الوظائف السابقة تلقائيًا.',
          ),
        ),
        SectionCard(
          title: tx(
            context,
            'Matches for Senior Oncology Nurse',
            'مطابقات وظيفة ممرض أورام أول',
          ),
          child: Column(
            children: list
                .map(
                  (c) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.auto_awesome_outlined,
                      color: Brand.teal,
                    ),
                    title: Text('${c.name} · ${c.matchScore}% match'),
                    subtitle: Text(
                      'Previous rejection: ${c.reason} · Interview ${c.interviewScore}%',
                    ),
                    trailing: FilledButton(
                      onPressed: () =>
                          store.moveCandidate(c, ApplicationStage.shortlisted),
                      child: Text(tx(context, 'Shortlist', 'إضافة للقائمة')),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PageHeader(
        title: tx(context, 'Notification hub', 'مركز الإشعارات'),
        subtitle: tx(
          context,
          'In-App, Email, SMS and WhatsApp delivery channels are operational.',
          'داخل التطبيق والبريد وSMS وواتساب — كل التكاملات تعمل بشكل طبيعي.',
        ),
        trailing: const DemoBadge(),
      ),
      Wrap(
        spacing: 8,
        children: ['In-App', 'Email', 'SMS', 'WhatsApp']
            .map(
              (channel) => Chip(
                label: Text(
                  '$channel · ${store.notifications.where((item) => item.channel == channel).length}',
                ),
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 14),
      SectionCard(
        title: tx(context, 'Communication activity', 'نشاط الاتصالات'),
        child: Column(
          children: store.notifications
              .map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.notifications_outlined,
                    color: Brand.blue,
                  ),
                  title: Text(item.title),
                  subtitle: Text(
                    '${item.body}\n${item.channel} · ${dateLabel(item.time)}',
                  ),
                  isThreeLine: true,
                  trailing: StatusPill(
                    item.status.name,
                    item.status == DeliveryState.pending
                        ? Brand.warning
                        : Brand.success,
                  ),
                ),
              )
              .toList(),
        ),
      ),
    ],
  );
}

class ExecutivePage extends StatelessWidget {
  const ExecutivePage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PageHeader(
        eyebrow: 'Leadership intelligence',
        contextLabel: 'Executive / Workforce Intelligence',
        title: tx(
          context,
          'Executive recruitment intelligence',
          'ذكاء التوظيف التنفيذي',
        ),
        subtitle: tx(
          context,
          'Strategic workforce signals for CCHF 57357.',
          'إشارات استراتيجية للقوى العاملة في مستشفى 57357.',
        ),
        trailing: const DemoBadge(),
      ),
      EnterpriseToolbar(
        label: 'FY 2026 · CCHF 57357 · DEMO / MOCK',
        child: Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.calendar_today_outlined, size: 17),
              label: const Text('Last 90 days'),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.apartment_outlined, size: 17),
              label: const Text('All departments'),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.location_on_outlined, size: 17),
              label: const Text('All locations'),
            ),
          ],
        ),
        trailing: OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.ios_share_outlined),
          label: const Text('Export report'),
        ),
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          const MetricTile(
            label: 'Average time to hire',
            value: '21.8d',
            icon: Icons.speed_outlined,
            color: Brand.blue,
          ),
          MetricTile(
            label: 'Offer acceptance',
            value:
                '${(store.candidates.where((c) => c.offerAccepted).length / store.candidates.where((c) => c.stage == ApplicationStage.hired || c.stage == ApplicationStage.offer).length * 100).round()}%',
            icon: Icons.handshake_outlined,
            color: Brand.success,
          ),
          const MetricTile(
            label: 'Cost per hire',
            value: 'EGP 11.8k',
            icon: Icons.account_balance_wallet_outlined,
            color: Brand.gold,
          ),
          const MetricTile(
            label: 'SLA compliance',
            value: '91%',
            icon: Icons.timer_outlined,
            color: Brand.teal,
          ),
        ],
      ),
      const SizedBox(height: 18),
      LayoutBuilder(
        builder: (context, box) => Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: box.maxWidth > 1050 ? box.maxWidth * .59 : box.maxWidth,
              child: SectionCard(
                title: 'Hiring trend',
                subtitle:
                    'Monthly hires · scope: all departments · last refreshed now',
                action: const StatusPill(
                  '+12% vs previous period',
                  Brand.success,
                ),
                child: const TrendChart(),
              ),
            ),
            SizedBox(
              width: box.maxWidth > 1050 ? box.maxWidth * .39 : box.maxWidth,
              child: SectionCard(
                title: 'Executive narrative',
                subtitle: 'Decision signals generated from demo data',
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InsightLine(
                      'SLA risk',
                      'Interview feedback is the only stage below target.',
                      Brand.danger,
                    ),
                    SizedBox(height: 14),
                    _InsightLine(
                      'Source signal',
                      'LinkedIn produces the strongest application volume.',
                      Brand.blue,
                    ),
                    SizedBox(height: 14),
                    _InsightLine(
                      'Capacity',
                      'Clinical Services holds the largest active workload.',
                      Brand.teal,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: tx(context, 'Source performance matrix', 'مصفوفة أداء المصادر'),
        subtitle:
            'Views → clicks → applications · source attribution is DEMO / MOCK',
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('SOURCE')),
              DataColumn(label: Text('VIEWS')),
              DataColumn(label: Text('CLICKS')),
              DataColumn(label: Text('APPLICATIONS')),
              DataColumn(label: Text('CONVERSION')),
              DataColumn(label: Text('DECISION')),
            ],
            rows: store.channels
                .map(
                  (c) => DataRow(
                    cells: [
                      DataCell(
                        Text(
                          c.channel,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      DataCell(Text('${c.views}')),
                      DataCell(Text('${c.clicks}')),
                      DataCell(Text('${c.applications}')),
                      DataCell(
                        Text('${(c.conversion * 100).toStringAsFixed(1)}%'),
                      ),
                      DataCell(
                        Text(
                          c.conversion > .3 ? 'Scale' : 'Optimize',
                          style: TextStyle(
                            color: c.conversion > .3
                                ? Brand.success
                                : Brand.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    ],
  );
}

class _InsightLine extends StatelessWidget {
  const _InsightLine(this.label, this.detail, this.color);
  final String label, detail;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 8,
        height: 8,
        margin: const EdgeInsets.only(top: 5),
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style,
            children: [
              TextSpan(
                text: '$label · ',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: detail),
            ],
          ),
        ),
      ),
    ],
  );
}

class WorkflowPage extends StatelessWidget {
  const WorkflowPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) {
    const stages = [
      ('Request', 'Hiring Manager'),
      ('Director', 'Department Director'),
      ('Finance', 'Finance · Mock'),
      ('HR approval', 'HR'),
      ('Publish', 'HR'),
      ('Candidate review', 'Recruiter'),
      ('Interview', 'HR + Panel'),
      ('Offer', 'HR'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: tx(context, 'Recruitment workflow', 'مسار التوظيف'),
          subtitle: tx(
            context,
            'Read-only map of owners, SLAs, active volumes and communications.',
            'خريطة للمالكين وSLA والحجم والاتصالات.',
          ),
          trailing: const DemoBadge(),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: stages
              .map(
                (stage) => Container(
                  width: 215,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Brand.blue.withValues(alpha: .15),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stage.$1,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      Text('Owner · ${stage.$2}'),
                      const Text('SLA · 24–72h'),
                      const Text('Notifications · Email, In-App'),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: .55,
                        color: Brand.blue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class AuditPage extends StatelessWidget {
  const AuditPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PageHeader(
        eyebrow: 'Governance',
        title: tx(
          context,
          'Immutable audit log',
          'سجل المراجعة غير القابل للتعديل',
        ),
        subtitle: tx(
          context,
          'Every change is recorded for governance and traceability.',
          'يتم تسجيل كل تغيير للحوكمة وقابلية التتبع.',
        ),
        trailing: const DemoBadge(),
      ),
      EnterpriseToolbar(
        label: '${store.audit.length} immutable events',
        child: const SizedBox(
          width: 280,
          child: TextField(
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: Icon(Icons.search),
              hintText: 'Search actor, entity or event',
            ),
          ),
        ),
        trailing: Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.filter_list_outlined),
              label: const Text('Filters'),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.ios_share_outlined),
              label: const Text('Export'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: tx(
          context,
          'Immutable event register',
          'سجل الأحداث غير القابل للتعديل',
        ),
        subtitle: 'DEMO / MOCK · timestamps shown in Africa/Cairo',
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('TIMESTAMP')),
              DataColumn(label: Text('ACTOR')),
              DataColumn(label: Text('ACTION')),
              DataColumn(label: Text('ENTITY')),
              DataColumn(label: Text('SOURCE')),
              DataColumn(label: Text('RESULT')),
            ],
            rows: store.audit
                .take(25)
                .map(
                  (item) => DataRow(
                    cells: [
                      DataCell(
                        Text(
                          '${dateLabel(item.time)} ${item.time.hour.toString().padLeft(2, '0')}:${item.time.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      DataCell(Text(item.actor)),
                      DataCell(
                        Text(
                          item.action,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DataCell(Text(item.entity)),
                      const DataCell(Text('In-memory demo')),
                      const DataCell(StatusPill('Recorded', Brand.success)),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    ],
  );
}

class JobsPage extends StatelessWidget {
  const JobsPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PageHeader(
        title: tx(context, 'Find your next purpose', 'ابحث عن خطوتك التالية'),
        subtitle: tx(
          context,
          'Join 57357 in creating a better future for every child.',
          'انضم إلى 57357 لصناعة مستقبل أفضل لكل طفل.',
        ),
      ),
      CandidateHero(candidate: store.candidates[1]),
      const SizedBox(height: 16),
      ...store.requisitions
          .where((item) => item.stage == RequisitionStage.published)
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionCard(
                title: item.title,
                subtitle:
                    '${item.department} · ${item.location} · ${item.salary}',
                action: const StatusPill('Open', Brand.success),
                child: Row(
                  children: [
                    Expanded(child: Text(item.skills.join(' · '))),
                    FilledButton(
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Quick application submitted — DEMO / MOCK',
                              ),
                            ),
                          ),
                      child: Text(tx(context, 'Quick apply', 'تقديم سريع')),
                    ),
                  ],
                ),
              ),
            ),
          ),
    ],
  );
}

class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PageHeader(
        title: tx(context, 'My applications', 'طلباتي'),
        subtitle: tx(
          context,
          'Track every step with transparent updates.',
          'تابع كل خطوة بتحديثات واضحة.',
        ),
      ),
      CandidateHero(candidate: store.candidates[1]),
      const SizedBox(height: 16),
      CandidateTimeline(candidate: store.candidates[1]),
    ],
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) {
    final c = store.candidates[1];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: tx(context, 'My profile', 'ملفي الشخصي'),
          subtitle: tx(
            context,
            'Complete your profile to unlock the best opportunities.',
            'أكمل ملفك للوصول إلى أفضل الفرص.',
          ),
        ),
        SectionCard(
          title: tx(context, 'Profile completion', 'اكتمال الملف'),
          subtitle: '${c.profileCompletion}%',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: c.profileCompletion / 100,
                minHeight: 12,
                color: Brand.teal,
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    [
                          'Personal information',
                          'Experience',
                          'Education',
                          'Skills',
                          'Languages',
                          'Certifications',
                          'Resume',
                          'Documents',
                        ]
                        .map(
                          (item) => Chip(
                            avatar: Icon(
                              item == 'Documents'
                                  ? Icons.error_outline
                                  : Icons.check_circle,
                              color: item == 'Documents'
                                  ? Brand.warning
                                  : Brand.success,
                              size: 17,
                            ),
                            label: Text(item),
                          ),
                        )
                        .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CandidateHero extends StatelessWidget {
  const CandidateHero({super.key, required this.candidate});
  final Candidate candidate;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Brand.navy, Brand.blue]),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoBadge(),
              const SizedBox(height: 14),
              Text(
                'Clinical Data Analyst',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'IT & Digital · Cairo · ${candidate.stage.label}',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              Text(
                candidate.confirmed
                    ? 'Your Teams interview is confirmed.'
                    : 'Your application is progressing to the interview stage.',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              const Text(
                'Overall score',
                style: TextStyle(color: Colors.white70),
              ),
              Text(
                '${candidate.overallScore}',
                style: const TextStyle(
                  fontSize: 32,
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class CandidateTimeline extends StatelessWidget {
  const CandidateTimeline({super.key, required this.candidate});
  final Candidate candidate;
  @override
  Widget build(BuildContext context) {
    final steps = [
      'Application received',
      'Under review',
      'Interview scheduled',
      'Interview confirmed',
      'Interview completed',
      'Decision pending',
      'Offer received',
      candidate.stage == ApplicationStage.hired ? 'Hired' : 'Closed',
    ];
    return SectionCard(
      title: tx(context, 'Your progress', 'تقدمك'),
      child: Wrap(
        spacing: 8,
        runSpacing: 9,
        children: List.generate(
          steps.length,
          (index) => Chip(
            avatar: Icon(
              index < 4 ? Icons.check_circle : Icons.circle_outlined,
              color: index < 4 ? Brand.success : Colors.grey,
              size: 17,
            ),
            label: Text(steps[index]),
          ),
        ),
      ),
    );
  }
}

class FunnelRow extends StatelessWidget {
  const FunnelRow(this.label, this.value, this.color, {super.key});
  final String label;
  final int value;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        SizedBox(width: 88, child: Text(label)),
        Expanded(
          child: LinearProgressIndicator(
            value: value / 100,
            minHeight: 12,
            color: color,
            backgroundColor: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 8),
        Text('$value'),
      ],
    ),
  );
}

class TrendChart extends StatelessWidget {
  const TrendChart({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 210,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: const [
        TrendBar('Mar', .38),
        TrendBar('Apr', .55),
        TrendBar('May', .48),
        TrendBar('Jun', .72),
        TrendBar('Jul', .64),
        TrendBar('Aug', .85),
      ],
    ),
  );
}

class TrendBar extends StatelessWidget {
  const TrendBar(this.label, this.value, {super.key});
  final String label;
  final double value;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Container(
        width: 30,
        height: 150 * value,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Brand.teal, Brand.blue],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      const SizedBox(height: 8),
      Text(label, style: const TextStyle(fontSize: 11)),
    ],
  );
}
