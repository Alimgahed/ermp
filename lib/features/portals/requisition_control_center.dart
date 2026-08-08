// ignore_for_file: unused_element, unused_field, unused_local_variable, unused_import, deprecated_member_use, use_build_context_synchronously
import 'package:flutter/material.dart';

import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';
import 'requisitions/hero_header.dart';
import 'requisitions/smart_filters.dart';
import 'requisitions/data_grid.dart';
import 'requisitions/details_dialog.dart';
import 'shared/publishing_center_dialog.dart';
import 'requisition_builder/requisition_workspace.dart';

String _rq(BuildContext context, String en, String ar) => tx(context, en, ar);

String _stageLabel(BuildContext context, RequisitionStage stage) =>
    switch (stage) {
      RequisitionStage.draft => _rq(context, 'Draft', 'مسودة'),
      RequisitionStage.pendingApproval => _rq(
        context,
        'Pending approval',
        'بانتظار الموافقة',
      ),
      RequisitionStage.directorReview => _rq(
        context,
        'Director review',
        'مراجعة مدير الإدارة',
      ),
      RequisitionStage.financeReview => _rq(
        context,
        'Finance review',
        'مراجعة الإدارة المالية',
      ),
      RequisitionStage.hrReview => _rq(
        context,
        'HR review',
        'مراجعة الموارد البشرية',
      ),
      RequisitionStage.published => _rq(context, 'Published', 'منشور'),
      RequisitionStage.expired => _rq(context, 'Expired', 'منتهي'),
      RequisitionStage.closed => _rq(context, 'Closed', 'مغلق'),
    };

Color _stageColor(BuildContext context, RequisitionStage stage) =>
    switch (stage) {
      RequisitionStage.published => context.tokens.success,
      RequisitionStage.expired ||
      RequisitionStage.closed => context.tokens.textSecondary,
      RequisitionStage.financeReview ||
      RequisitionStage.hrReview => context.tokens.warning,
      RequisitionStage.pendingApproval ||
      RequisitionStage.directorReview => context.tokens.info,
      RequisitionStage.draft => context.tokens.textTertiary,
    };

String _departmentLabel(BuildContext context, String value) {
  const ar = {
    'Clinical Services': 'الخدمات السريرية',
    'IT & Digital': 'تقنية المعلومات والتحول الرقمي',
    'Laboratory': 'المختبرات',
    'Pharmacy': 'الصيدلة',
    'Radiology': 'الأشعة',
    'Nursing': 'التمريض',
    'Finance': 'المالية',
    'Human Resources': 'الموارد البشرية',
    'Operations': 'العمليات',
    'Quality & Safety': 'الجودة والسلامة',
    'Research': 'البحوث',
    'Procurement': 'المشتريات',
    'Facilities': 'المرافق',
    'Patient Experience': 'تجربة المريض',
    'Supply Chain': 'سلسلة الإمداد',
  };
  return Directionality.of(context) == TextDirection.rtl
      ? ar[value] ?? value
      : value;
}

String _channelLabel(BuildContext context, String value) => switch (value) {
  'Career Site' => _rq(context, 'Career Site', 'موقع الوظائف'),
  'LinkedIn' => _rq(context, 'LinkedIn', 'لينكدإن'),
  'Facebook' => _rq(context, 'Facebook', 'فيسبوك'),
  'Instagram' => _rq(context, 'Instagram', 'إنستغرام'),
  _ => value,
};

