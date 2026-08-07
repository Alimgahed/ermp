// ignore_for_file: use_null_aware_elements, curly_braces_in_flow_control_structures, unused_element, unused_element_parameter, unused_element, unused_field, unused_local_variable, unused_import, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';
import '../shell/shell_navigation.dart';
import 'portal_pages.dart' show PortalPage, ScorecardDialog;
import 'requisition_builder/requisition_workspace.dart';

Color _enterpriseStatusColor(BuildContext context, Color requested) {
  if (requested == Brand.danger) return context.tokens.danger;
  if (requested == Brand.warning || requested == Brand.gold) {
    return context.tokens.warning;
  }
  if (requested == Brand.success) return context.tokens.success;
  if (requested == Brand.blue || requested == Brand.teal) {
    return context.tokens.info;
  }
  return requested;
}


class EnterprisePageContext extends StatelessWidget {
  const EnterprisePageContext({
    super.key,
    required this.eyebrow,
    required this.path,
    required this.title,
    required this.subtitle,
    this.primaryAction,
    this.primaryLabel,
  });
  final String eyebrow, path, title, subtitle;
  final VoidCallback? primaryAction;
  final String? primaryLabel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        enterpriseTx(context, path),
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  enterpriseTx(context, eyebrow).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.1,
                    color: Brand.teal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  enterpriseTx(context, title),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  enterpriseTx(context, subtitle),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (primaryAction != null && primaryLabel != null) ...[
            const SizedBox(width: 16),
            FilledButton.icon(
              onPressed: primaryAction,
              icon: const Icon(Icons.add),
              label: Text(enterpriseTx(context, primaryLabel!)),
            ),
          ],
        ],
      ),
      const SizedBox(height: 18),
    ],
  );
}

class EnterprisePanel extends StatelessWidget {
  const EnterprisePanel({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.action,
    this.padding = const EdgeInsets.all(20),
  });
  final Widget child;
  final String? title, subtitle;
  final Widget? action;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 24,
          offset: const Offset(0, 8),
        )
      ],
    ),
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        enterpriseTx(context, title!),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          enterpriseTx(context, subtitle!),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (action != null) action!,
              ],
            ),
          if (title != null) const SizedBox(height: 18),
          child,
        ],
      ),
    ),
  );
}

class EnterpriseMetric extends StatelessWidget {
  const EnterpriseMetric({
    super.key,
    required this.label,
    required this.value,
    required this.delta,
    required this.icon,
    required this.color,
    this.description,
  });
  final String label, value, delta;
  final IconData icon;
  final Color color;
  final String? description;
  @override
  Widget build(BuildContext context) {
    final resolvedColor = _enterpriseStatusColor(context, color);
    return EnterprisePanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: resolvedColor.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(icon, color: resolvedColor, size: 19),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_outward,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            enterpriseTx(context, label),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            enterpriseTx(context, delta),
            style: TextStyle(
              fontSize: 12,
              color: resolvedColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: 3),
            Text(
              enterpriseTx(context, description!),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class WorkspaceCommandBar extends StatelessWidget {
  const WorkspaceCommandBar({
    super.key,
    required this.count,
    required this.onSearch,
    this.trailing,
    this.placeholder = 'Search records',
  });
  final String count, placeholder;
  final ValueChanged<String> onSearch;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: Theme.of(context).dividerColor),
      borderRadius: BorderRadius.circular(8),
    ),
    child: LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxWidth < 1050;
        final search = TextField(
          onChanged: onSearch,
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search),
            hintText: enterpriseTx(context, placeholder),
          ),
        );
        final actions = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(enterpriseTx(context, 'Filters')),
                    content: SizedBox(
                      width: 400,
                      child: Text(enterpriseTx(context, 'Filter configuration will go here.')),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(enterpriseTx(context, 'Close')),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.filter_list_outlined, size: 18),
              label: Text(enterpriseTx(context, 'Filters')),
            ),
            OutlinedButton.icon(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(enterpriseTx(context, 'Views')),
                    content: SizedBox(
                      width: 400,
                      child: Text(enterpriseTx(context, 'Saved views will be listed here.')),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(enterpriseTx(context, 'Close')),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.bookmark_border, size: 18),
              label: Text(enterpriseTx(context, 'Views')),
            ),
            OutlinedButton.icon(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(enterpriseTx(context, 'Columns')),
                    content: SizedBox(
                      width: 400,
                      child: Text(enterpriseTx(context, 'Column visibility toggles will go here.')),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(enterpriseTx(context, 'Close')),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.view_column_outlined, size: 18),
              label: Text(enterpriseTx(context, 'Columns')),
            ),
            if (trailing != null) trailing!,
          ],
        );
        return compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    enterpriseTx(context, count),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  search,
                  const SizedBox(height: 10),
                  actions,
                ],
              )
            : Row(
                children: [
                  SizedBox(
                    width: 180,
                    child: Text(
                      enterpriseTx(context, count),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: search),
                  const SizedBox(width: 12),
                  actions,
                ],
              );
      },
    ),
  );
}

