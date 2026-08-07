import 'dart:async';
import 'simulation_engine.dart';

enum IntegrationStatus { connected, disconnected, connecting, error }

class EnterpriseIntegration {
  EnterpriseIntegration({
    required this.id,
    required this.name,
    required this.icon,
    this.status = IntegrationStatus.connected,
  });

  final String id;
  final String name;
  final String icon; // Asset path or icon data identifier
  IntegrationStatus status;
}

/// A centralized mock hub representing external enterprise systems.
class EnterpriseIntegrationHub {
  final Map<String, EnterpriseIntegration> _integrations = {
    'ms_graph': EnterpriseIntegration(id: 'ms_graph', name: 'Microsoft Graph (Teams/Calendar)', icon: 'ms_icon'),
    'linkedin': EnterpriseIntegration(id: 'linkedin', name: 'LinkedIn Recruiter', icon: 'linkedin_icon'),
    'openai': EnterpriseIntegration(id: 'openai', name: 'OpenAI (Parsing/Screening)', icon: 'openai_icon'),
    'twilio': EnterpriseIntegration(id: 'twilio', name: 'Twilio (SMS/WhatsApp)', icon: 'twilio_icon'),
    'sendgrid': EnterpriseIntegration(id: 'sendgrid', name: 'SendGrid (Email)', icon: 'sendgrid_icon'),
    'workday': EnterpriseIntegration(id: 'workday', name: 'Workday HRIS', icon: 'workday_icon'),
  };

  List<EnterpriseIntegration> get allIntegrations => _integrations.values.toList();

  EnterpriseIntegration? getIntegration(String id) => _integrations[id];

  /// Simulates calling an external service.
  Future<T> callService<T>(String integrationId, String actionName, FutureOr<T> Function() computation) async {
    final integration = _integrations[integrationId];
    if (integration == null) throw Exception('Integration $integrationId not found.');
    
    if (integration.status != IntegrationStatus.connected) {
      throw Exception('Integration ${integration.name} is currently ${integration.status.name}.');
    }

    await SimulationEngine.simulateIntegration(
      integrationName: integration.name,
      action: actionName,
    );
    return await computation();
  }
}
