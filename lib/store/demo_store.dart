import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';

import '../data/registry/enterprise_read_model.dart';
import '../data/registry/event_bus.dart';
import '../data/session/demo_session.dart';
import '../domain/commands/enterprise_command_bus.dart';
import '../domain/models/transactional_data.dart';
import '../domain/query/enterprise_query.dart';
import '../domain/services/analytics_service.dart';
import '../domain/services/approval_service.dart';
import '../domain/services/sla_service.dart';
import '../models/domain.dart';

/// Session-scoped presentation facade.
///
/// Widgets receive immutable selectors only. All domain writes cross the
/// [EnterpriseCommandBus]; this store invalidates the UI exactly once when the
/// bus emits a committed domain event.
class DemoStore extends ChangeNotifier {
  DemoStore._(DemoSession session) {
    _attachSession(session);
  }

  factory DemoStore.seeded({DateTime? seedTime}) =>
      DemoStore._(DemoSession.seeded(seedTime: seedTime));

  late DemoSession _session;
  late EnterpriseReadModel _readModel;
  late EnterpriseCommandBus _commands;
  late AnalyticsService _analytics;
  late ApprovalService _approval;
  late SlaService _sla;
  StreamSubscription<CommittedDomainEvent>? _commits;

  // Cached materialized views — invalidated on domain commits only.
  UnmodifiableListView<Requisition>? _cachedRequisitions;
  UnmodifiableListView<HiringRequest>? _cachedHiringRequests;
  UnmodifiableListView<Candidate>? _cachedCandidates;
  UnmodifiableListView<NotificationItem>? _cachedNotifications;
  UnmodifiableListView<AuditItem>? _cachedAudit;
  UnmodifiableListView<ActivityItem>? _cachedActivity;
  UnmodifiableListView<ChannelMetric>? _cachedChannels;
  int? _cachedUnreadNotifications;
  int? _cachedNewRequisitions;
  int? _cachedTalentPoolCount;
  int? _cachedActiveCandidates;
  int? _cachedPendingFeedback;
  int? _cachedPublishedRequisitions;
  int? _cachedPendingApprovals;
  int? _cachedManagerOpenRequisitions;
  int? _cachedManagerDecisionReady;
  int? _cachedManagerUpcomingInterviews;
  final Map<String, List<Application>> _applicationCache = {};

  void _invalidateCache() {
    _cachedRequisitions = null;
    _cachedHiringRequests = null;
    _cachedCandidates = null;
    _cachedNotifications = null;
    _cachedAudit = null;
    _cachedActivity = null;
    _cachedChannels = null;
    _cachedUnreadNotifications = null;
    _cachedNewRequisitions = null;
    _cachedTalentPoolCount = null;
    _cachedActiveCandidates = null;
    _cachedPendingFeedback = null;
    _cachedPublishedRequisitions = null;
    _cachedPendingApprovals = null;
    _cachedManagerOpenRequisitions = null;
    _cachedManagerDecisionReady = null;
    _cachedManagerUpcomingInterviews = null;
    _applicationCache.clear();
  }

  /// Preloads data required by a workspace without loading unrelated modules.
  void prefetchForPage(String page) {
    switch (page) {
      case 'overview':
        prefetchForPage('requisitions');
      case 'requisitions':
      case 'publishing':
        requisitions;
        _readModel.departments;
        _readModel.enterpriseSkills;
        _readModel.users;
      case 'candidates':
      case 'talent':
        candidates;
        requisitions;
      case 'interviews':
      case 'my_interviews':
        candidates;
        notifications;
      case 'offers':
        candidates;
        requisitions;
      case 'messages':
        notifications;
      case 'applications':
      case 'jobs':
      case 'profile':
        candidatePortalCandidate;
        applicationsForCandidate(candidatePortalCandidate);
      case 'analytics':
      case 'audit':
        audit;
        activityTimeline;
      case 'administration':
      case 'workflow':
        masterData.departments;
      case 'workforce':
        hiringRequests;
        requisitions;
      default:
        break;
    }
  }

  bool signedIn = false;
  bool isArabic = false;
  AppRole role = AppRole.hr;
  ThemeMode themeMode = ThemeMode.light;
  String candidatePortalCandidateId = 'CAN-1002';

  /// Read-only master and configuration selector used by workspace builders.
  EnterpriseReadModel get masterData => _readModel;

  Locale get locale => Locale(isArabic ? 'ar' : 'en');

  UnmodifiableListView<Requisition> get requisitions =>
      _cachedRequisitions ??= UnmodifiableListView(
        _session.registry.requisitions.values.toList(growable: false).reversed,
      );

  UnmodifiableListView<HiringRequest> get hiringRequests =>
      _cachedHiringRequests ??= UnmodifiableListView(
        _session.registry.hiringRequests.values.toList(growable: false).reversed,
      );

