import 'package:flutter/material.dart';

import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization/enterprise_localizations.dart';
import '../../models/domain.dart';
import '../../domain/query/enterprise_query.dart';
import '../../store/demo_store.dart';

class EnterpriseTopBar extends StatelessWidget {
  const EnterpriseTopBar({
    super.key,
    required this.store,
    required this.page,
    required this.onOpenNavigation,
    required this.onOpenNotifications,
    required this.onOpenSearch,
    required this.showNavigationButton,
  });

  final DemoStore store;
  final String page;
  final VoidCallback onOpenNavigation;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenSearch;
  final bool showNavigationButton;

  @override
  Widget build(BuildContext context) {
    final unread = store.unreadNotificationsCount;
    return Material(
      color: context.tokens.surfaceBase,
      child: Container(
        height: 72,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 12, 0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: context.tokens.borderSubtle),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 760;
            final medium = constraints.maxWidth < 1040;
            return Row(
              children: [
                if (showNavigationButton) ...[
                  IconButton(
                    tooltip: context.l10n.text(AppString.openNavigation),
                    onPressed: onOpenNavigation,
                    icon: const Icon(Icons.menu_open_rounded),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: _WorkspaceContext(
                    store: store,
                    page: page,
                    compact: compact,
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!medium)
                        SizedBox(
                          width: 400,
                          child: _SearchButton(onPressed: onOpenSearch),
                        )
                      else
                        IconButton(
                          tooltip: context.l10n.text(AppString.openSearch),
                          onPressed: onOpenSearch,
                          icon: const Icon(Icons.search_rounded),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Calendar',
                  onPressed: () {},
                  icon: const Icon(Icons.calendar_today_outlined, size: 20, color: Color(0xff455964)),
                ),
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible: unread > 0,
                  label: Text(unread.toString()),
                  backgroundColor: const Color(0xffF59E0B),
                  child: IconButton(
                    tooltip: context.l10n.text(AppString.notificationHub),
                    onPressed: onOpenNotifications,
                    icon: const Icon(Icons.notifications_none_rounded, size: 22, color: Color(0xff455964)),
                  ),
                ),
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible: true,
                  label: const Text('3'),
                  backgroundColor: const Color(0xffF59E0B),
                  child: IconButton(
                    tooltip: 'Messages',
                    onPressed: () {},
                    icon: const Icon(Icons.mail_outline_rounded, size: 22, color: Color(0xff455964)),
                  ),
                ),
                const SizedBox(width: 24),
                Container(width: 1, height: 32, color: context.tokens.borderSubtle),
                const SizedBox(width: 24),
                Image.asset('assets/branding/cchf_57357_logo.jpeg', height: 36),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WorkspaceContext extends StatelessWidget {
  const _WorkspaceContext({
    required this.store,
    required this.page,
    required this.compact,
  });
  final DemoStore store;
  final String page;
  final bool compact;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label:
        '${context.l10n.roleName(store.role)}, ${context.l10n.navLabel(page)}',
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact)
          Text(
            '${context.l10n.text(AppString.organization)}  /  ${context.l10n.roleName(store.role)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.tokens.textTertiary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        Text(
          context.l10n.navLabel(page),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.tokens.textPrimary,
            fontSize: compact ? 15 : 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.text(AppString.openSearch),
    child: InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(EnterpriseRadius.control),
      child: Container(
        height: 40,
        padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 8, 0),
        decoration: BoxDecoration(
          color: context.tokens.surfaceSubtle,
          borderRadius: BorderRadius.circular(EnterpriseRadius.control),
          border: Border.all(color: context.tokens.borderSubtle),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search_rounded,
              size: 19,
              color: context.tokens.textTertiary,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                context.l10n.text(AppString.globalSearch),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.tokens.textTertiary,
                  fontSize: 12,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: context.tokens.surfaceBase,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: context.tokens.borderSubtle),
              ),
              child: Text(
                '⌘K',
                style: TextStyle(
                  color: context.tokens.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LanguageControl extends StatelessWidget {
  const _LanguageControl({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: context.l10n.switchLanguageAction,
    excludeSemantics: true,
    child: Tooltip(
      message: context.l10n.switchLanguageAction,
      child: TextButton(
        onPressed: store.toggleLanguage,
        style: TextButton.styleFrom(
          foregroundColor: context.tokens.textSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(48, 40),
        ),
        child: Text(
          store.isArabic ? 'EN' : 'ع',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    ),
  );
}

class RoleMenu extends StatelessWidget {
  const RoleMenu({super.key, required this.store, this.compact = false});
  final DemoStore store;
  final bool compact;

  @override
  Widget build(BuildContext context) => PopupMenuButton<AppRole>(
    onSelected: store.switchRole,
    tooltip: context.l10n.text(AppString.switchRole),
    itemBuilder: (context) => AppRole.values
        .map(
          (role) => PopupMenuItem(
            value: role,
            child: Row(
              children: [
                Icon(_roleIcon(role), size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(context.l10n.roleName(role))),
                if (role == store.role)
                  const Icon(Icons.check_rounded, size: 18),
              ],
            ),
          ),
        )
        .toList(growable: false),
    child: Container(
      height: 40,
      padding: EdgeInsets.symmetric(horizontal: compact ? 9 : 11),
      decoration: BoxDecoration(
        color: context.tokens.surfaceSubtle,
        borderRadius: BorderRadius.circular(EnterpriseRadius.control),
        border: Border.all(color: context.tokens.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_roleIcon(store.role), size: 18),
          if (!compact) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 126),
              child: Text(
                context.l10n.roleName(store.role),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const SizedBox(width: 2),
          const Icon(Icons.expand_more_rounded, size: 17),
        ],
      ),
    ),
  );
}

class _AccountMenu extends StatelessWidget {
  const _AccountMenu({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: context.l10n.text(AppString.account),
    icon: const CircleAvatar(
      radius: 16,
      backgroundColor: Color(0xffd9f1fa),
      child: Icon(Icons.person_outline, size: 18, color: Color(0xff006f99)),
    ),
    onSelected: (value) {
      switch (value) {
        case 'language':
          store.toggleLanguage();
        case 'light':
          store.setTheme(ThemeMode.light);
        case 'dark':
          store.setTheme(ThemeMode.dark);
        case 'system':
          store.setTheme(ThemeMode.system);
        case 'reset':
          store.resetScenario();
        case 'signout':
          store.signOut();
      }
    },
    itemBuilder: (context) => [
      PopupMenuItem(
        enabled: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.roleName(store.role),
              style: TextStyle(
                color: context.tokens.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              context.l10n.text(AppString.demoEnvironment),
              style: TextStyle(
                color: context.tokens.textTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'language',
        child: _MenuRow(
          Icons.language_rounded,
          store.isArabic ? 'English' : 'العربية',
        ),
      ),
      PopupMenuItem(
        value: 'light',
        child: _MenuRow(
          Icons.light_mode_outlined,
          context.l10n.text(AppString.lightTheme),
        ),
      ),
      PopupMenuItem(
        value: 'dark',
        child: _MenuRow(
          Icons.dark_mode_outlined,
          context.l10n.text(AppString.darkTheme),
        ),
      ),
      PopupMenuItem(
        value: 'system',
        child: _MenuRow(
          Icons.brightness_auto_outlined,
          context.l10n.text(AppString.systemTheme),
        ),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'reset',
        child: _MenuRow(
          Icons.restart_alt_rounded,
          context.l10n.text(AppString.resetDemo),
        ),
      ),
      PopupMenuItem(
        value: 'signout',
        child: _MenuRow(
          Icons.logout_rounded,
          context.l10n.text(AppString.signOut),
        ),
      ),
    ],
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [Icon(icon, size: 18), const SizedBox(width: 10), Text(label)],
  );
}

IconData _roleIcon(AppRole role) => switch (role) {
  AppRole.hr => Icons.medical_services_outlined,
  AppRole.manager => Icons.badge_outlined,
  AppRole.candidate => Icons.person_outline,
  AppRole.executive => Icons.insights_outlined,
};

class GlobalSearchDialog extends StatefulWidget {
  const GlobalSearchDialog({super.key, required this.store});
  final DemoStore store;

  @override
  State<GlobalSearchDialog> createState() => _GlobalSearchDialogState();
}

class _GlobalSearchDialogState extends State<GlobalSearchDialog> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = controller.text.trim().toLowerCase();
    final results = widget.store.searchRecords(query);
    return Dialog(
      alignment: const Alignment(0, -.58),
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 620),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: context.l10n.text(AppString.globalSearch),
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: context.tokens.borderSubtle),
            Flexible(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  ...results.map(
                    (item) => ListTile(
                      leading: Icon(
                        item.ref.type == EntityType.requisition
                            ? Icons.assignment_outlined
                            : Icons.person_outline,
                      ),
                      title: Text(item.title),
                      subtitle: Text(item.subtitle),
                      trailing: const Icon(Icons.open_in_new_rounded, size: 17),
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
