import '../../data/repositories/master_data_repository.dart';
import '../../data/repositories/workforce_repository.dart';
import '../../data/repositories/application_repository.dart';
import '../../models/domain.dart'
    as legacy; // For enum ApplicationStage, RequisitionStage
import '../../data/registry/enterprise_data_registry.dart';

class AnalyticsService {
  AnalyticsService(EnterpriseDataRegistry registry)
    : _registry = registry,
      masterRepo = MasterDataRepository(registry),
      workforceRepo = WorkforceRepository(registry),
      applicationRepo = ApplicationRepository(registry);

  final EnterpriseDataRegistry _registry;
  final MasterDataRepository masterRepo;
  final WorkforceRepository workforceRepo;
  final ApplicationRepository applicationRepo;

  int getPublishedRequisitionsCount() {
    return workforceRepo
        .getRequestsByStage(legacy.RequisitionStage.published)
        .length;
  }

  int getActiveCandidatesCount() {
    return applicationRepo.getApplications().where((application) {
      final candidate = _registry.candidates[application.candidateId];
      return candidate != null &&
          candidate.stage != legacy.ApplicationStage.hired &&
          candidate.stage != legacy.ApplicationStage.rejected;
    }).length;
  }

  int getPendingFeedbackCount() {
    // Requires joining Application and Interview repos realistically,
    // For now we use applications that are in interview stage
    return applicationRepo
        .getApplicationsByStage(legacy.ApplicationStage.interview)
        .length;
  }
}