class EnterpriseHrDashboard extends StatefulWidget {
  const EnterpriseHrDashboard({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseHrDashboard> createState() => _EnterpriseHrDashboardState();
}

class _EnterpriseHrDashboardState extends State<EnterpriseHrDashboard> {
  final _worklistKey = GlobalKey();
  final _searchController = TextEditingController();
  final Set<String> _snoozedTaskIds = <String>{};
  Set<_OverviewExtraFilter> _extraFilters = <_OverviewExtraFilter>{};

  _OverviewScope _scope = _OverviewScope.allRecruitment;
  _OverviewQueueTab _queueTab = _OverviewQueueTab.priority;
  _OverviewSort _sort = _OverviewSort.urgency;
  _OverviewKpi? _selectedKpi;
  String _savedView = 'All active recruitment';
  String _period = 'Last 30 days';
  String _department = 'All departments';
  String _recruiter = 'All recruiters';
  String _query = '';
  bool _showFunnelTable = false;
  bool _isRefreshing = false;
  String? _refreshError;
  DateTime _refreshedAt = DateTime.now();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _visibleTasks(context);
    final slaEntries = _slaEntries(context);
    final candidates = widget.store.candidates;
    final awaitingReview = candidates
        .where(
          (candidate) =>
              candidate.stage == ApplicationStage.applied ||
              candidate.stage == ApplicationStage.hrReview,
        )
        .length;
    final interviewsToday = candidates
        .where((candidate) => candidate.stage == ApplicationStage.interview)
        .length;
    final slaRisk = widget.store.sla
        .where((item) => item.state != SlaState.healthy)
        .length;
    final offersPending = candidates
        .where((candidate) => candidate.stage == ApplicationStage.offer)
        .length;
    final kpis = <_OverviewKpiData>[
      _OverviewKpiData(
        id: _OverviewKpi.pendingApprovals,
        value: widget.store.pendingApprovals,
        label: _overviewText(context, 'Requests waiting', 'طلبات بانتظار الإعداد'),
        detail: _overviewText(
          context,
          'Needs configuration',
          'بحاجة لإعدادات',
        ),
        severity: _OverviewSeverity.attention,
        icon: Icons.assignment_late_outlined,
      ),
      _OverviewKpiData(
        id: _OverviewKpi.awaitingReview,
        value: awaitingReview,
        label: _overviewText(context, 'Candidates waiting', 'مرشحون بانتظار المراجعة'),
        detail: _overviewText(
          context,
          'HR screening queue',
          'قائمة فحص الموارد البشرية',
        ),
        severity: _OverviewSeverity.attention,
        icon: Icons.fact_check_outlined,
        trend: '-4%',
        trendUp: false,
      ),
      _OverviewKpiData(
        id: _OverviewKpi.openRequisitions,
        value: offersPending,
        label: _overviewText(context, 'Offers pending', 'عروض قيد الانتظار'),
        detail: _overviewText(
          context,
          'Ready for sending',
          'جاهزة للإرسال',
        ),
        severity: _OverviewSeverity.info,
        icon: Icons.handshake_outlined,
      ),
      _OverviewKpiData(
        id: _OverviewKpi.interviewsToday,
        value: interviewsToday,
        label: _overviewText(context, 'Interviews today', 'مقابلات اليوم'),
        detail: _overviewText(
          context,
          'Panels and assessments',
          'اللجان والتقييمات',
        ),
        severity: _OverviewSeverity.info,
        icon: Icons.event_available_outlined,
        trend: '+2',
        trendUp: true,
      ),
      _OverviewKpiData(
        id: _OverviewKpi.slaRisk,
        value: slaRisk,
        label: _overviewText(context, 'SLA risk', 'مخاطر SLA'),
        detail: _overviewText(
          context,
          'Requires action today',
          'تتطلب إجراء اليوم',
        ),
        severity: _OverviewSeverity.critical,
        icon: Icons.timer_outlined,
        trend: '+1',
        trendUp: false,
      ),
    ];

    if (widget.store.requisitions.isEmpty && widget.store.candidates.isEmpty) {
      return _OverviewNoDataState(onRefresh: () => _refresh(context));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _OverviewHeader(
          attentionCount: tasks.length,
          onCreateRequisition: _createRequisition,
          onOpenQueue: () => _openCompleteWorkQueue(context),
        ),
        _OverviewCommandBar(
          savedView: _savedView,
          period: _period,
          department: _department,
          recruiter: _recruiter,
          scope: _scope,
          searchController: _searchController,
          extraFilterCount: _extraFilters.length,
          isRefreshing: _isRefreshing,
          refreshedAt: _refreshedAt,
          onSavedViewChanged: (value) => setState(() => _savedView = value),
          onPeriodChanged: (value) => setState(() => _period = value),
          onDepartmentChanged: (value) => setState(() => _department = value),
          onRecruiterChanged: (value) => setState(() => _recruiter = value),
          onScopeChanged: (value) => setState(() => _scope = value),
          onQueryChanged: (value) => setState(() => _query = value),
          onMoreFilters: () => _showMoreFilters(context),
          onResetFilters: _extraFilters.isEmpty
              ? null
              : () => setState(() => _extraFilters = <_OverviewExtraFilter>{}),
          onRefresh: () => _refresh(context),
        ),
        if (_refreshError != null) ...[
          const SizedBox(height: 12),
          StateNotice(
            title: _overviewText(
              context,
              'Snapshot needs attention',
              'تحتاج اللقطة إلى متابعة',
            ),
            message: _refreshError!,
            action: TextButton(
              onPressed: () => _refresh(context),
              child: Text(_overviewText(context, 'Try again', 'حاول مرة أخرى')),
            ),
          ),
        ],
        if (_isRefreshing) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(minHeight: 2),
        ],
        const SizedBox(height: 24),
        
        // 2 & 3. Today's Focus & Critical Actions (Insights Feed)
        _InsightsFeed(store: widget.store),
        const SizedBox(height: 24),

        // 4. Interactive KPIs
        _OverviewKpiStrip(
          items: kpis,
          selected: _selectedKpi,
          onSelected: (value) => _selectKpi(context, value),
        ),
        const SizedBox(height: 24),
        
        // 5 & 6. My Interviews & My Tasks
        LayoutBuilder(
          builder: (context, box) {
            final split = box.maxWidth >= 760;
            final worklist = KeyedSubtree(
              key: _worklistKey,
              child: _OverviewWorklistPanel(
                tasks: tasks,
                tab: _queueTab,
                sort: _sort,
                selectedKpi: _selectedKpi,
                onTabChanged: (value) => setState(() => _queueTab = value),
                onSortChanged: (value) => setState(() => _sort = value),
                onOpenTask: (task) => _showTaskDialog(context, task),
                onSnoozeTask: (task) => _snoozeTask(context, task),
              ),
            );
            final agenda = _OverviewAgendaPanel(
              entries: _agendaEntries(context),
              onOpenCalendar: () => _openCalendar(context),
              onOpenEntry: (entry) => _showAgendaDialog(context, entry),
            );
            return split
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 8, child: worklist),
                      const SizedBox(width: 16),
                      Expanded(flex: 4, child: agenda),
                    ],
                  )
                : Column(
                    children: [worklist, const SizedBox(height: 16), agenda],
                  );
          },
        ),
        const SizedBox(height: 24),

        // 7. Recent Activity Feed
        const _RecentActivityFeed(),
        const SizedBox(height: 24),

        // 8. Operational Analytics (Pipeline + SLA)
        LayoutBuilder(
          builder: (context, box) {
            final split = box.maxWidth >= 760;
            final funnel = _OverviewFunnelPanel(
              showTable: _showFunnelTable,
              onToggleTable: () =>
                  setState(() => _showFunnelTable = !_showFunnelTable),
            );
            final sla = _OverviewSlaWatchlistPanel(
              entries: slaEntries,
              onOpenEntry: (entry) => _showSlaDialog(context, entry),
            );
            return split
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 8, child: funnel),
                      const SizedBox(width: 16),
                      Expanded(flex: 4, child: sla),
                    ],
                  )
                : Column(children: [funnel, const SizedBox(height: 16), sla]);
          },
        ),
        const SizedBox(height: 16),
        _OverviewDataDisclosure(refreshedAt: _refreshedAt),
      ],
    );
  }

  void _createRequisition() => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => RequisitionWorkspace(store: widget.store),
    ),
  );

  void _openCompleteWorkQueue(BuildContext context) {
    setState(() {
      _scope = _OverviewScope.allRecruitment;
      _queueTab = _OverviewQueueTab.all;
      _selectedKpi = null;
      _query = '';
      _searchController.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _worklistKey.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : EnterpriseMotion.standard,
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _selectKpi(BuildContext context, _OverviewKpi value) {
    String? targetPage;
    switch (value) {
      case _OverviewKpi.openRequisitions:
        targetPage = 'requisitions';
        break;
      case _OverviewKpi.awaitingReview:
        targetPage = 'candidates';
        break;
      case _OverviewKpi.pendingApprovals:
        targetPage = 'workflow';
        break;
      case _OverviewKpi.interviewsToday:
        targetPage = 'interviews';
        break;
      case _OverviewKpi.slaRisk:
        // For SLA risk, keep the filtering behavior on the overview page.
        break;
    }

    if (targetPage != null) {
      ShellNavigateNotification(targetPage).dispatch(context);
    } else {
      setState(() => _selectedKpi = _selectedKpi == value ? null : value);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _worklistKey.currentContext;
        if (target == null) return;
        Scrollable.ensureVisible(
          target,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : EnterpriseMotion.fast,
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  Future<void> _refresh(BuildContext context) async {
    if (_isRefreshing) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final successMessage = _overviewText(
      context,
      'Operational snapshot refreshed · DEMO / MOCK',
      'تم تحديث اللقطة التشغيلية · تجريبي',
    );
    final errorMessage = _overviewText(
      context,
      'The operational snapshot could not be refreshed. No data was changed.',
      'تعذر تحديث اللقطة التشغيلية. لم يتم تغيير أي بيانات.',
    );
    setState(() {
      _isRefreshing = true;
      _refreshError = null;
    });
    try {
      await Future<void>.delayed(
        reduceMotion ? Duration.zero : EnterpriseMotion.standard,
      );
      if (!mounted) return;
      setState(() {
        _refreshedAt = DateTime.now();
        _isRefreshing = false;
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text(successMessage, style: const TextStyle(color: Colors.white)),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isRefreshing = false;
        _refreshError = errorMessage;
      });
    }
  }

  Future<void> _showMoreFilters(BuildContext context) async {
    final result = await showDialog<Set<_OverviewExtraFilter>>(
      context: context,
      builder: (_) => _OverviewFilterDialog(initial: _extraFilters),
    );
    if (result != null && mounted) setState(() => _extraFilters = result);
  }

  void _snoozeTask(BuildContext context, _OverviewTask task) {
    setState(() => _snoozedTaskIds.add(task.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _overviewText(
            context,
            '${task.title} is snoozed for this demo session.',
            'تم تأجيل ${task.title} لهذه الجلسة التجريبية.',
          ),
          style: const TextStyle(color: Colors.white),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: context.tokens.info,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _showTaskDialog(BuildContext context, _OverviewTask task) =>
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(task.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.context),
              const SizedBox(height: 12),
              _OverviewDialogFact(
                label: _overviewText(context, 'Stage', 'المرحلة'),
                value: task.stage,
              ),
              _OverviewDialogFact(
                label: _overviewText(context, 'Owner', 'المسؤول'),
                value: task.owner,
              ),
              _OverviewDialogFact(
                label: _overviewText(context, 'Due / SLA', 'الاستحقاق / SLA'),
                value: task.due,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(_overviewText(context, 'Close', 'إغلاق')),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _openTaskDestination(context, task);
              },
              child: Text(task.action),
            ),
          ],
        ),
      );

  void _openTaskDestination(BuildContext context, _OverviewTask task) {
    switch (task.destination) {
      case _OverviewTaskDestination.interviews:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EnterpriseInterviewsWorkspace(store: widget.store),
          ),
        );
      case _OverviewTaskDestination.requisitions:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (routeContext) => Scaffold(
              appBar: AppBar(
                title: Text(
                  _overviewText(routeContext, 'Requisitions', 'طلبات التوظيف'),
                ),
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: PortalPage(store: widget.store, page: 'requisitions'),
              ),
            ),
          ),
        );
      case _OverviewTaskDestination.offers:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _overviewText(
                context,
                'Offer workspace is available from Offers & onboarding · DEMO / MOCK',
                'مساحة العروض متاحة من العروض وبدء العمل · تجريبي',
              ),
            ),
          ),
        );
    }
  }

  void _openCalendar(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => EnterpriseInterviewsWorkspace(store: widget.store),
    ),
  );

  Future<void> _showAgendaDialog(
    BuildContext context,
    _OverviewAgendaEntry entry,
  ) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('${entry.time} · ${entry.candidate}'),
      content: Text(
        '${entry.role}\n${entry.category} · ${entry.mode}\n${entry.confirmation}\n${entry.readiness} · ${entry.manager}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(_overviewText(context, 'Close', 'إغلاق')),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            _openCalendar(context);
          },
          child: Text(_overviewText(context, 'Open calendar', 'فتح التقويم')),
        ),
      ],
    ),
  );

  Future<void> _showSlaDialog(BuildContext context, _OverviewSlaEntry entry) =>
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(entry.stage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (entry.subject.isNotEmpty)
                _OverviewDialogFact(
                  label: _overviewText(
                    context,
                    'Related work',
                    'العمل المرتبط',
                  ),
                  value: entry.subject,
                ),
              _OverviewDialogFact(
                label: _overviewText(context, 'Items', 'العناصر'),
                value: _overviewCount(context, entry.count),
              ),
              _OverviewDialogFact(
                label: _overviewText(context, 'Target', 'الهدف'),
                value: entry.target,
              ),
              _OverviewDialogFact(
                label: _overviewText(context, 'Remaining', 'المتبقي'),
                value: entry.remaining,
              ),
              _OverviewDialogFact(
                label: _overviewText(context, 'Owner', 'المسؤول'),
                value: entry.owner,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(_overviewText(context, 'Close', 'إغلاق')),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _openCompleteWorkQueue(context);
              },
              child: Text(_overviewText(context, 'Open queue', 'فتح القائمة')),
            ),
          ],
        ),
      );

  List<_OverviewTask> _visibleTasks(BuildContext context) {
    var values = _buildTasks(context)
        .where((task) => !_snoozedTaskIds.contains(task.id))
        .toList(growable: false);
    if (_scope == _OverviewScope.myWorkload) {
      values = values.where((task) => task.mine).toList(growable: false);
    }
    if (_queueTab == _OverviewQueueTab.priority) {
      values = values
          .where((task) => task.severity != _OverviewSeverity.info)
          .toList(growable: false);
    }
    if (_selectedKpi != null) {
      values = values
          .where((task) => task.kpi == _selectedKpi)
          .toList(growable: false);
    }
    if (_extraFilters.contains(_OverviewExtraFilter.overdueOnly)) {
      values = values
          .where((task) => task.severity == _OverviewSeverity.critical)
          .toList(growable: false);
    }
    if (_extraFilters.contains(_OverviewExtraFilter.interviewsOnly)) {
      values = values
          .where(
            (task) => task.destination == _OverviewTaskDestination.interviews,
          )
          .toList(growable: false);
    }
    if (_extraFilters.contains(_OverviewExtraFilter.highImpact)) {
      values = values
          .where((task) => task.severity != _OverviewSeverity.info)
          .toList(growable: false);
    }
    final needle = _query.trim().toLowerCase();
    if (needle.isNotEmpty) {
      values = values
          .where(
            (task) =>
                '${task.title} ${task.context} ${task.stage} ${task.owner}'
                    .toLowerCase()
                    .contains(needle),
          )
          .toList(growable: false);
    }
    final sorted = values.toList(growable: false);
    sorted.sort(
      (a, b) => switch (_sort) {
        _OverviewSort.urgency => b.severity.index.compareTo(a.severity.index),
        _OverviewSort.due => a.dueSort.compareTo(b.dueSort),
        _OverviewSort.owner => a.owner.compareTo(b.owner),
      },
    );
    return sorted;
  }

  List<_OverviewTask> _buildTasks(BuildContext context) {
    final interviewCandidate = _candidateFor(ApplicationStage.interview);
    final reviewCandidate = _candidateFor(ApplicationStage.hrReview);
    final offerCandidate = _candidateFor(ApplicationStage.offer);
    final requisition = widget.store.requisitions.isEmpty
        ? null
        : widget.store.requisitions.first;
    return [
      _OverviewTask(
        id: 'feedback',
        kpi: _OverviewKpi.slaRisk,
        severity: _OverviewSeverity.critical,
        title: _overviewText(
          context,
          'Submit panel feedback',
          'إرسال تقييم اللجنة',
        ),
        context:
            '${interviewCandidate?.name ?? 'Omar Farouk'} · ${interviewCandidate?.department ?? _overviewText(context, 'Clinical Data Analyst', 'محلل بيانات سريرية')}',
        stage: _overviewText(context, 'Interview feedback', 'تقييم المقابلة'),
        owner: 'Dr. Karim Nassar',
        due: _overviewText(context, '2h overdue', 'متأخر ساعتين'),
        action: _overviewText(context, 'Open scorecard', 'فتح بطاقة التقييم'),
        destination: _OverviewTaskDestination.interviews,
        dueSort: 0,
        mine: true,
      ),
      _OverviewTask(
        id: 'approval',
        kpi: _OverviewKpi.pendingApprovals,
        severity: _OverviewSeverity.attention,
        title: _overviewText(
          context,
          'Approve high-budget requisition',
          'اعتماد طلب بميزانية مرتفعة',
        ),
        context:
            '${requisition?.title ?? _overviewText(context, 'Senior Oncology Nurse', 'ممرضة أورام أولى')} · ${requisition?.id ?? 'REQ-57357-104'}',
        stage: _overviewText(context, 'Finance approval', 'اعتماد المالية'),
        owner: _overviewText(context, 'Mona Adel', 'منى عادل'),
        due: _overviewText(context, 'Due today', 'مستحق اليوم'),
        action: _overviewText(context, 'Review approval', 'مراجعة الاعتماد'),
        destination: _OverviewTaskDestination.requisitions,
        dueSort: 1,
        mine: true,
      ),
      _OverviewTask(
        id: 'review',
        kpi: _OverviewKpi.awaitingReview,
        severity: _OverviewSeverity.attention,
        title: _overviewText(
          context,
          'Complete HR screening',
          'استكمال فحص الموارد البشرية',
        ),
        context:
            '${reviewCandidate?.name ?? _overviewText(context, 'Rania Mostafa', 'رانيا مصطفى')} · ${reviewCandidate?.department ?? _overviewText(context, 'Nursing', 'التمريض')}',
        stage: _overviewText(context, 'HR review', 'مراجعة الموارد البشرية'),
        owner: _overviewText(context, 'Sarah Mostafa', 'سارة مصطفى'),
        due: _overviewText(context, '6h remaining', 'متبقي 6 ساعات'),
        action: _overviewText(context, 'Review candidate', 'مراجعة المرشح'),
        destination: _OverviewTaskDestination.interviews,
        dueSort: 2,
        mine: true,
      ),
      _OverviewTask(
        id: 'offer',
        kpi: _OverviewKpi.openRequisitions,
        severity: _OverviewSeverity.info,
        title: _overviewText(
          context,
          'Follow up offer response',
          'متابعة الرد على العرض',
        ),
        context:
            '${offerCandidate?.name ?? _overviewText(context, 'Mariam Hassan', 'مريم حسن')} · ${offerCandidate?.department ?? _overviewText(context, 'Clinical services', 'الخدمات السريرية')}',
        stage: _overviewText(context, 'Offer response', 'الرد على العرض'),
        owner: _overviewText(context, 'Sarah Mostafa', 'سارة مصطفى'),
        due: _overviewText(context, '3d remaining', 'متبقي 3 أيام'),
        action: _overviewText(context, 'Open offer', 'فتح العرض'),
        destination: _OverviewTaskDestination.offers,
        dueSort: 3,
        mine: false,
      ),
      _OverviewTask(
        id: 'screening',
        kpi: _OverviewKpi.awaitingReview,
        severity: _OverviewSeverity.attention,
        title: _overviewText(
          context,
          'Review background check',
          'مراجعة الفحص الأمني',
        ),
        context: _overviewText(
          context,
          'Ahmed Ali · IT Department',
          'أحمد علي · قسم تكنولوجيا المعلومات',
        ),
        stage: _overviewText(context, 'Background Check', 'الفحص الأمني'),
        owner: _overviewText(context, 'Mona Adel', 'منى عادل'),
        due: _overviewText(context, '1d overdue', 'متأخر يوم'),
        action: _overviewText(context, 'Review document', 'مراجعة المستند'),
        destination: _OverviewTaskDestination.interviews,
        dueSort: 1,
        mine: true,
      ),
      _OverviewTask(
        id: 'interview_prep',
        kpi: _OverviewKpi.interviewsToday,
        severity: _OverviewSeverity.info,
        title: _overviewText(
          context,
          'Finalize interview questions',
          'الانتهاء من أسئلة المقابلة',
        ),
        context: _overviewText(
          context,
          'Nursing Staff · General Ward',
          'طاقم التمريض · الجناح العام',
        ),
        stage: _overviewText(context, 'Preparation', 'تحضير'),
        owner: _overviewText(context, 'Sarah Mostafa', 'سارة مصطفى'),
        due: _overviewText(context, '4h remaining', 'متبقي 4 ساعات'),
        action: _overviewText(context, 'Edit questions', 'تعديل الأسئلة'),
        destination: _OverviewTaskDestination.requisitions,
        dueSort: 2,
        mine: true,
      ),
    ];
  }

  Candidate? _candidateFor(ApplicationStage stage) {
    for (final candidate in widget.store.candidates) {
      if (candidate.stage == stage) return candidate;
    }
    return null;
  }

  List<_OverviewAgendaEntry> _agendaEntries(BuildContext context) => [
    _OverviewAgendaEntry(
      time: '10:00',
      candidate:
          _candidateFor(ApplicationStage.interview)?.name ?? 'Omar Farouk',
      role: _overviewText(
        context,
        'Clinical Data Analyst',
        'محلل بيانات سريرية',
      ),
      category: _overviewText(context, 'Live interview', 'مقابلة مباشرة'),
      mode: 'Microsoft Teams',
      confirmation: _overviewText(
        context,
        'Candidate confirmed',
        'تم تأكيد المرشح',
      ),
      readiness: _overviewText(context, 'Panel 3/3 ready', 'اللجنة 3/3 جاهزة'),
      manager: 'Dr. Karim Nassar',
      severity: _OverviewSeverity.info,
    ),
    _OverviewAgendaEntry(
      time: '13:30',
      candidate: _overviewText(context, 'Mariam Hassan', 'مريم حسن'),
      role: _overviewText(context, 'Senior Oncology Nurse', 'ممرضة أورام أولى'),
      category: _overviewText(context, 'Panel interview', 'مقابلة لجنة'),
      mode: _overviewText(context, 'Onsite', 'حضوري'),
      confirmation: _overviewText(context, 'Reminder sent', 'تم إرسال التذكير'),
      readiness: _overviewText(context, 'Panel 2/3 ready', 'اللجنة 2/3 جاهزة'),
      manager: _overviewText(context, 'Dr. Hala Fathy', 'د. هالة فتحي'),
      severity: _OverviewSeverity.attention,
    ),
    _OverviewAgendaEntry(
      time: '15:00',
      candidate: _overviewText(context, 'Nour Adel', 'نور عادل'),
      role: _overviewText(context, 'Clinical Pharmacist', 'صيدلي سريري'),
      category: _overviewText(context, 'Clinical assessment', 'تقييم سريري'),
      mode: _overviewText(context, 'Online assessment', 'تقييم عبر الإنترنت'),
      confirmation: _overviewText(
        context,
        'Awaiting completion',
        'بانتظار الإكمال',
      ),
      readiness: _overviewText(
        context,
        'HR monitoring',
        'تحت متابعة الموارد البشرية',
      ),
      manager: _overviewText(context, 'Dr. Salma Youssef', 'د. سلمى يوسف'),
      severity: _OverviewSeverity.attention,
    ),
  ];

  List<_OverviewSlaEntry> _slaEntries(BuildContext context) {
    final values = widget.store.sla
        .map((item) {
          final pieces = item.label.split(' · ');
          final stage = pieces.first;
          final subject = pieces.length > 1 ? pieces.last : '';
          final target = stage.startsWith('Feedback')
              ? '24h'
              : stage.startsWith('Offer')
              ? '120h'
              : stage.startsWith('Interview')
              ? '72h'
              : '24h';
          final owner = stage.startsWith('Feedback')
              ? 'Dr. Karim Nassar'
              : stage.startsWith('Offer')
              ? _overviewText(context, 'Sarah Mostafa', 'سارة مصطفى')
              : _overviewText(
                  context,
                  'HR Operations',
                  'عمليات الموارد البشرية',
                );
          return _OverviewSlaEntry(
            stage: _overviewText(context, stage, _slaArabic(stage)),
            subject: subject,
            count: 1,
            target: target,
            remaining: item.remainingHours < 0
                ? _overviewText(
                    context,
                    '${item.remainingHours.abs()}h overdue',
                    'متأخر ${item.remainingHours.abs()}س',
                  )
                : _overviewText(
                    context,
                    '${item.remainingHours}h remaining',
                    'متبقي ${item.remainingHours}س',
                  ),
            owner: owner,
            severity: _severityFromSla(item.state),
            sortValue: item.remainingHours,
          );
        })
        .toList(growable: false);
    values.sort((a, b) => a.sortValue.compareTo(b.sortValue));
    return values;
  }

  String _slaArabic(String label) => switch (label) {
    'HR review' => 'مراجعة الموارد البشرية',
    'Feedback' => 'التقييم',
    'Offer acceptance' => 'قبول العرض',
    _ => label,
  };
}

class _OverviewHeader extends StatelessWidget {
  const _OverviewHeader({
    required this.attentionCount,
    required this.onCreateRequisition,
    required this.onOpenQueue,
  });

