import 'package:flutter/material.dart';
import '../../store/demo_store.dart';
import '../../models/domain.dart';

class CandidateOverviewDark extends StatelessWidget {
  const CandidateOverviewDark({super.key, required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    // Pull candidate from the store's portal candidate (the one selected in the demo)
    final candidate = store.candidatePortalCandidate;
    final name = candidate.name.split(' ').first;
    final apps = store.applicationsForCandidate(candidate);
    final requisition = store.applicationRequisitionFor(candidate);
    final jobTitle = requisition?.title ?? 'Facilities Engineer';
    final department = requisition?.department ?? 'Facilities';
    final location = requisition?.location ?? 'Cairo';
    final appliedDate = store.applicationDateFor(candidate);
    final appStage = candidate.stage;
    final profileCompletion = candidate.profileCompletion;

    // Derive interview count from stage
    final interviewCount = appStage == ApplicationStage.interview ? 1 : 0;
    final offerCount = (appStage == ApplicationStage.offer || appStage == ApplicationStage.hired) ? 1 : 0;

    // Status text for the banner
    final (statusText, bannerTitle, bannerSubtitle) = switch (appStage) {
      ApplicationStage.applied => ('Applied', 'Application submitted!', 'Your application has been received. We\'ll review it shortly.'),
      ApplicationStage.hrReview => ('Under review', 'You\'re one step closer', 'Your application is under review. We\'ll notify you once there\'s an update.'),
      ApplicationStage.shortlisted => ('Shortlisted', 'Great news!', 'You\'ve been shortlisted! We\'ll contact you to schedule an interview.'),
      ApplicationStage.interview => ('Interview', 'Interview scheduled', 'Your interview has been scheduled. Check the details below.'),
      ApplicationStage.offer => ('Offer received', 'Congratulations! 🎉', 'You\'ve received an offer. Review the details and respond.'),
      ApplicationStage.hired => ('Hired', 'Welcome aboard! 🎉', 'Congratulations! Your onboarding journey begins now.'),
      ApplicationStage.rejected => ('Closed', 'Application closed', 'Unfortunately, this application did not proceed. Keep exploring opportunities!'),
    };

    // Recommended jobs from published requisitions (exclude current one)
    final recommendedJobs = store.requisitions
        .where((r) => r.stage == RequisitionStage.published && r.id != requisition?.id)
        .take(3)
        .toList();

    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header Banner ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF0F766E), Color(0xFF1E3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, $name 👋',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Good to see you again! Let\'s continue your journey.',
                        style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.8)),
                      ),
                    ],
                  ),
                ),
                // Avatar area
                Row(
                  children: [
                    // Notification bell
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        children: [
                          const Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
                          if (apps.isNotEmpty)
                            Positioned(
                              right: 0, top: 0,
                              child: Container(
                                width: 8, height: 8,
                                decoration: const BoxDecoration(color: Color(0xFFEF4444), shape: BoxShape.circle),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Profile avatar
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFF6366F1),
                      child: Text(
                        candidate.name.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white.withValues(alpha: 0.7), size: 22),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Top Metric Cards ──
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth > 900;
              final cardWidth = isDesktop ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _MetricCard(
                    width: cardWidth,
                    icon: Icons.work_rounded,
                    iconBg: const Color(0xFF3B82F6),
                    title: 'My Applications',
                    value: '${apps.length}',
                    subtitle: 'Active',
                    actionLabel: 'View all →',
                  ),
                  _MetricCard(
                    width: cardWidth,
                    icon: Icons.calendar_month_rounded,
                    iconBg: const Color(0xFF8B5CF6),
                    title: 'Interviews',
                    value: '$interviewCount',
                    subtitle: interviewCount > 0 ? 'Upcoming' : 'None scheduled',
                    actionLabel: 'View schedule →',
                  ),
                  _MetricCard(
                    width: cardWidth,
                    icon: Icons.verified_rounded,
                    iconBg: const Color(0xFF10B981),
                    title: 'Offers',
                    value: '$offerCount',
                    subtitle: 'Received',
                    actionLabel: 'View offers →',
                  ),
                  _ProfileStrengthCard(
                    width: cardWidth,
                    completion: profileCompletion,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // ── Keep Going Banner ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF1E293B), Color(0xFF312E81)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Keep going!', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 14, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text(bannerTitle, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        bannerSubtitle,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        child: const Text('View application →'),
                      ),
                    ],
                  ),
                ),
                if (MediaQuery.sizeOf(context).width > 700) ...[
                  const SizedBox(width: 24),
                  // Illustration placeholder using stacked icons
                  SizedBox(
                    width: 140,
                    height: 110,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Person silhouettes
                        Positioned(
                          left: 10, bottom: 10,
                          child: Icon(Icons.person, size: 60, color: const Color(0xFF6366F1).withValues(alpha: 0.5)),
                        ),
                        Positioned(
                          right: 10, bottom: 5,
                          child: Icon(Icons.person, size: 50, color: const Color(0xFF0F766E).withValues(alpha: 0.6)),
                        ),
                        Positioned(
                          right: 5, top: 5,
                          child: Container(
                            width: 36, height: 36,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check, color: Colors.white, size: 22),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Bottom Grid: Active Application + Recommended ──
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth > 900;
              if (isDesktop) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _ActiveApplicationCard(
                          jobTitle: jobTitle,
                          department: department,
                          location: location,
                          stage: appStage,
                          appliedDate: appliedDate,
                          statusText: statusText,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: _RecommendedJobsCard(jobs: recommendedJobs),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  _ActiveApplicationCard(
                    jobTitle: jobTitle,
                    department: department,
                    location: location,
                    stage: appStage,
                    appliedDate: appliedDate,
                    statusText: statusText,
                  ),
                  const SizedBox(height: 16),
                  _RecommendedJobsCard(jobs: recommendedJobs),
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          // ── Upcoming Interviews ──
          _UpcomingInterviewsCard(
            jobTitle: jobTitle,
            hasInterview: appStage == ApplicationStage.interview || appStage == ApplicationStage.hrReview || appStage == ApplicationStage.shortlisted,
          ),
        ],
      ),
    );
  }
}

