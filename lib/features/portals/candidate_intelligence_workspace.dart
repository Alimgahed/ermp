import 'package:flutter/material.dart';

import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import '../../../store/demo_store.dart';
import 'candidate_profile_dialog.dart';
import 'shared/schedule_interview_dialog.dart';

/// Enterprise HR candidate intelligence surface.
///
/// This workspace is intentionally presentation-only. All workflow mutations
/// are delegated to [DemoStore], so the canonical command bus remains the only
/// domain mutation boundary.
class EnterpriseCandidateIntelligenceWorkspace extends StatefulWidget {
  const EnterpriseCandidateIntelligenceWorkspace({
    super.key,
    required this.store,
  });

  final DemoStore store;

  @override
  State<EnterpriseCandidateIntelligenceWorkspace> createState() =>
      _EnterpriseCandidateIntelligenceWorkspaceState();
}

class _EnterpriseCandidateIntelligenceWorkspaceState
    extends State<EnterpriseCandidateIntelligenceWorkspace> {
  final _queryController = TextEditingController();
  final Set<String> _selectedIds = {};
  final Map<String, _CandidateSearchView> _savedViews = {};

  String _query = '';
  String? _department;
  String? _source;
  String _skill = '';
  ApplicationStage? _stage;
  int _minimumMatch = 0;
  bool _sortByMatch = true;
  bool _kanban = false;
  Candidate? _focusedCandidate;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  List<Candidate>? _cachedCandidates;

  void _invalidateCache() {
    _cachedCandidates = null;
  }

  @override
  void didUpdateWidget(covariant EnterpriseCandidateIntelligenceWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    _invalidateCache();
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _invalidateCache();
  }

  List<Candidate> get _filteredCandidates {
    if (_cachedCandidates != null) return _cachedCandidates!;
    final normalizedQuery = _query.trim().toLowerCase();
    final normalizedSkill = _skill.trim().toLowerCase();
    final result = widget.store.candidates
        .where((candidate) {
          final searchable = <String>[
            candidate.id,
            candidate.name,
            candidate.email,
            candidate.department,
            candidate.source,
            candidate.experience,
            candidate.education,
            ...candidate.skills,
          ].join(' ').toLowerCase();
          return (normalizedQuery.isEmpty ||
                  searchable.contains(normalizedQuery)) &&
              (_department == null || candidate.department == _department) &&
              (_source == null || candidate.source == _source) &&
              (_stage == null || candidate.stage == _stage) &&
              candidate.matchScore >= _minimumMatch &&
              (normalizedSkill.isEmpty ||
                  candidate.skills.any(
                    (value) => value.toLowerCase().contains(normalizedSkill),
                  ));
        })
        .toList(growable: false);
    result.sort(
      (a, b) => _sortByMatch
          ? b.matchScore.compareTo(a.matchScore)
          : a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    _cachedCandidates = result;
    return result;
  }

  int get _activeFilterCount => [
    _department,
    _source,
    _stage,
    if (_minimumMatch > 0) _minimumMatch,
    if (_skill.isNotEmpty) _skill,
  ].where((value) => value != null).length;

  @override
  Widget build(BuildContext context) {
    final candidates = _filteredCandidates;
    _selectedIds.removeWhere(
      (id) => !widget.store.candidates.any((candidate) => candidate.id == id),
    );

    return Semantics(
      container: true,
      label: tx(
        context,
        'HR candidate intelligence workspace',
        'مساحة ذكاء المرشحين للموارد البشرية',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            eyebrow: tx(context, 'Talent intelligence', 'ذكاء المواهب'),
            contextLabel: tx(
              context,
              'HR & Recruitment / Candidates',
              'الموارد البشرية والتوظيف / المرشحون',
            ),
            title: tx(context, 'Candidate intelligence', 'ذكاء المرشحين'),
            subtitle: tx(
              context,
              'Find, assess, compare, and progress qualified people from one decision workspace.',
              'ابحث عن المرشحين المؤهلين وقيّمهم وقارن بينهم وانقلهم عبر المراحل من مساحة قرار واحدة.',
            ),
            trailing: const DemoBadge(),
          ),
          _CommandBar(
            queryController: _queryController,
            resultCount: candidates.length,
            activeFilterCount: _activeFilterCount,
            sortByMatch: _sortByMatch,
            kanban: _kanban,
            savedViews: _savedViews.keys.toList(growable: false),
            onQueryChanged: (value) => setState(() => _query = value),
            onOpenFilters: _openAdvancedFilters,
            onClear: _clearFilters,
            onSaveView: _saveCurrentView,
            onLoadView: _loadSavedView,
            onDeleteView: _deleteSavedView,
            onSortChanged: (match) => setState(() => _sortByMatch = match),
            onViewChanged: (kanban) => setState(() => _kanban = kanban),
          ),
          const SizedBox(height: 14),
          _CandidateSummaryStrip(candidates: candidates),
          if (_selectedIds.isNotEmpty) ...[
            const SizedBox(height: 14),
            _BulkActionBar(
              count: _selectedIds.length,
              compareEnabled: _selectedIds.length >= 2,
              onCompare: _openComparison,
              onAction: _runBulkAction,
              onClear: () => setState(_selectedIds.clear),
            ),
          ],
          const SizedBox(height: 14),
          _buildDirectory(candidates),
        ],
      ),
    );
  }

  Widget _buildDirectory(List<Candidate> candidates) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx(
                        context,
                        _kanban ? 'Candidate pipeline' : 'Candidate directory',
                        _kanban ? 'مسار المرشحين' : 'دليل المرشحين',
                      ),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tx(
                        context,
                        _kanban
                            ? 'Drag a candidate to a valid stage; every move is audited.'
                            : 'Ranked by transparent profile and workflow evidence.',
                        _kanban
                            ? 'اسحب المرشح إلى مرحلة صالحة؛ تُسجَّل كل حركة في سجل المراجعة.'
                            : 'مرتّب حسب أدلة الملف ومسار العمل القابلة للتفسير.',
                      ),
                      style: TextStyle(
                        color: context.tokens.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                tx(
                  context,
                  '${candidates.length} records',
                  '${candidates.length} سجل',
                ),
                style: TextStyle(
                  color: context.tokens.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: context.tokens.borderSubtle),
        if (candidates.isEmpty)
          EmptyState(
            title: tx(
              context,
              'No candidates found',
              'لم يتم العثور على مرشحين',
            ),
            message: tx(
              context,
              'Clear filters or broaden the search criteria.',
              'امسح عوامل التصفية أو وسّع معايير البحث.',
            ),
            icon: Icons.person_search_outlined,
          )
        else if (_kanban)
          _CandidateKanban(
            candidates: candidates,
            focusedId: _focusedCandidate?.id,
            onFocused: _focusCandidate,
            onMoved: _moveCandidate,
          )
        else
          _CandidateTable(
            candidates: candidates,
            selectedIds: _selectedIds,
            focusedId: _focusedCandidate?.id,
            onSelectionChanged: _toggleSelection,
            onSelectAll: _toggleAll,
            onFocused: _focusCandidate,
            onAction: _runSingleAction,
            onAiInsights: _openAiInsights,
          ),
      ],
    ),
  );

  void _focusCandidate(Candidate candidate) {
    setState(() => _focusedCandidate = candidate);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: FractionallySizedBox(
          heightFactor: .86,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: _CandidateDetailPanel(
              store: widget.store,
              candidate: candidate,
              onAction: (candidate, action) {
                Navigator.pop(context);
                _runSingleAction(candidate, action);
              },
              onAiInsights: () {
                Navigator.pop(context);
                _openAiInsights(candidate);
              },
            ),
          ),
        ),
      ),
    );
  }

  void _toggleSelection(Candidate candidate, bool selected) => setState(() {
    if (selected) {
      _selectedIds.add(candidate.id);
    } else {
      _selectedIds.remove(candidate.id);
    }
  });

  void _toggleAll(List<Candidate> candidates, bool selected) => setState(() {
    if (selected) {
      _selectedIds.addAll(candidates.map((candidate) => candidate.id));
    } else {
      _selectedIds.removeAll(candidates.map((candidate) => candidate.id));
    }
  });

  void _clearFilters() => setState(() {
    _query = '';
    _queryController.clear();
    _department = null;
    _source = null;
    _stage = null;
    _minimumMatch = 0;
    _skill = '';
  });

  Future<void> _openAdvancedFilters() async {
    final result = await showDialog<_CandidateSearchView>(
      context: context,
      builder: (context) => _AdvancedFilterDialog(
        initial: _currentView(''),
        candidates: widget.store.candidates,
      ),
    );
    if (result == null) return;
    setState(() {
      _department = result.department;
      _source = result.source;
      _stage = result.stage;
      _minimumMatch = result.minimumMatch;
      _skill = result.skill;
    });
  }

  _CandidateSearchView _currentView(String name) => _CandidateSearchView(
    name: name,
    query: _query,
    department: _department,
    source: _source,
    skill: _skill,
    stage: _stage,
    minimumMatch: _minimumMatch,
    sortByMatch: _sortByMatch,
    kanban: _kanban,
  );

  Future<void> _saveCurrentView() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tx(context, 'Save search view', 'حفظ عرض البحث')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: tx(context, 'View name', 'اسم العرض'),
            hintText: tx(
              context,
              'e.g. Clinical shortlist',
              'مثال: القائمة السريرية',
            ),
          ),
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tx(context, 'Cancel', 'إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(tx(context, 'Save', 'حفظ')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || name == null || name.isEmpty) return;
    setState(() => _savedViews[name] = _currentView(name));
    _announce(tx(context, 'Search view saved', 'تم حفظ عرض البحث'));
  }

  void _loadSavedView(String name) {
    final view = _savedViews[name];
    if (view == null) return;
    setState(() {
      _query = view.query;
      _queryController.text = view.query;
      _department = view.department;
      _source = view.source;
      _skill = view.skill;
      _stage = view.stage;
      _minimumMatch = view.minimumMatch;
      _sortByMatch = view.sortByMatch;
      _kanban = view.kanban;
    });
  }

  void _deleteSavedView(String name) {
    setState(() => _savedViews.remove(name));
    _announce(tx(context, 'Saved view deleted', 'تم حذف العرض المحفوظ'));
  }

  List<Candidate> get _selectedCandidates => widget.store.candidates
      .where((candidate) => _selectedIds.contains(candidate.id))
      .toList(growable: false);

  Future<void> _runBulkAction(String action) async {
    final candidates = _selectedCandidates;
    if (candidates.isEmpty) return;
    if (action == 'compare') {
      _openComparison();
      return;
    }
    if (action == 'reject') {
      final reason = await _requestRejectionReason();
      if (reason == null) return;
      for (final candidate in candidates) {
        _safeCommand(
          () => widget.store.moveCandidate(
            candidate,
            ApplicationStage.rejected,
            reason: reason,
          ),
        );
      }
    } else if (action == 'shortlist') {
      for (final candidate in candidates) {
        _safeCommand(
          () => widget.store.moveCandidate(
            candidate,
            ApplicationStage.shortlisted,
          ),
        );
      }
    } else if (action == 'interview') {
      for (final candidate in candidates) {
        _safeCommand(() => widget.store.scheduleInterview(candidate));
      }
    } else if (action == 'assessment') {
      for (final candidate in candidates) {
        _safeCommand(
          () => widget.store.scheduleInterview(candidate, assessment: true),
        );
      }
    } else {
      _announce(
        tx(
          context,
          '${_bulkActionLabel(context, action)} prepared for ${candidates.length} candidates · DEMO / MOCK',
          'تم تجهيز ${_bulkActionLabel(context, action)} لـ ${candidates.length} مرشح · تجريبي',
        ),
      );
    }
    if (mounted &&
        {'reject', 'shortlist', 'interview', 'assessment'}.contains(action)) {
      setState(_selectedIds.clear);
    }
  }

  Future<void> _runSingleAction(Candidate candidate, String action) async {
    if (action == 'view_profile') {
      showDialog<void>(
        context: context,
        builder: (_) => CandidateProfileDialog(candidate: candidate),
      );
    } else if (action == 'reject') {
      final reason = await _requestRejectionReason();
      if (reason == null) return;
      _safeCommand(
        () => widget.store.moveCandidate(
          candidate,
          ApplicationStage.rejected,
          reason: reason,
        ),
      );
    } else if (action == 'shortlist') {
      _safeCommand(
        () =>
            widget.store.moveCandidate(candidate, ApplicationStage.shortlisted),
      );
    } else if (action == 'interview') {
      showDialog<void>(
        context: context,
        builder: (_) => ScheduleInterviewDialog(store: widget.store, candidate: candidate),
      );
    } else if (action == 'assessment') {
      _safeCommand(
        () => widget.store.scheduleInterview(candidate, assessment: true),
      );
    } else if (action == 'offer') {
      _safeCommand(() => widget.store.sendOffer(candidate));
    }
  }

  void _moveCandidate(Candidate candidate, ApplicationStage stage) {
    if (candidate.stage == stage) return;
    _safeCommand(() => widget.store.moveCandidate(candidate, stage));
  }

  void _safeCommand(VoidCallback command) {
    try {
      command();
      if (mounted) {
        setState(() {
          if (_focusedCandidate != null) {
            _focusedCandidate = widget.store.candidates
                .where((candidate) => candidate.id == _focusedCandidate!.id)
                .firstOrNull;
          }
        });
      }
    } catch (error) {
      _announce(
        tx(context, 'Action unavailable: $error', 'الإجراء غير متاح: $error'),
        error: true,
      );
    }
  }

  Future<String?> _requestRejectionReason() {
    var reason = tx(context, 'Role-fit review', 'مراجعة الملاءمة للدور');
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tx(context, 'Confirm rejection', 'تأكيد الرفض')),
        content: TextFormField(
          initialValue: reason,
          minLines: 2,
          maxLines: 4,
          onChanged: (value) => reason = value.trim(),
          decoration: InputDecoration(
            labelText: tx(context, 'Reason (required)', 'السبب (مطلوب)'),
            helperText: tx(
              context,
              'A multi-channel rejection event will be recorded as DEMO / MOCK.',
              'سيتم تسجيل حدث رفض متعدد القنوات كحدث تجريبي.',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tx(context, 'Cancel', 'إلغاء')),
          ),
          FilledButton(
            onPressed: () {
              if (reason.isNotEmpty) Navigator.pop(context, reason);
            },
            child: Text(tx(context, 'Reject', 'رفض')),
          ),
        ],
      ),
    );
  }

  void _openComparison() {
    final candidates = _selectedCandidates.take(4).toList(growable: false);
    if (candidates.length < 2) return;
    showDialog<void>(
      context: context,
      builder: (context) => _CandidateComparisonDialog(candidates: candidates),
    );
  }

  void _openAiInsights(Candidate candidate) => showDialog<void>(
    context: context,
    builder: (context) => _AiInsightsDialog(candidate: candidate),
  );

  void _announce(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? context.tokens.danger : null,
        ),
      );
  }
}

