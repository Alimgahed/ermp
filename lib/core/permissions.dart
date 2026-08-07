import '../models/domain.dart';

enum EnterprisePermission {
  createRequisition,
  publishRequisition,
  manageCandidate,
  scheduleInterview,
  confirmInterview,
  submitFeedback,
  unlockFeedback,
  completeAssessment,
  requestOffer,
  sendOffer,
  respondToOffer,
  uploadDocument,
  readNotification,
}

const permissionMatrix = <AppRole, Set<EnterprisePermission>>{
  AppRole.hr: {
    EnterprisePermission.createRequisition,
    EnterprisePermission.publishRequisition,
    EnterprisePermission.manageCandidate,
    EnterprisePermission.scheduleInterview,
    EnterprisePermission.unlockFeedback,
    EnterprisePermission.requestOffer,
    EnterprisePermission.sendOffer,
    EnterprisePermission.readNotification,
  },
  AppRole.manager: {
    EnterprisePermission.createRequisition,
    EnterprisePermission.submitFeedback,
    EnterprisePermission.requestOffer,
    EnterprisePermission.readNotification,
  },
  AppRole.candidate: {
    EnterprisePermission.confirmInterview,
    EnterprisePermission.completeAssessment,
    EnterprisePermission.respondToOffer,
    EnterprisePermission.uploadDocument,
    EnterprisePermission.readNotification,
  },
  AppRole.executive: {EnterprisePermission.readNotification},
};

bool hasPermission(AppRole role, EnterprisePermission permission) =>
    permissionMatrix[role]?.contains(permission) ?? false;

class PermissionDenied implements Exception {
  const PermissionDenied(this.role, this.permission);
  final AppRole role;
  final EnterprisePermission permission;

  @override
  String toString() =>
      'PermissionDenied: ${role.name} cannot perform ${permission.name}';
}
