// The public constructor intentionally keeps readable named parameters while
// the backing fields remain private to this command boundary.
// ignore_for_file: prefer_initializing_formals

import '../../core/permissions.dart';
import '../../data/registry/enterprise_data_registry.dart';
import '../../data/registry/event_bus.dart';
import '../../domain/models/master_data.dart';
import '../../domain/models/transactional_data.dart';
import '../../models/domain.dart';

enum CandidateApplicationOutcome {
  submitted,
  duplicateProfileLinked,
  duplicateApplication,
}

class CandidateApplicationResult {
  const CandidateApplicationResult({
    required this.applicationId,
    required this.candidateId,
    required this.requisitionId,
    required this.source,
    required this.outcome,
    required this.created,
  });

  final String applicationId;
  final String candidateId;
  final String requisitionId;
  final String source;
  final CandidateApplicationOutcome outcome;
  final bool created;

  bool get duplicateProfileDetected =>
      outcome == CandidateApplicationOutcome.duplicateProfileLinked;
  bool get duplicateApplication =>
      outcome == CandidateApplicationOutcome.duplicateApplication;
}

class CandidateApplicationPermissionDenied implements Exception {
  const CandidateApplicationPermissionDenied(this.role);
  final AppRole role;

  @override
  String toString() =>
      'CandidateApplicationPermissionDenied: ${role.name} cannot submit an application';
}

/// Transactional command boundary for every in-memory domain mutation.
///
/// A command is authorized and validated before changes are staged. The staged
/// graph, immutable audit/activity/notification records, and one domain event
/// are committed together. Widgets are invalidated only by that final event.
class EnterpriseCommandBus {
  EnterpriseCommandBus({
    required EnterpriseDataRegistry registry,
    required EventBus events,
    required DateTime Function() now,
    required AppRole Function() role,
  }) : _registry = registry,
       _events = events,
       _now = now,
       _role = role;

  final EnterpriseDataRegistry _registry;
  final EventBus _events;
  final DateTime Function() _now;
  final AppRole Function() _role;

  CandidateApplicationResult applyToRequisition({
    required String candidateId,
    required String requisitionId,
    required String email,
    required String source,
    required bool quickApply,
  }) {
    final candidate = _requiredCandidate(candidateId);
    final requisition = _requiredRequisition(requisitionId);
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedSource = source.trim();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const CommandValidationError('A valid email address is required.');
    }
    if (normalizedSource.isEmpty) {
      throw const CommandValidationError('Application source is required.');
    }

    Application? duplicateApplication;
    for (final application in _registry.applications.values) {
      if (application.candidateId == candidateId &&
          application.workforceRequestId == requisitionId) {
        duplicateApplication = application;
        break;
      }
    }
    Candidate? matchingProfile;
    for (final profile in _registry.candidates.values) {
      if (profile.email.trim().toLowerCase() == normalizedEmail) {
        matchingProfile = profile;
        break;
      }
    }
    final duplicateProfileDetected = quickApply && matchingProfile != null;
    final applicationId =
        duplicateApplication?.id ??
        'APP-57357-2026-${_registry.applications.length + 1001}';
    final outcome = duplicateApplication != null
        ? CandidateApplicationOutcome.duplicateApplication
        : duplicateProfileDetected
        ? CandidateApplicationOutcome.duplicateProfileLinked
        : CandidateApplicationOutcome.submitted;
    final action = switch (outcome) {
      CandidateApplicationOutcome.submitted => 'Candidate application received',
      CandidateApplicationOutcome.duplicateProfileLinked =>
        'Duplicate candidate profile detected and application linked',
      CandidateApplicationOutcome.duplicateApplication =>
        'Duplicate candidate application detected',
    };