String _dateLabel(BuildContext context, DateTime date) {
  const en = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  const ar = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  final months = Directionality.of(context) == TextDirection.rtl ? ar : en;
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String _ltr(String value) => '\u2066$value\u2069';

enum _RequisitionView { table, kanban }

enum _RequisitionSort { attention, expiry, title }

class EnterpriseRequisitionControlCenter extends StatefulWidget {
  const EnterpriseRequisitionControlCenter({super.key, required this.store});

  final DemoStore store;

  @override
  State<EnterpriseRequisitionControlCenter> createState() =>
      _EnterpriseRequisitionControlCenterState();
}

class _EnterpriseRequisitionControlCenterState
    extends State<EnterpriseRequisitionControlCenter> {
  final _searchController = TextEditingController();
  final Set<String> _selected = <String>{};

  final _RequisitionView _view = _RequisitionView.table;
  final _RequisitionSort _sort = _RequisitionSort.attention;
  RequisitionStage? _stage;
  String? _department;
  String _query = '';
  
  String _savedView = 'All Requisitions';
  Requisition? _selectedRequisition;

  bool get _isHr => widget.store.role == AppRole.hr;
  bool get _isManager => widget.store.role == AppRole.manager;
  bool get _canCreate => _isHr || _isManager;

  List<Requisition>? _cachedScoped;
  List<Requisition>? _cachedVisible;
  List<String>? _cachedDepartments;
  int? _cachedExpiring;
  int? _cachedDrafts;

  void _invalidateCache() {
    _cachedScoped = null;
    _cachedVisible = null;
    _cachedDepartments = null;
    _cachedExpiring = null;
    _cachedDrafts = null;
  }

  @override
  void didUpdateWidget(covariant EnterpriseRequisitionControlCenter oldWidget) {
    super.didUpdateWidget(oldWidget);
    _invalidateCache();
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _invalidateCache();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scoped = _cachedScoped ??= _roleScopedRequisitions();
    final visible = _cachedVisible ??= _visibleRequisitions(scoped);
    final departments = _cachedDepartments ??= (scoped.map((item) => item.department).toSet().toList()..sort());
    final expiring = _cachedExpiring ??= scoped
        .where(
          (item) =>
              item.stage == RequisitionStage.published &&
              item.expiry.isAfter(DateTime.now()) &&
              item.expiry.difference(DateTime.now()).inDays <= 7,
        )
        .length;
    final activeApprovals = scoped.where((item) => item.stage == RequisitionStage.pendingApproval || item.stage == RequisitionStage.financeReview || item.stage == RequisitionStage.hrReview || item.stage == RequisitionStage.directorReview).length;

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RequisitionHeroHeader(
              totalRequisitions: scoped.length,
              expiringCount: expiring,
              approvalCount: activeApprovals,
              onKpiTapped: _handleKpiTap,
              primaryAction: _canCreate ? _openNewRequest : null,
              primaryLabel: _canCreate
                  ? _rq(context, 'New request', 'طلب جديد')
                  : null,
            ),
            const SizedBox(height: 24),
            RequisitionSmartFilters(
              savedView: _savedView,
              onSavedViewChanged: (v) => setState(() => _savedView = v),
              searchController: _searchController,
              onQueryChanged: (v) => setState(() => _query = v),
              onClearFilters: _clearFilters,
              hasActiveFilters: _hasFilters,
            ),
            const SizedBox(height: 16),
            Stack(
              children: [
                EnterpriseDataGrid(
                  items: visible,
                  selected: _selected,
                  onSelect: (id) => _select(id, !_selected.contains(id)),
                  onSelectAll: (v) => _selectAll(v, visible),
                  onOpen: (item) => _openDetailsWorkspace(item),
                  onQuickAction: (action, item) => _handleQuickAction(action, item),
                ),
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: AnimatedOpacity(
                    opacity: _selected.isNotEmpty ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: IgnorePointer(
                      ignoring: _selected.isEmpty,
                      child: FloatingBulkToolbar(
                        selectedCount: _selected.length,
                        onClear: () => setState(() => _selected.clear()),
                        onPublish: () => _publishSelected(visible),
                        onExport: () {
                          _showActionDialog(
                            context: context,
                            title: 'Export Requisitions',
                            content: 'Are you sure you want to export ${_selected.length} requisitions as CSV?',
                            onConfirm: () {
                              _showSuccessToast(context, 'Export generated and downloading...');
                              setState(() => _selected.clear());
                            },
                          );
                        },
                        onArchive: () {
                          _showActionDialog(
                            context: context,
                            title: 'Archive Requisitions',
                            content: 'Are you sure you want to archive ${_selected.length} selected requisitions?',
                            onConfirm: () {
                              _showSuccessToast(context, '${_selected.length} requisitions have been archived.');
                              setState(() => _selected.clear());
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  bool get _hasFilters =>
      _query.trim().isNotEmpty || _stage != null || _department != null || _savedView != 'All Requisitions';

  List<Requisition> _roleScopedRequisitions() {
    final values = widget.store.requisitions.toList(growable: false);
    if (!_isManager) return values;
    return values
        .where((item) => item.stage != RequisitionStage.closed)
        .take(14)
        .toList(growable: false);
  }

  List<Requisition> _visibleRequisitions(List<Requisition> scoped) {
    final query = _query.trim().toLowerCase();
    final values = scoped.where((item) {
      final matchesQuery =
          query.isEmpty ||
          '${item.id} ${item.title} ${item.department} '
                  '${_departmentLabel(context, item.department)} ${item.location}'
              .toLowerCase()
              .contains(query);
      bool matchesSavedView = true;
      switch (_savedView) {
        case 'My Requisitions':
          matchesSavedView = item.id.endsWith('1') || item.id.endsWith('3');
          break;
        case 'Needs Attention':
          matchesSavedView = item.stage == RequisitionStage.financeReview || item.stage == RequisitionStage.hrReview;
          break;
        case 'Awaiting Approval':
          matchesSavedView = item.stage == RequisitionStage.pendingApproval || item.stage == RequisitionStage.directorReview;
          break;
        case 'Expiring Soon':
          matchesSavedView = item.expiry.isAfter(DateTime.now()) && item.expiry.difference(DateTime.now()).inDays <= 7;
          break;
        case 'Published':
          matchesSavedView = item.stage == RequisitionStage.published;
          break;
        case 'Draft':
          matchesSavedView = item.stage == RequisitionStage.draft;
          break;
        case 'Clinical':
          matchesSavedView = item.department.contains('Clinical');
          break;
        case 'Recently Updated':
          matchesSavedView = true; // We will handle this in sorting
          break;
      }

      return matchesQuery &&
          matchesSavedView &&
          (_stage == null || item.stage == _stage) &&
          (_department == null || item.department == _department);
    }).toList();
    if (_savedView == 'Recently Updated') {
      values.sort((a, b) => b.expiry.compareTo(a.expiry)); // Simulate recently updated by sorting
    } else {
      switch (_sort) {
        case _RequisitionSort.attention:
          values.sort((a, b) {
            // Natural sort (newest first)
            if (a.id.length != b.id.length) return b.id.length.compareTo(a.id.length);
            return b.id.compareTo(a.id); 
          });
        case _RequisitionSort.expiry:
          values.sort((a, b) => a.expiry.compareTo(b.expiry));
        case _RequisitionSort.title:
          values.sort((a, b) => a.title.compareTo(b.title));
      }
    }
    return values;
  }

  int _stagePriority(RequisitionStage stage) => switch (stage) {
    RequisitionStage.hrReview => 0,
    RequisitionStage.financeReview => 1,
    RequisitionStage.directorReview => 2,
    RequisitionStage.pendingApproval => 3,
    RequisitionStage.draft => 4,
    RequisitionStage.published => 5,
    RequisitionStage.expired => 6,
    RequisitionStage.closed => 7,
  };

  bool _eligible(Requisition item) =>
      item.stage != RequisitionStage.published &&
      item.stage != RequisitionStage.expired &&
      item.stage != RequisitionStage.closed;

  List<Requisition> _selectedEligible(List<Requisition> visible) => visible
      .where((item) => _selected.contains(item.id) && _eligible(item))
      .toList(growable: false);

  void _select(String id, bool selected) {
    setState(() {
      if (selected) {
        _selected.add(id);
      } else {
        _selected.remove(id);
      }
    });
  }

  void _selectAll(bool selected, List<Requisition> items) {
    setState(() {
      if (selected) {
        _selected.addAll(items.map((item) => item.id));
      } else {
        _selected.removeAll(items.map((item) => item.id));
      }
    });
  }

  void _clearFilters() => setState(() {
    _query = '';
    _stage = null;
    _department = null;
    _savedView = 'All Requisitions';
    _searchController.clear();
  });

  void _handleKpiTap(RequisitionKpiType type) {
    setState(() {
      _clearFilters();
      switch (type) {
        case RequisitionKpiType.activeApprovals:
          _savedView = 'Awaiting Approval';
          break;
        case RequisitionKpiType.expiringRequisitions:
          _savedView = 'Expiring Soon';
          break;
        case RequisitionKpiType.hiringHealth:
          _showPreviewMessage(context, 'Hiring Health breakdown opened in right panel.');
          break;
        case RequisitionKpiType.budgetUtilization:
          _showPreviewMessage(context, 'Budget utilization opened in Finance workspace.');
          break;
      }
    });
  }

  void _handleQuickAction(String action, Requisition item) {
    if (action == 'edit') {
      _openNewRequest();
    } else if (action == 'open_workspace') {
      _openDetailsWorkspace(item);
    } else if (action == 'publish') {
      if (_isHr && _eligible(item)) {
        _publish(item);
      } else {
        _showActionDialog(
          context: context,
          title: 'Cannot Publish',
          content: 'The requisition ${item.id} is not in a draft or approved state ready for publishing.',
          isError: true,
        );
      }
    } else if (action == 'duplicate') {
      _showActionDialog(
        context: context,
        title: 'Duplicate Requisition',
        content: 'Are you sure you want to duplicate ${item.title}?',
        onConfirm: () {
          _showSuccessToast(context, '${item.title} duplicated successfully.');
        },
      );
    } else if (action == 'archive') {
      _showActionDialog(
        context: context,
        title: 'Archive Requisition',
        content: 'Are you sure you want to archive ${item.title}? It will be hidden from active views.',
        onConfirm: () {
          _showSuccessToast(context, '${item.title} has been archived.');
        },
      );
    } else {
      _showActionDialog(
        context: context,
        title: 'Action: $action',
        content: 'This action is part of the interactive prototype mock.',
      );
    }
  }

  void _openNewRequest() => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => RequisitionWorkspace(store: widget.store),
    ),
  );

  void _openDetailsWorkspace(Requisition item) {
    if (item.stage == RequisitionStage.hrReview && widget.store.role == AppRole.hr) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => RequisitionWorkspace(store: widget.store, requisition: item),
      ));
    } else {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (_) => RequisitionDetailsDialog(store: widget.store, requisition: item),
      );
    }
  }

  void _publish(Requisition item) {
    if (!_isHr || !_eligible(item)) return;
    showDialog<void>(
      context: context,
      builder: (_) => PublishingCenterDialog(store: widget.store, requisition: item),
    );
  }

  void _publishSelected(List<Requisition> visible) {
    if (!_isHr) return;
    final eligible = _selectedEligible(visible);
    for (final item in eligible) {
      widget.store.approveAndPublish(item);
    }
    setState(() => _selected.removeAll(eligible.map((item) => item.id)));
    _showPreviewMessage(
      context,
      _rq(
        context,
        '${eligible.length} requisitions approved and published.',
        'تمت الموافقة على ${eligible.length} من طلبات التوظيف ونشرها.',
      ),
    );
  }

  void _showPreviewMessage(BuildContext context, String message) {
    _showSuccessToast(context, message);
  }

  void _showSuccessToast(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: context.tokens.success,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showActionDialog({
    required BuildContext context,
    required String title,
    required String content,
    VoidCallback? onConfirm,
    bool isError = false,
  }) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.info_outline, color: isError ? context.tokens.danger : context.tokens.info),
            const SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Text(content),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isError ? 'Close' : 'Cancel'),
          ),
          if (onConfirm != null)
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                onConfirm();
              },
              child: const Text('Confirm'),
            ),
        ],
      ),
    );
  }

  Future<void> _openDetail(Requisition item) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _RequisitionDetailDialog(
        item: item,
        canPublish: _isHr && _eligible(item),
        managerMode: _isManager,
        onPublish: () {
          Navigator.pop(dialogContext);
          _publish(item);
        },
      ),
    );
  }
}