  final int attentionCount;
  final VoidCallback onCreateRequisition;
  final VoidCallback onOpenQueue;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 720;
      final heading = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              _overviewText(
                context,
                'Welcome to 57357 Talent Operations',
                'مرحباً بك في عمليات التوظيف لـ 57357',
              ),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _overviewText(
              context,
              '$attentionCount work items need a decision or follow-up today.',
              '$attentionCount عناصر عمل تحتاج قرارًا أو متابعة اليوم.',
            ),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      );
      final actions = Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          FilledButton.icon(
            onPressed: onOpenQueue,
            icon: const Icon(Icons.checklist_rounded, size: 20, color: Color(0xFF0A2540)),
            label: Text(
              _overviewText(
                context,
                'Open Work Queue',
                'فتح قائمة العمل',
              ),
              style: const TextStyle(color: Color(0xFF0A2540), fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          OutlinedButton.icon(
            onPressed: onCreateRequisition,
            icon: const Icon(Icons.add_rounded, size: 20, color: Colors.white),
            label: Text(
              _overviewText(context, 'Create Requisition', 'إنشاء طلب توظيف'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white70),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      );
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFF0A2540), Color(0xFF1E4E79)], // Trust Blue
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0A2540).withValues(alpha: 0.3),
              blurRadius: 30,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [heading, const SizedBox(height: 24), actions],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: heading),
                  const SizedBox(width: 24),
                  actions,
                ],
              ),
      );
    },
  );
}

class _OverviewCommandBar extends StatelessWidget {
  const _OverviewCommandBar({
    required this.savedView,
    required this.period,
    required this.department,
    required this.recruiter,
    required this.scope,
    required this.searchController,
    required this.extraFilterCount,
    required this.isRefreshing,
    required this.refreshedAt,
    required this.onSavedViewChanged,
    required this.onPeriodChanged,
    required this.onDepartmentChanged,
    required this.onRecruiterChanged,
    required this.onScopeChanged,
    required this.onQueryChanged,
    required this.onMoreFilters,
    required this.onResetFilters,
    required this.onRefresh,
  });

  final String savedView;
  final String period;
  final String department;
  final String recruiter;
  final _OverviewScope scope;
  final TextEditingController searchController;
  final int extraFilterCount;
  final bool isRefreshing;
  final DateTime refreshedAt;
  final ValueChanged<String> onSavedViewChanged;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String> onDepartmentChanged;
  final ValueChanged<String> onRecruiterChanged;
  final ValueChanged<_OverviewScope> onScopeChanged;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onMoreFilters;
  final VoidCallback? onResetFilters;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          PopupMenuButton<String>(
            tooltip: 'Change saved view',
            onSelected: onSavedViewChanged,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All active recruitment', child: Text('All active recruitment')),
              const PopupMenuItem(value: 'My urgent work', child: Text('My urgent work')),
              const PopupMenuItem(value: 'Interview readiness', child: Text('Interview readiness')),
            ],
            child: _SmartFilterChip(
              label: savedView,
              icon: Icons.bookmark_outline,
              isActive: true,
              onTap: null,
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: 'Change period',
            onSelected: onPeriodChanged,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'Last 7 days', child: Text('Last 7 days')),
              const PopupMenuItem(value: 'Last 30 days', child: Text('Last 30 days')),
              const PopupMenuItem(value: 'This quarter', child: Text('This quarter')),
            ],
            child: _SmartFilterChip(
              label: period,
              icon: Icons.calendar_today_outlined,
              isActive: period != 'Last 30 days',
              onTap: null,
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: 'Change department',
            onSelected: onDepartmentChanged,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All departments', child: Text('All departments')),
              const PopupMenuItem(value: 'Clinical Services', child: Text('Clinical Services')),
              const PopupMenuItem(value: 'Nursing', child: Text('Nursing')),
              const PopupMenuItem(value: 'Technology', child: Text('Technology')),
            ],
            child: _SmartFilterChip(
              label: department,
              icon: Icons.business_outlined,
              isActive: department != 'All departments',
              onTap: null,
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: 'Change recruiter',
            onSelected: onRecruiterChanged,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All recruiters', child: Text('All recruiters')),
              const PopupMenuItem(value: 'Sarah Mostafa', child: Text('Sarah Mostafa')),
              const PopupMenuItem(value: 'Mona Adel', child: Text('Mona Adel')),
              const PopupMenuItem(value: 'Ahmed Nour', child: Text('Ahmed Nour')),
            ],
            child: _SmartFilterChip(
              label: recruiter,
              icon: Icons.person_outline,
              isActive: recruiter != 'All recruiters',
              onTap: null,
            ),
          ),
          const SizedBox(width: 8),
          _SmartFilterChip(
            label: 'Filters',
            icon: Icons.tune_rounded,
            isActive: extraFilterCount > 0,
            badgeCount: extraFilterCount > 0 ? extraFilterCount : null,
            onTap: onMoreFilters,
          ),
        ],
      ),
    );
  }
}

class _SmartFilterChip extends StatelessWidget {
  const _SmartFilterChip({
    required this.label,
    required this.icon,
    required this.isActive,
    this.onTap,
    this.badgeCount,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback? onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? Colors.blue.withValues(alpha: 0.1) : Colors.white,
            border: Border.all(color: isActive ? Colors.blue.shade200 : Colors.grey.shade300),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: isActive ? Colors.blue.shade700 : Colors.blueGrey.shade500),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? Colors.blue.shade700 : Colors.blueGrey.shade700,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              if (badgeCount != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade600,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badgeCount.toString(),
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewKpiStrip extends StatelessWidget {
  const _OverviewKpiStrip({
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<_OverviewKpiData> items;
  final _OverviewKpi? selected;
  final ValueChanged<_OverviewKpi> onSelected;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: _overviewText(
      context,
      'Recruitment operational indicators',
      'مؤشرات عمليات التوظيف',
    ),
    child: Row(
      children: [
        for (var index = 0; index < items.length; index++) ...[
          Expanded(
            child: _OverviewKpiCell(
              item: items[index],
              selected: selected == items[index].id,
              onTap: () => onSelected(items[index].id),
            ),
          ),
          if (index < items.length - 1) const SizedBox(width: 16),
        ]
      ],
    ),
  );
}

class _OverviewKpiCell extends StatefulWidget {
  const _OverviewKpiCell({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _OverviewKpiData item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_OverviewKpiCell> createState() => _OverviewKpiCellState();
}

class _OverviewKpiCellState extends State<_OverviewKpiCell> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    final color = widget.item.severity == _OverviewSeverity.critical 
        ? Colors.red.shade400 
        : widget.item.severity == _OverviewSeverity.attention 
        ? Colors.orange.shade400 
        : const Color(0xFF0A2540); // Trust Blue
    
    return Semantics(
      button: true,
      selected: widget.selected,
      label: '${widget.item.label}: ${_overviewCount(context, widget.item.value)}. ${widget.item.detail}',
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.identity()..translate(0.0, _hovered ? -4.0 : 0.0),
          decoration: BoxDecoration(
            color: widget.selected ? color.withValues(alpha: 0.05) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.selected ? color.withValues(alpha: 0.5) : Colors.white,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hovered ? 0.08 : 0.04),
                blurRadius: _hovered ? 24 : 12,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(widget.item.icon, size: 24, color: color),
                        ),
                        const Spacer(),
                        if (widget.selected)
                          Icon(Icons.check_circle_rounded, size: 20, color: color),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _overviewCount(context, widget.item.value),
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0A2540),
                            height: 1.0,
                            letterSpacing: -1,
                          ),
                        ),
                        if (widget.item.trend != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: (widget.item.trendUp ? Colors.green : Colors.red).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  widget.item.trendUp ? Icons.trending_up : Icons.trending_down,
                                  size: 14,
                                  color: widget.item.trendUp ? Colors.green.shade700 : Colors.red.shade700,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  widget.item.trend!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: widget.item.trendUp ? Colors.green.shade700 : Colors.red.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.item.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blueGrey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.item.detail,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey.shade300,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OverviewWorklistPanel extends StatelessWidget {
  const _OverviewWorklistPanel({
    required this.tasks,
    required this.tab,
    required this.sort,
    required this.selectedKpi,
    required this.onTabChanged,
    required this.onSortChanged,
    required this.onOpenTask,
    required this.onSnoozeTask,
  });

  final List<_OverviewTask> tasks;
  final _OverviewQueueTab tab;
  final _OverviewSort sort;
  final _OverviewKpi? selectedKpi;
  final ValueChanged<_OverviewQueueTab> onTabChanged;
  final ValueChanged<_OverviewSort> onSortChanged;
  final ValueChanged<_OverviewTask> onOpenTask;
  final ValueChanged<_OverviewTask> onSnoozeTask;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: _overviewText(
      context,
      'Priority worklist',
      'قائمة العمل ذات الأولوية',
    ),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          )
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        _overviewText(
                          context,
                          'Priority worklist',
                          'قائمة العمل ذات الأولوية',
                        ),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _worklistSubtitle(context),
                      style: TextStyle(
                        fontSize: 13,
                        color: context.tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_OverviewSort>(
                tooltip: _overviewText(
                  context,
                  'Sort worklist',
                  'ترتيب قائمة العمل',
                ),
                onSelected: onSortChanged,
                itemBuilder: (context) => [
                  _sortMenuItem(
                    context,
                    _OverviewSort.urgency,
                    'Urgency',
                    'الأولوية',
                  ),
                  _sortMenuItem(
                    context,
                    _OverviewSort.due,
                    'Due time',
                    'وقت الاستحقاق',
                  ),
                  _sortMenuItem(
                    context,
                    _OverviewSort.owner,
                    'Owner',
                    'المسؤول',
                  ),
                ],
                icon: const Icon(Icons.sort_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<_OverviewQueueTab>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _OverviewQueueTab.priority,
                    label: Text(_overviewText(context, 'Priority', 'الأولوية')),
                  ),
                  ButtonSegment(
                    value: _OverviewQueueTab.all,
                    label: Text(
                      _overviewText(context, 'All tasks', 'كل المهام'),
                    ),
                  ),
                ],
                selected: {tab},
                onSelectionChanged: (values) => onTabChanged(values.first),
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  minimumSize: WidgetStatePropertyAll(Size(0, 36)),
                ),
              ),
              if (selectedKpi != null)
                _OverviewInlinePill(
                  label: _overviewText(
                    context,
                    'KPI filter active',
                    'فلتر المؤشر نشط',
                  ),
                  severity: _OverviewSeverity.info,
                ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              final compact = box.maxWidth < 680;
              if (tasks.isEmpty) {
                return EmptyState(
                  title: _overviewText(
                    context,
                    'No matching work items',
                    'لا توجد عناصر عمل مطابقة',
                  ),
                  message: _overviewText(
                    context,
                    'Adjust the current scope, search, or filters to restore the queue.',
                    'عدّل النطاق أو البحث أو الفلاتر الحالية لإظهار القائمة.',
                  ),
                );
              }
              return Column(
                children: [
                  if (!compact) _OverviewWorklistLabels(),
                  for (final task in tasks)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _OverviewTaskRow(
                        task: task,
                        compact: compact,
                        onOpen: () => onOpenTask(task),
                        onSnooze: () => onSnoozeTask(task),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );

  String _worklistSubtitle(BuildContext context) => _overviewText(
    context,
    '${tasks.length} actionable items · sorted by ${_sortLabel(context)}',
    '${tasks.length} عناصر قابلة للتنفيذ · مرتبة حسب ${_sortLabel(context)}',
  );

  String _sortLabel(BuildContext context) => switch (sort) {
    _OverviewSort.urgency => _overviewText(context, 'urgency', 'الأولوية'),
    _OverviewSort.due => _overviewText(context, 'due time', 'وقت الاستحقاق'),
    _OverviewSort.owner => _overviewText(context, 'owner', 'المسؤول'),
  };

  CheckedPopupMenuItem<_OverviewSort> _sortMenuItem(
    BuildContext context,
    _OverviewSort value,
    String english,
    String arabic,
  ) => CheckedPopupMenuItem<_OverviewSort>(
    value: value,
    checked: sort == value,
    child: Text(_overviewText(context, english, arabic)),
  );
}

class _OverviewWorklistLabels extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 12, end: 10, bottom: 7),
    child: Row(
      children: [
        SizedBox(
          width: 92,
          child: _overviewColumnLabel(context, 'PRIORITY', 'الأولوية'),
        ),
        Expanded(
          flex: 4,
          child: _overviewColumnLabel(context, 'TASK', 'المهمة'),
        ),
        Expanded(
          flex: 3,
          child: _overviewColumnLabel(context, 'CONTEXT', 'السياق'),
        ),
        Expanded(
          flex: 2,
          child: _overviewColumnLabel(context, 'DUE / SLA', 'الاستحقاق / SLA'),
        ),
        const SizedBox(width: 36),
      ],
    ),
  );
}

class _OverviewTaskRow extends StatefulWidget {
  const _OverviewTaskRow({
    required this.task,
    required this.compact,
    required this.onOpen,
    required this.onSnooze,
  });

  final _OverviewTask task;
  final bool compact;
  final VoidCallback onOpen;
  final VoidCallback onSnooze;

  @override
  State<_OverviewTaskRow> createState() => _OverviewTaskRowState();
}

class _OverviewTaskRowState extends State<_OverviewTaskRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.task.severity == _OverviewSeverity.critical 
        ? Colors.red 
        : widget.task.severity == _OverviewSeverity.attention 
        ? Colors.orange 
        : Colors.blue;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _hovered ? Colors.blueGrey.shade50 : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _hovered ? Colors.blueGrey.shade200 : Colors.grey.shade200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: color.withValues(alpha: 0.1),
              child: Icon(Icons.assignment, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.task.title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0A2540)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.task.due,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(widget.task.context, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.blueGrey.shade600), overflow: TextOverflow.ellipsis),
                      ),
                      Text(' · ', style: TextStyle(color: Colors.blueGrey.shade300)),
                      Flexible(
                        child: Text(widget.task.stage, style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade500), overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  if (_hovered) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        FilledButton(
                          onPressed: widget.onOpen,
                          style: FilledButton.styleFrom(
                            backgroundColor: color,
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('Review Action'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: widget.onSnooze,
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: const Text('Snooze'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewAgendaPanel extends StatelessWidget {
  const _OverviewAgendaPanel({
    required this.entries,
    required this.onOpenCalendar,
    required this.onOpenEntry,
  });

  final List<_OverviewAgendaEntry> entries;
  final VoidCallback onOpenCalendar;
  final ValueChanged<_OverviewAgendaEntry> onOpenEntry;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: _overviewText(context, 'Today agenda', 'جدول اليوم'),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          )
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _overviewText(context, 'Today', 'اليوم'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0A2540)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${entries.length} scheduled · GMT+3',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.blueGrey.shade400),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: onOpenCalendar,
                icon: const Icon(Icons.calendar_month, size: 18),
                label: Text(_overviewText(context, 'Open Calendar', 'التقويم')),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.blueGrey.shade50,
                  foregroundColor: const Color(0xFF0A2540),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _WeekDaysStrip(),
          const SizedBox(height: 24),
          for (int i = 0; i < entries.length; i++)
            _OverviewAgendaRow(
              entry: entries[i],
              onOpen: () => onOpenEntry(entries[i]),
              isLast: i == entries.length - 1,
            ),
        ],
      ),
    ),
  );
}

class _WeekDaysStrip extends StatelessWidget {
  const _WeekDaysStrip();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _DayCircle('Sun', '14', false),
        _DayCircle('Mon', '15', false),
        _DayCircle('Tue', '16', false),
        _DayCircle('Wed', '17', true),
        _DayCircle('Thu', '18', false),
      ],
    );
  }
}

class _DayCircle extends StatelessWidget {
  const _DayCircle(this.day, this.date, this.isActive);
  final String day;
  final String date;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(day, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isActive ? Colors.blue.shade700 : Colors.blueGrey.shade300)),
        const SizedBox(height: 8),
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? Colors.blue.shade600 : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Text(
            date,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: isActive ? Colors.white : const Color(0xFF0A2540)),
          ),
        ),
      ],
    );
  }
}

class _OverviewAgendaRow extends StatefulWidget {
  const _OverviewAgendaRow({required this.entry, required this.onOpen, required this.isLast});
  final _OverviewAgendaEntry entry;
  final VoidCallback onOpen;
  final bool isLast;

  @override
  State<_OverviewAgendaRow> createState() => _OverviewAgendaRowState();
}

