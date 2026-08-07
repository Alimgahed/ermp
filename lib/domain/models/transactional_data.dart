class JobRequirement {
  JobRequirement({
    required this.id,
    required this.workforceRequestId,
    required this.skillId,
    required this.isMandatory,
  });
  final String id;
  final String workforceRequestId;
  final String skillId;
  final bool isMandatory;
}

class ApprovalRoute {
  ApprovalRoute({
    required this.id,
    required this.workforceRequestId,
    required List<ApprovalRouteStep> steps,
  }) : steps = List.unmodifiable(steps);
  final String id;
  final String workforceRequestId;
  final List<ApprovalRouteStep> steps;
}

class ApprovalRouteStep {
  ApprovalRouteStep({
    required this.id,
    required this.label,
    required this.approverId,
    required this.status,
    required this.updatedAt,
    this.comment = '',
  });
  final String id;
  final String label;
  final String approverId;
  final String status;
  final DateTime updatedAt;
  final String comment;

  ApprovalRouteStep copyWith({
    String? status,
    DateTime? updatedAt,
    String? comment,
  }) => ApprovalRouteStep(
    id: id,
    label: label,
    approverId: approverId,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
    comment: comment ?? this.comment,
  );
}

/// Immutable relationship between a candidate profile and requisition.
/// Pipeline state lives only on the canonical Candidate record.
class Application {
  Application({
    required this.id,
    required this.workforceRequestId,
    required this.candidateId,
    required this.appliedAt,
  });
  final String id;
  final String workforceRequestId;
  final String candidateId;
  final DateTime appliedAt;
}

class Interview {
  Interview({
    required this.id,
    required this.applicationId,
    required this.scheduledAt,
    required List<String> panelIds,
    this.score = 0,
    this.feedbackLocked = false,
    this.isConfirmed = false,
  }) : panelIds = List.unmodifiable(panelIds);
  final String id;
  final String applicationId;
  final DateTime scheduledAt;
  final List<String> panelIds;
  final int score;
  final bool feedbackLocked;
  final bool isConfirmed;

  Interview copyWith({int? score, bool? feedbackLocked, bool? isConfirmed}) =>
      Interview(
        id: id,
        applicationId: applicationId,
        scheduledAt: scheduledAt,
        panelIds: panelIds,
        score: score ?? this.score,
        feedbackLocked: feedbackLocked ?? this.feedbackLocked,
        isConfirmed: isConfirmed ?? this.isConfirmed,
      );
}

class Assessment {
  Assessment({
    required this.id,
    required this.applicationId,
    required this.score,
    required this.completedAt,
  });
  final String id;
  final String applicationId;
  final int score;
  final DateTime completedAt;
}

class Offer {
  Offer({
    required this.id,
    required this.applicationId,
    required this.isAccepted,
    required this.issuedAt,
  });
  final String id;
  final String applicationId;
  final bool isAccepted;
  final DateTime issuedAt;
}
