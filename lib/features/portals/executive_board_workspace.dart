import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';

/// Board-facing, read-only workforce intelligence.  This presentation layer
/// deliberately derives every signal from the session-scoped [DemoStore] or a
/// visible mock calculation; it never mutates recruitment state.
class EnterpriseExecutiveBoardWorkspace extends StatefulWidget {
  const EnterpriseExecutiveBoardWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseExecutiveBoardWorkspace> createState() =>
      _EnterpriseExecutiveBoardWorkspaceState();
}

class _EnterpriseExecutiveBoardWorkspaceState
    extends State<EnterpriseExecutiveBoardWorkspace> {
  String _period = 'FY 2026';
  String _department = 'All departments';
  String _source = 'All sources';
  String _recruiter = 'All recruiters';
  String _manager = 'All hiring managers';
  DateTime _refreshedAt = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final filters = _BoardFilters(
      period: _period,
      department: _department,
      source: _source,
      recruiter: _recruiter,
      manager: _manager,
    );
    final data = _BoardData.fromStore(widget.store, filters);

    return FocusTraversalGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BoardHeader(
            onExport: () => _showExportDialog(context, data),
            onRefresh: () {
              setState(() => _refreshedAt = DateTime.now());
              _boardToast(
                context,
                _bt(
                  context,
                  'Board data view refreshed · in-memory records unchanged',
                  'تم تحديث عرض بيانات مجلس الإدارة · سجلات الذاكرة لم تتغير',
                ),
              );
            },
          ),
          _BoardFilterBar(
            filters: filters,
            refreshedAt: _refreshedAt,
            onPeriod: (value) => setState(() => _period = value),
            onDepartment: (value) => setState(() => _department = value),
            onSource: (value) => setState(() => _source = value),
            onRecruiter: (value) => setState(() => _recruiter = value),
            onManager: (value) => setState(() => _manager = value),
            onReset: () => setState(() {
              _period = 'FY 2026';
              _department = 'All departments';
              _source = 'All sources';
              _recruiter = 'All recruiters';
              _manager = 'All hiring managers';
            }),
          ),
          const SizedBox(height: 16),
          _BoardKpiStrip(data: data),
          const SizedBox(height: 16),
          _BoardSplit(
            primary: _BoardFunnelPanel(data: data),
            secondary: _BoardNarrativePanel(data: data),
          ),
          const SizedBox(height: 16),
          _BoardSplit(
            primary: _BoardHiringTrendPanel(data: data),
            secondary: _BoardOwnershipPerformancePanel(data: data),
          ),
          const SizedBox(height: 16),
          _BoardSplit(
            primary: _BoardSourceJourneyPanel(data: data),
            secondary: _BoardStageDurationPanel(data: data),
          ),
          const SizedBox(height: 16),
          _BoardSplit(
            primary: _BoardDepartmentPanel(data: data),
            secondary: _BoardOperationalSignalsPanel(data: data),
          ),
          _BoardDisclosure(refreshedAt: _refreshedAt),
        ],
      ),
    );
  }
}

String _bt(BuildContext context, String english, String arabic) =>
    tx(context, english, arabic);

class _BoardFilters {
  const _BoardFilters({
    required this.period,
    required this.department,
    required this.source,
    required this.recruiter,
    required this.manager,
  });

  final String period;
  final String department;
  final String source;
  final String recruiter;
  final String manager;
}

class _BoardHeader extends StatelessWidget {
  const _BoardHeader({required this.onExport, required this.onRefresh});

  final VoidCallback onExport;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxWidth < 720;
        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _bt(
                context,
                'Executive / Workforce intelligence',
                'الإدارة التنفيذية / ذكاء القوى العاملة',
              ),
              style: TextStyle(
                fontSize: 12,
                color: context.tokens.textTertiary,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              _bt(
                context,
                'BOARD RECRUITMENT INTELLIGENCE',
                'ذكاء التوظيف لمجلس الإدارة',
              ),
              style: TextStyle(
                fontSize: 11,
                letterSpacing: Directionality.of(context) == TextDirection.rtl
                    ? 0
                    : .9,
                fontWeight: FontWeight.w800,
                color: context.tokens.info,
              ),
            ),
            const SizedBox(height: 6),
            Semantics(
              header: true,
              child: Text(
                _bt(
                  context,
                  'Workforce performance & hiring risk',
                  'أداء القوى العاملة ومخاطر التوظيف',
                ),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.tokens.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              _bt(
                context,
                'Decision-ready view of demand, conversion, service performance, and recruitment investment at CCHF 57357.',
                'عرض جاهز للقرار للطلب والتحويل وأداء الخدمة واستثمار التوظيف في مستشفى 57357.',
              ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.tokens.textSecondary,
              ),
            ),
          ],
        );
        final actions = Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const DemoBadge(),
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(_bt(context, 'Refresh view', 'تحديث العرض')),
            ),
            FilledButton.icon(
              onPressed: onExport,
              icon: const Icon(Icons.ios_share_outlined, size: 18),
              label: Text(
                _bt(context, 'Export board pack', 'تصدير حزمة المجلس'),
              ),
            ),
          ],
        );
        return compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [heading, const SizedBox(height: 14), actions],
              )
            : Row(
                children: [
                  Expanded(child: heading),
                  const SizedBox(width: 18),
                  actions,
                ],
              );
      },
    ),
  );
}

class _BoardFilterBar extends StatelessWidget {
  const _BoardFilterBar({
    required this.filters,
    required this.refreshedAt,
    required this.onPeriod,
    required this.onDepartment,
    required this.onSource,
    required this.onRecruiter,
    required this.onManager,
    required this.onReset,
  });

