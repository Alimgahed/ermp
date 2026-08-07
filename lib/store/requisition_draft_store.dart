import 'package:flutter/foundation.dart';
import '../domain/models/draft_models.dart';

class RequisitionDraftStore extends ChangeNotifier {
  RequisitionDraft draft = RequisitionDraft()..id = 'DRAFT-${DateTime.now().millisecondsSinceEpoch}';

  // Used for Smart Suggestions and Templates
  void loadTemplate(String templateId) {
    // Mock template loading
    draft = RequisitionDraft()
      ..id = 'DRAFT-${DateTime.now().millisecondsSinceEpoch}'
      ..title = 'Senior Software Engineer'
      ..departmentId = 'DEP-IT'
      ..jobFamilyId = 'JF-4' // IT
      ..employmentTypeId = 'FT'
      ..workModeId = 'HY'
      ..minSalary = 50000
      ..maxSalary = 75000
      ..currencyCode = 'EGP'
      ..budgetStatus = 'Pre-Approved';
    notifyListeners();
  }

  void loadDraft(RequisitionDraft existingDraft) {
    draft = existingDraft;
    notifyListeners();
  }

  void reset() {
    draft = RequisitionDraft()..id = 'DRAFT-${DateTime.now().millisecondsSinceEpoch}';
    notifyListeners();
  }

  void updateField(void Function(RequisitionDraft) updater) {
    updater(draft);
    notifyListeners(); // Triggers UI and live summary updates
  }
}
