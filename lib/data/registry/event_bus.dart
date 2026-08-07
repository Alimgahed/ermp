import 'dart:async';

import '../../models/domain.dart';

abstract class DomainEvent {}

/// The single immutable event emitted after a complete command transaction.
class CommittedDomainEvent extends DomainEvent {
  CommittedDomainEvent({
    required this.action,
    required this.entityId,
    required this.actorRole,
    required this.occurredAt,
    this.integration,
  });

  final String action;
  final String entityId;
  final AppRole actorRole;
  final DateTime occurredAt;
  final String? integration;
}

class EventBus {
  EventBus();

  final _controller = StreamController<DomainEvent>.broadcast(sync: true);

  Stream<T> on<T extends DomainEvent>() {
    return _controller.stream.where((event) => event is T).cast<T>();
  }

  void fire(DomainEvent event) {
    _controller.add(event);
  }

  void dispose() {
    _controller.close();
  }
}
