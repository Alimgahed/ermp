import '../registry/enterprise_data_registry.dart';
import '../../domain/models/master_data.dart';

class MasterDataRepository {
  MasterDataRepository(this._registry);
  final EnterpriseDataRegistry _registry;

  List<Department> getDepartments() =>
      List.unmodifiable(_registry.departments.values);
  Department? getDepartment(String id) => _registry.departments[id];

  List<Location> getLocations() =>
      List.unmodifiable(_registry.locations.values);
  Location? getLocation(String id) => _registry.locations[id];

  List<Skill> getSkills() => List.unmodifiable(_registry.skills.values);
  Skill? getSkill(String id) => _registry.skills[id];

  List<User> getUsers() => List.unmodifiable(_registry.users.values);
  User? getUser(String id) => _registry.users[id];

  List<Position> getPositions() =>
      List.unmodifiable(_registry.positions.values);
  Position? getPosition(String id) => _registry.positions[id];

  List<BusinessUnit> getBusinessUnits() =>
      List.unmodifiable(_registry.businessUnits.values);
  List<JobFamily> getJobFamilies() =>
      List.unmodifiable(_registry.jobFamilies.values);
  List<Language> getLanguages() =>
      List.unmodifiable(_registry.languages.values);
  List<Certification> getCertifications() =>
      List.unmodifiable(_registry.certifications.values);
  List<Currency> getCurrencies() =>
      List.unmodifiable(_registry.currencies.values);
  List<CostCenter> getCostCenters() =>
      List.unmodifiable(_registry.costCenters.values);
  List<BudgetCode> getBudgetCodes() =>
      List.unmodifiable(_registry.budgetCodes.values);
  List<EmploymentType> getEmploymentTypes() =>
      List.unmodifiable(_registry.employmentTypes.values);
  List<WorkMode> getWorkModes() =>
      List.unmodifiable(_registry.workModes.values);
}