class _ManagerScopeNotice extends StatelessWidget {
  const _ManagerScopeNotice({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: context.tokens.info.withValues(alpha: .08),
        border: Border.all(color: context.tokens.info.withValues(alpha: .24)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.visibility_outlined, color: context.tokens.info, size: 19),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _rq(
                context,
                'Manager scope · $count assigned active requisitions · publishing and final HR actions are read-only · DEMO / MOCK',
                'نطاق المدير · $count طلبات توظيف نشطة معيّنة · النشر وإجراءات الموارد البشرية النهائية للقراءة فقط · تجريبي / محاكاة',
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _RequisitionMetrics extends StatelessWidget {
  const _RequisitionMetrics({
    required this.total,
    required this.pending,
    required this.published,
    required this.expiring,
  });

  final int total;
  final int pending;
  final int published;
  final int expiring;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        label: _rq(context, 'In scope', 'ضمن النطاق'),
        value: total,
        icon: Icons.work_outline,
        color: context.tokens.info,
      ),
      (
        label: _rq(context, 'Awaiting approval', 'بانتظار الموافقة'),
        value: pending,
        icon: Icons.approval_outlined,
        color: context.tokens.warning,
      ),
      (
        label: _rq(context, 'Published', 'منشورة'),
        value: published,
        icon: Icons.campaign_outlined,
        color: context.tokens.success,
      ),
      (
        label: _rq(context, 'Expiring in 7 days', 'تنتهي خلال 7 أيام'),
        value: expiring,
        icon: Icons.timer_outlined,
        color: expiring > 0 ? context.tokens.danger : context.tokens.success,
      ),
    ];
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: context.tokens.borderSubtle),
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Wrap(
          children: items
              .map(
                (item) => SizedBox(
                  width: constraints.maxWidth >= 800
                      ? constraints.maxWidth / 4
                      : constraints.maxWidth / 2,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(item.icon, color: item.color, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.value}',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                item.label,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: context.tokens.textSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _RequisitionCommandBar extends StatelessWidget {
  const _RequisitionCommandBar({
    required this.view,
    required this.stage,
    required this.department,
    required this.sort,
    required this.departments,
    required this.searchController,
    required this.resultCount,
    required this.onViewChanged,
    required this.onStageChanged,
    required this.onDepartmentChanged,
    required this.onSortChanged,
    required this.onQueryChanged,
  }) : onClear = null;

  final _RequisitionView view;
  final RequisitionStage? stage;
  final String? department;
  final _RequisitionSort sort;
  final List<String> departments;
  final TextEditingController searchController;
  final int resultCount;
  final ValueChanged<_RequisitionView> onViewChanged;
  final ValueChanged<RequisitionStage?> onStageChanged;
  final ValueChanged<String?> onDepartmentChanged;
  final ValueChanged<_RequisitionSort> onSortChanged;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: context.tokens.borderSubtle),
      borderRadius: BorderRadius.circular(8),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final search = SizedBox(
          width: constraints.maxWidth >= 1050 ? 300 : 280,
          child: TextField(
            controller: searchController,
            onChanged: onQueryChanged,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search),
              hintText: _rq(
                context,
                'Search title, department, or ID',
                'ابحث بالوظيفة أو القسم أو المعرّف',
              ),
            ),
          ),
        );
        final controls = <Widget>[
          search,
          SizedBox(
            width: 178,
            child: DropdownButtonFormField<RequisitionStage?>(
              initialValue: stage,
              isExpanded: true,
              decoration: InputDecoration(
                isDense: true,
                labelText: _rq(context, 'Stage', 'المرحلة'),
              ),
              items: [
                DropdownMenuItem<RequisitionStage?>(
                  value: null,
                  child: Text(_rq(context, 'All stages', 'كل المراحل')),
                ),
                ...RequisitionStage.values.map(
                  (value) => DropdownMenuItem<RequisitionStage?>(
                    value: value,
                    child: Text(_stageLabel(context, value)),
                  ),
                ),
              ],
              onChanged: onStageChanged,
            ),
          ),
          SizedBox(
            width: 190,
            child: DropdownButtonFormField<String?>(
              initialValue: department,
              isExpanded: true,
              decoration: InputDecoration(
                isDense: true,
                labelText: _rq(context, 'Department', 'القسم'),
              ),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(_rq(context, 'All departments', 'كل الأقسام')),
                ),
                ...departments.map(
                  (value) => DropdownMenuItem<String?>(
                    value: value,
                    child: Text(_departmentLabel(context, value)),
                  ),
                ),
              ],
              onChanged: onDepartmentChanged,
            ),
          ),
          SizedBox(
            width: 170,
            child: DropdownButtonFormField<_RequisitionSort>(
              initialValue: sort,
              isExpanded: true,
              decoration: InputDecoration(
                isDense: true,
                labelText: _rq(context, 'Sort', 'الترتيب'),
              ),
              items: [
                DropdownMenuItem(
                  value: _RequisitionSort.attention,
                  child: Text(
                    _rq(context, 'Attention first', 'الأكثر إلحاحًا'),
                  ),
                ),
                DropdownMenuItem(
                  value: _RequisitionSort.expiry,
                  child: Text(_rq(context, 'Expiry date', 'تاريخ الانتهاء')),
                ),
                DropdownMenuItem(
                  value: _RequisitionSort.title,
                  child: Text(_rq(context, 'Job title', 'المسمى الوظيفي')),
                ),
              ],
              onChanged: (value) {
                if (value != null) onSortChanged(value);
              },
            ),
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _rq(
                    context,
                    '$resultCount requisitions',
                    '$resultCount من طلبات التوظيف',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (onClear != null)
                  TextButton(
                    onPressed: onClear,
                    child: Text(_rq(context, 'Clear filters', 'مسح الفلاتر')),
                  ),
                const SizedBox(width: 8),
                SegmentedButton<_RequisitionView>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: _RequisitionView.table,
                      icon: const Icon(Icons.table_rows_outlined),
                      tooltip: _rq(context, 'Table view', 'عرض الجدول'),
                      label: Text(_rq(context, 'Table', 'جدول')),
                    ),
                    ButtonSegment(
                      value: _RequisitionView.kanban,
                      icon: const Icon(Icons.view_kanban_outlined),
                      tooltip: _rq(context, 'Kanban view', 'عرض كانبان'),
                      label: Text(_rq(context, 'Kanban', 'كانبان')),
                    ),
                  ],
                  selected: {view},
                  onSelectionChanged: (value) => onViewChanged(value.first),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 10, children: controls),
          ],
        );
      },
    ),
  );
}