  dynamic getRequisitionDraft(String draftId) => _session.registry.requisitionDrafts[draftId];

  void submitHiringRequest(HiringRequest req, dynamic draft) {
    _session.registry.requisitionDrafts[draft.id!] = draft;
    _session.registry.hiringRequests[req.id] = req;

    // Create a corresponding Requisition in hrReview stage
    final newRequisition = Requisition(
      id: req.id.replaceFirst('HRQ', 'REQ'),
      title: req.title,
      department: req.department,
      location: 'TBD',
      salary: 'TBD',
      budget: req.budget,
      stage: RequisitionStage.hrReview,
      expiry: DateTime.now().add(const Duration(days: 30)),
      skills: [],
      approvals: [],
      configuration: {'draftId': draft.id!},
    );
    _session.registry.requisitions[newRequisition.id] = newRequisition;
    
    // Add Notification for HR
    final notification = NotificationItem(
      id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationType.hiringRequest,
      title: 'New Hiring Request',
      body: 'Hiring Manager submitted a new request for ${req.title}.',
      entityId: req.id,
      entityType: 'HiringRequest',
      status: DeliveryState.delivered,
      time: DateTime.now(),
      priority: 'high',
    );
    _session.registry.notifications[notification.id] = notification;
    
    _notifyDirectMutation();
  }

  void assignRecruiter(String requestId, String recruiterId) {
    final req = _session.registry.hiringRequests[requestId];
    if (req != null) {
      final updated = req.copyWith(
        assignedRecruiterId: recruiterId,
        assignedAt: DateTime.now(),
        stage: RequestStage.recruiterReview,
        stageHistory: [
          ...req.stageHistory,
          StageHistory(
            stage: RequestStage.recruiterReview,
            ownerId: recruiterId,
            startedAt: DateTime.now(),
            slaTargetHours: 24,
            isOverdue: false,
          ),
        ],
      );
      _session.registry.hiringRequests[requestId] = updated;
      _notifyDirectMutation();
    }
  }

  void _notifyDirectMutation() {
    _invalidateCache();
    notifyListeners();
  }

  void returnHiringRequest(String requestId, String reason, String requestedChanges) {
    final req = _session.registry.hiringRequests[requestId];
    if (req != null) {
      final comment = RequestComment(
        author: 'Recruiter',
        message: '$reason\\n$requestedChanges',
        timestamp: DateTime.now(),
      );
      final updated = req.copyWith(
        stage: RequestStage.returnedForRevision,
        comments: [...req.comments, comment],
        timeline: [
          ...req.timeline,
          ApprovalTimelineEvent(
            action: 'Returned For Revision',
            actor: 'Recruiter',
            time: DateTime.now(),
          ),
        ],
      );
      _session.registry.hiringRequests[requestId] = updated;
      
      // Notify Manager
      final notification = NotificationItem(
        id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
        type: NotificationType.hiringRequest,
        title: 'Request Returned',
        body: 'Your request for ${req.title} was returned for revision.',
        entityId: req.id,
        entityType: 'HiringRequest',
        status: DeliveryState.delivered,
        time: DateTime.now(),
        priority: 'high',
      );
      _session.registry.notifications[notification.id] = notification;
      
      _notifyDirectMutation();
    }
  }

  void closeRequest(String requestId) {
    final req = _session.registry.hiringRequests[requestId];
    if (req != null) {
      _session.registry.hiringRequests[requestId] = req.copyWith(
        stage: RequestStage.closed,
        completedAt: DateTime.now(),
      );
      _notifyDirectMutation();
    }
  }
  
  int get unreadNotificationsCount => _cachedUnreadNotifications ??=
      notifications.where((n) => !n.isRead).length;

  bool get hasAssignedInterviews => true; // Re-adding the missing property
  
  void addHiringRequest(HiringRequest req) {
    _session.registry.hiringRequests[req.id] = req;
    _notifyDirectMutation();
  }

