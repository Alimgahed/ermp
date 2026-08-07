import '../registry/enterprise_data_registry.dart';
import '../../models/domain.dart';
import '../../models/domain.dart' as legacy; // For stage enum

class WorkforceRepository {
  WorkforceRepository(this._registry);
  final EnterpriseDataRegistry _registry;

  List<Requisition> getRequests() =>
      List.unmodifiable(_registry.requisitions.values);

  Requisition? getRequest(String id) => _registry.requisitions[id];

  List<Requisition> getRequestsByDepartment(String department) {
    return _registry.requisitions.values
        .where((r) => r.department == department)
        .toList(growable: false);
  }

  List<Requisition> getRequestsByStage(legacy.RequisitionStage stage) {
    return _registry.requisitions.values
        .where((r) => r.stage == stage)
        .toList(growable: false);
  }
}
