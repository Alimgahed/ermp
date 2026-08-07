enum AppRole { hr, manager, candidate, executive }

enum RequestStage {
  draft,
  submitted,
  recruiterReview,
  returnedForRevision,
  recruitmentConfiguration,
  pendingPublish,
  published,
  closed,
}

enum RequestPriority {
  critical,
  high,
  medium,
  low
}

extension RequestPriorityText on RequestPriority {
  String get label => switch (this) {
    RequestPriority.critical => 'Critical',
    RequestPriority.high => 'High',
    RequestPriority.medium => 'Medium',
    RequestPriority.low => 'Low',
  };
}

enum RequisitionStage {
  draft,
  pendingApproval,
  directorReview,
  financeReview,
  hrReview,
  published,
  expired,
  closed,
}

extension RequestStageText on RequestStage {
  String get label => switch (this) {
    RequestStage.draft => 'Draft',
    RequestStage.submitted => 'Submitted',
    RequestStage.recruiterReview => 'Recruiter Review',
    RequestStage.returnedForRevision => 'Returned For Revision',
    RequestStage.recruitmentConfiguration => 'Recruitment Configuration',
    RequestStage.pendingPublish => 'Pending Publish',
    RequestStage.published => 'Published',
    RequestStage.closed => 'Closed',
  };
}

enum ApplicationStage {
  applied,
  hrReview,
  shortlisted,
  interview,
  offer,
  hired,
  rejected,
}

enum DeliveryState { delivered, pending, failed, read }

enum SlaState { healthy, attention, critical, overdue }

extension RequisitionStageText on RequisitionStage {
  String get label => switch (this) {
    RequisitionStage.draft => 'Draft',
    RequisitionStage.pendingApproval => 'Pending approval',
    RequisitionStage.directorReview => 'Director review',
    RequisitionStage.financeReview => 'Finance review',
    RequisitionStage.hrReview => 'HR review',
    RequisitionStage.published => 'Published',
    RequisitionStage.expired => 'Expired',
    RequisitionStage.closed => 'Closed',
  };
}

extension ApplicationStageText on ApplicationStage {
  String get label => switch (this) {
    ApplicationStage.applied => 'Applied',
    ApplicationStage.hrReview => 'HR review',
    ApplicationStage.shortlisted => 'Shortlisted',
    ApplicationStage.interview => 'Interview',
    ApplicationStage.offer => 'Offer',
    ApplicationStage.hired => 'Hired',
    ApplicationStage.rejected => 'Rejected',
  };
}

class SlaItem {
  const SlaItem(this.label, this.remainingHours, this.state);
  final String label;
  final int remainingHours;
  final SlaState state;
}

class HiringScoreBreakdown {
  HiringScoreBreakdown({
    required Map<String, int> components,
    required Map<String, double> appliedWeights,
    required this.finalScore,
    required this.recommendation,
  }) : components = Map.unmodifiable(components),
       appliedWeights = Map.unmodifiable(appliedWeights);

  final Map<String, int> components;
  final Map<String, double> appliedWeights;
  final int finalScore;
  final String recommendation;
}

class ApprovalStep {
  const ApprovalStep(
    this.label,
    this.owner,
    this.status,
    this.time, {
    this.comment = '',
  });
  final String label, owner, status, comment;
  final DateTime time;
}

class StageHistory {
  const StageHistory({
    required this.stage,
    required this.ownerId,
    required this.startedAt,
    this.completedAt,
    required this.slaTargetHours,
    required this.isOverdue,
  });
  final RequestStage stage;
  final String ownerId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int slaTargetHours;
  final bool isOverdue;
}

class RequestComment {
  const RequestComment({
    required this.author,
    required this.message,
    required this.timestamp,
  });
  final String author;
  final String message;
  final DateTime timestamp;
}

class ApprovalTimelineEvent {
  const ApprovalTimelineEvent({
    required this.action,
    required this.actor,
    required this.time,
  });
  final String action;
  final String actor;
  final DateTime time;
}