class _OverviewAgendaRowState extends State<_OverviewAgendaRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.entry.severity == _OverviewSeverity.critical 
        ? Colors.red 
        : widget.entry.severity == _OverviewSeverity.attention 
        ? Colors.orange 
        : Colors.blue;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 56,
            child: Column(
              children: [
                Text(
                  widget.entry.time,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0A2540)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
              if (!widget.isLast) Expanded(child: Container(width: 2, color: Colors.grey.shade200)),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: MouseRegion(
                onEnter: (_) => setState(() => _hovered = true),
                onExit: (_) => setState(() => _hovered = false),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _hovered ? color.withValues(alpha: 0.08) : color.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _hovered ? color.withValues(alpha: 0.2) : Colors.transparent),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.entry.candidate,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0A2540)),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.videocam_outlined, size: 14, color: color),
                                const SizedBox(width: 4),
                                Text(widget.entry.mode, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.entry.role,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.blueGrey.shade600),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.blueGrey.shade100,
                            child: Icon(Icons.person, size: 16, color: Colors.blueGrey.shade400),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Interviewer Panel',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.blueGrey.shade400),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_hovered)
                            FilledButton.icon(
                              onPressed: widget.onOpen,
                              icon: const Icon(Icons.bolt, size: 14),
                              label: const Text('Join / Manage'),
                              style: FilledButton.styleFrom(
                                backgroundColor: color,
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                              ),
                            )
                          else
                            Text(
                              widget.entry.confirmation,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.blueGrey.shade400),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _OverviewFunnelPanel extends StatelessWidget {
  const _OverviewFunnelPanel({
    required this.showTable,
    required this.onToggleTable,
  });

  final bool showTable;
  final VoidCallback onToggleTable;

  @override
  Widget build(BuildContext context) {
    final entries = <_OverviewFunnelEntry>[
      _OverviewFunnelEntry(
        'Applied',
        'تم التقديم',
        468,
        '—',
        '—',
        '0.6d',
        _OverviewSeverity.info,
      ),
      _OverviewFunnelEntry(
        'HR review',
        'مراجعة الموارد البشرية',
        304,
        '65%',
        '+4 pp',
        '1.8d',
        _OverviewSeverity.info,
      ),
      _OverviewFunnelEntry(
        'Interview',
        'مقابلة',
        142,
        '47%',
        '−3 pp',
        '4.2d',
        _OverviewSeverity.attention,
      ),
      _OverviewFunnelEntry(
        'Offer',
        'عرض',
        38,
        '27%',
        '−8 pp',
        '2.1d',
        _OverviewSeverity.attention,
      ),
      _OverviewFunnelEntry(
        'Hired',
        'تم التعيين',
        28,
        '74%',
        '+6 pp',
        '1.1d',
        _OverviewSeverity.healthy,
      ),
    ];
    return Semantics(
      container: true,
      label: _overviewText(context, 'Funnel and conversion', 'المسار والتحويل'),
      child: EnterprisePanel(
        padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          _overviewText(
                            context,
                            'Funnel & conversion',
                            'المسار والتحويل',
                          ),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _overviewText(
                          context,
                          'Last 30 days · stage-to-stage conversion',
                          'آخر 30 يومًا · التحويل بين المراحل',
                        ),
                        style: TextStyle(
                          fontSize: 13,
                          color: context.tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: onToggleTable,
                  icon: Icon(
                    showTable
                        ? Icons.bar_chart_outlined
                        : Icons.table_rows_outlined,
                    size: 17,
                  ),
                  label: Text(
                    _overviewText(
                      context,
                      showTable ? 'Chart' : 'Table',
                      showTable ? 'رسم' : 'جدول',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (showTable)
              _OverviewFunnelTable(entries: entries)
            else
              _OverviewFunnelVisual(entries: entries),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.tokens.warning.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(EnterpriseRadius.control),
                border: Border.all(
                  color: context.tokens.warning.withValues(alpha: .24),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.insights_outlined,
                    size: 18,
                    color: context.tokens.warning,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _overviewText(
                        context,
                        'Biggest drop-off: Interview → Offer (27%). Review panel capacity before increasing sourcing spend.',
                        'أكبر تراجع: من المقابلة إلى العرض (27٪). راجع سعة اللجان قبل زيادة الاستقطاب.',
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        color: context.tokens.textPrimary,
                      ),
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
}

class _OverviewFunnelVisual extends StatelessWidget {
  const _OverviewFunnelVisual({required this.entries});
  final List<_OverviewFunnelEntry> entries;

  @override
  Widget build(BuildContext context) => Semantics(
    label: _overviewText(
      context,
      'Funnel chart. Applied 468, HR review 304, Interview 142, Offer 38, Hired 28.',
      'مخطط المسار. تم التقديم 468، مراجعة الموارد البشرية 304، مقابلة 142، عرض 38، تم التعيين 28.',
    ),
    child: Column(
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _OverviewFunnelVisualRow(
              entry: entry,
              max: entries.first.count,
            ),
          ),
      ],
    ),
  );
}

class _OverviewFunnelVisualRow extends StatelessWidget {
  const _OverviewFunnelVisualRow({required this.entry, required this.max});
  final _OverviewFunnelEntry entry;
  final int max;

  @override
  Widget build(BuildContext context) {
    final color = _overviewSeverityColor(context, entry.severity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 86,
              child: Text(
                entry.label(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: entry.count / max,
                  minHeight: 12,
                  color: color,
                  backgroundColor: context.tokens.surfaceStrong,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 34,
              child: Text(
                _overviewCount(context, entry.count),
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 94, top: 3),
          child: Text(
            _overviewText(
              context,
              'Conversion ${entry.conversion} · ${entry.comparison} vs prior period · median ${entry.medianDuration}',
              'التحويل ${entry.conversion} · ${entry.comparison} مقارنة بالفترة السابقة · الوسيط ${entry.medianDuration}',
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: context.tokens.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _OverviewFunnelTable extends StatelessWidget {
  const _OverviewFunnelTable({required this.entries});
  final List<_OverviewFunnelEntry> entries;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final entry in entries)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: context.tokens.borderSubtle),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  entry.label(context),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _OverviewTableDatum(
                label: _overviewText(context, 'Count', 'العدد'),
                value: _overviewCount(context, entry.count),
              ),
              _OverviewTableDatum(
                label: _overviewText(context, 'Conversion', 'التحويل'),
                value: entry.conversion,
              ),
              _OverviewTableDatum(
                label: _overviewText(context, 'Change', 'التغير'),
                value: entry.comparison,
              ),
              _OverviewTableDatum(
                label: _overviewText(context, 'Median', 'الوسيط'),
                value: entry.medianDuration,
              ),
            ],
          ),
        ),
    ],
  );
}

class _OverviewSlaWatchlistPanel extends StatelessWidget {
  const _OverviewSlaWatchlistPanel({
    required this.entries,
    required this.onOpenEntry,
  });
  final List<_OverviewSlaEntry> entries;
  final ValueChanged<_OverviewSlaEntry> onOpenEntry;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: _overviewText(context, 'SLA watchlist', 'قائمة مراقبة SLA'),
    child: EnterprisePanel(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        _overviewText(
                          context,
                          'SLA watchlist',
                          'قائمة مراقبة SLA',
                        ),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _overviewText(
                        context,
                        'Overdue items first',
                        'العناصر المتأخرة أولًا',
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        color: context.tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: entries.isEmpty
                    ? null
                    : () => onOpenEntry(entries.first),
                child: Text(
                  _overviewText(context, 'Open queue', 'فتح القائمة'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (entries.isEmpty)
            EmptyState(
              title: _overviewText(
                context,
                'No SLA risks',
                'لا توجد مخاطر SLA',
              ),
              message: _overviewText(
                context,
                'All tracked stages are within their service targets.',
                'كل المراحل المتابعة ضمن أهداف الخدمة.',
              ),
            )
          else
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _OverviewSlaRow(
                  entry: entry,
                  onOpen: () => onOpenEntry(entry),
                ),
              ),
        ],
      ),
    ),
  );
}

class _OverviewSlaRow extends StatelessWidget {
  const _OverviewSlaRow({required this.entry, required this.onOpen});
  final _OverviewSlaEntry entry;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final color = _overviewSeverityColor(context, entry.severity);
    return Semantics(
      button: true,
      label:
          '${entry.stage}. ${_overviewSeverityLabel(context, entry.severity)}. ${entry.count} ${_overviewText(context, 'items', 'عناصر')}. ${entry.target}. ${entry.remaining}. ${entry.owner}',
      child: Material(
        color: context.tokens.surfaceSubtle,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(EnterpriseRadius.control),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.stage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _OverviewInlinePill(
                      label: _overviewSeverityLabel(context, entry.severity),
                      severity: entry.severity,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (entry.subject.isNotEmpty) ...[
                  Text(
                    entry.subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.tokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  '${_overviewCount(context, entry.count)} ${_overviewText(context, 'item', 'عنصر')} · ${_overviewText(context, 'target', 'الهدف')} ${entry.target}',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.tokens.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  entry.remaining,
                  style: TextStyle(
                    fontSize: 13,
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  entry.owner,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OverviewDataDisclosure extends StatelessWidget {
  const _OverviewDataDisclosure({required this.refreshedAt});
  final DateTime refreshedAt;

  @override
  Widget build(BuildContext context) => Semantics(
    label: _overviewText(
      context,
      'Demo data disclosure',
      'إفصاح بيانات تجريبية',
    ),
    child: Row(
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 15,
          color: context.tokens.textTertiary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            _overviewText(
              context,
              'Operational snapshot uses in-memory demonstration data. No external systems are contacted. ${_overviewRefreshLabel(context, refreshedAt)}.',
              'تستخدم اللقطة التشغيلية بيانات تجريبية داخل الذاكرة. لا يتم الاتصال بأي أنظمة خارجية. ${_overviewRefreshLabel(context, refreshedAt)}.',
            ),
            style: TextStyle(fontSize: 12, color: context.tokens.textTertiary),
          ),
        ),
      ],
    ),
  );
}

class _OverviewFilterDialog extends StatefulWidget {
  const _OverviewFilterDialog({required this.initial});
  final Set<_OverviewExtraFilter> initial;

  @override
  State<_OverviewFilterDialog> createState() => _OverviewFilterDialogState();
}

class _OverviewFilterDialogState extends State<_OverviewFilterDialog> {
  late Set<_OverviewExtraFilter> selected = {...widget.initial};

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(_overviewText(context, 'More filters', 'فلاتر إضافية')),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: _OverviewExtraFilter.values
          .map(
            (filter) => CheckboxListTile(
              value: selected.contains(filter),
              onChanged: (value) => setState(() {
                if (value ?? false)
                  selected.add(filter);
                else
                  selected.remove(filter);
              }),
              title: Text(_extraFilterLabel(context, filter)),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),
          )
          .toList(growable: false),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, <_OverviewExtraFilter>{}),
        child: Text(_overviewText(context, 'Reset', 'إعادة ضبط')),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(_overviewText(context, 'Cancel', 'إلغاء')),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, selected),
        child: Text(_overviewText(context, 'Apply filters', 'تطبيق الفلاتر')),
      ),
    ],
  );
}

class _OverviewInlinePill extends StatelessWidget {
  const _OverviewInlinePill({required this.label, required this.severity});
  final String label;
  final _OverviewSeverity severity;

  @override
  Widget build(BuildContext context) {
    final color = _overviewSeverityColor(context, severity);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(7, 4, 7, 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: .24)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _OverviewMiniTag extends StatelessWidget {
  const _OverviewMiniTag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(6, 3, 6, 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700),
    ),
  );
}

class _OverviewMetaText extends StatelessWidget {
  const _OverviewMetaText({
    required this.icon,
    required this.value,
    this.color,
  });
  final IconData icon;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 220),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color ?? context.tokens.textTertiary),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: color ?? context.tokens.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}

class _OverviewTableDatum extends StatelessWidget {
  const _OverviewTableDatum({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: context.tokens.textTertiary),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _OverviewDialogFact extends StatelessWidget {
  const _OverviewDialogFact({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: context.tokens.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _OverviewNoDataState extends StatelessWidget {
  const _OverviewNoDataState({required this.onRefresh});
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => EnterprisePanel(
    child: Column(
      children: [
        EmptyState(
          title: _overviewText(
            context,
            'No recruitment data is available',
            'لا تتوفر بيانات توظيف',
          ),
          message: _overviewText(
            context,
            'Refresh the demonstration scenario to restore the operational snapshot.',
            'حدّث السيناريو التجريبي لاستعادة اللقطة التشغيلية.',
          ),
        ),
        FilledButton.icon(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(
            _overviewText(context, 'Refresh snapshot', 'تحديث اللقطة'),
          ),
        ),
      ],
    ),
  );
}

enum _OverviewScope { myWorkload, allRecruitment }

enum _OverviewQueueTab { priority, all }

enum _OverviewSort { urgency, due, owner }

enum _OverviewKpi {
  openRequisitions,
  awaitingReview,
  pendingApprovals,
  interviewsToday,
  slaRisk,
}

enum _OverviewSeverity { info, healthy, attention, critical }

enum _OverviewTaskDestination { interviews, requisitions, offers }

enum _OverviewExtraFilter { overdueOnly, interviewsOnly, highImpact }

class _OverviewKpiData {
  const _OverviewKpiData({
    required this.id,
    required this.value,
    required this.label,
    required this.detail,
    required this.severity,
    required this.icon,
    this.trend,
    this.trendUp = true,
  });
  final _OverviewKpi id;
  final int value;
  final String label;
  final String detail;
  final _OverviewSeverity severity;
  final IconData icon;
  final String? trend;
  final bool trendUp;
}

class _OverviewTask {
  const _OverviewTask({
    required this.id,
    required this.kpi,
    required this.severity,
    required this.title,
    required this.context,
    required this.stage,
    required this.owner,
    required this.due,
    required this.action,
    required this.destination,
    required this.dueSort,
    required this.mine,
  });
  final String id;
  final _OverviewKpi kpi;
  final _OverviewSeverity severity;
  final String title;
  final String context;
  final String stage;
  final String owner;
  final String due;
  final String action;
  final _OverviewTaskDestination destination;
  final int dueSort;
  final bool mine;
}

class _OverviewAgendaEntry {
  const _OverviewAgendaEntry({
    required this.time,
    required this.candidate,
    required this.role,
    required this.category,
    required this.mode,
    required this.confirmation,
    required this.readiness,
    required this.manager,
    required this.severity,
  });
  final String time;
  final String candidate;
  final String role;
  final String category;
  final String mode;
  final String confirmation;
  final String readiness;
  final String manager;
  final _OverviewSeverity severity;
}

class _OverviewFunnelEntry {
  const _OverviewFunnelEntry(
    this.english,
    this.arabic,
    this.count,
    this.conversion,
    this.comparison,
    this.medianDuration,
    this.severity,
  );
  final String english;
  final String arabic;
  final int count;
  final String conversion;
  final String comparison;
  final String medianDuration;
  final _OverviewSeverity severity;
  String label(BuildContext context) => _overviewText(context, english, arabic);
}

class _OverviewSlaEntry {
  const _OverviewSlaEntry({
    required this.stage,
    required this.subject,
    required this.count,
    required this.target,
    required this.remaining,
    required this.owner,
    required this.severity,
    required this.sortValue,
  });
  final String stage;
  final String subject;
  final int count;
  final String target;
  final String remaining;
  final String owner;
  final _OverviewSeverity severity;
  final int sortValue;
}

String _overviewText(BuildContext context, String english, String arabic) =>
    tx(context, english, arabic);

String _overviewCount(BuildContext context, int value) =>
    MaterialLocalizations.of(context).formatDecimal(value);

String _overviewRefreshLabel(BuildContext context, DateTime refreshedAt) {
  final time = MaterialLocalizations.of(
    context,
  ).formatTimeOfDay(TimeOfDay.fromDateTime(refreshedAt));
  return _overviewText(context, 'Refreshed $time', 'تم التحديث في $time');
}

Color _overviewSeverityColor(
  BuildContext context,
  _OverviewSeverity severity,
) => switch (severity) {
  _OverviewSeverity.info => context.tokens.info,
  _OverviewSeverity.healthy => context.tokens.success,
  _OverviewSeverity.attention => context.tokens.warning,
  _OverviewSeverity.critical => context.tokens.danger,
};

_OverviewSeverity _severityFromSla(SlaState state) => switch (state) {
  SlaState.healthy => _OverviewSeverity.healthy,
  SlaState.attention => _OverviewSeverity.attention,
  SlaState.critical || SlaState.overdue => _OverviewSeverity.critical,
};

String _overviewSeverityLabel(
  BuildContext context,
  _OverviewSeverity severity,
) => switch (severity) {
  _OverviewSeverity.info => _overviewText(
    context,
    'In progress',
    'قيد التنفيذ',
  ),
  _OverviewSeverity.healthy => _overviewText(context, 'On track', 'ضمن المسار'),
  _OverviewSeverity.attention => _overviewText(
    context,
    'At risk',
    'معرّض للخطر',
  ),
  _OverviewSeverity.critical => _overviewText(context, 'Overdue', 'متأخر'),
};

String _extraFilterLabel(BuildContext context, _OverviewExtraFilter filter) =>
    switch (filter) {
      _OverviewExtraFilter.overdueOnly => _overviewText(
        context,
        'Overdue items only',
        'العناصر المتأخرة فقط',
      ),
      _OverviewExtraFilter.interviewsOnly => _overviewText(
        context,
        'Interview tasks only',
        'مهام المقابلات فقط',
      ),
      _OverviewExtraFilter.highImpact => _overviewText(
        context,
        'High-impact roles',
        'الأدوار عالية التأثير',
      ),
    };

Widget _overviewColumnLabel(
  BuildContext context,
  String english,
  String arabic,
) => Text(
  _overviewText(context, english, arabic),
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: TextStyle(
    fontSize: 11,
    color: context.tokens.textTertiary,
    fontWeight: FontWeight.w800,
    letterSpacing: Directionality.of(context) == TextDirection.rtl ? 0 : .55,
  ),
);

class _LegacyEnterpriseHrDashboard extends StatelessWidget {
  const _LegacyEnterpriseHrDashboard({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) {
    final metrics = [
      EnterpriseMetric(
        label: 'Open positions',
        value: '${store.publishedRequisitions}',
        delta: '+2 vs prior period',
        icon: Icons.work_outline,
        color: Brand.blue,
        description: 'Scope: all departments',
      ),
      EnterpriseMetric(
        label: 'Active candidates',
        value: '${store.activeCandidates}',
        delta: '+8% weekly flow',
        icon: Icons.groups_2_outlined,
        color: Brand.teal,
        description: 'Source: application events',
      ),
      EnterpriseMetric(
        label: 'Feedback overdue',
        value: '${store.pendingFeedback}',
        delta: 'Needs manager action',
        icon: Icons.rate_review_outlined,
        color: Brand.warning,
        description: 'SLA target: 24 hours',
      ),
      EnterpriseMetric(
        label: 'SLA risk',
        value:
            '${store.sla.where((item) => item.state != SlaState.healthy).length}',
        delta: 'Escalate today',
        icon: Icons.timer_outlined,
        color: Brand.danger,
        description: 'Source: demo SLA engine',
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EnterprisePageContext(
          eyebrow: 'Recruitment operations',
          path: 'HR & Recruitment / Overview',
          title: 'Recruitment operations',
          subtitle:
              'Decision queues, capacity, and hiring risk across CCHF 57357.',
          primaryLabel: 'New requisition',
          primaryAction: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RequisitionWorkspace(store: store),
            ),
          ),
        ),
        _scopeBar(context),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) => GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: box.maxWidth >= 1020
                ? 4
                : box.maxWidth >= 760
                ? 2
                : 1,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: box.maxWidth >= 1020 ? 1.1 : 2.2,
            children: metrics,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final attention = EnterprisePanel(
              title: 'Needs attention today',
              subtitle:
                  'Priority queue · source: workflow and SLA events · refreshed now · DEMO / MOCK',
              action: TextButton(
                onPressed: () {},
                child: const Text('Open work queue'),
              ),
              child: Column(
                children: [
                  _workRow(
                    context,
                    'Feedback overdue',
                    'Omar Farouk · Clinical Data Analyst · 2h beyond SLA',
                    'Open scorecard',
                    Brand.danger,
                    Icons.timer_outlined,
                  ),
                  const Divider(),
                  _workRow(
                    context,
                    '${store.pendingApprovals} requisitions await approval',
                    'Finance and HR review queues · conditional approvals included',
                    'Review approvals',
                    Brand.warning,
                    Icons.approval_outlined,
                  ),
                  const Divider(),
                  _workRow(
                    context,
                    'Offers awaiting response',
                    'Candidate response window closes within five days',
                    'Open offers',
                    Brand.blue,
                    Icons.description_outlined,
                  ),
                ],
              ),
            );
            final schedule = EnterprisePanel(
              title: 'Today’s interview agenda',
              subtitle: 'Africa/Cairo · panels and confirmations',
              action: const StatusPill('3 scheduled', Brand.blue),
              child: Column(
                children: [
                  _agendaRow(
                    context,
                    '10:00',
                    'Omar Farouk',
                    'Clinical Data Analyst · Microsoft Teams · Confirmed',
                    Brand.blue,
                  ),
                  const Divider(),
                  _agendaRow(
                    context,
                    '13:30',
                    'Mariam Hassan',
                    'Senior Oncology Nurse · Panel · Reminder sent',
                    Brand.teal,
                  ),
                  const Divider(),
                  _agendaRow(
                    context,
                    '15:00',
                    'Nour Adel',
                    'Clinical assessment · Awaiting completion',
                    Brand.warning,
                  ),
                ],
              ),
            );
            return box.maxWidth >= 1050
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: attention),
                      const SizedBox(width: 16),
                      Expanded(flex: 4, child: schedule),
                    ],
                  )
                : Column(
                    children: [attention, const SizedBox(height: 16), schedule],
                  );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) => box.maxWidth >= 1050
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _funnel(context)),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: _slaHeatmap(context, store)),
                  ],
                )
              : Column(
                  children: [
                    _funnel(context),
                    const SizedBox(height: 16),
                    _slaHeatmap(context, store),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _scopeBar(BuildContext context) => EnterprisePanel(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Icon(Icons.filter_alt_outlined, size: 18),
        Text(
          enterpriseTx(context, 'Last 30 days'),
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const _ScopeChip('All departments'),
        const _ScopeChip('All recruiters'),
        const _ScopeChip('Cairo and regional'),
        const SpacerWidget(),
        Text(
          enterpriseTx(context, 'Last refreshed just now · DEMO / MOCK'),
          style: TextStyle(fontSize: 12, color: context.tokens.textTertiary),
        ),
      ],
    ),
  );
}