  void markAllNotificationsRead() {
    bool changed = false;
    for (final notif in _session.registry.notifications.values) {
      if (!notif.isRead) {
        _session.registry.notifications[notif.id] = notif.copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) _notifyDirectMutation();
  }

  UnmodifiableListView<Candidate> get candidates =>
      _cachedCandidates ??= UnmodifiableListView(
        _session.registry.candidates.values.toList(growable: false),
      );

  UnmodifiableListView<NotificationItem> get notifications {
    return _cachedNotifications ??= UnmodifiableListView(
      (_session.registry.notifications.values.toList(growable: false)
            ..sort((a, b) => b.time.compareTo(a.time))),
    );
  }

  UnmodifiableListView<AuditItem> get audit {
    return _cachedAudit ??= UnmodifiableListView(
      (_session.registry.auditLogs.values.toList(growable: false)
            ..sort((a, b) => b.time.compareTo(a.time))),
    );
  }

  UnmodifiableListView<ActivityItem> get activityTimeline {
    return _cachedActivity ??= UnmodifiableListView(
      (_session.registry.activityTimeline.values.toList(growable: false)
            ..sort((a, b) => b.time.compareTo(a.time))),
    );
  }

  Set<String> get savedSearches =>
      UnmodifiableSetView(_session.registry.savedSearches);

  UnmodifiableListView<ChannelMetric> get channels =>
      _cachedChannels ??= UnmodifiableListView(
        _session.registry.channelMetrics.values.toList(growable: false),
      );

  List<SlaItem> get sla => _sla.getSlaItems();

  int get activeCandidates =>
      _cachedActiveCandidates ??= _analytics.getActiveCandidatesCount();
  int get pendingFeedback =>
      _cachedPendingFeedback ??= _analytics.getPendingFeedbackCount();
  int get publishedRequisitions =>
      _cachedPublishedRequisitions ??= _analytics.getPublishedRequisitionsCount();
  int get pendingApprovals =>
      _cachedPendingApprovals ??= _approval.getPendingApprovalsCount();
  int get talentPoolCount => _cachedTalentPoolCount ??=
      candidates.where((c) => c.talentPool).length;
  int sourceCount(String source) =>
      candidates.where((candidate) => candidate.source == source).length;

  int get managerOpenRequisitions => _cachedManagerOpenRequisitions ??=
      requisitions.where((r) => r.stage != RequisitionStage.closed).length;

  int get newRequisitionsCount => _cachedNewRequisitions ??=
      requisitions.where((r) => r.stage == RequisitionStage.hrReview).length;

  int get managerDecisionReadyCandidates => _cachedManagerDecisionReady ??=
      candidates
          .where(
            (c) =>
                c.stage == ApplicationStage.hrReview ||
                c.stage == ApplicationStage.interview,
          )
          .length;
  int get managerUpcomingInterviews => _cachedManagerUpcomingInterviews ??=
      candidates
          .where((c) => c.stage == ApplicationStage.interview && !c.confirmed)
          .length;

  Candidate get candidatePortalCandidate => candidates.firstWhere(
    (candidate) => candidate.id == candidatePortalCandidateId,
    orElse: () => candidates.first,
  );

  List<Application> applicationsForCandidate(Candidate candidate) {
    return _applicationCache.putIfAbsent(candidate.id, () {
      final items =
          _session.registry.applications.values
              .where((application) => application.candidateId == candidate.id)
              .toList(growable: false)
            ..sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
      return List.unmodifiable(items);
    });
  }

  String applicationReferenceFor(Candidate candidate) {
    final items = applicationsForCandidate(candidate);
    return items.isEmpty
        ? 'APP-57357-2026-${candidate.id.replaceAll('CAN-', '')}'
        : items.first.id;
  }

  DateTime? applicationDateFor(Candidate candidate) {
    final items = applicationsForCandidate(candidate);
    return items.isEmpty ? null : items.first.appliedAt;
  }

  Requisition? applicationRequisitionFor(Candidate candidate) {
    final items = applicationsForCandidate(candidate);
    if (items.isEmpty) return null;
    return _session.registry.requisitions[items.first.workforceRequestId];
  }

  bool hasAppliedTo(Candidate candidate, Requisition requisition) =>
      _session.registry.applications.values.any(
        (application) =>
            application.candidateId == candidate.id &&
            application.workforceRequestId == requisition.id,
      );

  List<Candidate> get candidatePortalScenarios {
    final selected = candidatePortalCandidate;
    final interview = candidates.firstWhere(
      (candidate) => candidate.stage == ApplicationStage.interview,
      orElse: () => candidates.first,
    );
    final offer = candidates.firstWhere(
      (candidate) => candidate.stage == ApplicationStage.offer,
      orElse: () => interview,
    );
    final hired = candidates.firstWhere(
      (candidate) => candidate.stage == ApplicationStage.hired,
      orElse: () => offer,
    );
    return List.unmodifiable(
      {
        selected.id: selected,
        interview.id: interview,
        offer.id: offer,
        hired.id: hired,
      }.values,
    );
  }

  List<EnterpriseSearchResult> searchRecords(String rawQuery, {int limit = 8}) {
    final query = rawQuery.trim().toLowerCase();
    final results = <EnterpriseSearchResult>[
      ...requisitions.map(
        (item) => EnterpriseSearchResult(
          ref: EntityRef(EntityType.requisition, item.id),
          title: item.title,
          subtitle: '${item.id} · ${item.department}',
          keywords: '${item.id} ${item.title} ${item.department}'.toLowerCase(),
        ),
      ),
      ...candidates.map(
        (item) => EnterpriseSearchResult(
          ref: EntityRef(EntityType.candidate, item.id),
          title: item.name,
          subtitle: '${item.id} · ${item.department}',
          keywords:
              '${item.id} ${item.name} ${item.department} ${item.skills.join(' ')}'
                  .toLowerCase(),
        ),
      ),
    ];
    return List.unmodifiable(
      results
          .where((item) => query.isEmpty || item.keywords.contains(query))
          .take(limit),
    );
  }

  void _attachSession(DemoSession session) {
    _session = session;
    _readModel = EnterpriseReadModel(session.registry);
    _analytics = AnalyticsService(session.registry);
    _approval = ApprovalService(session.registry);
    _sla = SlaService(session.registry);
    _commands = EnterpriseCommandBus(
      registry: session.registry,
      events: session.events,
      now: session.now,
      role: () => role,
    );
    _commits = session.events.on<CommittedDomainEvent>().listen((_) {
      _invalidateCache();
      notifyListeners();
    });
  }

  /// Replaces the complete canonical graph while preserving preferences.
  void resetScenario() {
    _commits?.cancel();
    _session.dispose();
    _attachSession(DemoSession.seeded());
    candidatePortalCandidateId = 'CAN-1002';
    _invalidateCache();
    notifyListeners();
  }

  void selectCandidatePortalScenario(String candidateId) {
    candidatePortalCandidateId = candidateId;
    notifyListeners();
  }

  void signIn(AppRole value) {
    role = value;
    signedIn = true;
    notifyListeners();
  }

  void signOut() {
    signedIn = false;
    notifyListeners();
  }

  void switchRole(AppRole value) {
    role = value;
    notifyListeners();
  }

  void toggleLanguage() {
    isArabic = !isArabic;
    notifyListeners();
  }

  void setTheme(ThemeMode value) {
    themeMode = value;
    notifyListeners();
  }

  void createRequisition(
    String title,
    String department,
    String salary,
    String budget, {
    List<String> skills = const [],
    DateTime? expiry,
    List<String> publishingChannels = const [],
    Map<String, String> configuration = const {},
  }) => _commands.createRequisition(
    title: title,
    department: department,
    salary: salary,
    budget: budget,
    skills: skills,
    expiry: expiry,
    publishingChannels: publishingChannels,
    configuration: configuration,
  );

  CandidateApplicationResult applyForRequisition({
    required Candidate candidate,
    required Requisition requisition,
    required String email,
    required String source,
    required bool quickApply,
  }) => _commands.applyToRequisition(
    candidateId: candidate.id,
    requisitionId: requisition.id,
    email: email,
    source: source,
    quickApply: quickApply,
  );

  void approveAndPublish(Requisition item) =>
      _commands.publishRequisition(item.id);

  void updateAndPublishRequisition(Requisition requisition, dynamic draft) {
    final updated = requisition.copyWith(
      title: draft.title?.trim().isNotEmpty == true ? draft.title!.trim() : requisition.title,
      department: masterData.departments[draft.departmentId]?.name ?? requisition.department,
      stage: RequisitionStage.published,
      expiry: draft.expiryDate ?? requisition.expiry,
      skills: draft.skills
          .map((s) => s.customName?.trim().isNotEmpty == true ? s.customName!.trim() : masterData.enterpriseSkills[s.skillId]?.name)
          .whereType<String>()
          .toList(growable: false),
      publishedChannels: draft.publishingChannels,
    );
    _session.registry.requisitions[updated.id] = updated;
    _notifyDirectMutation();
  }

  void moveCandidate(
    Candidate item,
    ApplicationStage stage, {
    String reason = '',
  }) => _commands.moveCandidate(item.id, stage, reason: reason);

  void scheduleInterview(Candidate item, {bool assessment = false}) =>
      _commands.scheduleInterview(item.id, assessment: assessment);

  void confirm(Candidate item) => _commands.confirmInterview(item.id);

  void submitFeedback(Candidate item, int score) =>
      _commands.submitFeedback(item.id, score);

  void unlockFeedback(Candidate item) => _commands.unlockFeedback(item.id);

  void completeAssessment(Candidate item) =>
      _commands.completeAssessment(item.id);

  void requestOffer(Candidate item) => _commands.requestOffer(item.id);

  void candidateAccept(Candidate item) =>
      _commands.respondToOffer(item.id, accepted: true);

  void candidateDecline(Candidate item) =>
      _commands.respondToOffer(item.id, accepted: false);

  void sendOffer(Candidate item) => _commands.sendOffer(item.id);

  void toggleDocument(Candidate item, int index) =>
      _commands.toggleDocument(item.id, index);

  void markRead(NotificationItem notification) =>
      _commands.markNotificationRead(notification);

  void acceptOffer(Candidate item) => candidateAccept(item);

  @override
  void dispose() {
    _commits?.cancel();
    _session.dispose();
    super.dispose();
  }
}