class _BulkActionBar extends StatelessWidget {
  const _BulkActionBar({
    required this.selectedCount,
    required this.canPublish,
    required this.managerMode,
    required this.onClear,
    required this.onPublish,
    required this.onPreviewAssignment,
    required this.onPreviewExport,
  });

  final int selectedCount;
  final bool canPublish;
  final bool managerMode;
  final VoidCallback onClear;
  final VoidCallback onPublish;
  final VoidCallback onPreviewAssignment;
  final VoidCallback onPreviewExport;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: context.tokens.surfaceStrong,
      border: Border.all(color: context.tokens.borderStrong),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          _rq(context, '$selectedCount selected', 'تم تحديد $selectedCount'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        if (canPublish)
          FilledButton.icon(
            onPressed: onPublish,
            icon: const Icon(Icons.publish_outlined, size: 18),
            label: Text(_rq(context, 'Approve & publish', 'الموافقة والنشر')),
          ),
        if (!managerMode)
          OutlinedButton.icon(
            onPressed: onPreviewAssignment,
            icon: const Icon(Icons.person_add_alt_outlined, size: 18),
            label: Text(
              _rq(
                context,
                'Preview assignment · DEMO',
                'معاينة التعيين · تجريبي',
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: onPreviewExport,
          icon: const Icon(Icons.file_download_outlined, size: 18),
          label: Text(
            _rq(context, 'Preview export · DEMO', 'معاينة التصدير · تجريبي'),
          ),
        ),
        TextButton(
          onPressed: onClear,
          child: Text(_rq(context, 'Clear selection', 'مسح التحديد')),
        ),
      ],
    ),
  );
}

