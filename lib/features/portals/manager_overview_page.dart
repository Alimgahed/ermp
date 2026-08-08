import 'package:flutter/material.dart';

import '../../core/design_system/enterprise_components.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';
import '../shell/shell_navigation.dart';

class ManagerOverviewPage extends StatelessWidget {
  const ManagerOverviewPage({super.key, required this.store});

  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final activeReqs = store.requisitions
            .where((r) => r.stage != RequisitionStage.closed)
            .toList();
        final pipelineCount = store.candidates
            .where(
              (c) =>
                  c.stage != ApplicationStage.rejected &&
                  c.stage != ApplicationStage.hired,
            )
            .length;
        final interviewsCount = store.candidates
            .where((c) => c.stage == ApplicationStage.interview)
            .length;
        final offersCount = store.candidates
            .where((c) => c.stage == ApplicationStage.offer)
            .length;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EnterpriseHero(
                title: 'Good morning, Omar 👋',
                subtitle: "Here's what's happening with your hiring today.",
                trailing: Row(
                  children: [
                    _buildHeroStat('3', 'Interviews today'),
                    const SizedBox(width: 32),
                    _buildHeroStat('2', 'Requests awaiting your action'),
                    const SizedBox(width: 32),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.calendar_today_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                      label: const Text(
                        'View my calendar',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: EnterpriseKPICard(
                      title: 'My open requests',
                      value: activeReqs.length.toString(),
                      trend: '2',
                      trendUp: true,
                      icon: Icons.assignment_outlined,
                      onTap: () => const ShellNavigateNotification(
                        'requests',
                      ).dispatch(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: EnterpriseKPICard(
                      title: 'Candidates in pipeline',
                      value: pipelineCount.toString(),
                      trend: '11',
                      trendUp: true,
                      icon: Icons.people_outline,
                      onTap: () => const ShellNavigateNotification(
                        'candidates',
                      ).dispatch(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: EnterpriseKPICard(
                      title: 'Interviews this week',
                      value: interviewsCount.toString(),
                      trend: '3',
                      trendUp: true,
                      icon: Icons.calendar_month_outlined,
                      onTap: () => const ShellNavigateNotification(
                        'interviews',
                      ).dispatch(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: EnterpriseKPICard(
                      title: 'Offers in progress',
                      value: offersCount.toString(),
                      trend: '15',
                      trendUp: true,
                      icon: Icons.verified_user_outlined,
                      onTap: () => const ShellNavigateNotification(
                        'candidates',
                      ).dispatch(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 8,
                    child: Column(
                      children: [
                        EnterpriseSection(
                          title: 'My open requests',
                          action: TextButton(
                            onPressed: () => const ShellNavigateNotification(
                              'requests',
                            ).dispatch(context),
                            child: const Row(
                              children: [
                                Text(
                                  'View all requests',
                                  style: TextStyle(
                                    color: Color(0xff1D4ED8),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 12,
                                  color: Color(0xff1D4ED8),
                                ),
                              ],
                            ),
                          ),
                          child: _buildRequestsTable(activeReqs),
                        ),
                        const SizedBox(height: 24),
                        EnterpriseSection(
                          title: 'Pipeline overview',
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: _buildPipeline(store),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        EnterpriseSection(
                          title: "Today's schedule",
                          action: TextButton(
                            onPressed: () {},
                            child: const Text(
                              'View calendar',
                              style: TextStyle(
                                color: Color(0xff1D4ED8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          child: _buildSchedule(store),
                        ),
                        const SizedBox(height: 24),
                        EnterpriseSection(
                          title: 'Recent activity',
                          child: _buildActivity(store),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeroStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildRequestsTable(List<Requisition> reqs) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xffdce4e8))),
          ),
          child: const Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'REQUEST / ROLE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff667983),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'DEPARTMENT',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff667983),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'CANDIDATES',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff667983),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'STATUS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff667983),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'UPDATED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff667983),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              SizedBox(width: 24),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: reqs.take(5).length,
          itemBuilder: (context, index) {
            final r = reqs[index];
            return InkWell(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xfff3f6f8))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            size: 20,
                            color: Color(0xff455964),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff17252e),
                                ),
                              ),
                              Text(
                                r.id,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xff667983),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        r.department,
                        style: const TextStyle(color: Color(0xff455964)),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '12',
                        style: const TextStyle(color: Color(0xff455964)),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: EnterpriseStatusChip(
                          label: r.stage == RequisitionStage.published
                              ? 'In Progress'
                              : (r.stage == RequisitionStage.draft
                                    ? 'Draft'
                                    : 'Pending Approval'),
                          color: r.stage == RequisitionStage.published
                              ? const Color(0xff1D4ED8)
                              : (r.stage == RequisitionStage.draft
                                    ? const Color(0xff667983)
                                    : const Color(0xffF59E0B)),
                        ),
                      ),
                    ),
                    const Expanded(
                      flex: 1,
                      child: Text(
                        '2m ago',
                        style: TextStyle(color: Color(0xff667983)),
                      ),
                    ),
                    const Icon(Icons.more_horiz, color: Color(0xffbac8cf)),
                  ],
                ),
              ),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Showing 1 to 5 of ${reqs.length} requests',
                style: const TextStyle(color: Color(0xff667983), fontSize: 13),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.chevron_left, size: 20),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xff1D4ED8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '1',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '2',
                    style: TextStyle(color: Color(0xff667983), fontSize: 13),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    '3',
                    style: TextStyle(color: Color(0xff667983), fontSize: 13),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.chevron_right, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPipeline(DemoStore store) {
    final screeningCount = store.candidates
        .where(
          (c) =>
              c.stage == ApplicationStage.applied ||
              c.stage == ApplicationStage.hrReview,
        )
        .length;
    final interviewCount = store.candidates
        .where((c) => c.stage == ApplicationStage.interview)
        .length;
    final offerCount = store.candidates
        .where((c) => c.stage == ApplicationStage.offer)
        .length;
    final hiredCount = store.candidates
        .where((c) => c.stage == ApplicationStage.hired)
        .length;

    return Row(
      children: [
        _buildPipelineStage(
          'Screening',
          screeningCount.toString(),
          const Color(0xff1D4ED8),
        ),
        const SizedBox(width: 8),
        _buildPipelineStage(
          'Interview',
          interviewCount.toString(),
          const Color(0xffF59E0B),
        ),
        const SizedBox(width: 8),
        _buildPipelineStage(
          'Offer',
          offerCount.toString(),
          const Color(0xff8B5CF6),
        ),
        const SizedBox(width: 8),
        _buildPipelineStage(
          'Hired',
          hiredCount.toString(),
          const Color(0xff10B981),
        ),
      ],
    );
  }

  Widget _buildPipelineStage(String title, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              count,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSchedule(DemoStore store) {
    final upcomingInterviews = store.candidates
        .where((c) => c.stage == ApplicationStage.interview)
        .take(3)
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          if (upcomingInterviews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'No interviews scheduled for today.',
                  style: TextStyle(color: Color(0xff667983)),
                ),
              ),
            )
          else ...[
            for (var i = 0; i < upcomingInterviews.length; i++) ...[
              if (i > 0) const SizedBox(height: 24),
              _buildScheduleItem(
                'TBD', // In a real app this would be scheduled time
                'Interview',
                upcomingInterviews[i].department,
                upcomingInterviews[i].name,
              ),
            ],
            if (store.managerUpcomingInterviews >
                upcomingInterviews.length) ...[
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(Icons.add, size: 16, color: Color(0xff1D4ED8)),
                  const SizedBox(width: 8),
                  Text(
                    '${store.managerUpcomingInterviews - upcomingInterviews.length} more interviews today',
                    style: const TextStyle(
                      color: Color(0xff1D4ED8),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildActivity(DemoStore store) {
    final activities = store.activityTimeline.take(4).toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          if (activities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'No recent activity.',
                  style: TextStyle(color: Color(0xff667983)),
                ),
              ),
            )
          else
            for (var i = 0; i < activities.length; i++) ...[
              if (i > 0) const SizedBox(height: 24),
              _buildActivityItem(
                Icons.history,
                const Color(0xff10B981),
                activities[i].action,
                activities[i].actor,
                '${DateTime.now().difference(activities[i].time).inMinutes}m ago',
              ),
            ],
        ],
      ),
    );
  }

  Widget _buildScheduleItem(
    String time,
    String type,
    String role,
    String person,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 60,
          child: Text(
            time,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: Color(0xff17252e),
            ),
          ),
        ),
        Container(
          width: 2,
          height: 40,
          color: const Color(0xff1D4ED8),
          margin: const EdgeInsets.symmetric(horizontal: 16),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                type,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Color(0xff17252e),
                ),
              ),
              Text(
                role,
                style: const TextStyle(fontSize: 12, color: Color(0xff667983)),
              ),
              Text(
                person,
                style: const TextStyle(fontSize: 12, color: Color(0xff667983)),
              ),
            ],
          ),
        ),
        Image.asset('assets/images/teams_logo.png', width: 100, height: 100),
      ],
    );
  }

  Widget _buildActivityItem(
    IconData icon,
    Color color,
    String title,
    String subtitle,
    String time,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xff17252e),
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Color(0xff667983)),
              ),
            ],
          ),
        ),
        Text(
          time,
          style: const TextStyle(fontSize: 11, color: Color(0xff667983)),
        ),
      ],
    );
  }
}
