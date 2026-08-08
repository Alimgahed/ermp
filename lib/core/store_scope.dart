import 'package:flutter/widgets.dart';

import '../store/demo_store.dart';

/// Provides [DemoStore] to the widget tree without forcing ancestor rebuilds.
///
/// Descendants should use [StoreScope.of] or [StoreScope.watch] instead of
/// receiving the store as a constructor parameter when possible.
class StoreScope extends InheritedNotifier<DemoStore> {
  const StoreScope({
    super.key,
    required DemoStore store,
    required super.child,
  }) : super(notifier: store);

  static DemoStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'StoreScope not found in widget tree');
    return scope!.notifier!;
  }

  /// Returns the store without registering a dependency (for one-off reads).
  static DemoStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'StoreScope not found in widget tree');
    return scope!.notifier!;
  }
}

/// Rebuilds only when [DemoStore] notifies listeners.
class StoreBuilder extends StatelessWidget {
  const StoreBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, DemoStore store) builder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: StoreScope.of(context),
      builder: (context, _) => builder(context, StoreScope.of(context)),
    );
  }
}