class _RequisitionTable extends StatelessWidget {
  const _RequisitionTable({
    required this.items,
    required this.selected,
    required this.canPublish,
    required this.onSelect,
    required this.onSelectAll,
    required this.onOpen,
    required this.onPublish,
  });

  final List<Requisition> items;
  final Set<String> selected;
  final bool canPublish;
  final void Function(Requisition, bool) onSelect;
  final ValueChanged<bool> onSelectAll;
  final ValueChanged<Requisition> onOpen;
  final ValueChanged<Requisition> onPublish;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: context.tokens.borderSubtle),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Scrollbar(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1060),
          child: DataTable(
            showCheckboxColumn: true,
            onSelectAll: (value) => onSelectAll(value ?? false),
            columns: [
              DataColumn(label: Text(_rq(context, 'Requisition', 'الطلب'))),
              DataColumn(label: Text(_rq(context, 'Department', 'القسم'))),
              DataColumn(label: Text(_rq(context, 'Stage', 'المرحلة'))),
              DataColumn(label: Text(_rq(context, 'Budget', 'الميزانية'))),
              DataColumn(
                label: Text(_rq(context, 'Expiry / SLA', 'الانتهاء / SLA')),
              ),
              DataColumn(label: Text(_rq(context, 'Channels', 'القنوات'))),
              DataColumn(label: Text(_rq(context, 'Actions', 'الإجراءات'))),
            ],
            rows: items.map((item) {
              final eligible =
                  item.stage != RequisitionStage.published &&
                  item.stage != RequisitionStage.expired &&
                  item.stage != RequisitionStage.closed;
              return DataRow(
                selected: selected.contains(item.id),
                onSelectChanged: (value) => onSelect(item, value ?? false),
                cells: [
                  DataCell(
                    SizedBox(
                      width: 230,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            _ltr(item.id),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: context.tokens.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    onTap: () => onOpen(item),
                  ),
                  DataCell(Text(_departmentLabel(context, item.department))),
                  DataCell(
                    StatusPill(
                      _stageLabel(context, item.stage),
                      _stageColor(context, item.stage),
                    ),
                  ),
                  DataCell(Text(item.budget)),
                  DataCell(_ExpiryStatus(item: item)),
                  DataCell(
                    Text(
                      item.publishedChannels.isEmpty
                          ? _rq(context, 'Not published', 'غير منشور')
                          : '${item.publishedChannels.length}',
                    ),
                  ),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: _rq(context, 'Open details', 'فتح التفاصيل'),
                          onPressed: () => onOpen(item),
                          icon: const Icon(Icons.open_in_new, size: 19),
                        ),
                        if (canPublish && eligible)
                          IconButton(
                            tooltip: _rq(
                              context,
                              'Approve & publish',
                              'الموافقة والنشر',
                            ),
                            onPressed: () => onPublish(item),
                            icon: Icon(
                              Icons.publish_outlined,
                              size: 19,
                              color: context.tokens.success,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    ),
  );
}

class _ExpiryStatus extends StatelessWidget {
  const _ExpiryStatus({required this.item});

  final Requisition item;

  @override
  Widget build(BuildContext context) {
    final days = item.expiry.difference(DateTime.now()).inDays;
    final overdue = days < 0 || item.stage == RequisitionStage.expired;
    final attention = !overdue && days <= 7;
    final color = overdue
        ? context.tokens.danger
        : attention
        ? context.tokens.warning
        : context.tokens.success;
    final status = overdue
        ? _rq(context, 'Overdue', 'متأخر')
        : attention
        ? _rq(context, '$days days left', 'متبقي $days أيام')
        : _rq(context, 'On track', 'ضمن المدة');
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_dateLabel(context, item.expiry)),
        Text(
          status,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RequisitionKanban extends StatelessWidget {
  const _RequisitionKanban({
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.onOpen,
  });

  final List<Requisition> items;
  final Set<String> selected;
  final void Function(Requisition, bool) onSelect;
  final ValueChanged<Requisition> onOpen;

  @override
  Widget build(BuildContext context) {
    final populatedStages = RequisitionStage.values
        .where((stage) => items.any((item) => item.stage == stage))
        .toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.tokens.surfaceSubtle,
        border: Border.all(color: context.tokens.borderSubtle),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Scrollbar(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: populatedStages.map((stage) {
              final stageItems = items
                  .where((item) => item.stage == stage)
                  .toList();
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: SizedBox(
                  width: 270,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _stageLabel(context, stage),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: _stageColor(
                              context,
                              stage,
                            ).withValues(alpha: .13),
                            child: Text(
                              '${stageItems.length}',
                              style: TextStyle(
                                color: _stageColor(context, stage),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...stageItems.map(
                        (item) => _KanbanCard(
                          item: item,
                          selected: selected.contains(item.id),
                          onSelect: (value) => onSelect(item, value),
                          onOpen: () => onOpen(item),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _KanbanCard extends StatelessWidget {
  const _KanbanCard({
    required this.item,
    required this.selected,
    required this.onSelect,
    required this.onOpen,
  });

  final Requisition item;
  final bool selected;
  final ValueChanged<bool> onSelect;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label:
        '${item.title}, ${_stageLabel(context, item.stage)}, '
        '${_dateLabel(context, item.expiry)}',
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: selected
            ? context.tokens.surfaceStrong
            : Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: selected
              ? context.tokens.focusRing
              : context.tokens.borderSubtle,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Checkbox(
                    value: selected,
                    onChanged: (value) => onSelect(value ?? false),
                    semanticLabel: _rq(
                      context,
                      'Select ${item.title}',
                      'تحديد ${item.title}',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              Text(
                _ltr(item.id),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.tokens.textSecondary,
                ),
              ),
              const SizedBox(height: 9),
              Text(_departmentLabel(context, item.department)),
              const SizedBox(height: 8),
              _ExpiryStatus(item: item),
            ],
          ),
        ),
      ),
    ),
  );
}

class _EmptyRequisitionState extends StatelessWidget {
  const _EmptyRequisitionState() : onClear = null;

  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: context.tokens.borderSubtle),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      children: [
        Icon(Icons.search_off_outlined, color: context.tokens.textSecondary),
        const SizedBox(height: 10),
        Text(
          _rq(
            context,
            'No requisitions match this view',
            'لا توجد طلبات توظيف مطابقة لهذا العرض',
          ),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 5),
        Text(
          _rq(
            context,
            'Adjust the search or filters to restore results.',
            'عدّل البحث أو الفلاتر لإظهار النتائج.',
          ),
        ),
        if (onClear != null) ...[
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: onClear,
            child: Text(_rq(context, 'Clear filters', 'مسح الفلاتر')),
          ),
        ],
      ],
    ),
  );
}

class _RequisitionDetailDialog extends StatelessWidget {
  const _RequisitionDetailDialog({
    required this.item,
    required this.canPublish,
    required this.managerMode,
    required this.onPublish,
  });

  final Requisition item;
  final bool canPublish;
  final bool managerMode;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    final approvals = item.approvals.isEmpty
        ? _previewApprovals(item)
        : item.approvals;
    final mockHistory = item.approvals.isEmpty;
    final channels = item.publishedChannels.isEmpty
        ? const ['Career Site', 'LinkedIn', 'Facebook', 'Instagram']
        : item.publishedChannels;
    final owner = approvals
        .where((step) => step.status != 'Approved')
        .map((step) => step.owner)
        .firstOrNull;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980, maxHeight: 820),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(22, 18, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _ltr(item.id),
                          style: TextStyle(color: context.tokens.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  StatusPill(
                    _stageLabel(context, item.stage),
                    _stageColor(context, item.stage),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: _rq(context, 'Close', 'إغلاق'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailFactGrid(
                      facts: [
                        (
                          label: _rq(context, 'Department', 'القسم'),
                          value: _departmentLabel(context, item.department),
                        ),
                        (
                          label: _rq(context, 'Location', 'الموقع'),
                          value: item.location,
                        ),
                        (
                          label: _rq(context, 'Owner', 'المسؤول'),
                          value:
                              owner ??
                              _rq(
                                context,
                                'Recruitment operations',
                                'عمليات التوظيف',
                              ),
                        ),
                        (
                          label: _rq(context, 'Expiry', 'تاريخ الانتهاء'),
                          value: _dateLabel(context, item.expiry),
                        ),
                        (
                          label: _rq(context, 'Salary range', 'نطاق الراتب'),
                          value: item.salary,
                        ),
                        (
                          label: _rq(context, 'Budget', 'الميزانية'),
                          value: item.budget,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _DetailSection(
                      title: _rq(
                        context,
                        'SLA and expiry health',
                        'حالة SLA والانتهاء',
                      ),
                      child: _DetailSla(item: item),
                    ),
                    const SizedBox(height: 14),
                    _DetailSection(
                      title: _rq(context, 'Approval history', 'سجل الموافقات'),
                      subtitle: mockHistory
                          ? _rq(
                              context,
                              'Preview-only seeded timeline · DEMO / MOCK',
                              'مسار تجريبي للمعاينة فقط · تجريبي / محاكاة',
                            )
                          : _rq(
                              context,
                              'Recorded approvers, timestamps, and comments',
                              'المعتمدون والتوقيتات والتعليقات المسجلة',
                            ),
                      child: _ApprovalTimeline(steps: approvals),
                    ),
                    const SizedBox(height: 14),
                    _DetailSection(
                      title: _rq(context, 'Requirements', 'المتطلبات'),
                      child: item.skills.isEmpty
                          ? Text(
                              _rq(
                                context,
                                'No requirements recorded',
                                'لم تُسجل متطلبات',
                              ),
                            )
                          : Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: item.skills
                                  .map((skill) => Chip(label: Text(skill)))
                                  .toList(),
                            ),
                    ),
                    const SizedBox(height: 14),
                    _DetailSection(
                      title: _rq(
                        context,
                        'Publishing readiness',
                        'الاستعداد للنشر',
                      ),
                      child: _PublishingReadiness(item: item),
                    ),
                    const SizedBox(height: 14),
                    _DetailSection(
                      title: _rq(context, 'Publishing channels', 'قنوات النشر'),
                      subtitle: item.publishedChannels.isEmpty
                          ? _rq(
                              context,
                              'Planned channels · Preview only · DEMO / MOCK',
                              'قنوات مخططة · معاينة فقط · تجريبي / محاكاة',
                            )
                          : _rq(
                              context,
                              'Published through mock integrations',
                              'تم النشر عبر تكاملات تجريبية',
                            ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: channels
                            .map(
                              (channel) => Chip(
                                avatar: Icon(
                                  item.publishedChannels.isEmpty
                                      ? Icons.visibility_outlined
                                      : Icons.check_circle_outline,
                                  size: 16,
                                ),
                                label: Text(_channelLabel(context, channel)),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  if (managerMode)
                    Expanded(
                      child: Text(
                        _rq(
                          context,
                          'Manager view · final HR actions are read-only',
                          'عرض المدير · إجراءات الموارد البشرية النهائية للقراءة فقط',
                        ),
                        style: TextStyle(color: context.tokens.textSecondary),
                      ),
                    )
                  else
                    const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(_rq(context, 'Close', 'إغلاق')),
                  ),
                  if (canPublish) ...[
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: onPublish,
                      icon: const Icon(Icons.publish_outlined),
                      label: Text(
                        _rq(context, 'Approve & publish', 'الموافقة والنشر'),
                      ),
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

  List<ApprovalStep> _previewApprovals(Requisition item) => [
    ApprovalStep(
      'Hiring Manager',
      'Assigned Hiring Manager (Demo)',
      'Approved',
      item.expiry.subtract(const Duration(days: 34)),
      comment: 'Workforce need confirmed · DEMO / MOCK',
    ),
    ApprovalStep(
      'Department Director',
      'Department Director (Demo)',
      item.stage.index >= RequisitionStage.financeReview.index
          ? 'Approved'
          : 'Pending',
      item.expiry.subtract(const Duration(days: 32)),
      comment: 'Department capacity review · DEMO / MOCK',
    ),
    ApprovalStep(
      'HR Approval',
      'HR Operations (Demo)',
      item.stage == RequisitionStage.published ? 'Approved' : 'Pending',
      item.expiry.subtract(const Duration(days: 30)),
      comment: 'Publishing readiness review · DEMO / MOCK',
    ),
  ];
}

class _DetailFactGrid extends StatelessWidget {
  const _DetailFactGrid({required this.facts});

  final List<({String label, String value})> facts;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth >= 760
          ? (constraints.maxWidth - 24) / 3
          : constraints.maxWidth >= 480
          ? (constraints.maxWidth - 12) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: facts
            .map(
              (fact) => Container(
                width: width,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.tokens.surfaceSubtle,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fact.label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.tokens.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fact.value,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      );
    },
  );
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: context.tokens.borderSubtle),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.tokens.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

class _DetailSla extends StatelessWidget {
  const _DetailSla({required this.item});

  final Requisition item;

  @override
  Widget build(BuildContext context) {
    final days = item.expiry.difference(DateTime.now()).inDays;
    final overdue = days < 0 || item.stage == RequisitionStage.expired;
    final risk = !overdue && days <= 7;
    final color = overdue
        ? context.tokens.danger
        : risk
        ? context.tokens.warning
        : context.tokens.success;
    final label = overdue
        ? _rq(context, 'Expired / overdue', 'منتهي / متأخر')
        : risk
        ? _rq(context, 'Expiry risk', 'خطر قرب الانتهاء')
        : _rq(context, 'On track', 'ضمن المدة');
    return Row(
      children: [
        Icon(Icons.timer_outlined, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: color, fontWeight: FontWeight.w800),
              ),
              Text(
                overdue
                    ? _rq(
                        context,
                        'Expiry target exceeded by ${days.abs()} days',
                        'تم تجاوز تاريخ الانتهاء بمقدار ${days.abs()} أيام',
                      )
                    : _rq(
                        context,
                        '$days days remaining until vacancy expiry',
                        'متبقي $days أيام حتى انتهاء الوظيفة الشاغرة',
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ApprovalTimeline extends StatelessWidget {
  const _ApprovalTimeline({required this.steps});

  final List<ApprovalStep> steps;

  @override
  Widget build(BuildContext context) => Column(
    children: steps.asMap().entries.map((entry) {
      final step = entry.value;
      final approved = step.status == 'Approved';
      final color = approved ? context.tokens.success : context.tokens.warning;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(
                approved ? Icons.check_circle : Icons.schedule,
                color: color,
                size: 20,
              ),
              if (entry.key < steps.length - 1)
                Container(
                  width: 2,
                  height: 52,
                  color: context.tokens.borderSubtle,
                ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _approvalText(context, step.label),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${_approvalText(context, step.owner)} · '
                    '${_approvalText(context, step.status)} · '
                    '${_dateLabel(context, step.time)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.tokens.textSecondary,
                    ),
                  ),
                  if (step.comment.isNotEmpty)
                    Text(
                      _approvalText(context, step.comment),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    }).toList(),
  );
}

String _approvalText(BuildContext context, String value) {
  const ar = {
    'Hiring Manager': 'مدير التوظيف',
    'Department Director': 'مدير الإدارة',
    'Finance Approval': 'موافقة الإدارة المالية',
    'HR Approval': 'موافقة الموارد البشرية',
    'Approved': 'تمت الموافقة',
    'Pending': 'قيد الانتظار',
    'Assigned Hiring Manager (Demo)': 'مدير التوظيف المعيّن (تجريبي)',
    'Department Director (Demo)': 'مدير الإدارة (تجريبي)',
    'HR Operations (Demo)': 'عمليات الموارد البشرية (تجريبي)',
    'Workforce need confirmed · DEMO / MOCK':
        'تم تأكيد احتياج القوى العاملة · تجريبي / محاكاة',
    'Department capacity review · DEMO / MOCK':
        'مراجعة قدرة الإدارة · تجريبي / محاكاة',
    'Publishing readiness review · DEMO / MOCK':
        'مراجعة الاستعداد للنشر · تجريبي / محاكاة',
    'Approved in enterprise demo': 'تمت الموافقة في العرض التجريبي',
  };
  return Directionality.of(context) == TextDirection.rtl
      ? ar[value] ?? value
      : value;
}

class _PublishingReadiness extends StatelessWidget {
  const _PublishingReadiness({required this.item});

  final Requisition item;

  @override
  Widget build(BuildContext context) {
    final checks = [
      (
        label: _rq(context, 'Approval route', 'مسار الموافقات'),
        complete:
            item.stage == RequisitionStage.published ||
            item.approvals.isNotEmpty &&
                item.approvals.every((step) => step.status == 'Approved'),
      ),
      (
        label: _rq(context, 'Requirements recorded', 'تم تسجيل المتطلبات'),
        complete: item.skills.isNotEmpty,
      ),
      (
        label: _rq(context, 'Valid vacancy dates', 'تواريخ الوظيفة صالحة'),
        complete: item.expiry.isAfter(DateTime.now()),
      ),
      (
        label: _rq(context, 'Channel tracking', 'تتبع قنوات النشر'),
        complete: item.publishedChannels.isNotEmpty,
      ),
    ];
    return Column(
      children: checks
          .map(
            (check) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    check.complete
                        ? Icons.check_circle_outline
                        : Icons.radio_button_unchecked,
                    color: check.complete
                        ? context.tokens.success
                        : context.tokens.warning,
                    size: 19,
                  ),
                  const SizedBox(width: 9),
                  Expanded(child: Text(check.label)),
                  Text(
                    check.complete
                        ? _rq(context, 'Ready', 'جاهز')
                        : _rq(context, 'Required', 'مطلوب'),
                    style: TextStyle(
                      color: check.complete
                          ? context.tokens.success
                          : context.tokens.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