class SpacerWidget extends StatelessWidget {
  const SpacerWidget({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox(width: 6);
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: context.tokens.surfaceStrong,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: context.tokens.borderSubtle),
    ),
    child: Text(
      enterpriseTx(context, label),
      style: const TextStyle(fontSize: 12),
    ),
  );
}

Widget _workRow(
  BuildContext context,
  String title,
  String meta,
  String action,
  Color color,
  IconData icon,
) => Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Icon(icon, color: color, size: 19),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            enterpriseTx(context, title),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            enterpriseTx(context, meta),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
    const SizedBox(width: 12),
    TextButton(onPressed: () {}, child: Text(enterpriseTx(context, action))),
  ],
);
Widget _agendaRow(
  BuildContext context,
  String time,
  String name,
  String meta,
  Color color,
) => Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    SizedBox(
      width: 48,
      child: Text(
        time,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    ),
    Container(width: 3, height: 40, color: color),
    const SizedBox(width: 10),
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(
            enterpriseTx(context, meta),
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    ),
  ],
);

Widget _funnel(BuildContext context) => EnterprisePanel(
  title: 'Pipeline health',
  subtitle:
      'Applications to hires · last 30 days · source: demo candidate events',
  action: TextButton(onPressed: () {}, child: const Text('View analysis')),
  child: Column(
    children: const [
      _FunnelStage('Applied', '468', 1, Brand.blue),
      _FunnelStage('HR review', '304', .72, Brand.teal),
      _FunnelStage('Interview', '142', .46, Color(0xff6858a7)),
      _FunnelStage('Offer', '38', .27, Brand.gold),
      _FunnelStage('Hired', '28', .19, Brand.success),
    ],
  ),
);

