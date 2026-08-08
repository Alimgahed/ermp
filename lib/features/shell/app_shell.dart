import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/layout/enterprise_breakpoints.dart';
import '../../store/demo_store.dart';
import '../../models/domain.dart';
import '../portals/shared/notification_hub_dialog.dart';
import '../portals/shared/demo_director_panel.dart';
import 'enterprise_navigation.dart';
import 'enterprise_top_bar.dart';
import 'shell_navigation.dart';
import 'workspace_page_cache.dart';

export 'enterprise_top_bar.dart' show RoleMenu;

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});
  final DemoStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  String page = 'overview';

  void _selectPage(String value) {
    if (value == page) return;
    widget.store.prefetchForPage(value);
    setState(() => page = value);
  }

  Future<void> _openSearch() => showDialog<void>(
    context: context,
    builder: (context) => GlobalSearchDialog(store: widget.store),
  );

  late AppRole _lastRole;
  late bool _lastHasInterviews;

  @override
  void initState() {
    super.initState();
    _lastRole = widget.store.role;
    _lastHasInterviews = widget.store.hasAssignedInterviews;
    widget.store.prefetchForPage(page);
    widget.store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    widget.store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (_lastRole != widget.store.role || _lastHasInterviews != widget.store.hasAssignedInterviews) {
      setState(() {
        _lastRole = widget.store.role;
        _lastHasInterviews = widget.store.hasAssignedInterviews;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final viewport = EnterpriseBreakpoints.of(width);
    final compact = viewport == EnterpriseViewport.compact;
    final tablet = viewport == EnterpriseViewport.tablet;
    final expandedNavigation = !compact && !tablet;
    final pages = shellPageIds(
      _lastRole,
      isInterviewer: _lastHasInterviews,
    );
    if (!pages.contains(page)) page = 'overview';

    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _OpenSearchIntent(),
        SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _OpenSearchIntent(),
        SingleActivator(LogicalKeyboardKey.keyD, control: true, shift: true):
            _OpenDemoDirectorIntent(),
        SingleActivator(LogicalKeyboardKey.keyD, meta: true, shift: true):
            _OpenDemoDirectorIntent(),
      },
      child: Actions(
        actions: {
          _OpenSearchIntent: CallbackAction<_OpenSearchIntent>(
            onInvoke: (_) {
              _openSearch();
              return null;
            },
          ),
          _OpenDemoDirectorIntent: CallbackAction<_OpenDemoDirectorIntent>(
            onInvoke: (_) {
              showDialog(
                context: context,
                builder: (context) => const DemoDirectorPanel(),
              );
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            backgroundColor: widget.store.role == AppRole.candidate
                ? const Color(0xFF0F172A)
                : const Color(0xFFF7F9FC),
            key: scaffoldKey,
            drawer: compact || tablet
                ? Drawer(
                    width: 304,
                    child: RepaintBoundary(
                      child: ListenableBuilder(
                        listenable: widget.store,
                        builder: (context, _) => EnterpriseNavigation(
                          store: widget.store,
                          selectedPage: page,
                          expanded: true,
                          onSelected: _selectPage,
                          closeDrawer: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                  )
                : null,
            endDrawer: const Drawer(
              width: 400,
              child: _ContextDrawerContent(),
            ),
            body: Row(
              children: [
                if (!compact)
                  RepaintBoundary(
                    child: SizedBox(
                      width: expandedNavigation ? 260 : 80,
                      child: ListenableBuilder(
                        listenable: widget.store,
                        builder: (context, _) => EnterpriseNavigation(
                          store: widget.store,
                          selectedPage: page,
                          expanded: expandedNavigation,
                          onSelected: _selectPage,
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      if (widget.store.role != AppRole.candidate)
                        RepaintBoundary(
                          child: EnterpriseTopBar(
                            store: widget.store,
                            page: page,
                              showNavigationButton: compact || tablet,
                              onOpenNavigation: () =>
                                  scaffoldKey.currentState?.openDrawer(),
                              onOpenNotifications: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => NotificationHubDialog(
                                    store: widget.store,
                                    onNavigate: (targetPage) {
                                      Navigator.pop(context);
                                      _selectPage(targetPage);
                                    },
                                  ),
                                );
                              },
                            onOpenSearch: _openSearch,
                          ),
                        ),
                      Expanded(
                        child: SafeArea(
                          top: false,
                          child: NotificationListener<ShellNavigateNotification>(
                            onNotification: (notification) {
                              _selectPage(notification.page);
                              return true;
                            },
                            child: EnterpriseCanvas(
                              child: WorkspacePageCache(
                                store: widget.store,
                                activePage: page,
                                  pageIds: pages,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    
  }
}

class _OpenSearchIntent extends Intent {
  const _OpenSearchIntent();
}

class _OpenDemoDirectorIntent extends Intent {
  const _OpenDemoDirectorIntent();
}

class _ContextDrawerContent extends StatelessWidget {
  const _ContextDrawerContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppBar(
          title: const Text('Context Preview'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
        const Expanded(
          child: Center(
            child: Text(
              'Select an entity (candidate, requisition, or task)\nto preview it here without leaving your workspace.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }
}
