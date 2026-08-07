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
                  for (final group in groups) ...[
                    if (expanded)
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          16,
                          12,
                          7,
                        ),
                        child: Text(
                          l10n.text(group.label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .58),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: l10n.isArabic ? 0 : .75,
                          ),
                        ),
                      ),
                    for (final destination in group.destinations)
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
            if (store.role == AppRole.candidate)
              _CandidateHelpCard(expanded: expanded)
            else
              _EnvironmentCard(expanded: expanded),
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

class _NavItem extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final foreground = selected
        ? Colors.white
        : Colors.white.withValues(alpha: .72);
    final tile = Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : EnterpriseMotion.fast,
          constraints: const BoxConstraints(minHeight: 44),
          padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 0),
          decoration: BoxDecoration(
            color: selected ? context.tokens.navSelected : Colors.transparent,
            borderRadius: BorderRadius.circular(EnterpriseRadius.control),
            border: selected
                ? Border.all(color: Colors.white.withValues(alpha: .12))
                : null,
          ),
          child: Row(
            mainAxisAlignment: expanded
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: badgeCount > 0,
                label: Text(badgeCount.toString()),
                backgroundColor: Colors.red,
                child: Icon(destination.icon, size: 20, color: foreground),
              ),
              if (expanded) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: expanded ? tile : Tooltip(message: label, child: tile),
    );
  }
}

class _EnvironmentCard extends StatelessWidget {
  const _EnvironmentCard({required this.expanded});
  final bool expanded;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(expanded ? 14 : 10),
    child: Tooltip(
      message: context.l10n.text(AppString.environmentDescription),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(expanded ? 12 : 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .07),
          borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
          border: Border.all(color: Colors.white.withValues(alpha: .10)),
        ),
        child: expanded
            ? Row(
                children: [
                  const Icon(
                    Icons.science_outlined,
                    size: 18,
                    color: Color(0xffffc34d),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.text(AppString.demoBadge),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          context.l10n.text(AppString.organization),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .62),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : const Icon(
                Icons.science_outlined,
                size: 20,
                color: Color(0xffffc34d),
              ),
      ),
    ),
  );
}

class _CandidateHelpCard extends StatelessWidget {
  const _CandidateHelpCard({required this.expanded});
  final bool expanded;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
    child: expanded
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.help_outline_rounded, color: Colors.white.withValues(alpha: 0.7), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Need help?', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                      Text('Contact support', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          )
        : Icon(Icons.help_outline_rounded, color: Colors.white.withValues(alpha: 0.5), size: 20),
  );
}