class HiringRequest {
  HiringRequest({
    required this.id,
    required this.title,
    required this.department,
    required this.budget,
    required this.stage,
    required this.createdAt,
    this.requester = 'Current Manager',
    this.priority = RequestPriority.medium,
    this.draftId,
    this.assignedRecruiterId,
    this.assignedAt,
    this.dueDate,
    this.completedAt,
    this.stageHistory = const [],
    this.comments = const [],
    this.timeline = const [],
  });
  
  final String id;
  final String title;
  final String department;
  final String budget;
  final RequestStage stage;
  final DateTime createdAt;
  final String requester;
  final RequestPriority priority;
  final String? draftId;
  final String? assignedRecruiterId;
  final DateTime? assignedAt;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final List<StageHistory> stageHistory;
  final List<RequestComment> comments;
  final List<ApprovalTimelineEvent> timeline;

  HiringRequest copyWith({
    RequestStage? stage,
    RequestPriority? priority,
    String? draftId,
    String? assignedRecruiterId,
    DateTime? assignedAt,
    DateTime? dueDate,
    DateTime? completedAt,
    List<StageHistory>? stageHistory,
    List<RequestComment>? comments,
    List<ApprovalTimelineEvent>? timeline,
  }) => HiringRequest(
    id: id,
    title: title,
    department: department,
    budget: budget,
    stage: stage ?? this.stage,
    createdAt: createdAt,
    requester: requester,
    priority: priority ?? this.priority,
    draftId: draftId ?? this.draftId,
    assignedRecruiterId: assignedRecruiterId ?? this.assignedRecruiterId,
    assignedAt: assignedAt ?? this.assignedAt,
    dueDate: dueDate ?? this.dueDate,
    completedAt: completedAt ?? this.completedAt,
    stageHistory: stageHistory ?? this.stageHistory,
    comments: comments ?? this.comments,
    timeline: timeline ?? this.timeline,
  );
}

class Requisition {
  Requisition({
    required this.id,
    required this.title,
    required this.department,
    required this.location,
    required this.salary,
    required this.budget,
    required this.stage,
    required this.expiry,
    required List<String> skills,
    required List<ApprovalStep> approvals,
    List<String> publishedChannels = const [],
    Map<String, String> configuration = const {},
  }) : skills = List.unmodifiable(skills),
       approvals = List.unmodifiable(approvals),
       publishedChannels = List.unmodifiable(publishedChannels),
       configuration = Map.unmodifiable(configuration);
  final String id, title, department, location, salary, budget;
  final RequisitionStage stage;
  final DateTime expiry;
  final List<String> skills;
  final List<ApprovalStep> approvals;
  final List<String> publishedChannels;
  final Map<String, String> configuration;

  Requisition copyWith({
    String? title,
    String? department,
    String? location,
    String? salary,
    String? budget,
    RequisitionStage? stage,
    DateTime? expiry,
    List<String>? skills,
    List<ApprovalStep>? approvals,
    List<String>? publishedChannels,
    Map<String, String>? configuration,
  }) => Requisition(
    id: id,
    title: title ?? this.title,
    department: department ?? this.department,
    location: location ?? this.location,
    salary: salary ?? this.salary,
    budget: budget ?? this.budget,
    stage: stage ?? this.stage,
    expiry: expiry ?? this.expiry,
    skills: skills ?? this.skills,
    approvals: approvals ?? this.approvals,
    publishedChannels: publishedChannels ?? this.publishedChannels,
    configuration: configuration ?? this.configuration,
  );
}

class Candidate {
  Candidate({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.source,
    required this.stage,
    required this.matchScore,
    required this.assessmentScore,
    required this.interviewScore,
    required List<String> skills,
    required this.experience,
    required this.education,
    this.talentPool = false,
    this.reason = '',
    this.feedbackLocked = false,
    this.confirmed = false,
    this.offerAccepted = false,
    List<bool> documents = const [true, false, false, false, false, false],
  }) : skills = List.unmodifiable(skills),
       documents = List.unmodifiable(documents);
  final String id, name, email, department, source, experience, education;
  final ApplicationStage stage;
  final int matchScore, assessmentScore, interviewScore;
  final List<String> skills;
  final bool talentPool, feedbackLocked, confirmed, offerAccepted;
  final String reason;
  final List<bool> documents;
  int get experienceScore {
    final years =
        int.tryParse(RegExp(r'\d+').firstMatch(experience)?.group(0) ?? '0') ??
        0;
    return (years * 10).clamp(0, 100);
  }

