import 'package:ermp/core/brand.dart';

import 'package:flutter/material.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../store/demo_store.dart';
import 'shared/global_activity_timeline.dart';

class EnterpriseWorkflowWorkspace extends StatefulWidget {
  const EnterpriseWorkflowWorkspace({super.key, required this.store});
  final DemoStore store;

  @override
  State<EnterpriseWorkflowWorkspace> createState() =>
      _EnterpriseWorkflowWorkspaceState();
}

class _EnterpriseWorkflowWorkspaceState extends State<EnterpriseWorkflowWorkspace> {
  int _activeStage = 0;

  final List<_StageData> _stages = [
    _StageData('Hiring Request', 'Hiring Manager', 'Active', '4h SLA', '↑ 12%', 4, Icons.post_add),
    _StageData('Recruiter Configuration', 'Recruiter', 'Active', '24h SLA', '↓ 2%', 2, Icons.settings),
    _StageData('Published', 'System', 'Live', '-', '↑ 45%', 18, Icons.public),
    _StageData('Applications', 'Candidate', 'Collecting', '-', '↑ 120%', 245, Icons.people),
    _StageData('AI Screening', 'System', 'Processing', '5m SLA', '-', 45, Icons.auto_awesome),
    _StageData('Recruiter Review', 'Recruiter', 'Active', '48h SLA', '↓ 5%', 30, Icons.rate_review),
    _StageData('Hiring Manager Review', 'Hiring Manager', 'Urgent', '48h SLA', '↑ 8%', 12, Icons.rule),
    _StageData('Interview', 'Interviewers', 'Scheduled', '1w SLA', '-', 8, Icons.video_camera_front),
    _StageData('Offer', 'Recruiter', 'Negotiating', '72h SLA', '-', 3, Icons.request_quote),
    _StageData('Onboarding', 'HR Operations', 'In Progress', '1w SLA', '-', 2, Icons.school),
    _StageData('Employee Created', 'System', 'Completed', '-', '-', 150, Icons.check_circle),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.tokens.canvas,
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            PageHeader(
              eyebrow: tx(context, 'Enterprise Command', 'القيادة المؤسسية'),
              contextLabel: tx(context, 'Recruitment Process Center', 'مركز عملية التوظيف'),
              title: tx(context, 'End-to-End Lifecycle', 'دورة الحياة الشاملة'),
              subtitle: tx(
                context,
                'Flagship visualization of the complete enterprise recruitment lifecycle.',
                'التصور الرئيسي لدورة حياة التوظيف المؤسسية الكاملة.',
              ),
              trailing: const DemoBadge(),
            ),
            const SizedBox(height: 32),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: _buildInteractivePipeline(context),
                ),
                const SizedBox(width: 32),
                Expanded(
                  flex: 3,
                  child: GlobalActivityTimeline(store: widget.store),
                ),
              ],
            ),
          ],
        ),
      
    );
  }

  Widget _buildInteractivePipeline(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: t.surfaceBase,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recruitment Pipeline',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: t.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Click on any stage to view operational details and quick actions.',
            style: TextStyle(color: t.textSecondary),
          ),
          const SizedBox(height: 32),
          Stepper(
            physics: const NeverScrollableScrollPhysics(),
            currentStep: _activeStage,
            onStepTapped: (index) => setState(() => _activeStage = index),
            controlsBuilder: (context, details) => const SizedBox.shrink(),
            steps: _stages.asMap().entries.map((entry) {
              final idx = entry.key;
              final stage = entry.value;
              final isActive = idx == _activeStage;

              return Step(
                isActive: isActive,
                state: idx < 2 ? StepState.complete : StepState.indexed,
                title: Text(
                  stage.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                    color: isActive ? Brand.teal : t.textPrimary,
                  ),
                ),
                content: _buildStageDetails(context, stage),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStageDetails(BuildContext context, _StageData stage) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: t.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Brand.teal.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(stage.icon, color: Brand.teal),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Volume: ${stage.count}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('Owner: ${stage.owner}', style: TextStyle(color: t.textSecondary)),
                      const SizedBox(width: 16),
                      Text('SLA: ${stage.sla}', style: TextStyle(color: t.textSecondary, fontWeight: FontWeight.bold)),
                    ],
                  )
                ],
              ),
              const Spacer(),
              Chip(
                label: Text(stage.status),
                backgroundColor: stage.status == 'Urgent' ? Brand.danger.withValues(alpha: 0.1) : Brand.success.withValues(alpha: 0.1),
                labelStyle: TextStyle(
                  color: stage.status == 'Urgent' ? Brand.danger : Brand.success,
                  fontWeight: FontWeight.bold,
                ),
                side: BorderSide.none,
              )
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () {},
                child: const Text('View Analytics'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(backgroundColor: Brand.teal),
                child: const Text('Action Required Items'),
              ),
            ],
          )
        ],
      ),
    );
  }
}

class _StageData {
  final String name;
  final String owner;
  final String status;
  final String sla;
  final String trend;
  final int count;
  final IconData icon;

  _StageData(this.name, this.owner, this.status, this.sla, this.trend, this.count, this.icon);
}