// ─── Metric Card ────────────────────────────────────────────────────────────

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.actionLabel,
  });
  final double width;
  final IconData icon;
  final Color iconBg;
  final String title, value, subtitle, actionLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconBg, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: const TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w600, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(value, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Color(0xFF0F172A), height: 1)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
          const SizedBox(height: 14),
          Text(actionLabel, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─── Profile Strength Card ──────────────────────────────────────────────────

class _ProfileStrengthCard extends StatelessWidget {
  const _ProfileStrengthCard({required this.width, required this.completion});
  final double width;
  final int completion;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Profile Strength', style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 14),
          Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: CircularProgressIndicator(
                      value: completion / 100,
                      strokeWidth: 5,
                      strokeCap: StrokeCap.round,
                      backgroundColor: const Color(0xFFE2E8F0),
                      color: const Color(0xFF6366F1),
                    ),
                  ),
                  Text('$completion%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                ],
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text('Complete your\nprofile', style: TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.3)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('Add missing info →', style: TextStyle(color: Color(0xFF0F172A), fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─── Active Application Card ────────────────────────────────────────────────

class _ActiveApplicationCard extends StatelessWidget {
  const _ActiveApplicationCard({
    required this.jobTitle,
    required this.department,
    required this.location,
    required this.stage,
    required this.appliedDate,
    required this.statusText,
  });
  final String jobTitle, department, location, statusText;
  final ApplicationStage stage;
  final DateTime? appliedDate;

  @override
  Widget build(BuildContext context) {
    final appliedStr = appliedDate != null
        ? '${appliedDate!.day} ${_monthName(appliedDate!.month)} ${appliedDate!.year}'
        : '2 Aug 2025';

    final reviewDate = appliedDate != null
        ? appliedDate!.add(const Duration(days: 1))
        : DateTime(2025, 8, 3);
    final reviewStr = '${reviewDate.day} ${_monthName(reviewDate.month)} ${reviewDate.year}';

    // Timeline step states
    final appliedDone = true; // Always done if they have an application
    final reviewDone = stage.index >= ApplicationStage.hrReview.index;
    final interviewDone = stage.index >= ApplicationStage.interview.index;
    final confirmedDone = stage.index >= ApplicationStage.offer.index;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Your Active Application', style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusColor(stage).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(statusText, style: TextStyle(color: _statusColor(stage), fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Job info
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFF0F766E), size: 22),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(jobTitle, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text('$department · $location · Full-time', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),
          // Timeline
          Row(
            children: [
              _TimelineStep(label: 'Application\nreceived', date: appliedStr, done: appliedDone, active: appliedDone, icon: Icons.check),
              _TimelineLine(done: reviewDone),
              _TimelineStep(label: 'Under\nreview', date: reviewDone ? reviewStr : 'Pending', done: reviewDone, active: reviewDone, icon: Icons.check),
              _TimelineLine(done: interviewDone),
              _TimelineStep(label: 'Interview\nscheduled', date: interviewDone ? 'Scheduled' : 'Pending', done: interviewDone, active: false, icon: Icons.calendar_today),
              _TimelineLine(done: confirmedDone),
              _TimelineStep(label: 'Interview\nconfirmed', date: confirmedDone ? 'Confirmed' : 'Pending', done: confirmedDone, active: false, icon: Icons.group),
            ],
          ),
          const SizedBox(height: 28),
          // Info box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('What happens next?', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(
                        _nextStepText(stage),
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      const Icon(Icons.mail_outline_rounded, color: Color(0xFF6366F1), size: 28),
                      Container(
                        width: 14, height: 14,
                        decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                        child: const Icon(Icons.check, color: Colors.white, size: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _nextStepText(ApplicationStage stage) => switch (stage) {
    ApplicationStage.applied || ApplicationStage.hrReview => 'Our team is reviewing your application. If shortlisted, we\'ll contact you to schedule an interview.',
    ApplicationStage.shortlisted => 'You\'ve been shortlisted! An interview will be scheduled soon.',
    ApplicationStage.interview => 'Your interview is coming up. Prepare well and check the details below.',
    ApplicationStage.offer => 'Review your offer letter and respond before the deadline.',
    ApplicationStage.hired => 'Welcome aboard! Check your onboarding checklist.',
    ApplicationStage.rejected => 'Keep exploring other opportunities. Your next role is out there!',
  };

  Color _statusColor(ApplicationStage stage) => switch (stage) {
    ApplicationStage.applied => const Color(0xFF3B82F6),
    ApplicationStage.hrReview => Colors.orange,
    ApplicationStage.shortlisted => const Color(0xFF8B5CF6),
    ApplicationStage.interview => const Color(0xFF6366F1),
    ApplicationStage.offer => const Color(0xFF10B981),
    ApplicationStage.hired => const Color(0xFF10B981),
    ApplicationStage.rejected => const Color(0xFFEF4444),
  };

  String _monthName(int m) => const ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m - 1];
}

// ─── Timeline Widgets ───────────────────────────────────────────────────────

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.label, required this.date, required this.done, required this.active, required this.icon});
  final String label, date;
  final bool done, active;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: done ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
            shape: BoxShape.circle,
          ),
          child: Icon(
            done ? Icons.check : icon,
            color: done ? Colors.white : const Color(0xFF94A3B8),
            size: 16,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: (done || active) ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
            fontSize: 11,
            fontWeight: done ? FontWeight.w600 : FontWeight.normal,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(date, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 10)),
      ],
    );
  }
}

