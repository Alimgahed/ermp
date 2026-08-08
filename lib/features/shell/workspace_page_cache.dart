import 'package:ermp/models/domain.dart';
import 'package:flutter/material.dart';

import '../../store/demo_store.dart';
import '../portals/portal_pages.dart';

/// Preserves workspace state and scroll positions across navigation.
///
/// Pages are built lazily on first visit and kept alive via [AutomaticKeepAliveClientMixin].
class WorkspacePageCache extends StatefulWidget {
  const WorkspacePageCache({
    super.key,
    required this.store,
    required this.activePage,
    required this.pageIds,
  });

  final DemoStore store;
  final String activePage;
  final List<String> pageIds;

  @override
  State<WorkspacePageCache> createState() => _WorkspacePageCacheState();
}

class _WorkspacePageCacheState extends State<WorkspacePageCache> {
  final Set<String> _visited = {'overview'};
  late AppRole _currentRole = widget.store.role;

  @override
  void didUpdateWidget(covariant WorkspacePageCache oldWidget) {
    super.didUpdateWidget(oldWidget);
    _visited.add(widget.activePage);
    if (_currentRole != widget.store.role) {
      _currentRole = widget.store.role;
      _visited
        ..clear()
        ..add(widget.activePage);
    }
  }

  @override
  Widget build(BuildContext context) {
    _visited.add(widget.activePage);
    final activeIndex = widget.pageIds
        .indexOf(widget.activePage)
        .clamp(0, widget.pageIds.length - 1);

    return IndexedStack(
      index: activeIndex,
      sizing: StackFit.passthrough,
      children: [
        for (final pageId in widget.pageIds)
          if (_visited.contains(pageId))
            RepaintBoundary(
              child: _CachedWorkspacePage(
                key: ValueKey('${widget.store.role.name}:$pageId'),
                store: widget.store,
                pageId: pageId,
                isActive: pageId == widget.activePage,
              ),
            )
          else
            const SizedBox.shrink(),
      ],
    );
  }
}

class _CachedWorkspacePage extends StatefulWidget {
  const _CachedWorkspacePage({
    super.key,
    required this.store,
    required this.pageId,
    required this.isActive,
  });

  final DemoStore store;
  final String pageId;
  final bool isActive;

  @override
  State<_CachedWorkspacePage> createState() => _CachedWorkspacePageState();
}

class _CachedWorkspacePageState extends State<_CachedWorkspacePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return PortalPage(store: widget.store, page: widget.pageId);
  }
}