class _CommandBar extends StatelessWidget {
  const _CommandBar({
    required this.queryController,
    required this.resultCount,
    required this.activeFilterCount,
    required this.sortByMatch,
    required this.kanban,
    required this.savedViews,
    required this.onQueryChanged,
    required this.onOpenFilters,
    required this.onClear,
    required this.onSaveView,
    required this.onLoadView,
    required this.onDeleteView,
    required this.onSortChanged,
    required this.onViewChanged,
  });

  final TextEditingController queryController;
  final int resultCount, activeFilterCount;
  final bool sortByMatch, kanban;
  final List<String> savedViews;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onOpenFilters, onClear, onSaveView;
  final ValueChanged<String> onLoadView, onDeleteView;
  final ValueChanged<bool> onSortChanged, onViewChanged;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 760;
          final search = TextField(
            controller: queryController,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: queryController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: tx(context, 'Clear search', 'مسح البحث'),
                      onPressed: onClear,
                      icon: const Icon(Icons.close, size: 18),
                    ),
              hintText: tx(
                context,
                'Search name, ID, skill, education or source',
                'ابحث بالاسم أو المعرّف أو المهارة أو التعليم أو المصدر',
              ),
            ),
          );
          final controls = Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Badge(
                isLabelVisible: activeFilterCount > 0,
                label: Text('$activeFilterCount'),
                child: OutlinedButton.icon(
                  onPressed: onOpenFilters,
                  icon: const Icon(Icons.tune, size: 18),
                  label: Text(tx(context, 'Filters', 'عوامل التصفية')),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: tx(context, 'Saved searches', 'عمليات البحث المحفوظة'),
                onSelected: (value) {
                  if (value == '__save') {
                    onSaveView();
                  } else if (value.startsWith('__delete:')) {
                    onDeleteView(value.substring(9));
                  } else {
                    onLoadView(value);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: '__save',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.bookmark_add_outlined),
                      title: Text(
                        tx(context, 'Save current view', 'حفظ العرض الحالي'),
                      ),
                    ),
                  ),
                  if (savedViews.isEmpty)
                    PopupMenuItem(
                      enabled: false,
                      child: Text(
                        tx(
                          context,
                          'No saved searches',
                          'لا توجد عمليات بحث محفوظة',
                        ),
                      ),
                    ),
                  ...savedViews.expand(
                    (name) => [
                      PopupMenuItem(value: name, child: Text(name)),
                      PopupMenuItem(
                        value: '__delete:$name',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 17,
                              color: context.tokens.danger,
                            ),
                            const SizedBox(width: 8),
                            Text(tx(context, 'Delete $name', 'حذف $name')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                child: OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.bookmarks_outlined, size: 18),
                  label: Text(tx(context, 'Saved', 'المحفوظات')),
                ),
              ),
              PopupMenuButton<bool>(
                tooltip: tx(context, 'Sort candidates', 'ترتيب المرشحين'),
                initialValue: sortByMatch,
                onSelected: onSortChanged,
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: true,
                    child: Text(tx(context, 'Match score', 'درجة المطابقة')),
                  ),
                  PopupMenuItem(
                    value: false,
                    child: Text(tx(context, 'Candidate name', 'اسم المرشح')),
                  ),
                ],
                child: IconButton.filledTonal(
                  onPressed: null,
                  icon: const Icon(Icons.sort, size: 19),
                ),
              ),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.table_rows_outlined, size: 18),
                    tooltip: tx(context, 'Table view', 'عرض الجدول'),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.view_kanban_outlined, size: 18),
                    tooltip: tx(context, 'Kanban view', 'عرض كانبان'),
                  ),
                ],
                selected: {kanban},
                onSelectionChanged: (value) => onViewChanged(value.first),
              ),
            ],
          );
          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                search,
                const SizedBox(height: 10),
                controls,
                const SizedBox(height: 6),
                Text(
                  tx(context, '$resultCount results', '$resultCount نتيجة'),
                  style: TextStyle(
                    color: context.tokens.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: search),
              const SizedBox(width: 10),
              controls,
              const SizedBox(width: 10),
              Text(
                tx(context, '$resultCount results', '$resultCount نتيجة'),
                style: TextStyle(
                  color: context.tokens.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _CandidateSummaryStrip extends StatelessWidget {
  const _CandidateSummaryStrip({required this.candidates});
  final List<Candidate> candidates;

  @override
  Widget build(BuildContext context) {
    final shortlisted = candidates
        .where((c) => c.stage == ApplicationStage.shortlisted)
        .length;
    final interviews = candidates
        .where((c) => c.stage == ApplicationStage.interview)
        .length;
    final atRisk = candidates.where((c) => c.matchScore < 70).length;
    final average = candidates.isEmpty
        ? 0
        : (candidates.fold<int>(0, (sum, item) => sum + item.matchScore) /
                  candidates.length)
              .round();
    final items = [
      (
        tx(context, 'Visible candidates', 'المرشحون الظاهرون'),
        '${candidates.length}',
        Icons.people_outline,
        context.tokens.info,
      ),
      (
        tx(context, 'Average match', 'متوسط المطابقة'),
        '$average%',
        Icons.track_changes_outlined,
        context.tokens.success,
      ),
      (
        tx(context, 'Shortlisted', 'القائمة المختصرة'),
        '$shortlisted',
        Icons.person_add_alt_1_outlined,
        context.tokens.info,
      ),
      (
        tx(context, 'In interview', 'في المقابلة'),
        '$interviews',
        Icons.event_available_outlined,
        context.tokens.warning,
      ),
      (
        tx(context, 'Needs review', 'تتطلب المراجعة'),
        '$atRisk',
        Icons.error_outline,
        context.tokens.danger,
      ),
    ];
    return Card(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = constraints.maxWidth < 760
              ? constraints.maxWidth / 2
              : constraints.maxWidth / 5;
          return Wrap(
            children: items
                .map(
                  (item) => SizedBox(
                    width: cellWidth,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          Icon(item.$3, size: 19, color: item.$4),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.$2,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  item.$1,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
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
                .toList(growable: false),
          );
        },
      ),
    );
  }
}

class _BulkActionBar extends StatelessWidget {
  const _BulkActionBar({
    required this.count,
    required this.compareEnabled,
    required this.onCompare,
    required this.onAction,
    required this.onClear,
  });
  final int count;
  final bool compareEnabled;
  final VoidCallback onCompare, onClear;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: tx(context, '$count candidates selected', 'تم تحديد $count مرشح'),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: context.tokens.navCanvas,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            tx(context, '$count selected', 'تم تحديد $count'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 4),
          FilledButton.tonalIcon(
            onPressed: compareEnabled ? onCompare : null,
            icon: const Icon(Icons.compare_arrows, size: 18),
            label: Text(tx(context, 'Compare', 'مقارنة')),
          ),
          PopupMenuButton<String>(
            tooltip: tx(context, 'Bulk actions', 'إجراءات جماعية'),
            onSelected: onAction,
            itemBuilder: (context) =>
                [
                      'shortlist',
                      'interview',
                      'assessment',
                      'reject',
                      'recruiter',
                      'notification',
                      'talent',
                    ]
                    .map(
                      (action) => PopupMenuItem(
                        value: action,
                        child: Text(_bulkActionLabel(context, action)),
                      ),
                    )
                    .toList(growable: false),
            child: FilledButton.tonalIcon(
              onPressed: null,
              icon: const Icon(Icons.bolt_outlined, size: 18),
              label: Text(tx(context, 'Bulk action', 'إجراء جماعي')),
            ),
          ),
          TextButton(
            onPressed: onClear,
            child: Text(
              tx(context, 'Clear selection', 'مسح التحديد'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
}

String _bulkActionLabel(BuildContext context, String action) =>
    switch (action) {
      'shortlist' => tx(context, 'Shortlist', 'إضافة للقائمة المختصرة'),
      'interview' => tx(context, 'Schedule interview', 'جدولة مقابلة'),
      'assessment' => tx(context, 'Assign assessment', 'تعيين تقييم'),
      'reject' => tx(context, 'Reject', 'رفض'),
      'recruiter' => tx(context, 'Assign recruiter', 'تعيين مسؤول توظيف'),
      'notification' => tx(context, 'Send notification', 'إرسال إشعار'),
      'talent' => tx(context, 'Add to Talent Pool', 'إضافة إلى بنك المواهب'),
      _ => action,
    };

class _CandidateTable extends StatelessWidget {
  const _CandidateTable({
    required this.candidates,
    required this.selectedIds,
    required this.focusedId,
    required this.onSelectionChanged,
    required this.onSelectAll,
    required this.onFocused,
    required this.onAction,
    required this.onAiInsights,
  });
  final List<Candidate> candidates;
  final Set<String> selectedIds;
  final String? focusedId;
  final void Function(Candidate, bool) onSelectionChanged;
  final void Function(List<Candidate>, bool) onSelectAll;
  final ValueChanged<Candidate> onFocused, onAiInsights;
  final void Function(Candidate, String) onAction;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: constraints.maxWidth > 1040 ? constraints.maxWidth : 1040),
        child: DataTable(
          showCheckboxColumn: true,
          headingRowColor: WidgetStatePropertyAll(context.tokens.surfaceSubtle),
          dataRowMinHeight: 64,
          dataRowMaxHeight: 70,
          onSelectAll: (value) => onSelectAll(candidates, value ?? false),
          columns: [
          DataColumn(label: Text(tx(context, 'CANDIDATE', 'المرشح'))),
          DataColumn(label: Text(tx(context, 'STAGE', 'المرحلة'))),
          DataColumn(label: Text(tx(context, 'MATCH', 'المطابقة'))),
          DataColumn(label: Text(tx(context, 'EVIDENCE', 'الأدلة'))),
          DataColumn(label: Text(tx(context, 'SOURCE', 'المصدر'))),
          DataColumn(label: Text(tx(context, 'ACTION', 'إجراء'))),
        ],
        rows: candidates
            .map((candidate) {
              final selected = selectedIds.contains(candidate.id);
              return DataRow(
                selected: selected,
                color: focusedId == candidate.id
                    ? WidgetStatePropertyAll(
                        context.tokens.info.withValues(alpha: .07),
                      )
                    : null,
                onSelectChanged: (value) =>
                    onSelectionChanged(candidate, value ?? false),
                cells: [
                  DataCell(
                    Semantics(
                      button: true,
                      label: tx(
                        context,
                        'Open ${candidate.name}',
                        'فتح ملف ${candidate.name}',
                      ),
                      child: InkWell(
                        onTap: () => onFocused(candidate),
                        child: SizedBox(
                          width: 250,
                          child: Row(
                            children: [
                              CandidateAvatar(name: candidate.name, size: 38),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      candidate.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      '${candidate.id} · ${candidate.department}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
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
                    ),
                  ),
                  DataCell(
                    StatusPill(
                      _stageLabel(context, candidate.stage),
                      applicationColor(candidate.stage),
                    ),
                  ),
                  DataCell(_ScoreRing(value: candidate.matchScore)),
                  DataCell(
                    SizedBox(
                      width: 190,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${tx(context, 'Assessment', 'التقييم')} ${candidate.assessmentScore == 0 ? '—' : '${candidate.assessmentScore}%'} · ${tx(context, 'Interview', 'المقابلة')} ${candidate.interviewScore == 0 ? '—' : '${candidate.interviewScore}%'}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            candidate.skills.take(2).join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: context.tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  DataCell(Text(candidate.source)),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: tx(
                            context,
                            'AI Insights (Demo)',
                            'رؤى الذكاء الاصطناعي (تجريبي)',
                          ),
                          onPressed: () => onAiInsights(candidate),
                          icon: Icon(
                            Icons.auto_awesome_outlined,
                            color: context.tokens.warning,
                            size: 19,
                          ),
                        ),
                        _CandidateActionMenu(
                          candidate: candidate,
                          onAction: onAction,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            })
            .toList(growable: false),
          ),
        ),
      ),
    );
  }

class _CandidateKanban extends StatelessWidget {
  const _CandidateKanban({
    required this.candidates,
    required this.focusedId,
    required this.onFocused,
    required this.onMoved,
  });
  final List<Candidate> candidates;
  final String? focusedId;
  final ValueChanged<Candidate> onFocused;
  final void Function(Candidate, ApplicationStage) onMoved;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 500,
    child: Scrollbar(
      thumbVisibility: true,
      child: ListView.separated(
        padding: const EdgeInsets.all(14),
        scrollDirection: Axis.horizontal,
        itemCount: ApplicationStage.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final stage = ApplicationStage.values[index];
          final stageCandidates = candidates
              .where((candidate) => candidate.stage == stage)
              .toList(growable: false);
          return DragTarget<Candidate>(
            onWillAcceptWithDetails: (details) => details.data.stage != stage,
            onAcceptWithDetails: (details) => onMoved(details.data, stage),
            builder: (context, candidateData, rejectedData) => Container(
              width: 248,
              decoration: BoxDecoration(
                color: candidateData.isNotEmpty
                    ? applicationColor(stage).withValues(alpha: .12)
                    : context.tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
                border: Border.all(
                  color: candidateData.isNotEmpty
                      ? applicationColor(stage)
                      : context.tokens.borderSubtle,
                  width: candidateData.isNotEmpty ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _stageLabel(context, stage),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: context.tokens.surfaceBase,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${stageCandidates.length}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: context.tokens.borderSubtle),
                  Expanded(
                    child: stageCandidates.isEmpty
                        ? Center(
                            child: Text(
                              tx(
                                context,
                                'Drop candidate here',
                                'اسحب المرشح هنا',
                              ),
                              style: TextStyle(
                                fontSize: 11,
                                color: context.tokens.textTertiary,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(10),
                            itemCount: stageCandidates.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, candidateIndex) {
                              final candidate = stageCandidates[candidateIndex];
                              final card = _KanbanCandidateCard(
                                candidate: candidate,
                                focused: candidate.id == focusedId,
                                onTap: () => onFocused(candidate),
                              );
                              return LongPressDraggable<Candidate>(
                                data: candidate,
                                feedback: Material(
                                  elevation: 8,
                                  borderRadius: BorderRadius.circular(
                                    EnterpriseRadius.control,
                                  ),
                                  child: SizedBox(
                                    width: 228,
                                    child: _KanbanCandidateCard(
                                      candidate: candidate,
                                      focused: true,
                                      onTap: null,
                                    ),
                                  ),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: .35,
                                  child: card,
                                ),
                                child: card,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _KanbanCandidateCard extends StatelessWidget {
  const _KanbanCandidateCard({
    required this.candidate,
    required this.focused,
    required this.onTap,
  });
  final Candidate candidate;
  final bool focused;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tx(
      context,
      'Open ${candidate.name}, ${candidate.matchScore}% match',
      'فتح ${candidate.name}، مطابقة ${candidate.matchScore}٪',
    ),
    child: Material(
      color: context.tokens.surfaceBase,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        side: BorderSide(
          color: focused ? context.tokens.info : context.tokens.borderSubtle,
          width: focused ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CandidateAvatar(name: candidate.name, size: 30),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      candidate.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    '${candidate.matchScore}%',
                    style: TextStyle(
                      color: _scoreColor(context, candidate.matchScore),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                candidate.department,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: context.tokens.textSecondary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                candidate.skills.take(2).join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _CandidateDetailPanel extends StatelessWidget {
  const _CandidateDetailPanel({
    required this.store,
    required this.candidate,
    required this.onAction,
    required this.onAiInsights,
  });
  final DemoStore store;
  final Candidate? candidate;
  final void Function(Candidate, String) onAction;
  final VoidCallback? onAiInsights;

  @override
  Widget build(BuildContext context) {
    final item = candidate;
    if (item == null) {
      return Card(
        child: EmptyState(
          title: tx(context, 'Select a candidate', 'اختر مرشحًا'),
          message: tx(
            context,
            'Open a row or card to review evidence and activity.',
            'افتح صفًا أو بطاقة لمراجعة الأدلة والنشاط.',
          ),
          icon: Icons.account_box_outlined,
        ),
      );
    }
    final activity = store.activityTimeline
        .where((event) => event.entity.contains(item.id))
        .take(4)
        .toList(growable: false);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CandidateAvatar(name: item.name, size: 46),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${item.id} · ${item.department}',
                        style: TextStyle(
                          fontSize: 12,
                          color: context.tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      StatusPill(
                        _stageLabel(context, item.stage),
                        applicationColor(item.stage),
                      ),
                    ],
                  ),
                ),
                _CandidateActionMenu(candidate: item, onAction: onAction),
              ],
            ),
            const SizedBox(height: 10),
            _HiringScoreDisclosure(candidate: item),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.tokens.info.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: context.tokens.info.withValues(alpha: .22),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.document_scanner_outlined,
                    color: context.tokens.info,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx(
                            context,
                            'CV parsed successfully',
                            'تم تحليل السيرة الذاتية بنجاح',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          tx(
                            context,
                            '${item.skills.length} skills and structured experience evidence extracted for matching.',
                            'تم استخراج ${item.skills.length} مهارات وأدلة خبرة منظمة للمطابقة.',
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            color: context.tokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const DemoBadge(),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _EvidenceMetric(
                    label: tx(context, 'CV match', 'مطابقة السيرة'),
                    value: '${item.matchScore}%',
                    color: _scoreColor(context, item.matchScore),
                  ),
                ),
                Expanded(
                  child: _EvidenceMetric(
                    label: tx(context, 'Overall', 'الإجمالي'),
                    value: '${item.overallScore}%',
                    color: _scoreColor(context, item.overallScore),
                  ),
                ),
                Expanded(
                  child: _EvidenceMetric(
                    label: tx(context, 'Profile', 'الملف'),
                    value: '${item.profileCompletion.clamp(0, 100)}%',
                    color: context.tokens.info,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _DetailRow(
              icon: Icons.work_outline,
              label: tx(context, 'Experience', 'الخبرة'),
              value: item.experience,
            ),
            _DetailRow(
              icon: Icons.school_outlined,
              label: tx(context, 'Education', 'التعليم'),
              value: item.education,
            ),
            _DetailRow(
              icon: Icons.campaign_outlined,
              label: tx(context, 'Source', 'المصدر'),
              value: item.source,
            ),
            _DetailRow(
              icon: Icons.alternate_email,
              label: tx(context, 'Email', 'البريد الإلكتروني'),
              value: item.email,
            ),
            const SizedBox(height: 12),
            Text(
              tx(context, 'Skills evidence', 'أدلة المهارات'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: item.skills
                  .map(
                    (skill) => Chip(
                      label: Text(skill),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onAiInsights,
              icon: const Icon(Icons.auto_awesome_outlined),
              label: Text(
                tx(
                  context,
                  'AI Insights (Demo)',
                  'رؤى الذكاء الاصطناعي (تجريبي)',
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    tx(context, 'Recent activity', 'النشاط الأخير'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const DemoBadge(),
              ],
            ),
            const SizedBox(height: 8),
            if (activity.isEmpty)
              Text(
                tx(
                  context,
                  'No recent activity for this record.',
                  'لا يوجد نشاط حديث لهذا السجل.',
                ),
                style: TextStyle(
                  fontSize: 12,
                  color: context.tokens.textSecondary,
                ),
              )
            else
              ...activity.map(
                (event) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Icon(
                          Icons.circle,
                          size: 8,
                          color: context.tokens.info,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.action,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${event.actor} · ${_shortDate(event.time)}',
                              style: TextStyle(
                                fontSize: 10,
                                color: context.tokens.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CandidateActionMenu extends StatelessWidget {
  const _CandidateActionMenu({required this.candidate, required this.onAction});
  final Candidate candidate;
  final void Function(Candidate, String) onAction;
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: tx(context, 'Candidate actions', 'إجراءات المرشح'),
    onSelected: (value) => onAction(candidate, value),
    itemBuilder: (context) => [
      for (final action in [
        'view_profile',
        'shortlist',
        'interview',
        'assessment',
        'offer',
        'reject',
      ])
        PopupMenuItem(
          value: action,
          child: Text(
            action == 'view_profile'
                ? tx(context, 'View Profile', 'عرض الملف')
                : action == 'offer'
                    ? tx(context, 'Send offer', 'إرسال عرض')
                    : _bulkActionLabel(context, action),
          ),
        ),
    ],
  );
}

class _EvidenceMetric extends StatelessWidget {
  const _EvidenceMetric({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label, value;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      Text(
        label,
        style: TextStyle(fontSize: 10, color: context.tokens.textSecondary),
      ),
    ],
  );
}

class _HiringScoreDisclosure extends StatelessWidget {
  const _HiringScoreDisclosure({required this.candidate});

  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    final score = candidate.hiringScore;
    const labelMap = <String, String>{
      'CV Match': 'مطابقة السيرة الذاتية',
      'Assessment': 'التقييم',
      'Interview / Panel': 'المقابلة / اللجنة',
      'Experience': 'الخبرة',
      'Skills': 'المهارات',
    };
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ExpansionTile(
        dense: true,
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(
          tx(context, 'Transparent score calculation', 'تفاصيل احتساب الدرجة'),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          tx(
            context,
            '${score.recommendation} · applied weights total 100%',
            '${switch (score.recommendation) {
              'Proceed' => 'موصى بالاستمرار',
              'Hold' => 'قيد المراجعة',
              _ => 'موصى بالرفض',
            }} · إجمالي الأوزان المطبقة 100٪',
          ),
          style: TextStyle(fontSize: 11, color: context.tokens.textSecondary),
        ),
        children: [
          const Divider(height: 1),
          for (final entry in score.components.entries)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tx(context, entry.key, labelMap[entry.key] ?? entry.key),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Text(
                    '${entry.value}% × ${(score.appliedWeights[entry.key]! * 100).toStringAsFixed(1)}%',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: context.tokens.textTertiary),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style.copyWith(fontSize: 12),
              children: [
                TextSpan(
                  text: '$label · ',
                  style: TextStyle(color: context.tokens.textSecondary),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.value});
  final int value;
  @override
  Widget build(BuildContext context) => Semantics(
    label: tx(context, '$value percent match', 'مطابقة $value بالمائة'),
    child: SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: value / 100,
            strokeWidth: 5,
            backgroundColor: context.tokens.surfaceStrong,
            color: _scoreColor(context, value),
          ),
          Text(
            '$value',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    ),
  );
}

class _AdvancedFilterDialog extends StatefulWidget {
  const _AdvancedFilterDialog({
    required this.initial,
    required this.candidates,
  });
  final _CandidateSearchView initial;
  final List<Candidate> candidates;
  @override
  State<_AdvancedFilterDialog> createState() => _AdvancedFilterDialogState();
}

class _AdvancedFilterDialogState extends State<_AdvancedFilterDialog> {
  String? department, source;
  ApplicationStage? stage;
  late int minimumMatch;
  late final TextEditingController skillController;

  @override
  void initState() {
    super.initState();
    department = widget.initial.department;
    source = widget.initial.source;
    stage = widget.initial.stage;
    minimumMatch = widget.initial.minimumMatch;
    skillController = TextEditingController(text: widget.initial.skill);
  }

  @override
  void dispose() {
    skillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final departments =
        widget.candidates.map((c) => c.department).toSet().toList()..sort();
    final sources = widget.candidates.map((c) => c.source).toSet().toList()
      ..sort();
    return AlertDialog(
      title: Text(
        tx(
          context,
          'Advanced candidate filters',
          'عوامل تصفية المرشحين المتقدمة',
        ),
      ),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String?>(
                initialValue: department,
                decoration: InputDecoration(
                  labelText: tx(context, 'Department', 'القسم'),
                ),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(tx(context, 'All departments', 'جميع الأقسام')),
                  ),
                  ...departments.map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  ),
                ],
                onChanged: (value) => setState(() => department = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: source,
                decoration: InputDecoration(
                  labelText: tx(context, 'Source', 'المصدر'),
                ),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(tx(context, 'All sources', 'جميع المصادر')),
                  ),
                  ...sources.map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  ),
                ],
                onChanged: (value) => setState(() => source = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ApplicationStage?>(
                initialValue: stage,
                decoration: InputDecoration(
                  labelText: tx(context, 'Pipeline stage', 'مرحلة المسار'),
                ),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(tx(context, 'All stages', 'جميع المراحل')),
                  ),
                  ...ApplicationStage.values.map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text(_stageLabel(context, value)),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => stage = value),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: skillController,
                decoration: InputDecoration(
                  labelText: tx(
                    context,
                    'Skill or certification',
                    'المهارة أو الشهادة',
                  ),
                  hintText: tx(context, 'e.g. Oncology', 'مثال: طب الأورام'),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tx(
                        context,
                        'Minimum match score',
                        'الحد الأدنى لدرجة المطابقة',
                      ),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '$minimumMatch%',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              Slider(
                value: minimumMatch.toDouble(),
                min: 0,
                max: 100,
                divisions: 20,
                label: '$minimumMatch%',
                onChanged: (value) =>
                    setState(() => minimumMatch = value.round()),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() {
            department = null;
            source = null;
            stage = null;
            minimumMatch = 0;
            skillController.clear();
          }),
          child: Text(tx(context, 'Reset', 'إعادة تعيين')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tx(context, 'Cancel', 'إلغاء')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _CandidateSearchView(
              name: '',
              query: widget.initial.query,
              department: department,
              source: source,
              skill: skillController.text.trim(),
              stage: stage,
              minimumMatch: minimumMatch,
              sortByMatch: widget.initial.sortByMatch,
              kanban: widget.initial.kanban,
            ),
          ),
          child: Text(tx(context, 'Apply filters', 'تطبيق عوامل التصفية')),
        ),
      ],
    );
  }
}

class _CandidateComparisonDialog extends StatelessWidget {
  const _CandidateComparisonDialog({required this.candidates});
  final List<Candidate> candidates;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String Function(Candidate))>[
      (
        tx(context, 'Overall hiring score', 'درجة التوظيف الإجمالية'),
        (c) => '${c.overallScore}%',
      ),
      (
        tx(context, 'CV match', 'مطابقة السيرة الذاتية'),
        (c) => '${c.matchScore}%',
      ),
      (tx(context, 'Experience', 'الخبرة'), (c) => c.experience),
      (tx(context, 'Education', 'التعليم'), (c) => c.education),
      (tx(context, 'Skills', 'المهارات'), (c) => c.skills.join(', ')),
      (
        tx(context, 'Assessment', 'التقييم'),
        (c) => c.assessmentScore == 0 ? '—' : '${c.assessmentScore}%',
      ),
      (
        tx(context, 'Interview / panel', 'المقابلة / اللجنة'),
        (c) => c.interviewScore == 0 ? '—' : '${c.interviewScore}%',
      ),
      (tx(context, 'Source', 'المصدر'), (c) => c.source),
    ];
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: tx(context, 'Close comparison', 'إغلاق المقارنة'),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
          title: Text(tx(context, 'Candidate comparison', 'مقارنة المرشحين')),
          actions: const [
            Padding(
              padding: EdgeInsetsDirectional.only(end: 16),
              child: Center(child: DemoBadge()),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const FixedColumnWidth(250),
            border: TableBorder.all(color: context.tokens.borderSubtle),
            children: [
              TableRow(
                decoration: BoxDecoration(color: context.tokens.surfaceSubtle),
                children: [
                  _comparisonCell(
                    context,
                    tx(context, 'Evidence', 'الأدلة'),
                    header: true,
                  ),
                  ...candidates.map(
                    (candidate) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CandidateAvatar(name: candidate.name),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              candidate.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              ...rows.map(
                (row) => TableRow(
                  children: [
                    _comparisonCell(context, row.$1, header: true),
                    ...candidates.map(
                      (candidate) =>
                          _comparisonCell(context, row.$2(candidate)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _comparisonCell(
    BuildContext context,
    String value, {
    bool header = false,
  }) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(
      value,
      style: TextStyle(
        fontSize: 13,
        fontWeight: header ? FontWeight.w800 : FontWeight.w500,
        color: header
            ? context.tokens.textPrimary
            : context.tokens.textSecondary,
      ),
    ),
  );
}

class _AiInsightsDialog extends StatelessWidget {
  const _AiInsightsDialog({required this.candidate});
  final Candidate candidate;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Row(
      children: [
        Icon(Icons.auto_awesome, color: context.tokens.warning),
        const SizedBox(width: 8),
        Expanded(
          child: Text(tx(context, 'AI Insights', 'رؤى الذكاء الاصطناعي')),
        ),
        const DemoBadge(),
      ],
    ),
    content: SizedBox(
      width: 620,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            StateNotice(
              title: tx(
                context,
                'AI Recommendation (Demo)',
                'توصية الذكاء الاصطناعي (تجريبية)',
              ),
              message: tx(
                context,
                'Generated from seeded profile evidence only. No external AI service is called.',
                'تم إنشاؤها من أدلة الملف التجريبية فقط. لا يتم استدعاء أي خدمة ذكاء اصطناعي خارجية.',
              ),
            ),
            const SizedBox(height: 16),
            _InsightSection(
              icon: Icons.thumb_up_alt_outlined,
              title: tx(context, 'Strengths', 'نقاط القوة'),
              value: tx(
                context,
                '${candidate.skills.take(3).join(', ')} supported by ${candidate.experience} experience.',
                '${candidate.skills.take(3).join('، ')} مدعومة بخبرة ${candidate.experience}.',
              ),
            ),
            _InsightSection(
              icon: Icons.rule_outlined,
              title: tx(context, 'Areas to validate', 'جوانب تحتاج للتحقق'),
              value: tx(
                context,
                'Validate role-specific exposure and recent practice through structured evidence.',
                'تحقق من الخبرة الخاصة بالدور والممارسة الحديثة من خلال أدلة منظمة.',
              ),
            ),
            _InsightSection(
              icon: Icons.quiz_outlined,
              title: tx(
                context,
                'Suggested interview questions',
                'أسئلة مقابلة مقترحة',
              ),
              value: tx(
                context,
                'Describe a high-pressure case. How did you prioritize safety, communication, and outcomes?',
                'صف حالة عالية الضغط. كيف رتّبت أولويات السلامة والتواصل والنتائج؟',
              ),
            ),
            _InsightSection(
              icon: Icons.payments_outlined,
              title: tx(
                context,
                'Suggested salary range',
                'نطاق الراتب المقترح',
              ),
              value: tx(
                context,
                'EGP 38,000–52,000 monthly · validate against requisition band.',
                '38,000–52,000 جنيه شهريًا · يجب التحقق من نطاق طلب التوظيف.',
              ),
            ),
            _InsightSection(
              icon: Icons.recommend_outlined,
              title: tx(context, 'Hiring recommendation', 'توصية التوظيف'),
              value: candidate.matchScore >= 70
                  ? tx(
                      context,
                      'Proceed to a structured interview.',
                      'المتابعة إلى مقابلة منظمة.',
                    )
                  : tx(
                      context,
                      'Hold for HR evidence review.',
                      'تعليق لحين مراجعة الأدلة بواسطة الموارد البشرية.',
                    ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(tx(context, 'Close', 'إغلاق')),
      ),
    ],
  );
}

class _InsightSection extends StatelessWidget {
  const _InsightSection({
    required this.icon,
    required this.title,
    required this.value,
  });
  final IconData icon;
  final String title, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: context.tokens.info.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: context.tokens.info),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(
                value,
                style: TextStyle(color: context.tokens.textSecondary),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CandidateSearchView {
  const _CandidateSearchView({
    required this.name,
    required this.query,
    required this.department,
    required this.source,
    required this.skill,
    required this.stage,
    required this.minimumMatch,
    required this.sortByMatch,
    required this.kanban,
  });
  final String name, query, skill;
  final String? department, source;
  final ApplicationStage? stage;
  final int minimumMatch;
  final bool sortByMatch, kanban;
}

String _stageLabel(BuildContext context, ApplicationStage stage) =>
    switch (stage) {
      ApplicationStage.applied => tx(context, 'Applied', 'تم التقديم'),
      ApplicationStage.hrReview => tx(
        context,
        'HR review',
        'مراجعة الموارد البشرية',
      ),
      ApplicationStage.shortlisted => tx(
        context,
        'Shortlisted',
        'القائمة المختصرة',
      ),
      ApplicationStage.interview => tx(context, 'Interview', 'مقابلة'),
      ApplicationStage.offer => tx(context, 'Offer', 'عرض'),
      ApplicationStage.hired => tx(context, 'Hired', 'تم التعيين'),
      ApplicationStage.rejected => tx(context, 'Rejected', 'مرفوض'),
    };

Color _scoreColor(BuildContext context, int value) {
  if (value >= 80) return context.tokens.success;
  if (value >= 65) return context.tokens.warning;
  return context.tokens.danger;
}

String _shortDate(DateTime value) =>
    '${value.day}/${value.month} · ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
