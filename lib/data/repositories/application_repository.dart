import '../registry/enterprise_data_registry.dart';
import '../../domain/models/transactional_data.dart';
import '../../models/domain.dart' as legacy; // For stage enum

class ApplicationRepository {
  ApplicationRepository(this._registry);
  final EnterpriseDataRegistry _registry;

  List<Application> getApplications() =>
      List.unmodifiable(_registry.applications.values);

  Application? getApplication(String id) => _registry.applications[id];

  List<Application> getApplicationsForRequest(String requestId) {
    return _registry.applications.values
        .where((a) => a.workforceRequestId == requestId)
        .toList(growable: false);
  }

  List<Application> getApplicationsByStage(legacy.ApplicationStage stage) {
    return _registry.applications.values
        .where((application) {
          final candidate = _registry.candidates[application.candidateId];
          return candidate?.stage == stage;
        })
        .toList(growable: false);
  }
}