class _TimelineLine extends StatelessWidget {
  const _TimelineLine({required this.done});
  final bool done;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 40, left: 4, right: 4),
        decoration: BoxDecoration(
          color: done ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}

// ─── Recommended Jobs Card ──────────────────────────────────────────────────

class _RecommendedJobsCard extends StatelessWidget {
  const _RecommendedJobsCard({required this.jobs});
  final List<Requisition> jobs;

  @override
  Widget build(BuildContext context) {
    // Fallback titles if not enough published requisitions
    final fallback = [
      ('Clinical Data Analyst', 'Research · Hybrid'),
      ('Healthcare Administrator', 'Operations · On-site'),
      ('Senior Quality Specialist', 'Quality & Safety · Hybrid'),
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recommended for you', style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
              Text('View all', style: TextStyle(color: const Color(0xFF64748B), fontSize: 12)),
            ],
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const Divider(height: 28, color: Color(0xFFF1F5F9)),
            _JobRow(
              title: i < jobs.length ? jobs[i].title : fallback[i].$1,
              meta: i < jobs.length ? '${jobs[i].department} · ${jobs[i].location}' : fallback[i].$2,
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Explore more jobs →', style: TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.title, required this.meta});
  final String title, meta;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.work_outline_rounded, color: Color(0xFF64748B), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 2),
              Text(meta, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
            ],
          ),
        ),
        const Icon(Icons.bookmark_border_rounded, color: Color(0xFFCBD5E1), size: 22),
      ],
    );
  }
}

// ─── Upcoming Interviews Card ───────────────────────────────────────────────

class _UpcomingInterviewsCard extends StatelessWidget {
  const _UpcomingInterviewsCard({required this.jobTitle, required this.hasInterview});
  final String jobTitle;
  final bool hasInterview;

  @override
  Widget build(BuildContext context) {
    final interviewDate = DateTime.now().add(const Duration(days: 4));
    final daysDiff = interviewDate.difference(DateTime.now()).inDays;
    final monthNames = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final dayNames = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.calendar_today_rounded, color: Color(0xFF6366F1), size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Text('Upcoming Interviews', style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              Text('View all →', style: TextStyle(color: const Color(0xFF64748B), fontSize: 12)),
            ],
          ),
          const SizedBox(height: 20),
          if (hasInterview)
            Row(
              children: [
                // Date block
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        monthNames[interviewDate.month - 1].toUpperCase(),
                        style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                      Text(
                        '${interviewDate.day}',
                        style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 22),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Interview details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$jobTitle Interview', style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Text('Technical Interview · 10:00 AM', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.videocam_rounded, size: 13, color: Color(0xFF3B82F6)),
                                SizedBox(width: 4),
                                Text('Microsoft Teams', style: TextStyle(color: Color(0xFF3B82F6), fontSize: 11, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Right side
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('In $daysDiff days', style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(
                      '${dayNames[interviewDate.weekday - 1]}, ${interviewDate.day} ${monthNames[interviewDate.month - 1]} ${interviewDate.year}',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('View details', style: TextStyle(fontSize: 12, color: Color(0xFF0F172A), fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            )
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text('No upcoming interviews scheduled', style: TextStyle(color: const Color(0xFF94A3B8), fontSize: 14)),
              ),
            ),
        ],
      ),
    );
  }
}
