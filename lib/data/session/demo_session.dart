import '../registry/data_generator.dart';
import '../registry/enterprise_data_registry.dart';
import '../registry/event_bus.dart';

/// Owns every mutable object for a single, isolated in-memory demo run.
class DemoSession {
  DemoSession._({
    required this.registry,
    required this.events,
    required this.now,
  });

  factory DemoSession.seeded({DateTime? seedTime}) {
    final clock = seedTime ?? DateTime(2026, 8, 7, 9);
    final registry = EnterpriseDataRegistry();
    DataGenerator.populate(registry, now: clock);
    return DemoSession._(
      registry: registry,
      events: EventBus(),
      now: () => clock,
    );
  }

  final EnterpriseDataRegistry registry;
  final EventBus events;
  final DateTime Function() now;

  void dispose() => events.dispose();
}