    return _execute(
      requiredRole: AppRole.candidate,
      action: action,
      entityId: candidateId,
      integration: 'Career portal · $normalizedSource',
      stage: (transaction) {
        if (requisition.stage != RequisitionStage.published) {
          throw const CommandValidationError(
            'Applications are accepted for published vacancies only.',
          );
        }
        if (duplicateApplication == null) {
          transaction.put(
            _registry.applications,
            applicationId,
            Application(
              id: applicationId,
              workforceRequestId: requisitionId,
              candidateId: candidateId,
              appliedAt: _now(),
            ),
          );
          transaction.put(
            _registry.candidates,
            candidateId,
            Candidate(
              id: candidate.id,
              name: candidate.name,
              email: email.trim(),
              department: requisition.department,
              source: normalizedSource,
              stage: ApplicationStage.applied,
              matchScore: candidate.matchScore,
              assessmentScore: 0,
              interviewScore: 0,
              skills: candidate.skills,
              experience: candidate.experience,
              education: candidate.education,
              talentPool: candidate.talentPool,
              documents: candidate.documents,
            ),
          );
          final metric = _registry.channelMetrics[normalizedSource];
          transaction.put(
            _registry.channelMetrics,
            normalizedSource,
            metric == null
                ? ChannelMetric(normalizedSource, 1, 1, 1)
                : ChannelMetric(
                    metric.channel,
                    metric.views,
                    metric.clicks,
                    metric.applications + 1,
                  ),
          );
        }
        return CandidateApplicationResult(
          applicationId: applicationId,
          candidateId: candidateId,
          requisitionId: requisitionId,
          source: normalizedSource,
          outcome: outcome,
          created: duplicateApplication == null,
        );
      },
    );
  }

  String createRequisition({
    required String title,
    required String department,
    required String salary,
    required String budget,
    List<String> skills = const [],
    DateTime? expiry,
    List<String> publishingChannels = const [],
    Map<String, String> configuration = const {},
  }) {
    final sequence = _registry.requisitions.length + 100;
    final id = 'REQ-57357-$sequence';
    return _execute(
      permission: EnterprisePermission.createRequisition,
      action: 'Created requisition',
      entityId: id,
      stage: (transaction) {
        if (title.trim().isEmpty || department.trim().isEmpty) {
          throw const CommandValidationError(
            'Title and department are required.',
          );
        }
        final departmentEntry = _registry.departments.entries.firstWhere(
          (entry) => entry.value.name == department,
          orElse: () => _registry.departments.entries.first,
        );
        final location = _registry.locations.values.first;
        final manager = _registry.users.values.firstWhere(
          (user) => user.role == AppRole.manager,
        );
        final hrApprovers = _registry.users.values
            .where((user) => user.role == AppRole.hr)
            .toList(growable: false);
        final salaryAmount = _largestCurrencyAmount(salary);
        final budgetAmount = _largestCurrencyAmount(budget);
        final requiresFinance = salaryAmount > 50000 || budgetAmount > 300000;
        final positionId = 'POS-${_registry.positions.length + 1}';
        final resolvedExpiry = expiry ?? _now().add(const Duration(days: 30));
        final approvalSteps = <ApprovalStep>[
          ApprovalStep(
            'Hiring Manager',
            manager.name,
            'Approved',
            _now(),
            comment: 'Workforce need submitted',
          ),
          ApprovalStep(
            'Department Director',
            'Department Director (Mock)',
            'Pending',
            _now(),
          ),
          if (requiresFinance)
            ApprovalStep(
              'Finance Approval',
              'Finance Controller (Mock)',
              'Pending',
              _now(),
              comment:
                  'Conditional threshold: salary > EGP 50,000 or budget > EGP 300,000',
            ),
          ApprovalStep(
            'HR Approval',
            hrApprovers.first.name,
            'Pending',
            _now(),
          ),
        ];

        transaction.put(
          _registry.positions,
          positionId,
          Position(
            id: positionId,
            title: title.trim(),
            departmentId: departmentEntry.key,
          ),
        );
        transaction.put(
          _registry.requisitions,
          id,
          Requisition(
            id: id,
            title: title.trim(),
            department: departmentEntry.value.name,
            location: location.name,
            salary: salary,
            budget: budget,
            stage: RequisitionStage.pendingApproval,
            expiry: resolvedExpiry,
            skills: skills.isEmpty
                ? const ['Clinical expertise', 'Communication']
                : skills,
            approvals: approvalSteps,
            publishedChannels: publishingChannels,
            configuration: configuration,
          ),
        );
        transaction.put(
          _registry.approvalRoutes,
          'RTE-$sequence',
          ApprovalRoute(
            id: 'RTE-$sequence',
            workforceRequestId: id,
            steps: [
              ApprovalRouteStep(
                id: 'STP-$sequence-1',
                label: 'Hiring Manager',
                approverId: manager.id,
                status: 'Approved',
                updatedAt: _now(),
                comment: 'Workforce need submitted',
              ),
              ApprovalRouteStep(
                id: 'STP-$sequence-2',
                label: 'Department Director',
                approverId: manager.id,
                status: 'Pending',
                updatedAt: _now(),
              ),
              if (requiresFinance)
                ApprovalRouteStep(
                  id: 'STP-$sequence-3',
                  label: 'Finance Approval',
                  approverId: hrApprovers.length > 1
                      ? hrApprovers[1].id
                      : hrApprovers.first.id,
                  status: 'Pending',
                  updatedAt: _now(),
                  comment:
                      'Conditional threshold: salary > EGP 50,000 or budget > EGP 300,000',
                ),
              ApprovalRouteStep(
                id: 'STP-$sequence-${requiresFinance ? 4 : 3}',
                label: 'HR Review',
                approverId: hrApprovers.first.id,
                status: 'Pending',
                updatedAt: _now(),
              ),
            ],
          ),
        );
        return id;
      },
    );
  }

  void publishRequisition(String requisitionId) => _execute(
    permission: EnterprisePermission.publishRequisition,
    action: 'HR approved and published',
    entityId: requisitionId,
    integration: 'Social publishing',
    stage: (transaction) {
      final requisition = _requiredRequisition(requisitionId);
      transaction.put(
        _registry.requisitions,
        requisitionId,
        Requisition(
          id: requisition.id,
          title: requisition.title,
          department: requisition.department,
          location: requisition.location,
          salary: requisition.salary,
          budget: requisition.budget,
          stage: RequisitionStage.published,
          expiry: requisition.expiry,
          skills: requisition.skills,
          approvals: [
            for (final step in requisition.approvals)
              ApprovalStep(
                step.label,
                step.owner,
                'Approved',
                _now(),
                comment: step.comment.isEmpty
                    ? 'Approved in enterprise demo'
                    : step.comment,
              ),
          ],
          publishedChannels: const [
            'Career Site',
            'LinkedIn',
            'Facebook',
            'Instagram',
          ],
          configuration: requisition.configuration,
        ),
      );
      for (final routeEntry in _registry.approvalRoutes.entries) {
        if (routeEntry.value.workforceRequestId != requisitionId) continue;
        transaction.put(
          _registry.approvalRoutes,
          routeEntry.key,
          ApprovalRoute(
            id: routeEntry.value.id,
            workforceRequestId: requisitionId,
            steps: [
              for (final step in routeEntry.value.steps)
                step.copyWith(
                  status: 'Approved',
                  updatedAt: _now(),
                  comment: step.comment.isEmpty
                      ? 'Approved in enterprise demo'
                      : step.comment,
                ),
            ],
          ),
        );
      }
    },
  );

  void moveCandidate(
    String candidateId,
    ApplicationStage stage, {
    String reason = '',
  }) => _execute(
    permission: EnterprisePermission.manageCandidate,
    action: 'Candidate moved to ${stage.label}',
    entityId: candidateId,
    stage: (transaction) {
      final candidate = _requiredCandidate(candidateId);
      transaction.put(
        _registry.candidates,
        candidateId,
        candidate.copyWith(
          stage: stage,
          talentPool: stage == ApplicationStage.rejected
              ? true
              : candidate.talentPool,
          reason: stage == ApplicationStage.rejected
              ? (reason.isEmpty ? 'Role-fit review' : reason)
              : candidate.reason,
        ),
      );
    },
  );

  void scheduleInterview(
    String candidateId, {
    bool assessment = false,
  }) => _execute(
    permission: EnterprisePermission.scheduleInterview,
    action: assessment ? 'Assessment assigned' : 'Teams interview scheduled',
    entityId: candidateId,
    integration: assessment ? 'Assessment engine' : 'Microsoft Teams',
    stage: (transaction) {
      final candidate = _requiredCandidate(candidateId);
      final application = _requiredApplication(candidateId);
      final id = 'INT-${_registry.interviews.length + 1}';
      transaction.put(
        _registry.candidates,
        candidateId,
        candidate.copyWith(stage: ApplicationStage.interview, confirmed: false),
      );
      transaction.put(
        _registry.interviews,
        id,
        Interview(
          id: id,
          applicationId: application.id,
          scheduledAt: _now().add(const Duration(days: 1)),
          panelIds: _registry.users.values
              .where((user) => user.role == AppRole.manager)
              .take(2)
              .map((user) => user.id)
              .toList(growable: false),
        ),
      );
    },
  );

  void confirmInterview(String candidateId) => _execute(
    permission: EnterprisePermission.confirmInterview,
    action: 'Candidate confirmed attendance',
    entityId: candidateId,
    stage: (transaction) {
      final candidate = _requiredCandidate(candidateId);
      final application = _requiredApplication(candidateId);
      transaction.put(
        _registry.candidates,
        candidateId,
        candidate.copyWith(confirmed: true),
      );
      for (final entry in _registry.interviews.entries) {
        if (entry.value.applicationId == application.id) {
          transaction.put(
            _registry.interviews,
            entry.key,
            entry.value.copyWith(isConfirmed: true),
          );
        }
      }
    },
  );

  void submitFeedback(String candidateId, int score) => _execute(
    permission: EnterprisePermission.submitFeedback,
    action: 'Panel feedback submitted and locked',
    entityId: candidateId,
    stage: (transaction) {
      if (score < 0 || score > 100) {
        throw const CommandValidationError('Score must be between 0 and 100.');
      }
      final candidate = _requiredCandidate(candidateId);
      final application = _requiredApplication(candidateId);
      transaction.put(
        _registry.candidates,
        candidateId,
        candidate.copyWith(interviewScore: score, feedbackLocked: true),
      );
      for (final entry in _registry.interviews.entries) {
        if (entry.value.applicationId == application.id) {
          transaction.put(
            _registry.interviews,
            entry.key,
            entry.value.copyWith(score: score, feedbackLocked: true),
          );
        }
      }
    },
  );

  void unlockFeedback(String candidateId) => _execute(
    permission: EnterprisePermission.unlockFeedback,
    action: 'HR unlocked panel feedback',
    entityId: candidateId,
    stage: (transaction) {
      final candidate = _requiredCandidate(candidateId);
      final application = _requiredApplication(candidateId);
      transaction.put(
        _registry.candidates,
        candidateId,
        candidate.copyWith(feedbackLocked: false),
      );
      for (final entry in _registry.interviews.entries) {
        if (entry.value.applicationId == application.id) {
          transaction.put(
            _registry.interviews,
            entry.key,
            entry.value.copyWith(feedbackLocked: false),
          );
        }
      }
    },
  );

  void completeAssessment(String candidateId) => _execute(
    permission: EnterprisePermission.completeAssessment,
    action: 'Assessment passed at 84%',
    entityId: candidateId,
    integration: 'Assessment engine',
    stage: (transaction) {
      final candidate = _requiredCandidate(candidateId);
      final application = _requiredApplication(candidateId);
      final id = 'ASM-${_registry.assessments.length + 1}';
      transaction.put(
        _registry.candidates,
        candidateId,
        candidate.copyWith(assessmentScore: 84),
      );
      transaction.put(
        _registry.assessments,
        id,
        Assessment(
          id: id,
          applicationId: application.id,
          score: 84,
          completedAt: _now(),
        ),
      );
    },
  );

  void requestOffer(String candidateId) => _setCandidateStage(
    candidateId: candidateId,
    permission: EnterprisePermission.requestOffer,
    stage: ApplicationStage.offer,
    action: 'Offer drafting requested',
  );

  void sendOffer(String candidateId) => _execute(
    permission: EnterprisePermission.sendOffer,
    action: 'Offer sent to candidate',
    entityId: candidateId,
    integration: 'Email',
    stage: (transaction) {
      final candidate = _requiredCandidate(candidateId);
      final application = _requiredApplication(candidateId);
      final id = 'OFF-${_registry.offers.length + 1}';
      transaction.put(
        _registry.candidates,
        candidateId,
        candidate.copyWith(stage: ApplicationStage.offer),
      );
      transaction.put(
        _registry.offers,
        id,
        Offer(
          id: id,
          applicationId: application.id,
          isAccepted: false,
          issuedAt: _now(),
        ),
      );
    },
  );

  void respondToOffer(String candidateId, {required bool accepted}) => _execute(
    permission: EnterprisePermission.respondToOffer,
    action: accepted
        ? 'Candidate accepted offer and Oracle Fusion handoff queued'
        : 'Candidate declined offer',
    entityId: candidateId,
    integration: accepted ? 'Oracle Fusion HCM' : null,
    stage: (transaction) {
      final candidate = _requiredCandidate(candidateId);
      final application = _requiredApplication(candidateId);
      if (accepted) {
        transaction.put(
          _registry.candidates,
          candidateId,
          candidate.copyWith(
            offerAccepted: true,
            stage: ApplicationStage.hired,
          ),
        );
        final existing = _registry.offers.entries
            .where((entry) => entry.value.applicationId == application.id)
            .firstOrNull;
        final id = existing?.key ?? 'OFF-${_registry.offers.length + 1}';
        transaction.put(
          _registry.offers,
          id,
          Offer(
            id: id,
            applicationId: application.id,
            isAccepted: true,
            issuedAt: existing?.value.issuedAt ?? _now(),
          ),
        );
      } else {
        transaction.put(
          _registry.candidates,
          candidateId,
          candidate.copyWith(
            reason: 'Candidate declined offer',
            stage: ApplicationStage.rejected,
            talentPool: true,
          ),
        );
      }
    },
  );

  void toggleDocument(String candidateId, int index) => _execute(
    permission: EnterprisePermission.uploadDocument,
    action: 'Candidate updated document',
    entityId: candidateId,
    integration: 'Document storage',
    stage: (transaction) {
      final candidate = _requiredCandidate(candidateId);
      if (index < 0 || index >= candidate.documents.length) {
        throw const CommandValidationError('Invalid document index.');
      }
      final documents = candidate.documents.toList(growable: false);
      documents[index] = !documents[index];
      transaction.put(
        _registry.candidates,
        candidateId,
        candidate.copyWith(documents: documents),
      );
    },
  );

  void markNotificationRead(NotificationItem notification) {
    final entry = _registry.notifications.entries.firstWhere(
      (entry) => identical(entry.value, notification),
      orElse: () => _registry.notifications.entries.firstWhere(
        (entry) =>
            entry.value.title == notification.title &&
            entry.value.time == notification.time,
      ),
    );
    _execute(
      permission: EnterprisePermission.readNotification,
      action: 'Notification marked read',
      entityId: entry.key,
      createNotification: false,
      stage: (transaction) => transaction.put(
        _registry.notifications,
        entry.key,
        entry.value.copyWith(status: DeliveryState.read),
      ),
    );
  }

  void _setCandidateStage({
    required String candidateId,
    required EnterprisePermission permission,
    required ApplicationStage stage,
    required String action,
  }) => _execute(
    permission: permission,
    action: action,
    entityId: candidateId,
    stage: (transaction) {
      final candidate = _requiredCandidate(candidateId);
      transaction.put(
        _registry.candidates,
        candidateId,
        candidate.copyWith(stage: stage),
      );
    },
  );

  Candidate _requiredCandidate(String id) {
    final value = _registry.candidates[id];
    if (value == null) throw CommandValidationError('Candidate $id not found.');
    return value;
  }

  Requisition _requiredRequisition(String id) {
    final value = _registry.requisitions[id];
    if (value == null) {
      throw CommandValidationError('Requisition $id not found.');
    }
    return value;
  }

  Application _requiredApplication(String candidateId) {
    for (final application in _registry.applications.values) {
      if (application.candidateId == candidateId) return application;
    }
    throw CommandValidationError(
      'Application for candidate $candidateId not found.',
    );
  }

  T _execute<T>({
    EnterprisePermission? permission,
    AppRole? requiredRole,
    required String action,
    required String entityId,
    required T Function(_StagedTransaction transaction) stage,
    String? integration,
    bool createNotification = true,
  }) {
    final role = _role();
    if (requiredRole != null && role != requiredRole) {
      throw CandidateApplicationPermissionDenied(role);
    }
    if (permission != null && !hasPermission(role, permission)) {
      throw PermissionDenied(role, permission);
    }

    final transaction = _StagedTransaction();
    final result = stage(transaction);
    final occurredAt = _now().add(
      Duration(seconds: _registry.auditLogs.length),
    );
    final suffix = integration == null ? '' : ' · $integration · DEMO / MOCK';
    final auditId = 'AUD-${_registry.auditLogs.length + 1}';
    final activityId = 'ACT-${_registry.activityTimeline.length + 1}';
    transaction.put(
      _registry.auditLogs,
      auditId,
      AuditItem('$action$suffix', entityId, role.name, occurredAt),
    );
    transaction.put(
      _registry.activityTimeline,
      activityId,
      ActivityItem('$action$suffix', entityId, role.name, occurredAt),
    );
    if (createNotification) {
      final deliveryChannels = <(String, DeliveryState)>[
        ('In-App', DeliveryState.delivered),
        ('Email', DeliveryState.delivered),
        ('SMS', DeliveryState.pending),
        ('WhatsApp', DeliveryState.delivered),
      ];
      for (var index = 0; index < deliveryChannels.length; index++) {
        final delivery = deliveryChannels[index];
        final notificationId =
            'NOT-${_registry.notifications.length + index + 1}';
        transaction.put(
          _registry.notifications,
          notificationId,
          NotificationItem(
            id: notificationId,
            type: NotificationType.systemEvent,
            title: action,
            body:
                '$entityId updated${integration == null ? '' : ' · $integration'} · DEMO / MOCK',
            channel: delivery.$1,
            status: delivery.$2,
            time: occurredAt.add(Duration(milliseconds: index)),
          ),
        );
      }
    }

    transaction.commit();
    _events.fire(
      CommittedDomainEvent(
        action: action,
        entityId: entityId,
        actorRole: role,
        occurredAt: occurredAt,
        integration: integration,
      ),
    );
    return result;
  }

  static num _largestCurrencyAmount(String value) {
    final matches = RegExp(r'\d[\d,]*').allMatches(value);
    var largest = 0;
    for (final match in matches) {
      final parsed = int.tryParse(match.group(0)!.replaceAll(',', '')) ?? 0;
      if (parsed > largest) largest = parsed;
    }
    return largest;
  }
}

class _StagedTransaction {
  final List<void Function()> _operations = [];

  void put<K, V>(Map<K, V> map, K key, V value) {
    _operations.add(() => map[key] = value);
  }

  void commit() {
    for (final operation in _operations) {
      operation();
    }
  }
}

class CommandValidationError implements Exception {
  const CommandValidationError(this.message);
  final String message;

  @override
  String toString() => 'CommandValidationError: $message';
}
