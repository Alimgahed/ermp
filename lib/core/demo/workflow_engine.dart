
/// Defines a stage in the recruitment lifecycle.
class JourneyStage {
  const JourneyStage({
    required this.id,
    required this.label,
    required this.ownerRole,
    required this.allowedActions,
    this.slaHours = 24,
  });

  final String id;
  final String label;
  final String ownerRole; // e.g., 'HR', 'Hiring Manager', 'System'
  final int slaHours;
  final List<String> allowedActions;
}

/// Represents an entity's position within a journey.
class JourneyState {
  JourneyState({
    required this.entityId,
    required this.currentStageId,
    required this.startedAt,
    this.completedAt,
    required this.history,
  });

  final String entityId;
  String currentStageId;
  DateTime startedAt;
  DateTime? completedAt;
  final List<JourneyHistoryEntry> history;
}

class JourneyHistoryEntry {
  const JourneyHistoryEntry({
    required this.stageId,
    required this.enteredAt,
    this.exitedAt,
    this.triggeredBy,
    this.actionTaken,
  });

  final String stageId;
  final DateTime enteredAt;
  final DateTime? exitedAt;
  final String? triggeredBy;
  final String? actionTaken;
}

/// Centralized engine for managing business stages across the platform.
class WorkflowEngine {
  final Map<String, List<JourneyStage>> _workflows = {};
  final Map<String, JourneyState> _activeJourneys = {};

  void registerWorkflow(String workflowType, List<JourneyStage> stages) {
    _workflows[workflowType] = stages;
  }

  JourneyState startJourney(String workflowType, String entityId) {
    final stages = _workflows[workflowType];
    if (stages == null || stages.isEmpty) {
      throw Exception('Workflow $workflowType not found or empty.');
    }
    
    final state = JourneyState(
      entityId: entityId,
      currentStageId: stages.first.id,
      startedAt: DateTime.now(),
      history: [
        JourneyHistoryEntry(
          stageId: stages.first.id,
          enteredAt: DateTime.now(),
        ),
      ],
    );
    _activeJourneys[entityId] = state;
    return state;
  }

  void transition(String entityId, String action, String nextStageId, {String? userRole}) {
    final state = _activeJourneys[entityId];
    if (state == null) throw Exception('No active journey for $entityId');

    // Simulate validation
    // ...

    final now = DateTime.now();
    // Close current history
    if (state.history.isNotEmpty) {
      final last = state.history.last;
      state.history[state.history.length - 1] = JourneyHistoryEntry(
        stageId: last.stageId,
        enteredAt: last.enteredAt,
        exitedAt: now,
        triggeredBy: userRole,
        actionTaken: action,
      );
    }

    state.currentStageId = nextStageId;
    state.startedAt = now;
    state.history.add(
      JourneyHistoryEntry(
        stageId: nextStageId,
        enteredAt: now,
      )
    );
  }

  JourneyState? getJourneyState(String entityId) => _activeJourneys[entityId];
}
