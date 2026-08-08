import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization/enterprise_localizations.dart';
import '../../store/demo_store.dart';
import '../../models/domain.dart';
import 'shell_navigation.dart';

class EnterpriseNavigation extends StatelessWidget {
  const EnterpriseNavigation({
    super.key,
    required this.store,
    required this.selectedPage,
    required this.onSelected,
    required this.expanded,
    this.closeDrawer,
  });

  final DemoStore store;
  final String selectedPage;
  final ValueChanged<String> onSelected;
  final bool expanded;
  final VoidCallback? closeDrawer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groups = shellGroups(store.role, isInterviewer: store.hasAssignedInterviews);
    return Material(
      color: context.tokens.navCanvas,
      child: SafeArea(
        child: Column(
          children: [
            _BrandHeader(store: store, expanded: expanded),
            Container(height: 1, color: Colors.white.withValues(alpha: .10)),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  expanded ? 12 : 8,
                  14,
                  expanded ? 12 : 8,
                  16,
                ),
                children: [
                  for (var i = 0; i < groups.length; i++) ...[
                    for (final destination in groups[i].destinations)
                      _NavItem(
                        destination: destination,
                        label: l10n.navLabel(destination.id),
                        selected: destination.id == selectedPage,
                        expanded: expanded,
                        badgeCount: destination.id == 'requisitions' ? store.newRequisitionsCount : 0,
                        onTap: () {
                          onSelected(destination.id);
                          closeDrawer?.call();
                        },
                      ),
                  ],
                ],
              ),
            ),
            _ProfileCard(store: store, expanded: expanded),
          ],
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.store, required this.expanded});
  final DemoStore store;
  final bool expanded;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: expanded ? 18 : 12, vertical: 18),
    child: Row(
      mainAxisAlignment: expanded
          ? MainAxisAlignment.start
          : MainAxisAlignment.center,
      children: [
        const BrandLogo(size: 46, showBorder: false),
        if (expanded) ...[
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.text(AppString.productName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.text(AppString.productArea),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .64),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.destination,
    required this.label,
    required this.selected,
    required this.expanded,
    required this.onTap,
    this.badgeCount = 0,
  });

  final ShellDestination destination;
  final String label;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final foreground = widget.selected ? Colors.white : Colors.white.withValues(alpha: _hovering ? 0.9 : 0.7);
    final tile = Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: widget.selected 
                  ? LinearGradient(colors: [const Color(0xff1D4ED8), const Color(0xff1D4ED8).withValues(alpha: 0.5)])
                  : _hovering
                      ? LinearGradient(colors: [Colors.white.withValues(alpha: 0.1), Colors.white.withValues(alpha: 0.05)])
                      : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Active indicator
                Container(
                  width: 4,
                  height: 24,
                  margin: const EdgeInsets.only(left: 2),
                  decoration: BoxDecoration(
                    color: widget.selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: widget.expanded ? 10 : 0, right: widget.expanded ? 16 : 0),
                    child: Row(
                      mainAxisAlignment: widget.expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        widget.badgeCount > 0
                            ? Badge(
                                label: Text(widget.badgeCount.toString()),
                                backgroundColor: const Color(0xffF59E0B),
                                child: Icon(widget.destination.icon, size: 20, color: foreground),
                              )
                            : Icon(widget.destination.icon, size: 20, color: foreground),
                        if (widget.expanded) ...[
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: foreground,
                                fontSize: 14,
                                height: 1.2,
                                fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: widget.expanded ? tile : Tooltip(message: widget.label, child: tile),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.store, required this.expanded});
  final DemoStore store;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    String name = 'Omar Hassan';
    String roleStr = 'Hiring Manager';
    String avatar = 'assets/images/omar.png';

    if (store.role == AppRole.hr) {
      name = 'Elena Rossi';
      roleStr = 'Talent Acquisition';
      avatar = 'assets/images/elena.png';
    } else if (store.role == AppRole.candidate) {
      name = 'Sarah Jenkins';
      roleStr = 'Candidate';
      avatar = 'assets/images/sarah.png';
    } else if (store.role == AppRole.executive) {
      name = 'John Doe';
      roleStr = 'Executive';
      avatar = 'assets/images/john.png';
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(expanded ? 12 : 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              mainAxisAlignment: expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(avatar, width: 40, height: 40, fit: BoxFit.cover),
                ),
                if (expanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          roleStr,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down, color: Colors.white.withValues(alpha: 0.5), size: 20),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          PopupMenuButton<AppRole>(
            tooltip: 'Switch Role',
            onSelected: store.switchRole,
            offset: const Offset(200, 0), // Open to the right of the drawer
            itemBuilder: (context) => const [
              PopupMenuItem(value: AppRole.candidate, child: Text('Candidate')),
              PopupMenuItem(value: AppRole.hr, child: Text('HR & Recruiter')),
              PopupMenuItem(value: AppRole.manager, child: Text('Hiring Manager')),
              PopupMenuItem(value: AppRole.executive, child: Text('Executive')),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.swap_horiz, color: Colors.white, size: 16),
                  if (expanded) ...[
                    const SizedBox(width: 8),
                    const Text('Switch Role', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
