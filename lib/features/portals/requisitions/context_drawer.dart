import 'package:flutter/material.dart';

import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';
import '../../../models/domain.dart';

class RequisitionContextDrawer extends StatefulWidget {
  const RequisitionContextDrawer({
    super.key,
    required this.item,
    required this.onClose,
    required this.onOpenWorkspace,
    this.onPublish,
  });

  final Requisition item;
  final VoidCallback onClose;
  final VoidCallback onOpenWorkspace;
  final VoidCallback? onPublish;

  @override
  State<RequisitionContextDrawer> createState() => _RequisitionContextDrawerState();
}

class _RequisitionContextDrawerState extends State<RequisitionContextDrawer> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void didUpdateWidget(RequisitionContextDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) {
      _tabController.index = 0;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 500,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 24,
            offset: const Offset(-8, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          TabBar(
            controller: _tabController,
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: context.tokens.textSecondary,
            indicatorColor: Theme.of(context).colorScheme.primary,
            tabs: [
              Tab(text: tx(context, 'Overview', 'نظرة عامة')),
              Tab(text: tx(context, 'Requirements', 'المتطلبات')),
              Tab(text: tx(context, 'Approvals', 'الموافقات')),
              Tab(text: tx(context, 'Activity', 'النشاط')),
            ],
          ),
          Divider(height: 1, color: Theme.of(context).dividerColor),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _OverviewTab(item: widget.item),
                _RequirementsTab(item: widget.item),
                _ApprovalsTab(item: widget.item),
                const Center(child: Text('Activity timeline coming soon')),
              ],
            ),
          ),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.id,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.item.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.item.department,
                      style: TextStyle(
                        fontSize: 14,
                        color: context.tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: widget.onClose,
                tooltip: tx(context, 'Close drawer', 'إغلاق الواجهة'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onOpenWorkspace,
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(tx(context, 'Full Workspace', 'مساحة العمل الكاملة')),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(tx(context, 'Edit', 'تعديل')),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        children: [
          OutlinedButton(
            onPressed: widget.onClose,
            child: Text(tx(context, 'Close', 'إغلاق')),
          ),
          const Spacer(),
          if (widget.onPublish != null)
            FilledButton.icon(
              onPressed: widget.onPublish,
              icon: const Icon(Icons.campaign_outlined, size: 18),
              label: Text(tx(context, 'Approve & Publish', 'موافقة ونشر')),
            ),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.item});
  final Requisition item;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _DetailRow(label: tx(context, 'Location', 'الموقع'), value: item.location),
        const SizedBox(height: 16),
        _DetailRow(label: tx(context, 'Budget', 'الميزانية'), value: item.budget),
        const SizedBox(height: 16),
        _DetailRow(label: tx(context, 'Salary Range', 'نطاق الراتب'), value: item.salary),
        const SizedBox(height: 16),
        _DetailRow(label: tx(context, 'Expiry Date', 'تاريخ الانتهاء'), value: '${item.expiry.day}/${item.expiry.month}/${item.expiry.year}'),
      ],
    );
  }
}

class _RequirementsTab extends StatelessWidget {
  const _RequirementsTab({required this.item});
  final Requisition item;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(tx(context, 'Skills Required', 'المهارات المطلوبة'), style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: item.skills.map((s) => Chip(label: Text(s, style: const TextStyle(fontSize: 12)))).toList(),
        ),
      ],
    );
  }
}

class _ApprovalsTab extends StatelessWidget {
  const _ApprovalsTab({required this.item});
  final Requisition item;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: item.approvals.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final step = item.approvals[index];
        final isApproved = step.status.toLowerCase().contains('approve');
        return Row(
          children: [
            Icon(
              isApproved ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              color: isApproved ? context.tokens.success : context.tokens.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.label, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Approved by ${step.owner}', style: TextStyle(fontSize: 12, color: context.tokens.textSecondary)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(
              color: context.tokens.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