class _FunnelStage extends StatelessWidget {
  const _FunnelStage(this.label, this.value, this.width, this.color);
  final String label, value;
  final double width;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        SizedBox(
          width: 88,
          child: Text(
            enterpriseTx(context, label),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: width,
              child: Container(
                height: 26,
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsetsDirectional.only(start: 8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .16),
                  border: BorderDirectional(
                    start: BorderSide(color: color, width: 3),
                  ),
                ),
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 46,
          child: Text(
            '${(width * 100).round()}%',
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

Widget _slaHeatmap(BuildContext context, DemoStore store) => EnterprisePanel(
  title: 'SLA risk by stage',
  subtitle: 'Targets: review 24h · scheduling 72h · offers 120h',
  child: Column(
    children: [
      ...store.sla.map((item) {
        final color = switch (item.state) {
          SlaState.healthy => Brand.success,
          SlaState.attention => Brand.warning,
          SlaState.critical || SlaState.overdue => Brand.danger,
        };
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(width: 10, height: 30, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      enterpriseTx(context, item.label),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: item.remainingHours < 0
                          ? 1
                          : (1 - item.remainingHours / 120).clamp(.08, .92),
                      color: color,
                      minHeight: 5,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                item.remainingHours < 0
                    ? '${item.remainingHours.abs()} ${enterpriseTx(context, 'hours overdue')}'
                    : '${item.remainingHours} ${enterpriseTx(context, 'hours left')}',
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }),
    ],
  ),
);

class EnterpriseManagerDashboard extends StatelessWidget {
  const EnterpriseManagerDashboard({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      EnterprisePageContext(
        eyebrow: 'Manager decision workspace',
        path: 'Hiring Manager / My work',
        title: 'Decisions waiting for you',
        subtitle:
            'Prioritize feedback, interviews, and requests that are blocking hiring.',
      ),
      LayoutBuilder(
        builder: (context, box) => GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: box.maxWidth >= 900 ? 3 : 1,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: box.maxWidth >= 900 ? 2.2 : 2.8,
          children: [
            EnterpriseMetric(
              label: 'My open requisitions',
              value: '3',
              delta: '1 at approval risk',
              icon: Icons.assignment_outlined,
              color: Brand.blue,
            ),
            EnterpriseMetric(
              label: 'Decision-ready candidates',
              value: '6',
              delta: '2 require review today',
              icon: Icons.groups_outlined,
              color: Brand.teal,
            ),
            EnterpriseMetric(
              label: 'Feedback due',
              value: '${store.pendingFeedback}',
              delta: 'SLA target: 24 hours',
              icon: Icons.rate_review_outlined,
              color: Brand.warning,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      EnterprisePanel(
        title: 'My decisions due',
        subtitle: 'Ranked by hiring impact and service-level risk',
        child: Column(
          children: [
            _workRow(
              context,
              'Clinical Data Analyst · Omar Farouk',
              'Panel feedback incomplete · interview concluded today · HR recommendation ready',
              'Review candidate',
              Brand.danger,
              Icons.priority_high_outlined,
            ),
            const Divider(),
            _workRow(
              context,
              'Senior Oncology Nurse requisition',
              'Department Director approval complete · HR review is next',
              'Open requisition',
              Brand.blue,
              Icons.assignment_turned_in_outlined,
            ),
            const Divider(),
            _workRow(
              context,
              'Panel interview availability',
              'Two interviewers have not confirmed next Tuesday availability',
              'Review schedule',
              Brand.warning,
              Icons.event_available_outlined,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      EnterprisePanel(
        title: 'Panel alignment',
        subtitle:
            'Independent interviewer scorecards · source: demo feedback data',
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text(enterpriseTx(context, 'CANDIDATE'))),
              DataColumn(label: Text(enterpriseTx(context, 'PANEL STATUS'))),
              DataColumn(label: Text(enterpriseTx(context, 'AVERAGE'))),
              DataColumn(label: Text(enterpriseTx(context, 'RECOMMENDATION'))),
              DataColumn(label: Text(enterpriseTx(context, 'NEXT ACTION'))),
            ],
            rows: [
              DataRow(
                cells: [
                  const DataCell(Text('Omar Farouk')),
                  const DataCell(StatusPill('1 of 3 submitted', Brand.warning)),
                  const DataCell(Text('4.2 / 5')),
                  DataCell(Text(enterpriseTx(context, 'Proceed'))),
                  DataCell(
                    TextButton(
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => ScorecardDialog(
                          store: store,
                          candidate: store.candidates[1],
                        ),
                      ),
                      child: Text(enterpriseTx(context, 'Open scorecard')),
                    ),
                  ),
                ],
              ),
              DataRow(
                cells: [
                  const DataCell(Text('Mariam Hassan')),
                  DataCell(
                    StatusPill(
                      enterpriseTx(context, 'Complete'),
                      Brand.success,
                    ),
                  ),
                  const DataCell(Text('4.5 / 5')),
                  DataCell(Text(enterpriseTx(context, 'Proceed'))),
                  DataCell(Text(enterpriseTx(context, 'View decision'))),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class EnterpriseRequisitionWorkspace extends StatefulWidget {
  const EnterpriseRequisitionWorkspace({super.key, required this.store});
  final DemoStore store;
  @override
  State<EnterpriseRequisitionWorkspace> createState() =>
      _EnterpriseRequisitionWorkspaceState();
}

class _EnterpriseRequisitionWorkspaceState
    extends State<EnterpriseRequisitionWorkspace> {
  String query = '';
  final Set<String> selected = {};
  int page = 0;
  @override
  Widget build(BuildContext context) {
    final rows = widget.store.requisitions
        .where(
          (r) =>
              query.isEmpty ||
              '${r.id} ${r.title} ${r.department} ${r.location}'
                  .toLowerCase()
                  .contains(query.toLowerCase()),
        )
        .toList();
    final visible = rows.skip(page * 10).take(10).toList();
    final pages = (rows.length / 10).ceil().clamp(1, 99);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EnterprisePageContext(
          eyebrow: 'Workforce planning',
          path: 'HR & Recruitment / Requisitions',
          title: 'Requisition workspace',
          subtitle:
              'Manage demand, approvals, budget health, and publishing readiness.',
          primaryLabel: 'New requisition',
          primaryAction: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RequisitionWorkspace(store: widget.store),
            ),
          ),
        ),
        WorkspaceCommandBar(
          count: '${rows.length} requisitions in current view',
          onSearch: (value) => setState(() {
            query = value;
            page = 0;
          }),
          placeholder: 'Search requisitions, departments or IDs',
          trailing: OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.view_kanban_outlined, size: 18),
            label: Text(enterpriseTx(context, 'Board')),
          ),
        ),
        if (selected.isNotEmpty) ...[
          const SizedBox(height: 12),
          _bulkBar(
            context,
            '${selected.length} requisitions selected',
            ['Assign recruiter', 'Export', 'Close requisitions'],
            () => setState(selected.clear),
          ),
        ],
        const SizedBox(height: 16),
        EnterprisePanel(
          title: 'Active requisition list',
          subtitle:
              'Saved view: All active · default sort: approval/SLA risk · DEMO / MOCK',
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  dataRowMinHeight: 64,
                  dataRowMaxHeight: 64,
                  columns: [
                    DataColumn(label: Text('')),
                    DataColumn(
                      label: Text(enterpriseTx(context, 'REQUISITION')),
                    ),
                    DataColumn(
                      label: Text(enterpriseTx(context, 'DEPARTMENT')),
                    ),
                    DataColumn(label: Text(enterpriseTx(context, 'APPROVAL'))),
                    DataColumn(label: Text(enterpriseTx(context, 'BUDGET'))),
                    DataColumn(
                      label: Text(enterpriseTx(context, 'EXPIRY / SLA')),
                    ),
                    DataColumn(label: Text(enterpriseTx(context, 'STATUS'))),
                    DataColumn(label: Text(enterpriseTx(context, 'ACTION'))),
                  ],
                  rows: visible
                      .map(
                        (r) => DataRow(
                          selected: selected.contains(r.id),
                          onSelectChanged: (value) => setState(
                            () => value == true
                                ? selected.add(r.id)
                                : selected.remove(r.id),
                          ),
                          cells: [
                            DataCell(
                              Container(
                                width: 6,
                                height: 36,
                                color: requisitionColor(r.stage),
                              ),
                            ),
                            DataCell(
                              SizedBox(
                                width: 225,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      r.id,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: context.tokens.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            DataCell(Text(r.department)),
                            DataCell(_approvalMini(context, r)),
                            DataCell(Text(r.budget)),
                            DataCell(
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(dateLabel(r.expiry)),
                                  Text(
                                    r.expiry.isBefore(DateTime.now())
                                        ? enterpriseTx(context, 'Expired')
                                        : '${r.expiry.difference(DateTime.now()).inDays} ${enterpriseTx(context, 'days left')}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color:
                                          r.expiry
                                                  .difference(DateTime.now())
                                                  .inDays <
                                              4
                                          ? Brand.danger
                                          : context.tokens.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(
                              StatusPill(
                                r.stage.label,
                                requisitionColor(r.stage),
                              ),
                            ),
                            DataCell(
                              PopupMenuButton<String>(
                                tooltip: enterpriseTx(
                                  context,
                                  'Requisition actions',
                                ),
                                onSelected: (value) {
                                  if (value == 'publish') {
                                    widget.store.approveAndPublish(r);
                                  }
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'open',
                                    child: Text(
                                      enterpriseTx(context, 'Open workspace'),
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'publish',
                                    child: Text(
                                      enterpriseTx(
                                        context,
                                        'Approve and publish',
                                      ),
                                    ),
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
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Text(
                      tx(
                        context,
                        'Showing ${rows.isEmpty ? 0 : page * 10 + 1}–${page * 10 + visible.length} of ${rows.length}',
                        'عرض ${rows.isEmpty ? 0 : page * 10 + 1}–${page * 10 + visible.length} من ${rows.length}',
                      ),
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
                      '${page + 1} / $pages',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    IconButton(
                      onPressed: page >= pages - 1
                          ? null
                          : () => setState(() => page++),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Widget _approvalMini(BuildContext context, Requisition r) {
  final complete = r.approvals.where((a) => a.status == 'Approved').length;
  return SizedBox(
    width: 120,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$complete / ${r.approvals.length} ${enterpriseTx(context, 'steps')}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: r.approvals.isEmpty ? 0 : complete / r.approvals.length,
          color: complete == r.approvals.length ? Brand.success : Brand.warning,
          minHeight: 5,
        ),
      ],
    ),
  );
}

Widget _bulkBar(
  BuildContext context,
  String summary,
  List<String> actions,
  VoidCallback clear,
) => Container(
  width: double.infinity,
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
  decoration: BoxDecoration(
    color: Brand.navy,
    borderRadius: BorderRadius.circular(8),
  ),
  child: Wrap(
    spacing: 12,
    runSpacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        enterpriseTx(context, summary),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      ...actions.map(
        (a) => TextButton(
          onPressed: () {},
          child: Text(
            enterpriseTx(context, a),
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
      TextButton(
        onPressed: clear,
        child: Text(
          enterpriseTx(context, 'Clear'),
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    ],
  ),
);

class EnterpriseInterviewsWorkspace extends StatefulWidget {
  const EnterpriseInterviewsWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseInterviewsWorkspace> createState() =>
      _EnterpriseInterviewsWorkspaceState();
}

class _EnterpriseInterviewsWorkspaceState
    extends State<EnterpriseInterviewsWorkspace> {
  _CalendarView view = _CalendarView.week;
  Candidate? selected;
  DateTime date = DateTime(2026, 9, 16);
  String resource = 'All interviewers';

  @override
  Widget build(BuildContext context) {
    final scheduled = widget.store.candidates
        .where((candidate) => candidate.stage == ApplicationStage.interview)
        .take(12)
        .toList();
    final list = _resourceCandidates(scheduled);
    if (selected == null || !list.contains(selected)) {
      selected = list.isEmpty ? null : list.first;
    }
    return Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EnterprisePageContext(
            eyebrow: 'Interview operations',
            path: 'HR & Recruitment / Interviews',
            title: 'Interview scheduling workspace',
            subtitle:
                'Coordinate availability, panel assignments, candidate confirmations, and decision feedback.',
            primaryLabel: 'Schedule interview',
            primaryAction: selected == null
                ? null
                : () => _scheduleSelected(context),
          ),
          _CalendarToolbar(
            date: date,
            view: MediaQuery.sizeOf(context).width < 760
                ? _CalendarView.day
                : view,
            compact: MediaQuery.sizeOf(context).width < 760,
            resource: resource,
            onBack: () => _shiftDate(-1),
            onForward: () => _shiftDate(1),
            onToday: () => setState(() => date = DateTime(2026, 9, 16)),
            onView: (value) => setState(() => view = value),
            onResource: (value) => setState(() => resource = value),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, box) {
              final effectiveView = box.maxWidth < 760 ? _CalendarView.day : view;
              final calendar = _InterviewCalendar(
                view: effectiveView,
                date: date,
                resource: resource,
                candidates: list,
                selected: selected,
                onSelect: (candidate) => setState(() => selected = candidate),
              );
              final detail = _InterviewDetail(
                store: widget.store,
                candidate: selected,
                onScorecard: selected == null
                    ? null
                    : () => _openScorecard(context, selected!),
                onSchedule: selected == null
                    ? null
                    : () => _scheduleSelected(context),
              );
              return box.maxWidth >= 1080
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: calendar),
                        const SizedBox(width: 16),
                        Expanded(flex: 4, child: detail),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        calendar,
                        const SizedBox(height: 12),
                        Semantics(
                          button: true,
                          label: enterpriseTx(context, 'Open appointment detail'),
                          child: OutlinedButton.icon(
                            onPressed: selected == null
                                ? null
                                : () => showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    showDragHandle: true,
                                    builder: (_) => SafeArea(
                                      child: SingleChildScrollView(
                                        padding: const EdgeInsets.fromLTRB(
                                          16,
                                          8,
                                          16,
                                          32,
                                        ),
                                        child: detail,
                                      ),
                                    ),
                                  ),
                            icon: const Icon(Icons.open_in_new_outlined),
                            label: Text(
                              enterpriseTx(context, 'Open appointment detail'),
                            ),
                          ),
                        ),
                      ],
                    );
            },
          ),
          const SizedBox(height: 16),
          _InterviewWorklist(
            candidates: list,
            selected: selected,
            onSelect: (candidate) => setState(() => selected = candidate),
            onScorecard: (candidate) => _openScorecard(context, candidate),
          ),
        ],
      ),
    );
  }

  void _scheduleSelected(BuildContext context) {
    final candidate = selected;
    if (candidate == null) return;
    widget.store.scheduleInterview(candidate);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Demo Teams Meeting Generated for ${candidate.name}'),
      ),
    );
  }

  List<Candidate> _resourceCandidates(List<Candidate> candidates) {
    if (resource == 'All interviewers') return candidates;
    if (resource == 'Dr. Karim Nassar') {
      return candidates
          .asMap()
          .entries
          .where((entry) => entry.key.isEven)
          .map((entry) => entry.value)
          .toList();
    }
    final clinical = candidates
        .where(
          (candidate) =>
              candidate.department.toLowerCase().contains('clinical') ||
              candidate.department.toLowerCase().contains('nurs'),
        )
        .toList();
    return clinical.isEmpty ? candidates.take(3).toList() : clinical;
  }

  void _shiftDate(int direction) {
    final next = switch (view) {
      _CalendarView.month => DateTime(
        date.year,
        date.month + direction,
        date.day,
      ),
      _CalendarView.week => date.add(Duration(days: 7 * direction)),
      _ => date.add(Duration(days: direction)),
    };
    setState(() => date = next);
  }

  void _openScorecard(BuildContext context, Candidate candidate) =>
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => FractionallySizedBox(
          heightFactor: .93,
          child: _EnterpriseScorecardSheet(
            store: widget.store,
            candidate: candidate,
          ),
        ),
      );
}

enum _CalendarView { month, week, day, agenda }

class _CalendarToolbar extends StatelessWidget {
  const _CalendarToolbar({
    required this.date,
    required this.view,
    required this.onBack,
    required this.onForward,
    required this.onToday,
    required this.onView,
    required this.resource,
    required this.onResource,
    required this.compact,
  });

  final DateTime date;
  final _CalendarView view;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final VoidCallback onToday;
  final ValueChanged<_CalendarView> onView;
  final String resource;
  final ValueChanged<String> onResource;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: Theme.of(context).dividerColor),
      borderRadius: BorderRadius.circular(8),
    ),
    child: LayoutBuilder(
      builder: (context, box) {
        final dateControl = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onBack,
              tooltip: enterpriseTx(context, 'Previous date'),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              '${_calendarDateLabel(context, date)} · Africa/Cairo',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            IconButton(
              onPressed: onForward,
              tooltip: enterpriseTx(context, 'Next date'),
              icon: const Icon(Icons.chevron_right),
            ),
            TextButton(
              onPressed: onToday,
              child: Text(enterpriseTx(context, 'Today')),
            ),
          ],
        );
        final switcher = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _CalendarView.values
                .where(
                  (item) =>
                      !compact ||
                      item == _CalendarView.day ||
                      item == _CalendarView.agenda,
                )
                .map(
                  (item) => Padding(
                    padding: const EdgeInsetsDirectional.only(start: 6),
                    child: ChoiceChip(
                      label: Text(
                        enterpriseTx(
                          context,
                          item.name[0].toUpperCase() + item.name.substring(1),
                        ),
                      ),
                      selected: view == item,
                      onSelected: (_) => onView(item),
                    ),
                  ),
                )
                .toList(),
          ),
        );
        final resourceSelector = SizedBox(
          width: box.maxWidth < 760 ? 210 : 190,
          child: DropdownButtonFormField<String>(
            key: ValueKey(resource),
            initialValue: resource,
            isDense: true,
            decoration: InputDecoration(
              labelText: enterpriseTx(context, 'Interviewer'),
              isDense: true,
            ),
            items: [
              DropdownMenuItem(
                value: 'All interviewers',
                child: Text(enterpriseTx(context, 'All interviewers')),
              ),
              const DropdownMenuItem(
                value: 'Dr. Karim Nassar',
                child: Text('Dr. Karim Nassar'),
              ),
              DropdownMenuItem(
                value: 'Clinical panel',
                child: Text(enterpriseTx(context, 'Clinical panel')),
              ),
            ],
            onChanged: (value) {
              if (value != null) onResource(value);
            },
          ),
        );
        return box.maxWidth < 760
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  dateControl,
                  const SizedBox(height: 10),
                  resourceSelector,
                  const SizedBox(height: 10),
                  switcher,
                ],
              )
            : Row(
                children: [
                  dateControl,
                  const Spacer(),
                  resourceSelector,
                  const SizedBox(width: 10),
                  switcher,
                ],
              );
      },
    ),
  );
}

String _calendarDateLabel(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatMediumDate(date);

class _InterviewCalendar extends StatelessWidget {
  const _InterviewCalendar({
    required this.view,
    required this.date,
    required this.resource,
    required this.candidates,
    required this.selected,
    required this.onSelect,
  });

  final _CalendarView view;
  final DateTime date;
  final String resource;
  final List<Candidate> candidates;
  final Candidate? selected;
  final ValueChanged<Candidate> onSelect;

  @override
  Widget build(BuildContext context) => EnterprisePanel(
    title: '${view.name[0].toUpperCase()}${view.name.substring(1)} view',
    subtitle: 'Calendar legend',
    action: const DemoBadge(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${enterpriseTx(context, 'Blue = Teams · Teal = onsite · Gold = assessment · red = SLA attention')} · ${enterpriseTx(context, resource)}',
          style: TextStyle(fontSize: 11, color: context.tokens.textSecondary),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: view == _CalendarView.month ? 420 : 400,
          child: switch (view) {
            _CalendarView.month => _MonthCalendar(
              date: date,
              candidates: candidates,
              selected: selected,
              onSelect: onSelect,
            ),
            _CalendarView.week => _WeekCalendar(
              date: date,
              candidates: candidates,
              selected: selected,
              onSelect: onSelect,
            ),
            _CalendarView.day => _DayCalendar(
              date: date,
              candidates: candidates,
              selected: selected,
              onSelect: onSelect,
            ),
            _CalendarView.agenda => _AgendaCalendar(
              date: date,
              candidates: candidates,
              selected: selected,
              onSelect: onSelect,
            ),
          },
        ),
      ],
    ),
  );
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.date,
    required this.candidates,
    required this.selected,
    required this.onSelect,
  });

  final DateTime date;
  final List<Candidate> candidates;
  final Candidate? selected;
  final ValueChanged<Candidate> onSelect;

  @override
  Widget build(BuildContext context) {
    const weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    final monthStart = DateTime(date.year, date.month);
    final firstWeekday = monthStart.weekday - 1;
    final daysInMonth = DateTime(date.year, date.month + 1, 0).day;
    final itemCount = firstWeekday + daysInMonth > 35 ? 42 : 35;
    final secondEventDay = date.day + 2 > daysInMonth
        ? date.day - 2
        : date.day + 2;
    return Column(
      children: [
        Row(
          children: weekdays
              .map(
                (weekday) => Expanded(
                  child: Text(
                    enterpriseTx(context, weekday),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.25,
            ),
            itemCount: itemCount,
            itemBuilder: (context, index) {
              final day = index - firstWeekday + 1;
              final visible = day > 0 && day <= daysInMonth;
              if (!visible) return const SizedBox.shrink();
              final event = day == date.day && candidates.isNotEmpty
                  ? candidates.first
                  : day == secondEventDay && candidates.length > 1
                  ? candidates[1]
                  : null;
              final weekend = index % 7 >= 5;
              final activeDate = day == date.day;
              return Semantics(
                label:
                    '${_calendarDateLabel(context, DateTime(date.year, date.month, day))}${event == null ? '' : ', ${event.name} interview'}',
                child: Container(
                  margin: const EdgeInsets.all(2),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: activeDate
                        ? Brand.blue.withValues(alpha: .07)
                        : weekend
                        ? context.tokens.surfaceSubtle
                        : null,
                    border: Border.all(
                      color: activeDate ? Brand.blue : Brand.border,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: activeDate
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: activeDate ? context.tokens.info : null,
                        ),
                      ),
                      if (event != null) ...[
                        const SizedBox(height: 4),
                        Tooltip(
                          message: '10:00 · ${event.name}',
                          child: InkWell(
                            onTap: () => onSelect(event),
                            borderRadius: BorderRadius.circular(3),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(3),
                              color: identical(event, selected)
                                  ? Theme.of(context).colorScheme.primary
                                  : context.tokens.info.withValues(alpha: .13),
                              child: Text(
                                '10:00 ${event.name.split(' ').first}',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: identical(event, selected)
                                      ? Theme.of(context).colorScheme.onPrimary
                                      : context.tokens.info,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WeekCalendar extends StatelessWidget {
  const _WeekCalendar({
    required this.date,
    required this.candidates,
    required this.selected,
    required this.onSelect,
  });

  final DateTime date;
  final List<Candidate> candidates;
  final Candidate? selected;
  final ValueChanged<Candidate> onSelect;

  @override
  Widget build(BuildContext context) {
    final weekStart = date.subtract(Duration(days: date.weekday - 1));
    const weekdays = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    return Row(
      children: [
        const SizedBox(
          width: 54,
          child: Column(
            children: [
              Text('09:00', style: TextStyle(fontSize: 11)),
              SizedBox(height: 62),
              Text('10:00', style: TextStyle(fontSize: 11)),
              SizedBox(height: 62),
              Text('11:00', style: TextStyle(fontSize: 11)),
              SizedBox(height: 62),
              Text('12:00', style: TextStyle(fontSize: 11)),
              SizedBox(height: 62),
              Text('13:00', style: TextStyle(fontSize: 11)),
            ],
          ),
        ),
        ...List.generate(5, (index) {
          final day = weekStart.add(Duration(days: index));
          final candidate = candidates.isEmpty
              ? null
              : candidates[index % candidates.length];
          final activeDay = day.day == date.day && day.month == date.month;
          return Expanded(
            child: Column(
              children: [
                Text(
                  '${enterpriseTx(context, weekdays[day.weekday % 7])} ${day.day}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: activeDay ? FontWeight.w800 : FontWeight.w700,
                    color: activeDay ? context.tokens.info : null,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: activeDay
                          ? Brand.blue.withValues(alpha: .04)
                          : null,
                      border: Border.all(
                        color: activeDay ? Brand.blue : Brand.border,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 18,
                          left: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            color: Brand.teal.withValues(alpha: .12),
                            child: Text(
                              enterpriseTx(context, 'Panel availability'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        if (candidate != null)
                          Positioned(
                            top: 96 + (index.isOdd ? 46 : 0),
                            left: 4,
                            right: 4,
                            child: Tooltip(
                              message: '10:00 · ${candidate.name}',
                              child: InkWell(
                                onTap: () => onSelect(candidate),
                                borderRadius: BorderRadius.circular(3),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  color: identical(candidate, selected)
                                      ? Theme.of(context).colorScheme.primary
                                      : context.tokens.info.withValues(
                                          alpha: .16,
                                        ),
                                  child: Text(
                                    '10:00\n${candidate.name.split(' ').first}',
                                    maxLines: 2,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: identical(candidate, selected)
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.onPrimary
                                          : context.tokens.info,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _DayCalendar extends StatelessWidget {
  const _DayCalendar({
    required this.date,
    required this.candidates,
    required this.selected,
    required this.onSelect,
  });

  final DateTime date;
  final List<Candidate> candidates;
  final Candidate? selected;
  final ValueChanged<Candidate> onSelect;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          _calendarDateLabel(context, date),
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      Expanded(
        child: ListView(
          children: [
            _CalendarAgendaRow(
              time: '09:30',
              title: enterpriseTx(context, 'Panel availability'),
              meta: 'Dr. Karim Nassar · ${enterpriseTx(context, 'available')}',
              color: Brand.success,
            ),
            if (candidates.isNotEmpty)
              _CalendarAgendaRow(
                time: '10:00',
                title: candidates.first.name,
                meta: '${candidates.first.department} · Teams · 45 min',
                color: Brand.blue,
                selected: identical(candidates.first, selected),
                onTap: () => onSelect(candidates.first),
              ),
            if (candidates.length > 1)
              _CalendarAgendaRow(
                time: '13:30',
                title: candidates[1].name,
                meta:
                    '${candidates[1].department} · ${enterpriseTx(context, 'Onsite panel')}',
                color: Brand.teal,
                selected: identical(candidates[1], selected),
                onTap: () => onSelect(candidates[1]),
              ),
            if (candidates.length > 2)
              _CalendarAgendaRow(
                time: '15:00',
                title: candidates[2].name,
                meta: enterpriseTx(
                  context,
                  'Technical assessment · candidate action pending',
                ),
                color: Brand.warning,
                selected: identical(candidates[2], selected),
                onTap: () => onSelect(candidates[2]),
              ),
          ],
        ),
      ),
    ],
  );
}

class _AgendaCalendar extends StatelessWidget {
  const _AgendaCalendar({
    required this.date,
    required this.candidates,
    required this.selected,
    required this.onSelect,
  });

  final DateTime date;
  final List<Candidate> candidates;
  final Candidate? selected;
  final ValueChanged<Candidate> onSelect;

  @override
  Widget build(BuildContext context) => _DayCalendar(
    date: date,
    candidates: candidates,
    selected: selected,
    onSelect: onSelect,
  );
}

class _CalendarAgendaRow extends StatelessWidget {
  const _CalendarAgendaRow({
    required this.time,
    required this.title,
    required this.meta,
    required this.color,
    this.selected = false,
    this.onTap,
  });
  final String time;
  final String title;
  final String meta;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: .14) : null,
        border: Border.all(color: selected ? color : Brand.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 55,
            child: Text(
              time,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Container(width: 3, height: 38, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(meta, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          if (onTap != null) Icon(Icons.chevron_right, color: color),
        ],
      ),
    ),
  );
}

class _InterviewDetail extends StatelessWidget {
  const _InterviewDetail({
    required this.store,
    required this.candidate,
    required this.onScorecard,
    required this.onSchedule,
  });
  final DemoStore store;
  final Candidate? candidate;
  final VoidCallback? onScorecard;
  final VoidCallback? onSchedule;
  @override
  Widget build(BuildContext context) => EnterprisePanel(
    title: candidate == null
        ? enterpriseTx(context, 'Appointment detail')
        : candidate!.name,
    subtitle: candidate == null
        ? 'Select an event from the calendar'
        : '${candidate!.department} · 10:00 · Microsoft Teams (Mock)',
    child: candidate == null
        ? EmptyState(
            title: enterpriseTx(context, 'No appointment selected'),
            message: enterpriseTx(
              context,
              'Choose a calendar event to see the panel and candidate context.',
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CandidateAvatar(name: candidate!.name, size: 42),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          candidate!.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'Panel: Dr. Karim Nassar · 3 interviewers',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              _InterviewFact(
                'Candidate response',
                candidate!.confirmed ? 'Confirmed' : 'Awaiting confirmation',
              ),
              const _InterviewFact(
                'Meeting',
                'Teams URL / Meeting ID 882 410 772 · passcode CCHF · DEMO / MOCK',
              ),
              _InterviewFact(
                'Feedback',
                candidate!.feedbackLocked
                    ? 'Submitted and locked'
                    : 'Panel feedback pending',
              ),
              const _InterviewFact(
                'SLA',
                'Feedback due within 24h of completion',
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, box) => box.maxWidth < 460
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FilledButton.icon(
                            onPressed: onScorecard,
                            icon: const Icon(Icons.rate_review_outlined),
                            label: Text(
                              enterpriseTx(
                                context,
                                candidate!.feedbackLocked
                                    ? 'View locked scorecard'
                                    : 'Open scorecard',
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: onSchedule,
                            icon: const Icon(Icons.event_available_outlined),
                            label: Text(
                              enterpriseTx(
                                context,
                                'Generate / refresh Teams mock',
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: onScorecard,
                              icon: const Icon(Icons.rate_review_outlined),
                              label: Text(
                                enterpriseTx(
                                  context,
                                  candidate!.feedbackLocked
                                      ? 'View locked scorecard'
                                      : 'Open scorecard',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: onSchedule,
                            child: Text(
                              enterpriseTx(context, 'Refresh Teams mock'),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
  );
}

class _InterviewFact extends StatelessWidget {
  const _InterviewFact(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          enterpriseTx(context, label),
          style: TextStyle(fontSize: 11, color: context.tokens.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          enterpriseTx(context, value),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class _InterviewWorklist extends StatelessWidget {
  const _InterviewWorklist({
    required this.candidates,
    required this.selected,
    required this.onSelect,
    required this.onScorecard,
  });
  final List<Candidate> candidates;
  final Candidate? selected;
  final ValueChanged<Candidate> onSelect;
  final ValueChanged<Candidate> onScorecard;
  @override
  Widget build(BuildContext context) => EnterprisePanel(
    title: 'Interview worklist',
    subtitle: 'Candidate confirmation, panel readiness, and feedback health',
    padding: EdgeInsets.zero,
    child: LayoutBuilder(
      builder: (context, box) => box.maxWidth < 760
          ? Column(
              children: candidates
                  .map(
                    (candidate) => _CalendarAgendaRow(
                      time: '10:00',
                      title: candidate.name,
                      meta:
                          '${candidate.department} · ${candidate.confirmed ? 'Confirmed' : 'Response pending'}',
                      color: candidate.feedbackLocked
                          ? Brand.success
                          : Brand.warning,
                      selected: identical(candidate, selected),
                      onTap: () => onSelect(candidate),
                    ),
                  )
                  .toList(),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text(enterpriseTx(context, 'CANDIDATE'))),
                  DataColumn(label: Text(enterpriseTx(context, 'ROLE'))),
                  DataColumn(label: Text(enterpriseTx(context, 'FORMAT'))),
                  DataColumn(label: Text(enterpriseTx(context, 'PANEL'))),
                  DataColumn(label: Text(enterpriseTx(context, 'STATUS'))),
                  DataColumn(label: Text(enterpriseTx(context, 'ACTION'))),
                ],
                rows: candidates
                    .map(
                      (candidate) => DataRow(
                        selected: identical(candidate, selected),
                        onSelectChanged: (_) => onSelect(candidate),
                        cells: [
                          DataCell(
                            Text(
                              candidate.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          DataCell(Text(candidate.department)),
                          DataCell(Text(enterpriseTx(context, 'Teams · Mock'))),
                          DataCell(
                            Text(enterpriseTx(context, '3 interviewers')),
                          ),
                          DataCell(
                            StatusPill(
                              candidate.confirmed
                                  ? 'Confirmed'
                                  : 'Awaiting candidate',
                              candidate.confirmed
                                  ? Brand.success
                                  : Brand.warning,
                            ),
                          ),
                          DataCell(
                            FilledButton.tonal(
                              onPressed: () => onScorecard(candidate),
                              child: Text(
                                candidate.feedbackLocked
                                    ? enterpriseTx(context, 'Locked scorecard')
                                    : enterpriseTx(context, 'Scorecard'),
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
  );
}

class _EnterpriseScorecardSheet extends StatefulWidget {
  const _EnterpriseScorecardSheet({
    required this.store,
    required this.candidate,
  });
  final DemoStore store;
  final Candidate candidate;
  @override
  State<_EnterpriseScorecardSheet> createState() =>
      _EnterpriseScorecardSheetState();
}

class _EnterpriseScorecardSheetState extends State<_EnterpriseScorecardSheet> {
  final Map<String, int> ratings = {
    for (final item in _scorecardCriteria) item: 4,
  };
  final Map<String, TextEditingController> evidence = {
    for (final item in _scorecardCriteria) item: TextEditingController(),
  };
  String recommendation = 'Proceed';
  bool showErrors = false;
  @override
  void dispose() {
    for (final item in evidence.values) {
      item.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locked = widget.candidate.feedbackLocked;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          enterpriseTx(
            context,
            locked ? 'Locked panel scorecard' : 'Panel scorecard',
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Brand.navy,
            child: Row(
              children: [
                CandidateAvatar(name: widget.candidate.name, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.candidate.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${widget.candidate.department} · Panel member: Dr. Karim Nassar',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusPill(
                  locked ? 'Locked' : 'Feedback pending',
                  locked ? Brand.success : Brand.gold,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  enterpriseTx(
                    context,
                    'Rate every criterion and record specific evidence. Submitted feedback becomes read-only; HR unlocks are auditable.',
                  ),
                ),
                const SizedBox(height: 16),
                ..._scorecardCriteria.map(
                  (criterion) => _ScorecardCriterion(
                    criterion: criterion,
                    rating: ratings[criterion]!,
                    controller: evidence[criterion]!,
                    locked: locked,
                    showError:
                        showErrors && evidence[criterion]!.text.trim().isEmpty,
                    onRating: (value) =>
                        setState(() => ratings[criterion] = value),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  enterpriseTx(context, 'Final recommendation'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'Proceed',
                      label: Text(enterpriseTx(context, 'Proceed')),
                    ),
                    ButtonSegment(
                      value: 'Hold',
                      label: Text(enterpriseTx(context, 'Hold')),
                    ),
                    ButtonSegment(
                      value: 'Reject',
                      label: Text(enterpriseTx(context, 'Reject')),
                    ),
                  ],
                  selected: {recommendation},
                  onSelectionChanged: locked
                      ? null
                      : (value) => setState(() => recommendation = value.first),
                ),
                const SizedBox(height: 18),
                if (locked)
                  Container(
                    padding: const EdgeInsets.all(14),
                    color: Brand.success.withValues(alpha: .08),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_outline, color: Brand.success),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            enterpriseTx(
                              context,
                              'Submitted feedback is read-only. HR may unlock it; each unlock is captured in the Audit Log.',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Row(
              children: [
                if (locked)
                  OutlinedButton.icon(
                    onPressed: () {
                      widget.store.unlockFeedback(widget.candidate);
                      setState(() {});
                    },
                    icon: const Icon(Icons.lock_open_outlined),
                    label: Text(enterpriseTx(context, 'HR unlock (Mock)')),
                  )
                else
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.lock_outline),
                      label: Text(
                        enterpriseTx(context, 'Submit & lock scorecard'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    final missing = evidence.values.any((item) => item.text.trim().isEmpty);
    if (missing) {
      setState(() => showErrors = true);
      return;
    }
    final score = (ratings.values.reduce((a, b) => a + b) / ratings.length * 20)
        .round();
    widget.store.submitFeedback(widget.candidate, score);
    Navigator.pop(context);
  }
}

const _scorecardCriteria = [
  'Technical / Clinical Skills',
  'Communication',
  'Problem Solving',
  'Experience',
  'Role Fit',
  'Culture & Values Fit',
];

class _ScorecardCriterion extends StatelessWidget {
  const _ScorecardCriterion({
    required this.criterion,
    required this.rating,
    required this.controller,
    required this.locked,
    required this.showError,
    required this.onRating,
  });
  final String criterion;
  final int rating;
  final TextEditingController controller;
  final bool locked;
  final bool showError;
  final ValueChanged<int> onRating;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      border: Border.all(color: showError ? Brand.danger : Brand.border),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          enterpriseTx(context, criterion),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          children: List.generate(5, (index) {
            final value = index + 1;
            return ChoiceChip(
              label: Text('$value'),
              selected: rating == value,
              onSelected: locked ? null : (_) => onRating(value),
            );
          }),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          enabled: !locked,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: enterpriseTx(context, 'Evidence / comment (required)'),
            errorText: showError
                ? enterpriseTx(
                    context,
                    'Evidence is required before submission',
                  )
                : null,
            alignLabelWithHint: true,
          ),
        ),
      ],
    ),
  );
}

class EnterpriseExecutiveDashboard extends StatefulWidget {
  const EnterpriseExecutiveDashboard({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseExecutiveDashboard> createState() =>
      _EnterpriseExecutiveDashboardState();
}

class _EnterpriseExecutiveDashboardState
    extends State<EnterpriseExecutiveDashboard> {
  String period = 'FY 2026';
  String department = 'All departments';
  String source = 'All sources';
  String location = 'Cairo / regional';

  List<ChannelMetric> get _channels => source == 'All sources'
      ? widget.store.channels
      : widget.store.channels
            .where((channel) => channel.channel == source)
            .toList();

  List<int> get _trendValues {
    const base = [24, 31, 28, 39, 45, 42, 54];
    final sourceFactor = switch (source) {
      'LinkedIn' => .48,
      'Career Site' => .36,
      'Facebook' => .22,
      'Instagram' => .15,
      _ => 1.0,
    };
    final departmentOffset = switch (department) {
      'Clinical Services' => 4,
      'Nursing' => 2,
      'Technology' => -2,
      _ => 0,
    };
    return List.generate(
      base.length,
      (index) => ((base[index] * sourceFactor) + departmentOffset)
          .round()
          .clamp(4, 60)
          .toInt(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final channels = _channels;
    final trendValues = _trendValues;
    final applications = channels.fold<int>(
      0,
      (total, channel) => total + channel.applications,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EnterprisePageContext(
          eyebrow: 'Leadership intelligence',
          path: 'Executive / Workforce Intelligence',
          title: 'Hiring performance and risk',
          subtitle: 'Board-level workforce signals across CCHE 57357.',
          primaryLabel: 'Export report',
          primaryAction: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                enterpriseTx(
                  context,
                  'Board report export prepared · PDF / Excel / CSV · DEMO / MOCK',
                ),
              ),
            ),
          ),
        ),
        EnterprisePanel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _DashboardFilterMenu(
                label: 'Period',
                value: period,
                options: const ['FY 2026', 'Q3 2026', 'Last 90 days'],
                onSelected: (value) => setState(() => period = value),
              ),
              _DashboardFilterMenu(
                label: 'Department',
                value: department,
                options: const [
                  'All departments',
                  'Clinical Services',
                  'Nursing',
                  'Technology',
                ],
                onSelected: (value) => setState(() => department = value),
              ),
              _DashboardFilterMenu(
                label: 'Source',
                value: source,
                options: const [
                  'All sources',
                  'Career Site',
                  'LinkedIn',
                  'Facebook',
                  'Instagram',
                ],
                onSelected: (value) => setState(() => source = value),
              ),
              _DashboardFilterMenu(
                label: 'Location',
                value: location,
                options: const ['Cairo / regional', 'Cairo', 'Regional'],
                onSelected: (value) => setState(() => location = value),
              ),
              const SizedBox(width: 8),
              Text(
                enterpriseTx(
                  context,
                  'Source: in-memory demo · refreshed now · DEMO / MOCK',
                ),
                style: TextStyle(
                  fontSize: 12,
                  color: context.tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) => GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: box.maxWidth >= 1020
                ? 4
                : box.maxWidth >= 760
                ? 2
                : 1,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: box.maxWidth >= 1020 ? 1.1 : 2.2,
            children: [
              const EnterpriseMetric(
                label: 'Time to hire',
                value: '21.8d',
                delta: '2.4d below target',
                icon: Icons.speed_outlined,
                color: Brand.success,
                description: 'Target: 24 days',
              ),
              const EnterpriseMetric(
                label: 'Offer acceptance',
                value: '82%',
                delta: '+5pp vs prior period',
                icon: Icons.handshake_outlined,
                color: Brand.teal,
                description: 'Target: 80%',
              ),
              EnterpriseMetric(
                label: 'Qualified applications',
                value: '$applications',
                delta: source == 'All sources'
                    ? 'All recruitment sources'
                    : '$source attribution',
                icon: Icons.groups_outlined,
                color: Brand.blue,
                description: 'Current source selection',
              ),
              const EnterpriseMetric(
                label: 'SLA compliance',
                value: '91%',
                delta: '3 stages at risk',
                icon: Icons.timer_outlined,
                color: Brand.warning,
                description: 'Target: 95%',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final trend = _HiringTrendPanel(
              values: trendValues,
              period: period,
              department: department,
              source: source,
            );
            final insights = EnterprisePanel(
              title: 'Board narrative',
              subtitle: 'Decision insights generated from demo data',
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Narrative(
                    'Risk',
                    'Feedback turnaround is below target in Clinical Services.',
                    Brand.danger,
                  ),
                  SizedBox(height: 16),
                  _Narrative(
                    'Opportunity',
                    'LinkedIn contributes the highest qualified application volume.',
                    Brand.blue,
                  ),
                  SizedBox(height: 16),
                  _Narrative(
                    'Action',
                    'Increase panel availability for nursing requisitions this week.',
                    Brand.teal,
                  ),
                ],
              ),
            );
            return box.maxWidth >= 1050
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: trend),
                      const SizedBox(width: 16),
                      Expanded(flex: 3, child: insights),
                    ],
                  )
                : Column(
                    children: [trend, const SizedBox(height: 16), insights],
                  );
          },
        ),
        const SizedBox(height: 16),
        EnterprisePanel(
          title: 'Source conversion matrix',
          subtitle:
              'Views → clicks → applications · decision-ready attribution',
          padding: EdgeInsets.zero,
          child: LayoutBuilder(
            builder: (context, box) => box.maxWidth < 980
                ? _SourceConversionCards(channels: channels)
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: [
                        DataColumn(
                          label: Text(enterpriseTx(context, 'SOURCE')),
                        ),
                        DataColumn(label: Text(enterpriseTx(context, 'VIEWS'))),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'CLICKS')),
                        ),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'APPLICATIONS')),
                        ),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'CONVERSION')),
                        ),
                        DataColumn(
                          label: Text(enterpriseTx(context, 'RECOMMENDATION')),
                        ),
                      ],
                      rows: channels
                          .map((channel) => _sourceRow(context, channel))
                          .toList(),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  DataRow _sourceRow(BuildContext context, ChannelMetric channel) => DataRow(
    cells: [
      DataCell(
        Text(
          channel.channel,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      DataCell(Text('${channel.views}')),
      DataCell(Text('${channel.clicks}')),
      DataCell(Text('${channel.applications}')),
      DataCell(Text('${(channel.conversion * 100).toStringAsFixed(1)}%')),
      DataCell(
        Text(
          enterpriseTx(
            context,
            channel.conversion > .3
                ? 'Scale investment'
                : 'Optimize conversion',
          ),
          style: TextStyle(
            color: channel.conversion > .3 ? Brand.success : Brand.warning,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

class _DashboardFilterMenu extends StatelessWidget {
  const _DashboardFilterMenu({
    required this.label,
    required this.value,
    required this.options,
    required this.onSelected,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${enterpriseTx(context, label)}: ${enterpriseTx(context, value)}',
    child: Tooltip(
      message:
          '${enterpriseTx(context, label)}: ${enterpriseTx(context, value)}',
      child: PopupMenuButton<String>(
        onSelected: onSelected,
        itemBuilder: (context) => options
            .map(
              (option) => CheckedPopupMenuItem<String>(
                value: option,
                checked: option == value,
                child: Text(enterpriseTx(context, option)),
              ),
            )
            .toList(),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 7, 8, 7),
          decoration: BoxDecoration(
            color: context.tokens.surfaceStrong,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: context.tokens.borderSubtle),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${enterpriseTx(context, label)}: ',
                style: TextStyle(
                  fontSize: 11,
                  color: context.tokens.textTertiary,
                ),
              ),
              Text(
                enterpriseTx(context, value),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.expand_more, size: 16),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SourceConversionCards extends StatelessWidget {
  const _SourceConversionCards({required this.channels});

  final List<ChannelMetric> channels;

  @override
  Widget build(BuildContext context) => Column(
    children: channels
        .map(
          (channel) => Semantics(
            label:
                '${channel.channel}: ${channel.views} views, ${channel.clicks} clicks, ${channel.applications} applications, ${(channel.conversion * 100).toStringAsFixed(1)} percent conversion',
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Theme.of(context).dividerColor),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          channel.channel,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      StatusPill(
                        '${(channel.conversion * 100).toStringAsFixed(1)}% conversion',
                        channel.conversion > .3 ? Brand.success : Brand.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _SourceDatum('VIEWS', '${channel.views}'),
                      _SourceDatum('CLICKS', '${channel.clicks}'),
                      _SourceDatum('APPLICATIONS', '${channel.applications}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    enterpriseTx(
                      context,
                      channel.conversion > .3
                          ? 'Scale investment'
                          : 'Optimize conversion',
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      color: channel.conversion > .3
                          ? Brand.success
                          : Brand.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .toList(),
  );
}

class _SourceDatum extends StatelessWidget {
  const _SourceDatum(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        enterpriseTx(context, label),
        style: TextStyle(fontSize: 11, color: context.tokens.textSecondary),
      ),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
    ],
  );
}

class _Narrative extends StatelessWidget {
  const _Narrative(this.label, this.text, this.color);
  final String label, text;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 8,
        height: 8,
        margin: const EdgeInsets.only(top: 5),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style,
            children: [
              TextSpan(
                text: '${enterpriseTx(context, label)} · ',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: enterpriseTx(context, text)),
            ],
          ),
        ),
      ),
    ],
  );
}

class _HiringTrendPanel extends StatefulWidget {
  const _HiringTrendPanel({
    required this.values,
    required this.period,
    required this.department,
    required this.source,
  });

  final List<int> values;
  final String period;
  final String department;
  final String source;

  @override
  State<_HiringTrendPanel> createState() => _HiringTrendPanelState();
}

class _HiringTrendPanelState extends State<_HiringTrendPanel> {
  bool showTable = false;
  int? selectedMonth;
  static const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul'];

  @override
  Widget build(BuildContext context) {
    final selection = [
      enterpriseTx(context, widget.period),
      enterpriseTx(context, widget.department),
      enterpriseTx(context, widget.source),
    ].join(' · ');
    return EnterprisePanel(
      title: 'Hiring trend',
      subtitle: 'Interactive monthly hiring trend · DEMO / MOCK',
      action: TextButton.icon(
        onPressed: () => setState(() => showTable = !showTable),
        icon: Icon(
          showTable ? Icons.bar_chart_outlined : Icons.table_rows_outlined,
          size: 17,
        ),
        label: Text(
          enterpriseTx(context, showTable ? 'View chart' : 'View data table'),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: '${enterpriseTx(context, 'Selection')}: $selection',
            child: Text(
              '${enterpriseTx(context, 'Selection')}: $selection',
              style: TextStyle(
                fontSize: 12,
                color: context.tokens.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            child: showTable
                ? _TrendDataTable(
                    key: const ValueKey('trend-table'),
                    months: months,
                    values: widget.values,
                    scope: selection,
                    selectedMonth: selectedMonth,
                    onSelect: _selectMonth,
                  )
                : _AccessibleTrendChart(
                    key: const ValueKey('trend-chart'),
                    months: months,
                    values: widget.values,
                    selectedMonth: selectedMonth,
                    onSelect: _selectMonth,
                  ),
          ),
          if (selectedMonth != null) ...[
            const SizedBox(height: 12),
            StateNotice(
              title:
                  '${months[selectedMonth!]} ${enterpriseTx(context, 'drill-down')}',
              message:
                  '${widget.values[selectedMonth!]} ${enterpriseTx(context, 'hires')} · $selection · ${enterpriseTx(context, 'Demo data only')}',
              action: TextButton(
                onPressed: () => setState(() => selectedMonth = null),
                child: Text(enterpriseTx(context, 'Clear selection')),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _selectMonth(int index) => setState(() => selectedMonth = index);
}

class _AccessibleTrendChart extends StatelessWidget {
  const _AccessibleTrendChart({
    super.key,
    required this.months,
    required this.values,
    required this.selectedMonth,
    required this.onSelect,
  });

  final List<String> months;
  final List<int> values;
  final int? selectedMonth;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    const max = 60;
    return SizedBox(
      height: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                enterpriseTx(context, 'Hires'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                enterpriseTx(context, 'Axis: 0–60 hires / month'),
                style: TextStyle(
                  fontSize: 11,
                  color: context.tokens.textSecondary,
                ),
              ),
              const Spacer(),
              const Icon(Icons.circle, color: Brand.blue, size: 10),
              const SizedBox(width: 4),
              Text(
                enterpriseTx(context, 'Hires'),
                style: TextStyle(
                  fontSize: 11,
                  color: context.tokens.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(values.length, (index) {
                final value = values[index];
                return Expanded(
                  child: Tooltip(
                    message: '${months[index]} · $value hires',
                    child: Semantics(
                      button: true,
                      selected: selectedMonth == index,
                      label:
                          '${months[index]}: $value ${enterpriseTx(context, 'hires')}',
                      child: InkWell(
                        onTap: () => onSelect(index),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '$value',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    heightFactor: value / max,
                                    widthFactor: .72,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: selectedMonth == index
                                            ? context.tokens.success
                                            : context.tokens.info,
                                        border: selectedMonth == index
                                            ? Border.all(
                                                color: context.tokens.focusRing,
                                                width: 2,
                                              )
                                            : null,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(4),
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                months[index],
                                style: TextStyle(
                                  fontSize: 11,
                                  color: context.tokens.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendDataTable extends StatelessWidget {
  const _TrendDataTable({
    super.key,
    required this.months,
    required this.values,
    required this.scope,
    required this.selectedMonth,
    required this.onSelect,
  });

  final List<String> months;
  final List<int> values;
  final String scope;
  final int? selectedMonth;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 220,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: DataTable(
          columns: [
            DataColumn(label: Text(enterpriseTx(context, 'MONTH'))),
            DataColumn(label: Text(enterpriseTx(context, 'HIRES'))),
            DataColumn(label: Text(enterpriseTx(context, 'CHANGE VS PRIOR'))),
            DataColumn(label: Text(enterpriseTx(context, 'SCOPE'))),
          ],
          rows: List.generate(months.length, (index) {
            final delta = index == 0
                ? '—'
                : '${values[index] - values[index - 1] >= 0 ? '+' : ''}${values[index] - values[index - 1]}';
            return DataRow(
              selected: selectedMonth == index,
              onSelectChanged: (_) => onSelect(index),
              cells: [
                DataCell(Text(months[index])),
                DataCell(
                  Text(
                    '${values[index]}',
                    style: const TextStyle(
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                DataCell(Text(delta)),
                DataCell(
                  SizedBox(
                    width: 180,
                    child: Text(scope, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    ),
  );
}


class _RecentActivityFeed extends StatelessWidget {
  const _RecentActivityFeed();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.history, color: Colors.blueGrey.shade700, size: 20),
                ),
                const SizedBox(width: 16),
                Text('Recent Activity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF0A2540))),
              ],
            ),
            const SizedBox(height: 32),
            _ActivityRow(time: '10m ago', actor: 'Dr. Karim Nassar', action: 'submitted feedback for', target: 'Omar Farouk', isFirst: true),
            _ActivityRow(time: '1h ago', actor: 'Sarah Mostafa', action: 'moved', target: 'Mariam Hassan', suffix: 'to Interview Stage'),
            _ActivityRow(time: '3h ago', actor: 'System', action: 'auto-published', target: 'Senior Oncology Nurse (REQ-042)', isLast: true),
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.time, required this.actor, required this.action, required this.target, this.suffix, this.isFirst = false, this.isLast = false});
  final String time;
  final String actor;
  final String action;
  final String target;
  final String? suffix;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 60,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(time, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: Colors.blue.shade400, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2))),
              if (!isLast) Expanded(child: Container(width: 2, color: Colors.grey.shade200)),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(color: Color(0xFF0A2540), fontSize: 15, height: 1.4),
                  children: [
                    TextSpan(text: actor, style: const TextStyle(fontWeight: FontWeight.bold)),
                    TextSpan(text: ' $action '),
                    TextSpan(text: target, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                    if (suffix != null) TextSpan(text: ' $suffix'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightsFeed extends StatelessWidget {
  const _InsightsFeed({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Today's Focus", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFF0A2540))),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _InsightCard(
                icon: Icons.group_add,
                color: Brand.teal,
                title: '3 Candidates',
                text: 'Waiting for Interview Feedback',
                actionText: 'Review now',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _InsightCard(
                icon: Icons.campaign,
                color: Brand.blue,
                title: '2 Requisitions',
                text: 'Pending Publication',
                actionText: 'Publish now',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _InsightCard(
                icon: Icons.trending_up,
                color: Brand.gold,
                title: 'SLA Alert',
                text: 'Nursing reqs are aging',
                actionText: 'View metrics',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InsightCard extends StatefulWidget {
  const _InsightCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
    required this.actionText,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String text;
  final String actionText;

  @override
  State<_InsightCard> createState() => _InsightCardState();
}

class _InsightCardState extends State<_InsightCard> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _hover ? widget.color : Colors.grey.shade200),
          boxShadow: [
            if (_hover) BoxShadow(color: widget.color.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: widget.color.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(widget.icon, color: widget.color),
            ),
            const SizedBox(height: 16),
            Text(widget.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(widget.text, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(widget.actionText, style: TextStyle(color: widget.color, fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward, color: widget.color, size: 16),
              ],
            )
          ],
        ),
      ),
    );
  }
}