  int get skillsScore => (skills.length * 20).clamp(0, 100);

  HiringScoreBreakdown get hiringScore {
    final hasAssessment = assessmentScore > 0;
    final weights = hasAssessment
        ? <String, double>{
            'CV Match': .25,
            'Assessment': .20,
            'Interview / Panel': .30,
            'Experience': .15,
            'Skills': .10,
          }
        : <String, double>{
            'CV Match': .3125,
            'Assessment': 0,
            'Interview / Panel': .375,
            'Experience': .1875,
            'Skills': .125,
          };
    final components = <String, int>{
      'CV Match': matchScore,
      'Assessment': assessmentScore,
      'Interview / Panel': interviewScore,
      'Experience': experienceScore,
      'Skills': skillsScore,
    };
    final finalScore = components.entries
        .fold<double>(
          0,
          (total, entry) => total + entry.value * weights[entry.key]!,
        )
        .round();
    return HiringScoreBreakdown(
      components: components,
      appliedWeights: weights,
      finalScore: finalScore,
      recommendation: finalScore >= 80
          ? 'Proceed'
          : finalScore >= 65
          ? 'Hold'
          : 'Reject',
    );
  }

  int get overallScore => hiringScore.finalScore;
  int get profileCompletion =>
      (70 + documents.where((item) => item).length * 5).clamp(0, 100);

  Candidate copyWith({
    ApplicationStage? stage,
    int? matchScore,
    int? assessmentScore,
    int? interviewScore,
    bool? talentPool,
    bool? feedbackLocked,
    bool? confirmed,
    bool? offerAccepted,
    String? reason,
    List<bool>? documents,
  }) => Candidate(
    id: id,
    name: name,
    email: email,
    department: department,
    source: source,
    stage: stage ?? this.stage,
    matchScore: matchScore ?? this.matchScore,
    assessmentScore: assessmentScore ?? this.assessmentScore,
    interviewScore: interviewScore ?? this.interviewScore,
    skills: skills,
    experience: experience,
    education: education,
    talentPool: talentPool ?? this.talentPool,
    feedbackLocked: feedbackLocked ?? this.feedbackLocked,
    confirmed: confirmed ?? this.confirmed,
    offerAccepted: offerAccepted ?? this.offerAccepted,
    reason: reason ?? this.reason,
    documents: documents ?? this.documents,
  );
}

enum NotificationType { hiringRequest, candidate, interview, offer, systemEvent, reminder }

class NotificationItem {
  NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.entityId,
    this.entityType,
    this.channel = 'portal',
    required this.status,
    required this.time,
    this.isRead = false,
    this.priority = 'normal',
  });
  
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String? entityId;
  final String? entityType;
  final String channel;
  final DeliveryState status;
  final DateTime time;
  final bool isRead;
  final String priority;

  NotificationItem copyWith({DeliveryState? status, bool? isRead}) => NotificationItem(
    id: id,
    type: type,
    title: title,
    body: body,
    entityId: entityId,
    entityType: entityType,
    channel: channel,
    status: status ?? this.status,
    time: time,
    isRead: isRead ?? this.isRead,
    priority: priority,
  );
}

class AuditItem {
  const AuditItem(this.action, this.entity, this.actor, this.time);
  final String action, entity, actor;
  final DateTime time;
}

class ActivityItem {
  const ActivityItem(this.action, this.entity, this.actor, this.time);
  final String action, entity, actor;
  final DateTime time;
}

class ChannelMetric {
  const ChannelMetric(this.channel, this.views, this.clicks, this.applications);
  final String channel;
  final int views, clicks, applications;
  double get conversion => clicks == 0 ? 0 : applications / clicks;
}
