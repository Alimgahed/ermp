import 'package:flutter/material.dart';

import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import 'shared/journey_tracker.dart';

class CandidateProfileDialog extends StatefulWidget {
  const CandidateProfileDialog({super.key, required this.candidate});
  final Candidate candidate;

  @override
  State<CandidateProfileDialog> createState() => _CandidateProfileDialogState();
}

class _CandidateProfileDialogState extends State<CandidateProfileDialog> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = widget.candidate;

    return Dialog(
      backgroundColor: t.surfaceBase,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100, maxHeight: 850),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: t.surfaceBase,
                border: Border(bottom: BorderSide(color: t.borderSubtle)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: t.surfaceSubtle,
                    radius: 36,
                    child: Text(
                      c.name.substring(0, 1).toUpperCase(),
                      style: TextStyle(color: t.textPrimary, fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              c.name,
                              style: TextStyle(color: t.textPrimary, fontSize: 26, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: applicationColor(c.stage).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(color: applicationColor(c.stage).withValues(alpha: 0.3)),
                              ),
                              child: Text(
                                c.stage.toString().split('.').last.toUpperCase(),
                                style: TextStyle(color: applicationColor(c.stage), fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: t.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(color: t.success.withValues(alpha: 0.3)),
                              ),
                              child: Text(
                                '${c.overallScore}% Match',
                                style: TextStyle(color: t.success, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${c.id}  •  ${c.department}  •  ${c.source}',
                          style: TextStyle(color: t.textSecondary, fontSize: 15),
                        ),
                        const SizedBox(height: 24),
                        JourneyTracker(
                          entityName: c.name,
                          stages: const [
                            'Applied',
                            'AI Screening',
                            'HR Review',
                            'Shortlisted',
                            'Interview',
                            'Offer',
                            'Hired'
                          ],
                          currentStageIndex: c.stage.index,
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: t.surfaceSubtle,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: t.borderSubtle),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildMeta(
                                  t,
                                  Icons.person_outline,
                                  'Current Owner',
                                  _getOwnerForStage(c.stage),
                                ),
                              ),
                              Expanded(
                                child: _buildMeta(
                                  t,
                                  Icons.timer_outlined,
                                  'SLA Status',
                                  'On Track (12h left)',
                                  color: Colors.green,
                                ),
                              ),
                              Expanded(
                                child: _buildMeta(
                                  t,
                                  Icons.arrow_forward,
                                  'Next Action',
                                  _getActionForStage(c.stage),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.download_outlined, size: 18),
                        label: Text(tx(context, 'Download CV', 'تحميل السيرة الذاتية')),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Tabs
            Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: t.borderSubtle)),
              ),
              child: Row(
                children: [
                  _TabButton(
                    label: tx(context, 'Resume & CV', 'السيرة الذاتية'),
                    isActive: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                  _TabButton(
                    label: tx(context, 'Skills & Info', 'المهارات والمعلومات'),
                    isActive: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                  _TabButton(
                    label: tx(context, 'Screening Q&A', 'أسئلة الفرز'),
                    isActive: _tabIndex == 2,
                    onTap: () => setState(() => _tabIndex = 2),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: ColoredBox(
                color: t.surfaceSubtle.withValues(alpha: 0.3),
                child: IndexedStack(
                  index: _tabIndex,
                  children: [
                    _ResumeTab(candidate: c),
                    _SkillsTab(candidate: c),
                    _QuestionsTab(candidate: c),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildMeta(EnterpriseTokens t, IconData icon, String label, String value, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color ?? t.textSecondary),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: t.textTertiary)),
            Text(value, style: TextStyle(fontSize: 13, color: color ?? t.textPrimary, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  String _getOwnerForStage(ApplicationStage stage) {
    switch (stage) {
      case ApplicationStage.applied:
        return 'System (AI)';
      case ApplicationStage.hrReview:
        return 'HR / Recruitment';
      case ApplicationStage.shortlisted:
        return 'Hiring Manager';
      case ApplicationStage.interview:
        return 'Interview Panel';
      case ApplicationStage.offer:
        return 'HR / Recruitment';
      case ApplicationStage.hired:
      case ApplicationStage.rejected:
        return 'Closed';
    }
  }

  String _getActionForStage(ApplicationStage stage) {
    switch (stage) {
      case ApplicationStage.applied:
        return 'Auto-Screening';
      case ApplicationStage.hrReview:
        return 'Review & Shortlist';
      case ApplicationStage.shortlisted:
        return 'Review & Schedule';
      case ApplicationStage.interview:
        return 'Submit Scorecards';
      case ApplicationStage.offer:
        return 'Send Offer';
      case ApplicationStage.hired:
      case ApplicationStage.rejected:
        return 'None';
    }
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.label, required this.isActive, required this.onTap});
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? t.info : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? t.info : t.textSecondary,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _ResumeTab extends StatelessWidget {
  const _ResumeTab({required this.candidate});
  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    // Pick one of the 3 CV images based on the candidate's ID to keep it consistent per candidate
    final cvIndex = (candidate.id.hashCode % 3) + 1;
    final imagePath = 'assets/images/cv$cvIndex.jpeg'; // Assuming the images are saved as cv1.jpeg, cv2.jpeg, cv3.jpeg

    return Center(
      child: Container(
        width: 800,
        margin: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          child: Image.asset(
            imagePath,
            width: 800,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 1000,
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.broken_image, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Please add $imagePath to the assets/images/ folder',
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}



class _SkillsTab extends StatelessWidget {
  const _SkillsTab({required this.candidate});
  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        Text(tx(context, 'Technical & Soft Skills', 'المهارات التقنية والشخصية'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: t.textPrimary)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: candidate.skills.map((skill) => Chip(
            label: Text(skill),
            backgroundColor: t.surfaceBase,
            side: BorderSide(color: t.borderSubtle),
          )).toList(),
        ),
        const SizedBox(height: 32),
        Text(tx(context, 'Personal Information', 'المعلومات الشخصية'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: t.textPrimary)),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: t.surfaceBase,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: t.borderSubtle),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _InfoRow(label: 'Full Name', value: candidate.name),
                const Divider(),
                _InfoRow(label: 'Email', value: candidate.email),
                const Divider(),
                const _InfoRow(label: 'Phone Number', value: '+971 50 123 4567'),
                const Divider(),
                const _InfoRow(label: 'Location', value: 'Dubai, United Arab Emirates'),
                const Divider(),
                const _InfoRow(label: 'Nationality', value: 'Egyptian'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(label, style: TextStyle(color: t.textSecondary, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value, style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

class _QuestionsTab extends StatelessWidget {
  const _QuestionsTab({required this.candidate});
  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    
    // Mocked answers based on candidate details
    final qas = [
      {
        'q': 'Why are you interested in this role?',
        'a': 'With my background in ${candidate.department}, I am very passionate about driving impact. I saw this role as the perfect opportunity to utilize my ${candidate.experience} to solve complex challenges.',
      },
      {
        'q': 'What is your expected salary?',
        'a': 'My expected salary is in line with the market rate for someone with my experience level, roughly around \$80,000 - \$95,000 annually, but I am open to negotiation based on the full compensation package.',
      },
      {
        'q': 'Are you willing to relocate?',
        'a': 'Yes, I am fully open to relocation depending on the opportunity and package offered.',
      },
      {
        'q': 'Describe a challenging project you worked on.',
        'a': 'In my previous role, we had a major system migration that required coordinating across 3 different departments with tight deadlines. I organized daily syncs and created a centralized tracker, which helped us launch successfully 2 days ahead of schedule.',
      },
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(32),
      itemCount: qas.length,
      separatorBuilder: (_, _) => const SizedBox(height: 24),
      itemBuilder: (context, index) {
        final qa = qas[index];
        return Card(
          elevation: 0,
          color: t.surfaceBase,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: t.borderSubtle),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.help_outline, color: t.info, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        qa['q']!,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: t.textPrimary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: t.surfaceSubtle.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: t.borderSubtle.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.format_quote, color: t.textTertiary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          qa['a']!,
                          style: TextStyle(fontSize: 15, color: t.textSecondary, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
