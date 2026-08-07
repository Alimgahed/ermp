import '../../data/registry/enterprise_data_registry.dart';
import '../models/transactional_data.dart';

class ApprovalService {
  ApprovalService(this._registry);
  final EnterpriseDataRegistry _registry;

  ApprovalRoute? getRouteForRequest(String requestId) {
    try {
      return _registry.approvalRoutes.values.firstWhere(
        (route) => route.workforceRequestId == requestId,
      );
    } catch (_) {
      return null;
    }
  }

  int getPendingApprovalsCount() {
    return _registry.approvalRoutes.values
        .expand((r) => r.steps)
        .where((s) => s.status == 'Pending')
        .length;
  }
}
