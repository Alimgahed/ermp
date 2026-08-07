import '../../models/domain.dart'; // For SlaItem, SlaState
import '../../data/registry/enterprise_data_registry.dart';

class SlaService {
  SlaService(this._registry);
  final EnterpriseDataRegistry _registry;

  List<SlaItem> getSlaItems() {
    return List.unmodifiable(_registry.slaTrackers.values);
  }
}
