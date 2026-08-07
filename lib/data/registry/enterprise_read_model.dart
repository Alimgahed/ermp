import 'dart:collection';

import '../../domain/models/master_data.dart';
import '../../models/domain.dart';
import 'enterprise_data_registry.dart';

/// Immutable selector boundary exposed to widgets.
///
/// The underlying registry remains private to the command/query layer. Maps
/// cannot be changed and every value type exposed here is immutable.
class EnterpriseReadModel {
  EnterpriseReadModel(this._registry);

  final EnterpriseDataRegistry _registry;

  UnmodifiableMapView<String, Department> get departments =>
      UnmodifiableMapView(_registry.departments);
  UnmodifiableMapView<String, Location> get locations =>
      UnmodifiableMapView(_registry.locations);
  UnmodifiableMapView<String, Skill> get skills =>
      UnmodifiableMapView(_registry.skills);
  UnmodifiableMapView<String, User> get users =>
      UnmodifiableMapView(_registry.users);
  UnmodifiableMapView<String, Position> get positions =>
      UnmodifiableMapView(_registry.positions);
  UnmodifiableMapView<String, BusinessUnit> get businessUnits =>
      UnmodifiableMapView(_registry.businessUnits);
  UnmodifiableMapView<String, JobFamily> get jobFamilies =>
      UnmodifiableMapView(_registry.jobFamilies);
  UnmodifiableMapView<String, Language> get languages =>
      UnmodifiableMapView(_registry.languages);
  UnmodifiableMapView<String, Certification> get certifications =>
      UnmodifiableMapView(_registry.certifications);
  UnmodifiableMapView<String, Currency> get currencies =>
      UnmodifiableMapView(_registry.currencies);
  UnmodifiableMapView<String, CostCenter> get costCenters =>
      UnmodifiableMapView(_registry.costCenters);
  UnmodifiableMapView<String, BudgetCode> get budgetCodes =>
      UnmodifiableMapView(_registry.budgetCodes);
  UnmodifiableMapView<String, EmploymentType> get employmentTypes =>
      UnmodifiableMapView(_registry.employmentTypes);
  UnmodifiableMapView<String, WorkMode> get workModes =>
      UnmodifiableMapView(_registry.workModes);
  UnmodifiableMapView<String, QuestionBankItem> get questionBank =>
      UnmodifiableMapView(_registry.questionBank);
  UnmodifiableMapView<String, ScreeningTemplate> get screeningTemplates =>
      UnmodifiableMapView(_registry.screeningTemplates);
  UnmodifiableMapView<String, EvaluationTemplate> get evaluationTemplates =>
      UnmodifiableMapView(_registry.evaluationTemplates);
  UnmodifiableMapView<String, AssessmentTemplate> get assessmentTemplates =>
      UnmodifiableMapView(_registry.assessmentTemplates);
  UnmodifiableMapView<String, ApprovalWorkflow> get approvalWorkflows =>
      UnmodifiableMapView(_registry.approvalWorkflows);
  UnmodifiableMapView<String, EnterpriseSkill> get enterpriseSkills =>
      UnmodifiableMapView(_registry.enterpriseSkills);
  UnmodifiableMapView<String, JobFamilyConfiguration>
  get jobFamilyConfigurations =>
      UnmodifiableMapView(_registry.jobFamilyConfigurations);
  UnmodifiableMapView<String, Candidate> get candidates =>
      UnmodifiableMapView(_registry.candidates);
  UnmodifiableMapView<String, Requisition> get requisitions =>
      UnmodifiableMapView(_registry.requisitions);
}
