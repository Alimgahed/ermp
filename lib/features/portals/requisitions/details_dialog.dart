import 'package:flutter/material.dart';

import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';
import '../../../models/domain.dart';
import '../../../store/demo_store.dart';
import '../candidate_profile_dialog.dart';

class RequisitionDetailsDialog extends StatefulWidget {
  const RequisitionDetailsDialog({
    super.key,
    required this.store,
    required this.requisition,
  });
  final DemoStore store;
  final Requisition requisition;

  @override
  State<RequisitionDetailsDialog> createState() => _RequisitionDetailsDialogState();
}

class _RequisitionDetailsDialogState extends State<RequisitionDetailsDialog> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = widget.requisition;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(48),
      child: Container(
        width: 1200,
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 32,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          children: [
            _buildHeader(context, r, t),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _OverviewTab(requisition: r),
                  _PipelineTab(store: widget.store, requisition: r),
                  _CandidatesTab(store: widget.store, requisition: r),
                  _ApprovalsTab(requisition: r),
                  _HistoryTab(requisition: r),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Requisition r, EnterpriseTokens t) {
    return Container(
      decoration: BoxDecoration(
        color: t.surfaceSubtle,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(bottom: BorderSide(color: t.borderSubtle)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.work_outline, size: 32, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            r.title,
                            style: TextStyle(color: t.textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: t.info.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: t.info.withValues(alpha: 0.3)),
                            ),
                            child: Text(r.stage.toString().split('.').last.toUpperCase(), style: TextStyle(color: t.info, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${r.id}  •  ${r.department}  •  ${r.location}',
                        style: TextStyle(color: t.textSecondary, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    _ActionButton(
                      icon: Icons.edit_outlined,
                      label: tx(context, 'Edit', 'تعديل'),
                      onPressed: () {},
                    ),
                    const SizedBox(width: 8),
                    _ActionButton(
                      icon: Icons.campaign_outlined,
                      label: tx(context, 'Publish', 'نشر'),
                      isPrimary: true,
                      onPressed: () {},
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: tx(context, 'Close', 'إغلاق'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: Theme.of(context).colorScheme.primary,
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: t.textSecondary,
            indicatorWeight: 3,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            tabs: [
              Tab(text: tx(context, 'Overview', 'نظرة عامة')),
              Tab(text: tx(context, 'Pipeline', 'مسار التوظيف')),
              Tab(text: tx(context, 'Candidates', 'المرشحين')),
              Tab(text: tx(context, 'Approvals', 'الموافقات')),
              Tab(text: tx(context, 'History', 'السجل')),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final primary = Theme.of(context).colorScheme.primary;

    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: isPrimary ? Theme.of(context).colorScheme.onPrimary : t.textPrimary,
        backgroundColor: isPrimary ? primary : Theme.of(context).colorScheme.surface,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: isPrimary ? BorderSide.none : BorderSide(color: t.borderSubtle),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.requisition});
  final Requisition requisition;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Key Details', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              _DetailCard(title: 'Budget', value: requisition.budget),
              const SizedBox(width: 16),
              _DetailCard(title: 'Salary Range', value: requisition.salary),
              const SizedBox(width: 16),
              _DetailCard(title: 'Status', value: requisition.stage.toString().split('.').last.toUpperCase()),
            ],
          ),
          const SizedBox(height: 32),
          Text('Required Skills', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: requisition.skills.map((s) => Chip(
              label: Text(s), 
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              backgroundColor: context.tokens.surfaceSubtle,
              side: BorderSide(color: context.tokens.borderSubtle),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border.all(color: t.borderSubtle),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: t.textSecondary, fontSize: 14)),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(color: t.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _PipelineTab extends StatelessWidget {
  const _PipelineTab({required this.store, required this.requisition});
  final DemoStore store;
  final Requisition requisition;

  @override
  Widget build(BuildContext context) {
    // Only published/closed requisitions should have candidates.
    final isActive = requisition.stage == RequisitionStage.published || 
                     requisition.stage == RequisitionStage.expired || 
                     requisition.stage == RequisitionStage.closed;
    
    // Filter candidates by department to mock a pipeline for this requisition
    final pool = isActive ? store.candidates.where((c) => c.department == requisition.department).toList() : [];
    final applied = pool.length;
    final hrReview = pool.where((c) => c.stage.index >= ApplicationStage.hrReview.index).length;
    final shortlisted = pool.where((c) => c.stage.index >= ApplicationStage.shortlisted.index).length;
    final interview = pool.where((c) => c.stage.index >= ApplicationStage.interview.index).length;
    final offer = pool.where((c) => c.stage.index >= ApplicationStage.offer.index).length;
    
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Conversion Pipeline', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          _FunnelRow(label: 'Applied', count: applied, max: applied),
          _FunnelRow(label: 'HR Review', count: hrReview, max: applied),
          _FunnelRow(label: 'Shortlisted', count: shortlisted, max: applied),
          _FunnelRow(label: 'Interview', count: interview, max: applied),
          _FunnelRow(label: 'Offer', count: offer, max: applied),
        ],
      ),
    );
  }
}

class _FunnelRow extends StatelessWidget {
  const _FunnelRow({required this.label, required this.count, required this.max});
  final String label;
  final int count;
  final int max;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fraction = max == 0 ? 0.0 : (count / max);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
          SizedBox(width: 48, child: Text(count.toString(), style: TextStyle(color: t.textSecondary, fontSize: 15))),
          Expanded(
            child: Stack(
              children: [
                Container(height: 32, decoration: BoxDecoration(color: t.surfaceSubtle, borderRadius: BorderRadius.circular(8))),
                FractionallySizedBox(
                  widthFactor: fraction,
                  child: Container(height: 32, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(8))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CandidatesTab extends StatelessWidget {
  const _CandidatesTab({required this.store, required this.requisition});
  final DemoStore store;
  final Requisition requisition;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    
    final isActive = requisition.stage == RequisitionStage.published || 
                     requisition.stage == RequisitionStage.expired || 
                     requisition.stage == RequisitionStage.closed;
                     
    final pool = isActive ? store.candidates.where((c) => c.department == requisition.department).toList() : [];
    
    if (pool.isEmpty) {
      return Center(
        child: Text(
          isActive ? tx(context, 'No candidates have applied yet.', 'لم يتقدم أي مرشح بعد.') : tx(context, 'Requisition is not published yet.', 'لم يتم نشر الوظيفة بعد.'),
          style: TextStyle(color: t.textSecondary),
        ),
      );
    }
    
    return ListView.separated(
      padding: const EdgeInsets.all(32),
      itemCount: pool.length,
      separatorBuilder: (_, _) => Divider(color: t.borderSubtle),
      itemBuilder: (context, index) {
        final c = pool[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          leading: CircleAvatar(
            backgroundColor: t.surfaceSubtle, 
            radius: 24,
            child: Icon(Icons.person, color: t.textSecondary),
          ),
          title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          subtitle: Text('${c.stage.toString().split('.').last.toUpperCase()} • ${c.overallScore}% Match', style: const TextStyle(fontSize: 13)),
          trailing: OutlinedButton(
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (_) => CandidateProfileDialog(candidate: c),
              );
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: t.borderSubtle),
            ),
            child: Text(tx(context, 'View Profile', 'عرض الملف')),
          ),
        );
      },
    );
  }
}

class _ApprovalsTab extends StatelessWidget {
  const _ApprovalsTab({required this.requisition});
  final Requisition requisition;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    
    // Fallback mock approvals if empty (especially for Published/Closed stages)
    final approvals = requisition.approvals.isEmpty && 
        (requisition.stage == RequisitionStage.published || requisition.stage == RequisitionStage.closed)
        ? [
            ApprovalStep('Direct Manager', 'Ahmed Nabil', 'Approved', requisition.expiry.subtract(const Duration(days: 40))),
            ApprovalStep('Department Head', 'Sarah Connor', 'Approved', requisition.expiry.subtract(const Duration(days: 38))),
            ApprovalStep('Finance', 'Omar Yassin', 'Approved', requisition.expiry.subtract(const Duration(days: 35))),
            ApprovalStep('HR Director', 'Laila Mahmoud', 'Approved', requisition.expiry.subtract(const Duration(days: 33))),
          ]
        : requisition.approvals;

    if (approvals.isEmpty) {
      return Center(child: Text(tx(context, 'No approvals required yet.', 'لا توجد موافقات مطلوبة حتى الآن.'), style: TextStyle(color: t.textSecondary)));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(32),
      itemCount: approvals.length,
      separatorBuilder: (_, _) => Divider(color: t.borderSubtle),
      itemBuilder: (context, index) {
        final step = approvals[index];
        final isApproved = step.status.toLowerCase().contains('approve');
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isApproved ? t.success.withValues(alpha: 0.1) : t.warning.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isApproved ? Icons.check_circle_rounded : Icons.pending_outlined,
              color: isApproved ? t.success : t.warning,
            ),
          ),
          title: Text(step.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          subtitle: Text('${step.owner} • ${step.status} on ${step.time.toString().substring(0, 10)}'),
        );
      },
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({required this.requisition});
  final Requisition requisition;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    
    // Mock history items
    final history = [
      {'title': 'Requisition Published', 'date': requisition.expiry.subtract(const Duration(days: 30)).toString().substring(0, 10), 'user': 'System'},
      {'title': 'Final Approval Granted', 'date': requisition.expiry.subtract(const Duration(days: 33)).toString().substring(0, 10), 'user': 'Laila Mahmoud'},
      {'title': 'Finance Approved', 'date': requisition.expiry.subtract(const Duration(days: 35)).toString().substring(0, 10), 'user': 'Omar Yassin'},
      {'title': 'Department Head Approved', 'date': requisition.expiry.subtract(const Duration(days: 38)).toString().substring(0, 10), 'user': 'Sarah Connor'},
      {'title': 'Direct Manager Approved', 'date': requisition.expiry.subtract(const Duration(days: 40)).toString().substring(0, 10), 'user': 'Ahmed Nabil'},
      {'title': 'Requisition Created', 'date': requisition.expiry.subtract(const Duration(days: 41)).toString().substring(0, 10), 'user': 'Ahmed Nabil'},
    ];
    
    // Only show published events for published/closed reqs
    final isActive = requisition.stage == RequisitionStage.published || requisition.stage == RequisitionStage.closed;
    final displayHistory = isActive ? history : history.skip(1).toList(); // Skip 'Published' if not published

    return ListView.builder(
      padding: const EdgeInsets.all(32),
      itemCount: displayHistory.length,
      itemBuilder: (context, index) {
        final item = displayHistory[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: index == 0 ? Theme.of(context).colorScheme.primary : t.borderSubtle,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (index != displayHistory.length - 1)
                    Container(
                      width: 2,
                      height: 48,
                      color: t.borderSubtle,
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('${item['date']} • By ${item['user']}', style: TextStyle(color: t.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
