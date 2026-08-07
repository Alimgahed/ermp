import '../../domain/models/master_data.dart';
import '../../domain/models/transactional_data.dart';
import '../../models/domain.dart' as model;

class EnterpriseDataRegistry {
  /// A registry belongs to one demo session. It is intentionally not a
  /// singleton so tests, resets, and parallel demos never share mutable state.
  EnterpriseDataRegistry();

  // --- MASTER DATA ---
  final Map<String, Department> departments = {};
  final Map<String, Location> locations = {};
  final Map<String, Skill> skills = {};
  final Map<String, User> users = {};
  final Map<String, Position> positions = {};
  final Map<String, BusinessUnit> businessUnits = {};
  final Map<String, JobFamily> jobFamilies = {};
  final Map<String, Language> languages = {};
  final Map<String, Certification> certifications = {};
  final Map<String, Currency> currencies = {};
  final Map<String, CostCenter> costCenters = {};
  final Map<String, BudgetCode> budgetCodes = {};
  final Map<String, EmploymentType> employmentTypes = {};
  final Map<String, WorkMode> workModes = {};

  final Map<String, QuestionBankItem> questionBank = {};
  final Map<String, ScreeningTemplate> screeningTemplates = {};
  final Map<String, EvaluationTemplate> evaluationTemplates = {};
  final Map<String, AssessmentTemplate> assessmentTemplates = {};
  final Map<String, ApprovalWorkflow> approvalWorkflows = {};
  final Map<String, EnterpriseSkill> enterpriseSkills = {};
  final Map<String, JobFamilyConfiguration> jobFamilyConfigurations = {};

  // --- CANONICAL TRANSACTIONAL GRAPH ---
  // Candidate and requisition records are immutable and exist in exactly one
  // map. Related application/interview/offer entities reference them by ID.
  final Map<String, model.Candidate> candidates = {};
  final Map<String, model.Requisition> requisitions = {};
  final Map<String, model.HiringRequest> hiringRequests = {};
  final Map<String, dynamic> requisitionDrafts = {};
  final Map<String, Application> applications = {};
  final Map<String, Interview> interviews = {};
  final Map<String, Assessment> assessments = {};
  final Map<String, Offer> offers = {};
  final Map<String, ApprovalRoute> approvalRoutes = {};
  final Map<String, model.NotificationItem> notifications = {};
  final Map<String, model.AuditItem> auditLogs = {};
  final Map<String, model.ActivityItem> activityTimeline = {};
  final Map<String, model.ChannelMetric> channelMetrics = {};
  final Map<String, model.SlaItem> slaTrackers = {};
  final Set<String> savedSearches = {};
}
