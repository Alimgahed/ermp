import '../registry/enterprise_data_registry.dart';
import '../../domain/models/transactional_data.dart';

class InteractionRepository {
  InteractionRepository(this._registry);
  final EnterpriseDataRegistry _registry;

  List<Interview> getInterviews() =>
      List.unmodifiable(_registry.interviews.values);
  List<Interview> getInterviewsForApplication(String applicationId) {
    return _registry.interviews.values
        .where((i) => i.applicationId == applicationId)
        .toList(growable: false);
  }

  List<Assessment> getAssessments() =>
      List.unmodifiable(_registry.assessments.values);
  List<Assessment> getAssessmentsForApplication(String applicationId) {
    return _registry.assessments.values
        .where((a) => a.applicationId == applicationId)
        .toList(growable: false);
  }

  List<Offer> getOffers() => List.unmodifiable(_registry.offers.values);
  List<Offer> getOffersForApplication(String applicationId) {
    return _registry.offers.values
        .where((o) => o.applicationId == applicationId)
        .toList(growable: false);
  }
}