  final _BoardFilters filters;
  final DateTime refreshedAt;
  final ValueChanged<String> onPeriod;
  final ValueChanged<String> onDepartment;
  final ValueChanged<String> onSource;
  final ValueChanged<String> onRecruiter;
  final ValueChanged<String> onManager;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: _bt(context, 'Board report filters', 'فلاتر تقرير مجلس الإدارة'),
    child: _BoardPanel(
      title: _bt(context, 'Reporting context', 'سياق التقرير'),
      subtitle: _bt(
        context,
        'All selections update the in-memory board view only.',
        'تحدّث جميع الاختيارات عرض المجلس داخل الذاكرة فقط.',
      ),
      padding: const EdgeInsets.all(12),
      action: TextButton.icon(
        onPressed: onReset,
        icon: const Icon(Icons.restart_alt_rounded, size: 17),
        label: Text(_bt(context, 'Reset filters', 'إعادة ضبط الفلاتر')),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _BoardMenu(
            icon: Icons.calendar_today_outlined,
            label: _bt(context, 'Period', 'الفترة'),
            value: filters.period,
            options: const ['FY 2026', 'Q3 2026', 'Last 90 days'],
            display: (value) => _boardPeriod(context, value),
            onSelected: onPeriod,
          ),
          _BoardMenu(
            icon: Icons.account_tree_outlined,
            label: _bt(context, 'Department', 'القسم'),
            value: filters.department,
            options: const [
              'All departments',
              'Clinical Services',
              'Nursing',
              'Technology',
            ],
            display: (value) => _boardDepartment(context, value),
            onSelected: onDepartment,
          ),
          _BoardMenu(
            icon: Icons.hub_outlined,
            label: _bt(context, 'Source', 'المصدر'),
            value: filters.source,
            options: const [
              'All sources',
              'Career Site',
              'LinkedIn',
              'Facebook',
              'Instagram',
            ],
            display: (value) => _boardSource(context, value),
            onSelected: onSource,
          ),
          _BoardMenu(
            icon: Icons.badge_outlined,
            label: _bt(context, 'Recruiter', 'مسؤول التوظيف'),
            value: filters.recruiter,
            options: const [
              'All recruiters',
              'Sarah Mostafa',
              'Mona Adel',
              'Ahmed Nour',
            ],
            display: (value) => _boardRecruiter(context, value),
            onSelected: onRecruiter,
          ),
          _BoardMenu(
            icon: Icons.people_outline_rounded,
            label: _bt(context, 'Hiring manager', 'مدير التوظيف'),
            value: filters.manager,
            options: const [
              'All hiring managers',
              'Dr. Karim Nassar',
              'Dr. Hala Fathy',
              'Dr. Salma Youssef',
            ],
            display: (value) => _boardManager(context, value),
            onSelected: onManager,
          ),
          Container(
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsetsDirectional.fromSTEB(10, 7, 10, 7),
            decoration: BoxDecoration(
              color: context.tokens.surfaceSubtle,
              border: Border.all(color: context.tokens.borderSubtle),
              borderRadius: BorderRadius.circular(EnterpriseRadius.control),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.update_rounded,
                  size: 16,
                  color: context.tokens.textTertiary,
                ),
                const SizedBox(width: 6),
                Text(
                  _bt(
                    context,
                    'Refreshed ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(refreshedAt))}',
                    'تم التحديث ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(refreshedAt))}',
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: context.tokens.textSecondary,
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

class _BoardMenu extends StatelessWidget {
  const _BoardMenu({
    required this.icon,
    required this.label,
    required this.value,
    required this.options,
    required this.display,
    required this.onSelected,
  });

  final IconData icon;
  final String label;
  final String value;
  final List<String> options;
  final String Function(String) display;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final shown = display(value);
    return Semantics(
      button: true,
      label: '$label: $shown',
      child: PopupMenuButton<String>(
        tooltip: label,
        onSelected: onSelected,
        itemBuilder: (context) => options
            .map(
              (option) => CheckedPopupMenuItem<String>(
                value: option,
                checked: option == value,
                child: Text(display(option)),
              ),
            )
            .toList(growable: false),
        child: Container(
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsetsDirectional.fromSTEB(10, 7, 7, 7),
          decoration: BoxDecoration(
            color: context.tokens.surfaceSubtle,
            border: Border.all(color: context.tokens.borderSubtle),
            borderRadius: BorderRadius.circular(EnterpriseRadius.control),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: context.tokens.textSecondary),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 154),
                child: Text(
                  shown,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 17,
                color: context.tokens.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoardKpiStrip extends StatelessWidget {
  const _BoardKpiStrip({required this.data});
  final _BoardData data;

  @override
  Widget build(BuildContext context) {
    final items = [
      _BoardKpi(
        _bt(context, 'Time to hire', 'الوقت حتى التعيين'),
        '${data.timeToHire.toStringAsFixed(1)}d',
        _bt(
          context,
          '${(24 - data.timeToHire).abs().toStringAsFixed(1)}d ${data.timeToHire <= 24 ? 'below' : 'above'} target',
          '${(24 - data.timeToHire).abs().toStringAsFixed(1)} يوم ${data.timeToHire <= 24 ? 'أقل من' : 'أعلى من'} الهدف',
        ),
        Icons.speed_outlined,
        data.timeToHire <= 24 ? context.tokens.success : context.tokens.warning,
      ),
      _BoardKpi(
        _bt(context, 'Cost per hire', 'تكلفة التعيين'),
        _boardEgp(data.costPerHire),
        _bt(context, 'fully loaded mock estimate', 'تقدير تجريبي شامل'),
        Icons.account_balance_wallet_outlined,
        context.tokens.info,
      ),
      _BoardKpi(
        _bt(context, 'Offer acceptance', 'قبول العروض'),
        '${data.offerAcceptance.toStringAsFixed(0)}%',
        _bt(
          context,
          '${data.interviewToOffer}% interview → offer',
          '${data.interviewToOffer}٪ مقابلة ← عرض',
        ),
        Icons.handshake_outlined,
        context.tokens.success,
      ),
      _BoardKpi(
        _bt(context, 'SLA performance', 'أداء SLA'),
        '${data.slaPerformance}%',
        _bt(
          context,
          '${data.slaRisk} stages need attention',
          '${data.slaRisk} مراحل تحتاج اهتمامًا',
        ),
        Icons.timer_outlined,
        data.slaRisk == 0 ? context.tokens.success : context.tokens.warning,
      ),
      _BoardKpi(
        _bt(context, 'Open positions', 'الوظائف المفتوحة'),
        '${data.openPositions}',
        _bt(
          context,
          '${data.openPositionsClinical} clinical priority',
          '${data.openPositionsClinical} أولوية سريرية',
        ),
        Icons.work_outline_rounded,
        context.tokens.info,
      ),
      _BoardKpi(
        _bt(context, 'Budget utilization', 'استخدام الميزانية'),
        '${data.budgetUtilization}%',
        _bt(
          context,
          '${_boardEgp(data.budgetCommitted)} committed',
          '${_boardEgp(data.budgetCommitted)} ملتزم بها',
        ),
        Icons.pie_chart_outline_rounded,
        data.budgetUtilization <= 85
            ? context.tokens.success
            : context.tokens.warning,
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 700) {
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: items
                .map(
                  (item) =>
                      SizedBox(width: 210, child: _BoardKpiCell(item: item)),
                )
                .toList(growable: false),
          );
        }
        return Container(
          decoration: BoxDecoration(
            color: context.tokens.surfaceBase,
            border: Border.all(color: context.tokens.borderSubtle),
            borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
          ),
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: index == items.length - 1
                          ? null
                          : BorderDirectional(
                              end: BorderSide(
                                color: context.tokens.borderSubtle,
                              ),
                            ),
                    ),
                    child: _BoardKpiCell(item: items[index], connected: true),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _BoardKpi {
  const _BoardKpi(this.label, this.value, this.detail, this.icon, this.color);
  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;
}

class _BoardKpiCell extends StatelessWidget {
  const _BoardKpiCell({required this.item, this.connected = false});
  final _BoardKpi item;
  final bool connected;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${item.label}: ${item.value}. ${item.detail}',
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(13, 13, 11, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, size: 17, color: item.color),
          ),
          const SizedBox(height: 10),
          Text(
            item.value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.tokens.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: context.tokens.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.detail,
            maxLines: connected ? 2 : 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: context.tokens.textSecondary),
          ),
        ],
      ),
    ),
  );
}

class _BoardSplit extends StatelessWidget {
  const _BoardSplit({required this.primary, required this.secondary});
  final Widget primary;
  final Widget secondary;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth >= 720
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 8, child: primary),
              const SizedBox(width: 16),
              Expanded(flex: 4, child: secondary),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [primary, const SizedBox(height: 16), secondary],
          ),
  );
}

class _BoardPanel extends StatelessWidget {
  const _BoardPanel({
    required this.title,
    required this.child,
    this.subtitle,
    this.action,
    this.padding = const EdgeInsets.all(16),
  });
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? action;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: title,
    child: Container(
      decoration: BoxDecoration(
        color: context.tokens.surfaceBase,
        border: Border.all(color: context.tokens.borderSubtle),
        borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
      ),
      child: Padding(
        padding: padding,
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
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: context.tokens.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 13,
                            color: context.tokens.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (action != null) ...[const SizedBox(width: 10), action!],
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    ),
  );
}

class _BoardData {
  const _BoardData({
    required this.filters,
    required this.sources,
    required this.funnel,
    required this.monthly,
    required this.yearly,
    required this.departments,
    required this.stageDurations,
    required this.timeToHire,
    required this.costPerHire,
    required this.offerAcceptance,
    required this.slaPerformance,
    required this.slaRisk,
    required this.openPositions,
    required this.openPositionsClinical,
    required this.budgetUtilization,
    required this.budgetCommitted,
    required this.interviewToOffer,
    required this.notificationDelivery,
    required this.rejectionReasons,
  });

  final _BoardFilters filters;
  final List<_BoardSourceMetric> sources;
  final List<_BoardFunnelStage> funnel;
  final List<int> monthly;
  final List<int> yearly;
  final List<_BoardDepartmentMetric> departments;
  final List<_BoardStageDuration> stageDurations;
  final double timeToHire;
  final int costPerHire;
  final double offerAcceptance;
  final int slaPerformance;
  final int slaRisk;
  final int openPositions;
  final int openPositionsClinical;
  final int budgetUtilization;
  final int budgetCommitted;
  final int interviewToOffer;
  final List<_BoardDeliveryMetric> notificationDelivery;
  final List<_BoardReason> rejectionReasons;

  int get sourceViews => sources.fold(0, (sum, item) => sum + item.views);
  int get sourceClicks => sources.fold(0, (sum, item) => sum + item.clicks);
  int get applications =>
      sources.fold(0, (sum, item) => sum + item.applications);

  factory _BoardData.fromStore(DemoStore store, _BoardFilters filters) {
    final periodFactor = switch (filters.period) {
      'Q3 2026' => .68,
      'Last 90 days' => .42,
      _ => 1.0,
    };
    final departmentFactor = switch (filters.department) {
      'Clinical Services' => .48,
      'Nursing' => .35,
      'Technology' => .22,
      _ => 1.0,
    };
    final recruiterFactor = switch (filters.recruiter) {
      'Sarah Mostafa' => .46,
      'Mona Adel' => .32,
      'Ahmed Nour' => .24,
      _ => 1.0,
    };
    final managerFactor = switch (filters.manager) {
      'Dr. Karim Nassar' => .38,
      'Dr. Hala Fathy' => .31,
      'Dr. Salma Youssef' => .27,
      _ => 1.0,
    };
    final scale =
        periodFactor * departmentFactor * recruiterFactor * managerFactor;
    int scaled(num value, {int minimum = 0}) =>
        math.max(minimum, (value * scale).round());
    final selectedChannels = filters.source == 'All sources'
        ? store.channels
        : store.channels
              .where((item) => item.channel == filters.source)
              .toList();
    final sources = selectedChannels
        .map(
          (item) => _BoardSourceMetric(
            channel: item.channel,
            views: scaled(item.views, minimum: 1),
            clicks: scaled(item.clicks),
            applications: scaled(item.applications),
          ),
        )
        .toList(growable: false);
    final applications = sources.fold(
      0,
      (sum, item) => sum + item.applications,
    );
    final interviews = scaled(applications * .36, minimum: 1);
    final offers = scaled(interviews * .27, minimum: 1);
    final hires = scaled(offers * .74, minimum: 1);
    final departmentFilterActive = filters.department != 'All departments';
    final baseOpen = departmentFilterActive
        ? store.requisitions
              .where((item) => item.department == filters.department)
              .length
        : store.requisitions
              .where((item) => item.stage != RequisitionStage.closed)
              .length;
    final openPositions = math.max(1, scaled(baseOpen == 0 ? 7 : baseOpen));
    final risk = store.sla
        .where((item) => item.state != SlaState.healthy)
        .length;
    final timeOffset = switch (filters.department) {
      'Clinical Services' => 1.8,
      'Nursing' => 1.1,
      'Technology' => -.8,
      _ => 0.0,
    };
    final timeToHire =
        21.8 + timeOffset + (filters.source == 'All sources' ? 0 : -.6);
    final deliveryCounts = <DeliveryState, int>{
      for (final state in DeliveryState.values)
        state: store.notifications.where((item) => item.status == state).length,
    };
    return _BoardData(
      filters: filters,
      sources: sources,
      funnel: [
        _BoardFunnelStage(
          'Applied',
          'تم التقديم',
          applications,
          '100%',
          '0.7d',
          Brand.blue,
        ),
        _BoardFunnelStage(
          'HR review',
          'مراجعة الموارد البشرية',
          scaled(applications * .63),
          '63%',
          '1.9d',
          Brand.teal,
        ),
        _BoardFunnelStage(
          'Interview',
          'مقابلة',
          interviews,
          '57%',
          '4.4d',
          Brand.gold,
        ),
        _BoardFunnelStage('Offer', 'عرض', offers, '27%', '2.2d', Brand.warning),
        _BoardFunnelStage(
          'Hired',
          'تم التعيين',
          hires,
          '74%',
          '1.2d',
          Brand.success,
        ),
      ],
      monthly: [
        24,
        31,
        28,
        39,
        45,
        42,
        54,
      ].map((value) => scaled(value, minimum: 1)).toList(),
      yearly: [
        188,
        214,
        236,
        258,
        274,
      ].map((value) => scaled(value, minimum: 1)).toList(),
      departments: [
        _BoardDepartmentMetric(
          'Clinical Services',
          'الخدمات السريرية',
          scaled(12, minimum: 1),
          scaled(7, minimum: 1),
          78,
        ),
        _BoardDepartmentMetric(
          'Nursing',
          'التمريض',
          scaled(9, minimum: 1),
          scaled(5, minimum: 1),
          82,
        ),
        _BoardDepartmentMetric(
          'Technology',
          'التقنية',
          scaled(6, minimum: 1),
          scaled(3, minimum: 1),
          88,
        ),
        _BoardDepartmentMetric(
          'Laboratory',
          'المختبرات',
          scaled(5, minimum: 1),
          scaled(2, minimum: 1),
          90,
        ),
      ],
      stageDurations: const [
        _BoardStageDuration(
          'HR review',
          'مراجعة الموارد البشرية',
          '1.9d',
          .42,
          Brand.teal,
        ),
        _BoardStageDuration('Scheduling', 'الجدولة', '2.7d', .57, Brand.gold),
        _BoardStageDuration(
          'Interview',
          'المقابلة',
          '4.4d',
          .88,
          Brand.warning,
        ),
        _BoardStageDuration('Feedback', 'التقييم', '1.3d', .31, Brand.blue),
        _BoardStageDuration(
          'Offer acceptance',
          'قبول العرض',
          '3.1d',
          .62,
          Brand.teal,
        ),
      ],
      timeToHire: timeToHire,
      costPerHire: scaled(24500, minimum: 1000),
      offerAcceptance: 82 + (filters.source == 'LinkedIn' ? 3 : 0),
      slaPerformance: math.max(75, 95 - risk * 2),
      slaRisk: risk,
      openPositions: openPositions,
      openPositionsClinical: math.max(1, scaled(4)),
      budgetUtilization: math.min(
        96,
        74 + (filters.department == 'Clinical Services' ? 8 : 0),
      ),
      budgetCommitted: scaled(1840000, minimum: 100000),
      interviewToOffer: interviews == 0
          ? 0
          : ((offers / interviews) * 100).round(),
      notificationDelivery: [
        _BoardDeliveryMetric(
          'Email',
          'البريد الإلكتروني',
          deliveryCounts[DeliveryState.delivered]! +
              deliveryCounts[DeliveryState.read]!,
          96,
          Brand.success,
        ),
        _BoardDeliveryMetric(
          'WhatsApp',
          'واتساب',
          deliveryCounts[DeliveryState.delivered]!,
          94,
          Brand.teal,
        ),
        _BoardDeliveryMetric(
          'SMS',
          'رسالة نصية',
          deliveryCounts[DeliveryState.pending]! + 4,
          89,
          Brand.warning,
        ),
        _BoardDeliveryMetric(
          'In-App',
          'داخل التطبيق',
          deliveryCounts[DeliveryState.read]! + 7,
          98,
          Brand.blue,
        ),
      ],
      rejectionReasons: const [
        _BoardReason('Role-specific experience', 'خبرة متخصصة في الدور', 31),
        _BoardReason('Compensation alignment', 'مواءمة التعويضات', 24),
        _BoardReason('Assessment result', 'نتيجة التقييم', 19),
        _BoardReason('Availability', 'الإتاحة', 13),
      ],
    );
  }
}

class _BoardSourceMetric {
  const _BoardSourceMetric({
    required this.channel,
    required this.views,
    required this.clicks,
    required this.applications,
  });
  final String channel;
  final int views;
  final int clicks;
  final int applications;
  double get conversion => clicks == 0 ? 0 : applications / clicks;
}

class _BoardFunnelStage {
  const _BoardFunnelStage(
    this.english,
    this.arabic,
    this.count,
    this.conversion,
    this.duration,
    this.color,
  );
  final String english;
  final String arabic;
  final int count;
  final String conversion;
  final String duration;
  final Color color;
  String label(BuildContext context) => _bt(context, english, arabic);
}

class _BoardDepartmentMetric {
  const _BoardDepartmentMetric(
    this.english,
    this.arabic,
    this.open,
    this.hires,
    this.sla,
  );
  final String english;
  final String arabic;
  final int open;
  final int hires;
  final int sla;
  String label(BuildContext context) => _bt(context, english, arabic);
}

class _BoardStageDuration {
  const _BoardStageDuration(
    this.english,
    this.arabic,
    this.duration,
    this.ratio,
    this.color,
  );
  final String english;
  final String arabic;
  final String duration;
  final double ratio;
  final Color color;
  String label(BuildContext context) => _bt(context, english, arabic);
}

class _BoardDeliveryMetric {
  const _BoardDeliveryMetric(
    this.english,
    this.arabic,
    this.events,
    this.rate,
    this.color,
  );
  final String english;
  final String arabic;
  final int events;
  final int rate;
  final Color color;
  String label(BuildContext context) => _bt(context, english, arabic);
}

class _BoardReason {
  const _BoardReason(this.english, this.arabic, this.value);
  final String english;
  final String arabic;
  final int value;
  String label(BuildContext context) => _bt(context, english, arabic);
}

String _boardEgp(int value) {
  if (value >= 1000000) return 'EGP ${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return 'EGP ${(value / 1000).toStringAsFixed(1)}K';
  return 'EGP $value';
}

String _boardPeriod(BuildContext context, String value) => switch (value) {
  'FY 2026' => _bt(context, 'FY 2026', 'السنة المالية 2026'),
  'Q3 2026' => _bt(context, 'Q3 2026', 'الربع الثالث 2026'),
  'Last 90 days' => _bt(context, 'Last 90 days', 'آخر 90 يومًا'),
  _ => value,
};

String _boardDepartment(BuildContext context, String value) => switch (value) {
  'All departments' => _bt(context, 'All departments', 'جميع الأقسام'),
  'Clinical Services' => _bt(context, 'Clinical Services', 'الخدمات السريرية'),
  'Nursing' => _bt(context, 'Nursing', 'التمريض'),
  'Technology' => _bt(context, 'Technology', 'التقنية'),
  _ => value,
};

String _boardSource(BuildContext context, String value) => switch (value) {
  'All sources' => _bt(context, 'All sources', 'جميع المصادر'),
  'Career Site' => _bt(context, 'Career Site', 'موقع الوظائف'),
  'LinkedIn' => _bt(context, 'LinkedIn', 'لينكدإن'),
  'Facebook' => _bt(context, 'Facebook', 'فيسبوك'),
  'Instagram' => _bt(context, 'Instagram', 'إنستغرام'),
  _ => value,
};

String _boardRecruiter(BuildContext context, String value) => switch (value) {
  'All recruiters' => _bt(context, 'All recruiters', 'جميع مسؤولي التوظيف'),
  'Sarah Mostafa' => _bt(context, 'Sarah Mostafa', 'سارة مصطفى'),
  'Mona Adel' => _bt(context, 'Mona Adel', 'منى عادل'),
  'Ahmed Nour' => _bt(context, 'Ahmed Nour', 'أحمد نور'),
  _ => value,
};

String _boardManager(BuildContext context, String value) => switch (value) {
  'All hiring managers' => _bt(
    context,
    'All hiring managers',
    'جميع مديري التوظيف',
  ),
  'Dr. Karim Nassar' => _bt(context, 'Dr. Karim Nassar', 'د. كريم نصار'),
  'Dr. Hala Fathy' => _bt(context, 'Dr. Hala Fathy', 'د. هالة فتحي'),
  'Dr. Salma Youssef' => _bt(context, 'Dr. Salma Youssef', 'د. سلمى يوسف'),
  _ => value,
};

class _BoardFunnelPanel extends StatefulWidget {
  const _BoardFunnelPanel({required this.data});
  final _BoardData data;

  @override
  State<_BoardFunnelPanel> createState() => _BoardFunnelPanelState();
}

class _BoardFunnelPanelState extends State<_BoardFunnelPanel> {
  bool _showTable = false;
  int? _selected;

  @override
  Widget build(BuildContext context) => _BoardPanel(
    title: _bt(
      context,
      'Recruitment funnel & conversion',
      'مسار التوظيف والتحويل',
    ),
    subtitle: _bt(
      context,
      'Applications to hires · volume, stage conversion, and median duration · DEMO / MOCK',
      'من الطلبات إلى التعيين · الحجم والتحويل بين المراحل والمدة الوسيطة · تجريبي',
    ),
    action: TextButton.icon(
      onPressed: () => setState(() => _showTable = !_showTable),
      icon: Icon(
        _showTable ? Icons.bar_chart_outlined : Icons.table_rows_outlined,
        size: 17,
      ),
      label: Text(
        _bt(
          context,
          _showTable ? 'Chart' : 'Table',
          _showTable ? 'رسم' : 'جدول',
        ),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : EnterpriseMotion.fast,
          child: _showTable
              ? _BoardFunnelTable(
                  key: const ValueKey('board-funnel-table'),
                  stages: widget.data.funnel,
                  selected: _selected,
                  onSelect: (value) => setState(() => _selected = value),
                )
              : _BoardFunnelChart(
                  key: const ValueKey('board-funnel-chart'),
                  stages: widget.data.funnel,
                  selected: _selected,
                  onSelect: (value) => setState(() => _selected = value),
                ),
        ),
        if (_selected != null) ...[
          const SizedBox(height: 12),
          _BoardSelectionNotice(stage: widget.data.funnel[_selected!]),
        ],
      ],
    ),
  );
}

class _BoardFunnelChart extends StatelessWidget {
  const _BoardFunnelChart({
    super.key,
    required this.stages,
    required this.selected,
    required this.onSelect,
  });
  final List<_BoardFunnelStage> stages;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Semantics(
    label: _bt(
      context,
      'Recruitment funnel chart showing applications through hires.',
      'مخطط مسار التوظيف يوضح الطلبات حتى التعيينات.',
    ),
    child: Column(
      children: [
        for (var index = 0; index < stages.length; index++)
          _BoardFunnelBar(
            stage: stages[index],
            maximum: stages.first.count,
            selected: index == selected,
            onTap: () => onSelect(index),
          ),
      ],
    ),
  );
}

class _BoardFunnelBar extends StatelessWidget {
  const _BoardFunnelBar({
    required this.stage,
    required this.maximum,
    required this.selected,
    required this.onTap,
  });
  final _BoardFunnelStage stage;
  final int maximum;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _boardTone(context, stage.color);
    return Semantics(
      button: true,
      selected: selected,
      label: _bt(
        context,
        '${stage.label(context)}: ${stage.count}, ${stage.conversion} conversion, ${stage.duration} median duration.',
        '${stage.label(context)}: ${stage.count}، تحويل ${stage.conversion}، مدة وسيطة ${stage.duration}.',
      ),
      child: Material(
        color: selected ? color.withValues(alpha: .08) : Colors.transparent,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(EnterpriseRadius.control),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 104,
                      child: Text(
                        stage.label(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: context.tokens.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: maximum == 0 ? 0 : stage.count / maximum,
                          minHeight: 13,
                          color: color,
                          backgroundColor: context.tokens.surfaceStrong,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 42,
                      child: Text(
                        MaterialLocalizations.of(
                          context,
                        ).formatDecimal(stage.count),
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 13,
                          fontFeatures: [FontFeature.tabularFigures()],
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 114, top: 3),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      _bt(
                        context,
                        '${stage.conversion} from previous stage · ${stage.duration} median',
                        '${stage.conversion} من المرحلة السابقة · الوسيط ${stage.duration}',
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        color: context.tokens.textSecondary,
                      ),
                    ),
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

class _BoardFunnelTable extends StatelessWidget {
  const _BoardFunnelTable({
    super.key,
    required this.stages,
    required this.selected,
    required this.onSelect,
  });
  final List<_BoardFunnelStage> stages;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      headingTextStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: context.tokens.textTertiary,
      ),
      columns: [
        DataColumn(label: Text(_bt(context, 'STAGE', 'المرحلة'))),
        DataColumn(label: Text(_bt(context, 'VOLUME', 'الحجم'))),
        DataColumn(label: Text(_bt(context, 'CONVERSION', 'التحويل'))),
        DataColumn(label: Text(_bt(context, 'MEDIAN', 'الوسيط'))),
      ],
      rows: List.generate(stages.length, (index) {
        final stage = stages[index];
        return DataRow(
          selected: selected == index,
          onSelectChanged: (_) => onSelect(index),
          cells: [
            DataCell(
              Text(
                stage.label(context),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            DataCell(_BoardNumber('${stage.count}')),
            DataCell(Text(stage.conversion)),
            DataCell(Text(stage.duration)),
          ],
        );
      }),
    ),
  );
}

class _BoardSelectionNotice extends StatelessWidget {
  const _BoardSelectionNotice({required this.stage});
  final _BoardFunnelStage stage;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: context.tokens.info.withValues(alpha: .09),
      border: Border.all(color: context.tokens.info.withValues(alpha: .24)),
      borderRadius: BorderRadius.circular(EnterpriseRadius.control),
    ),
    child: Text(
      _bt(
        context,
        '${stage.label(context)} drill-down selected · ${stage.count} items · ${stage.conversion} conversion · DEMO / MOCK',
        'تم اختيار تفاصيل ${stage.label(context)} · ${stage.count} عنصر · تحويل ${stage.conversion} · تجريبي',
      ),
      style: TextStyle(fontSize: 12, color: context.tokens.textPrimary),
    ),
  );
}

class _BoardNarrativePanel extends StatelessWidget {
  const _BoardNarrativePanel({required this.data});
  final _BoardData data;

  @override
  Widget build(BuildContext context) => _BoardPanel(
    title: _bt(context, 'Executive narrative', 'ملخص الإدارة التنفيذية'),
    subtitle: _bt(
      context,
      'What changed, where it matters, and the next leadership decision.',
      'ما الذي تغير، وأين يؤثر، وما هو القرار القيادي التالي.',
    ),
    child: Column(
      children: [
        _BoardNarrativeRow(
          title: _bt(context, 'Risk', 'مخاطر'),
          text: _bt(
            context,
            '${data.slaRisk} recruitment stages require attention; interview feedback remains the largest timing exposure.',
            '${data.slaRisk} مراحل توظيف تحتاج اهتمامًا؛ تقييم المقابلات ما زال أكبر تعرض زمني.',
          ),
          color: context.tokens.danger,
          icon: Icons.warning_amber_outlined,
        ),
        const SizedBox(height: 12),
        _BoardNarrativeRow(
          title: _bt(context, 'Opportunity', 'فرصة'),
          text: _bt(
            context,
            '${data.sources.isEmpty ? 'No selected source' : _boardSource(context, data.sources.first.channel)} is the strongest attributable demand signal in the current selection.',
            '${data.sources.isEmpty ? 'لا يوجد مصدر محدد' : _boardSource(context, data.sources.first.channel)} هو أقوى إشارة طلب منسوبة في الاختيار الحالي.',
          ),
          color: context.tokens.info,
          icon: Icons.insights_outlined,
        ),
        const SizedBox(height: 12),
        _BoardNarrativeRow(
          title: _bt(context, 'Board action', 'إجراء المجلس'),
          text: _bt(
            context,
            'Protect clinical panel capacity and approve targeted investment before the next demand peak.',
            'احمِ سعة اللجان السريرية واعتمد الاستثمار المستهدف قبل ذروة الطلب القادمة.',
          ),
          color: context.tokens.success,
          icon: Icons.task_alt_outlined,
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: context.tokens.surfaceSubtle,
            borderRadius: BorderRadius.circular(EnterpriseRadius.control),
          ),
          child: Row(
            children: [
              Icon(
                Icons.auto_graph_rounded,
                size: 17,
                color: context.tokens.textSecondary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  _bt(
                    context,
                    'Narrative derived from the active filter context · DEMO / MOCK',
                    'الملخص مشتق من سياق الفلاتر النشط · تجريبي',
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: context.tokens.textSecondary,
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

class _BoardNarrativeRow extends StatelessWidget {
  const _BoardNarrativeRow({
    required this.title,
    required this.text,
    required this.color,
    required this.icon,
  });
  final String title;
  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 17, color: color),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: RichText(
          text: TextSpan(
            style: TextStyle(fontSize: 13, color: context.tokens.textPrimary),
            children: [
              TextSpan(
                text: '$title · ',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              TextSpan(text: text),
            ],
          ),
        ),
      ),
    ],
  );
}

class _BoardHiringTrendPanel extends StatefulWidget {
  const _BoardHiringTrendPanel({required this.data});
  final _BoardData data;

  @override
  State<_BoardHiringTrendPanel> createState() => _BoardHiringTrendPanelState();
}

class _BoardHiringTrendPanelState extends State<_BoardHiringTrendPanel> {
  bool _yearly = false;
  bool _table = false;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final values = _yearly ? widget.data.yearly : widget.data.monthly;
    final labels = _yearly
        ? const ['2022', '2023', '2024', '2025', '2026']
        : const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul'];
    return _BoardPanel(
      title: _bt(context, 'Hiring trend', 'اتجاه التوظيف'),
      subtitle: _bt(
        context,
        '${_yearly ? 'Yearly' : 'Monthly'} hires · interactive chart and data table · DEMO / MOCK',
        '${_yearly ? 'تعيينات سنوية' : 'تعيينات شهرية'} · رسم وجدول بيانات تفاعليان · تجريبي',
      ),
      action: Wrap(
        spacing: 4,
        children: [
          IconButton(
            tooltip: _bt(
              context,
              _yearly ? 'Show monthly hiring' : 'Show yearly hiring',
              _yearly ? 'عرض التوظيف الشهري' : 'عرض التوظيف السنوي',
            ),
            onPressed: () => setState(() {
              _yearly = !_yearly;
              _selected = null;
            }),
            icon: Icon(
              _yearly
                  ? Icons.calendar_month_outlined
                  : Icons.calendar_view_month_outlined,
              size: 19,
            ),
          ),
          IconButton(
            tooltip: _bt(
              context,
              _table ? 'Show chart' : 'Show data table',
              _table ? 'عرض الرسم' : 'عرض جدول البيانات',
            ),
            onPressed: () => setState(() => _table = !_table),
            icon: Icon(
              _table ? Icons.bar_chart_outlined : Icons.table_rows_outlined,
              size: 19,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                label: Text(_bt(context, 'Monthly', 'شهري')),
              ),
              ButtonSegment(
                value: true,
                label: Text(_bt(context, 'Yearly', 'سنوي')),
              ),
            ],
            selected: {_yearly},
            onSelectionChanged: (values) => setState(() {
              _yearly = values.first;
              _selected = null;
            }),
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : EnterpriseMotion.fast,
            child: _table
                ? _BoardTrendTable(
                    key: const ValueKey('board-trend-table'),
                    labels: labels,
                    values: values,
                    selected: _selected,
                    onSelect: (value) => setState(() => _selected = value),
                  )
                : _BoardTrendChart(
                    key: const ValueKey('board-trend-chart'),
                    labels: labels,
                    values: values,
                    selected: _selected,
                    onSelect: (value) => setState(() => _selected = value),
                  ),
          ),
          if (_selected != null) ...[
            const SizedBox(height: 12),
            Text(
              _bt(
                context,
                '${labels[_selected!]} · ${values[_selected!]} hires · ${_boardPeriod(context, widget.data.filters.period)} selection · DEMO / MOCK',
                '${labels[_selected!]} · ${values[_selected!]} تعيينًا · اختيار ${_boardPeriod(context, widget.data.filters.period)} · تجريبي',
              ),
              style: TextStyle(
                fontSize: 12,
                color: context.tokens.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BoardTrendChart extends StatelessWidget {
  const _BoardTrendChart({
    super.key,
    required this.labels,
    required this.values,
    required this.selected,
    required this.onSelect,
  });
  final List<String> labels;
  final List<int> values;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final maximum = values.reduce(math.max).toDouble();
    return Semantics(
      label: _bt(
        context,
        'Interactive hiring trend chart',
        'مخطط اتجاه التوظيف التفاعلي',
      ),
      child: SizedBox(
        height: 230,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(values.length, (index) {
            final selectedBar = selected == index;
            return Expanded(
              child: Tooltip(
                message: '${labels[index]} · ${values[index]}',
                child: Semantics(
                  button: true,
                  selected: selectedBar,
                  label:
                      '${labels[index]}: ${values[index]} ${_bt(context, 'hires', 'تعيينات')}',
                  child: InkWell(
                    onTap: () => onSelect(index),
                    borderRadius: BorderRadius.circular(
                      EnterpriseRadius.control,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${values[index]}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: maximum == 0
                                    ? 0
                                    : values[index] / maximum,
                                widthFactor: .68,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: selectedBar
                                        ? context.tokens.success
                                        : context.tokens.info,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(5),
                                    ),
                                    border: selectedBar
                                        ? Border.all(
                                            color: context.tokens.focusRing,
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            labels[index],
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
    );
  }
}

class _BoardTrendTable extends StatelessWidget {
  const _BoardTrendTable({
    super.key,
    required this.labels,
    required this.values,
    required this.selected,
    required this.onSelect,
  });
  final List<String> labels;
  final List<int> values;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 230,
    child: SingleChildScrollView(
      child: DataTable(
        headingTextStyle: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: context.tokens.textTertiary,
        ),
        columns: [
          DataColumn(label: Text(_bt(context, 'PERIOD', 'الفترة'))),
          DataColumn(label: Text(_bt(context, 'HIRES', 'التعيينات'))),
          DataColumn(label: Text(_bt(context, 'CHANGE', 'التغير'))),
        ],
        rows: List.generate(labels.length, (index) {
          final delta = index == 0
              ? '—'
              : '${values[index] - values[index - 1] >= 0 ? '+' : ''}${values[index] - values[index - 1]}';
          return DataRow(
            selected: selected == index,
            onSelectChanged: (_) => onSelect(index),
            cells: [
              DataCell(Text(labels[index])),
              DataCell(_BoardNumber('${values[index]}')),
              DataCell(Text(delta)),
            ],
          );
        }),
      ),
    ),
  );
}

class _BoardOwnershipPerformancePanel extends StatelessWidget {
  const _BoardOwnershipPerformancePanel({required this.data});
  final _BoardData data;

  @override
  Widget build(BuildContext context) {
    final recruiterRows = [
      _BoardPerson('Sarah Mostafa', 'سارة مصطفى', 32, 87, 18),
      _BoardPerson('Mona Adel', 'منى عادل', 24, 84, 14),
      _BoardPerson('Ahmed Nour', 'أحمد نور', 19, 81, 11),
    ];
    final managerRows = [
      _BoardPerson('Dr. Karim Nassar', 'د. كريم نصار', 18, 89, 10),
      _BoardPerson('Dr. Hala Fathy', 'د. هالة فتحي', 14, 86, 8),
      _BoardPerson('Dr. Salma Youssef', 'د. سلمى يوسف', 12, 82, 7),
    ];
    return _BoardPanel(
      title: _bt(context, 'Leadership ownership', 'ملكية القيادة'),
      subtitle: _bt(
        context,
        'Recruiter and hiring-manager performance · selected reporting context.',
        'أداء مسؤولي التوظيف ومديري التوظيف · سياق التقرير المحدد.',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BoardPerformanceGroup(
            title: _bt(context, 'Top recruiters', 'أفضل مسؤولي التوظيف'),
            rows: recruiterRows,
            scale: data.filters.recruiter == 'All recruiters' ? 1 : .56,
          ),
          const Divider(height: 26),
          _BoardPerformanceGroup(
            title: _bt(context, 'Top hiring managers', 'أفضل مديري التوظيف'),
            rows: managerRows,
            scale: data.filters.manager == 'All hiring managers' ? 1 : .54,
          ),
        ],
      ),
    );
  }
}

class _BoardPerson {
  const _BoardPerson(
    this.english,
    this.arabic,
    this.hires,
    this.sla,
    this.interviews,
  );
  final String english;
  final String arabic;
  final int hires;
  final int sla;
  final int interviews;
  String label(BuildContext context) => _bt(context, english, arabic);
}

class _BoardPerformanceGroup extends StatelessWidget {
  const _BoardPerformanceGroup({
    required this.title,
    required this.rows,
    required this.scale,
  });
  final String title;
  final List<_BoardPerson> rows;
  final double scale;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: 13,
          color: context.tokens.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 8),
      for (final row in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  row.label(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _bt(
                  context,
                  '${math.max(1, (row.hires * scale).round())} hires',
                  '${math.max(1, (row.hires * scale).round())} تعيينًا',
                ),
                style: TextStyle(
                  fontSize: 12,
                  color: context.tokens.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              _BoardTinyPill(
                label: '${row.sla}%',
                color: row.sla >= 85
                    ? context.tokens.success
                    : context.tokens.warning,
              ),
            ],
          ),
        ),
    ],
  );
}

class _BoardSourceJourneyPanel extends StatefulWidget {
  const _BoardSourceJourneyPanel({required this.data});
  final _BoardData data;

  @override
  State<_BoardSourceJourneyPanel> createState() =>
      _BoardSourceJourneyPanelState();
}

class _BoardSourceJourneyPanelState extends State<_BoardSourceJourneyPanel> {
  bool _table = false;
  String? _selected;

  @override
  Widget build(BuildContext context) => _BoardPanel(
    title: _bt(context, 'Source conversion journey', 'رحلة تحويل المصدر'),
    subtitle: _bt(
      context,
      'Source → view → click → application → interview → offer → hire · DEMO / MOCK',
      'مصدر ← مشاهدة ← نقرة ← طلب ← مقابلة ← عرض ← تعيين · تجريبي',
    ),
    action: TextButton.icon(
      onPressed: () => setState(() => _table = !_table),
      icon: Icon(
        _table ? Icons.account_tree_outlined : Icons.table_rows_outlined,
        size: 17,
      ),
      label: Text(
        _bt(context, _table ? 'Journey' : 'Table', _table ? 'رحلة' : 'جدول'),
      ),
    ),
    child: widget.data.sources.isEmpty
        ? EmptyState(
            title: _bt(
              context,
              'No sources in this view',
              'لا توجد مصادر في هذا العرض',
            ),
            message: _bt(
              context,
              'Adjust the source filter to restore mock performance data.',
              'عدّل فلتر المصدر لاستعادة بيانات الأداء التجريبية.',
            ),
          )
        : _table
        ? _BoardSourceTable(
            sources: widget.data.sources,
            selected: _selected,
            onSelect: (value) => setState(() => _selected = value),
          )
        : Column(
            children: widget.data.sources
                .map(
                  (source) => _BoardSourceJourneyRow(
                    source: source,
                    selected: _selected == source.channel,
                    onTap: () => setState(() => _selected = source.channel),
                  ),
                )
                .toList(growable: false),
          ),
  );
}

class _BoardSourceJourneyRow extends StatelessWidget {
  const _BoardSourceJourneyRow({
    required this.source,
    required this.selected,
    required this.onTap,
  });
  final _BoardSourceMetric source;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final interviews = math.max(1, (source.applications * .36).round());
    final offers = math.max(1, (interviews * .27).round());
    final hires = math.max(1, (offers * .74).round());
    final steps = [
      source.views,
      source.clicks,
      source.applications,
      interviews,
      offers,
      hires,
    ];
    return Semantics(
      button: true,
      selected: selected,
      label: _bt(
        context,
        '${_boardSource(context, source.channel)} source journey: ${source.views} views, ${source.clicks} clicks, ${source.applications} applications.',
        'رحلة مصدر ${_boardSource(context, source.channel)}: ${source.views} مشاهدة، ${source.clicks} نقرة، ${source.applications} طلب.',
      ),
      child: Material(
        color: selected
            ? context.tokens.info.withValues(alpha: .08)
            : context.tokens.surfaceSubtle,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(EnterpriseRadius.control),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(
                color: selected
                    ? context.tokens.info
                    : context.tokens.borderSubtle,
              ),
              borderRadius: BorderRadius.circular(EnterpriseRadius.control),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _boardSource(context, source.channel),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    _BoardTinyPill(
                      label: '${(source.conversion * 100).toStringAsFixed(1)}%',
                      color: source.conversion >= .3
                          ? context.tokens.success
                          : context.tokens.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                LayoutBuilder(
                  builder: (context, box) => Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: List.generate(steps.length, (index) {
                      final labels = [
                        _bt(context, 'View', 'مشاهدة'),
                        _bt(context, 'Click', 'نقرة'),
                        _bt(context, 'Apply', 'تقديم'),
                        _bt(context, 'Interview', 'مقابلة'),
                        _bt(context, 'Offer', 'عرض'),
                        _bt(context, 'Hire', 'تعيين'),
                      ];
                      return _BoardJourneyDatum(
                        label: labels[index],
                        value: steps[index],
                        emphasis: index == 2 || index == 5,
                      );
                    }),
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

class _BoardJourneyDatum extends StatelessWidget {
  const _BoardJourneyDatum({
    required this.label,
    required this.value,
    required this.emphasis,
  });
  final String label;
  final int value;
  final bool emphasis;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 72),
    padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 8, 6),
    decoration: BoxDecoration(
      color: emphasis
          ? context.tokens.info.withValues(alpha: .10)
          : context.tokens.surfaceBase,
      border: Border.all(
        color: emphasis
            ? context.tokens.info.withValues(alpha: .28)
            : context.tokens.borderSubtle,
      ),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: context.tokens.textSecondary),
        ),
      ],
    ),
  );
}

class _BoardSourceTable extends StatelessWidget {
  const _BoardSourceTable({
    required this.sources,
    required this.selected,
    required this.onSelect,
  });
  final List<_BoardSourceMetric> sources;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      headingTextStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: context.tokens.textTertiary,
      ),
      columns: [
        DataColumn(label: Text(_bt(context, 'SOURCE', 'المصدر'))),
        DataColumn(label: Text(_bt(context, 'VIEWS', 'المشاهدات'))),
        DataColumn(label: Text(_bt(context, 'CLICKS', 'النقرات'))),
        DataColumn(label: Text(_bt(context, 'APPLICATIONS', 'الطلبات'))),
        DataColumn(label: Text(_bt(context, 'CONVERSION', 'التحويل'))),
      ],
      rows: sources
          .map(
            (source) => DataRow(
              selected: selected == source.channel,
              onSelectChanged: (_) => onSelect(source.channel),
              cells: [
                DataCell(
                  Text(
                    _boardSource(context, source.channel),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                DataCell(_BoardNumber('${source.views}')),
                DataCell(_BoardNumber('${source.clicks}')),
                DataCell(_BoardNumber('${source.applications}')),
                DataCell(
                  Text('${(source.conversion * 100).toStringAsFixed(1)}%'),
                ),
              ],
            ),
          )
          .toList(growable: false),
    ),
  );
}

class _BoardStageDurationPanel extends StatelessWidget {
  const _BoardStageDurationPanel({required this.data});
  final _BoardData data;

  @override
  Widget build(BuildContext context) => _BoardPanel(
    title: _bt(context, 'Stage speed & conversion', 'سرعة المرحلة والتحويل'),
    subtitle: _bt(
      context,
      'Median duration, interview-to-offer, and offer response health.',
      'المدة الوسيطة والتحويل من المقابلة إلى العرض وصحة الاستجابة للعرض.',
    ),
    child: Column(
      children: [
        for (final stage in data.stageDurations)
          _BoardDurationRow(stage: stage),
        const Divider(height: 26),
        _BoardSignalFact(
          icon: Icons.swap_horiz_rounded,
          label: _bt(context, 'Interview → offer', 'مقابلة ← عرض'),
          value: '${data.interviewToOffer}%',
          detail: _bt(
            context,
            'conversion in current context',
            'التحويل في السياق الحالي',
          ),
          color: context.tokens.info,
        ),
        const SizedBox(height: 10),
        _BoardSignalFact(
          icon: Icons.handshake_outlined,
          label: _bt(context, 'Offer acceptance trend', 'اتجاه قبول العروض'),
          value: '${data.offerAcceptance.toStringAsFixed(0)}%',
          detail: _bt(
            context,
            '+5pp compared with prior period · DEMO / MOCK',
            '+5 نقاط مئوية مقارنة بالفترة السابقة · تجريبي',
          ),
          color: context.tokens.success,
        ),
      ],
    ),
  );
}

class _BoardDurationRow extends StatelessWidget {
  const _BoardDurationRow({required this.stage});
  final _BoardStageDuration stage;

  @override
  Widget build(BuildContext context) {
    final color = _boardTone(context, stage.color);
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Text(
              stage.label(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: stage.ratio,
                minHeight: 7,
                color: color,
                backgroundColor: context.tokens.surfaceStrong,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 34,
            child: Text(
              stage.duration,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardDepartmentPanel extends StatefulWidget {
  const _BoardDepartmentPanel({required this.data});
  final _BoardData data;

  @override
  State<_BoardDepartmentPanel> createState() => _BoardDepartmentPanelState();
}

class _BoardDepartmentPanelState extends State<_BoardDepartmentPanel> {
  bool _table = false;
  String? _selected;

  @override
  Widget build(BuildContext context) => _BoardPanel(
    title: _bt(
      context,
      'Department demand & open positions',
      'طلب الأقسام والوظائف المفتوحة',
    ),
    subtitle: _bt(
      context,
      'Open positions, hires, and SLA performance by department · DEMO / MOCK',
      'الوظائف المفتوحة والتعيينات وأداء SLA حسب القسم · تجريبي',
    ),
    action: TextButton.icon(
      onPressed: () => setState(() => _table = !_table),
      icon: Icon(
        _table ? Icons.bar_chart_outlined : Icons.table_rows_outlined,
        size: 17,
      ),
      label: Text(
        _bt(context, _table ? 'Chart' : 'Table', _table ? 'رسم' : 'جدول'),
      ),
    ),
    child: _table
        ? _BoardDepartmentTable(
            metrics: widget.data.departments,
            selected: _selected,
            onSelect: (value) => setState(() => _selected = value),
          )
        : Column(
            children: widget.data.departments
                .map(
                  (metric) => _BoardDepartmentRow(
                    metric: metric,
                    selected: _selected == metric.english,
                    onTap: () => setState(() => _selected = metric.english),
                  ),
                )
                .toList(growable: false),
          ),
  );
}

class _BoardDepartmentRow extends StatelessWidget {
  const _BoardDepartmentRow({
    required this.metric,
    required this.selected,
    required this.onTap,
  });
  final _BoardDepartmentMetric metric;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: _bt(
      context,
      '${metric.label(context)}: ${metric.open} open positions, ${metric.hires} hires, ${metric.sla}% SLA.',
      '${metric.label(context)}: ${metric.open} وظائف مفتوحة، ${metric.hires} تعيينات، SLA ${metric.sla}٪.',
    ),
    child: Material(
      color: selected
          ? context.tokens.info.withValues(alpha: .08)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            children: [
              SizedBox(
                width: 132,
                child: Text(
                  metric.label(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: metric.open / 12,
                    minHeight: 10,
                    color: metric.sla >= 85
                        ? context.tokens.success
                        : context.tokens.warning,
                    backgroundColor: context.tokens.surfaceStrong,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 72,
                child: Text(
                  _bt(
                    context,
                    '${metric.open} open · ${metric.hires} hired',
                    '${metric.open} مفتوحة · ${metric.hires} تعيين',
                  ),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11,
                    color: context.tokens.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _BoardTinyPill(
                label: '${metric.sla}%',
                color: metric.sla >= 85
                    ? context.tokens.success
                    : context.tokens.warning,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _BoardDepartmentTable extends StatelessWidget {
  const _BoardDepartmentTable({
    required this.metrics,
    required this.selected,
    required this.onSelect,
  });
  final List<_BoardDepartmentMetric> metrics;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      headingTextStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: context.tokens.textTertiary,
      ),
      columns: [
        DataColumn(label: Text(_bt(context, 'DEPARTMENT', 'القسم'))),
        DataColumn(label: Text(_bt(context, 'OPEN', 'مفتوحة'))),
        DataColumn(label: Text(_bt(context, 'HIRES', 'التعيينات'))),
        DataColumn(label: Text(_bt(context, 'SLA', 'SLA'))),
      ],
      rows: metrics
          .map(
            (metric) => DataRow(
              selected: selected == metric.english,
              onSelectChanged: (_) => onSelect(metric.english),
              cells: [
                DataCell(
                  Text(
                    metric.label(context),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                DataCell(_BoardNumber('${metric.open}')),
                DataCell(_BoardNumber('${metric.hires}')),
                DataCell(Text('${metric.sla}%')),
              ],
            ),
          )
          .toList(growable: false),
    ),
  );
}

class _BoardOperationalSignalsPanel extends StatelessWidget {
  const _BoardOperationalSignalsPanel({required this.data});
  final _BoardData data;

  @override
  Widget build(BuildContext context) => _BoardPanel(
    title: _bt(context, 'Operating signals', 'الإشارات التشغيلية'),
    subtitle: _bt(
      context,
      'Rejection patterns, notification delivery, and investment governance.',
      'أنماط الرفض وتسليم الإشعارات وحوكمة الاستثمار.',
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _bt(context, 'Top rejection reasons', 'أبرز أسباب الرفض'),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        for (final reason in data.rejectionReasons)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    reason.label(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.tokens.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 52,
                  child: LinearProgressIndicator(
                    value: reason.value / 35,
                    minHeight: 6,
                    color: context.tokens.danger,
                    backgroundColor: context.tokens.surfaceStrong,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${reason.value}%',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        const Divider(height: 25),
        Text(
          _bt(context, 'Notification delivery', 'تسليم الإشعارات'),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        for (final delivery in data.notificationDelivery)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              children: [
                SizedBox(
                  width: 72,
                  child: Text(
                    delivery.label(context),
                    style: TextStyle(
                      fontSize: 12,
                      color: context.tokens.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: delivery.rate / 100,
                      minHeight: 6,
                      color: _boardTone(context, delivery.color),
                      backgroundColor: context.tokens.surfaceStrong,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  '${delivery.rate}%',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        const Divider(height: 25),
        _BoardSignalFact(
          icon: Icons.account_balance_wallet_outlined,
          label: _bt(context, 'Budget utilization', 'استخدام الميزانية'),
          value: '${data.budgetUtilization}%',
          detail: _bt(
            context,
            '${_boardEgp(data.budgetCommitted)} committed · cost per hire ${_boardEgp(data.costPerHire)}',
            '${_boardEgp(data.budgetCommitted)} ملتزم بها · تكلفة التعيين ${_boardEgp(data.costPerHire)}',
          ),
          color: data.budgetUtilization <= 85
              ? context.tokens.success
              : context.tokens.warning,
        ),
        const Divider(height: 25),
        _BoardSignalFact(
          icon: Icons.balance_outlined,
          label: _bt(
            context,
            'Equitable pipeline monitoring',
            'مراقبة عدالة مسار المرشحين',
          ),
          value: '49% / 51%',
          detail: _bt(
            context,
            'Anonymized gender representation signal; no sensitive profile data is stored · DEMO / MOCK',
            'مؤشر مجهّل لتمثيل النوع؛ لا تُحفظ بيانات شخصية حساسة · تجريبي / محاكاة',
          ),
          color: context.tokens.info,
        ),
        const SizedBox(height: 14),
        _BoardSignalFact(
          icon: Icons.auto_graph_outlined,
          label: _bt(
            context,
            'Predictive hiring outlook',
            'التوقع الاستباقي للتوظيف',
          ),
          value: '+12 roles',
          detail: _bt(
            context,
            'Predictive Recommendation (Demo): protect clinical panel capacity for the next demand peak.',
            'توصية تنبؤية (تجريبية): الحفاظ على سعة لجان التوظيف السريري لموجة الطلب القادمة.',
          ),
          color: context.tokens.warning,
        ),
      ],
    ),
  );
}

class _BoardSignalFact extends StatelessWidget {
  const _BoardSignalFact({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 17, color: color),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              style: TextStyle(
                fontSize: 11,
                color: context.tokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _BoardTinyPill extends StatelessWidget {
  const _BoardTinyPill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(7, 4, 7, 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      border: Border.all(color: color.withValues(alpha: .24)),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w800),
    ),
  );
}

class _BoardNumber extends StatelessWidget {
  const _BoardNumber(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Text(
    value,
    style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
  );
}

class _BoardDisclosure extends StatelessWidget {
  const _BoardDisclosure({required this.refreshedAt});
  final DateTime refreshedAt;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 15),
    child: Semantics(
      label: _bt(
        context,
        'Demonstration data disclosure',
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
              _bt(
                context,
                'Board metrics combine in-memory recruitment data with clearly labeled mock-derived calculations. No external system, document, or export is created.',
                'تجمع مؤشرات المجلس بيانات التوظيف داخل الذاكرة مع حسابات مشتقة تجريبية واضحة. لا يتم إنشاء أي نظام أو مستند أو تصدير خارجي.',
              ),
              style: TextStyle(
                fontSize: 12,
                color: context.tokens.textTertiary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            MaterialLocalizations.of(
              context,
            ).formatTimeOfDay(TimeOfDay.fromDateTime(refreshedAt)),
            style: TextStyle(fontSize: 11, color: context.tokens.textTertiary),
          ),
        ],
      ),
    ),
  );
}

void _showExportDialog(BuildContext context, _BoardData data) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(_bt(context, 'Export board pack', 'تصدير حزمة المجلس')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DemoBadge(),
          const SizedBox(height: 12),
          Text(
            _bt(
              context,
              'Select a demonstration export. The selected report context is ${_boardPeriod(context, data.filters.period)} · ${_boardDepartment(context, data.filters.department)}.',
              'اختر تصديرًا تجريبيًا. سياق التقرير المحدد هو ${_boardPeriod(context, data.filters.period)} · ${_boardDepartment(context, data.filters.department)}.',
            ),
            style: TextStyle(fontSize: 13, color: context.tokens.textSecondary),
          ),
          const SizedBox(height: 14),
          for (final type in const ['PDF', 'Excel', 'CSV'])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                type == 'PDF'
                    ? Icons.picture_as_pdf_outlined
                    : type == 'Excel'
                    ? Icons.table_chart_outlined
                    : Icons.data_object_outlined,
              ),
              title: Text('$type · ${_bt(context, 'DEMO / MOCK', 'تجريبي')}'),
              subtitle: Text(
                _bt(context, 'No file is created', 'لا يتم إنشاء ملف'),
              ),
              onTap: () {
                Navigator.pop(dialogContext);
                _boardToast(
                  context,
                  _bt(
                    context,
                    '$type board export prepared · DEMO / MOCK',
                    'تم إعداد تصدير مجلس الإدارة بصيغة $type · تجريبي',
                  ),
                );
              },
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(_bt(context, 'Close', 'إغلاق')),
        ),
      ],
    ),
  );
}

Color _boardTone(BuildContext context, Color color) {
  if (color == Brand.success) {
    return context.tokens.success;
  }
  if (color == Brand.warning || color == Brand.gold) {
    return context.tokens.warning;
  }
  if (color == Brand.danger) {
    return context.tokens.danger;
  }
  return context.tokens.info;
}

void _boardToast(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));
