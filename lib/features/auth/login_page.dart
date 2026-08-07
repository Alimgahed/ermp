import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization/enterprise_localizations.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key, required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, constraints) {
        final split = constraints.maxWidth >= 980;
        return Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: context.tokens.canvas)),
            if (split)
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                width: constraints.maxWidth * .48,
                child: const _MissionPanel(),
              ),
            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: constraints.maxWidth < 600 ? 20 : 40,
                  vertical: 28,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 56,
                  ),
                  child: Row(
                    children: [
                      if (split) const Expanded(child: SizedBox()),
                      Expanded(
                        child: Align(
                          alignment: Alignment.center,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: _AccessPanel(
                              store: store,
                              showCompactBrand: !split,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _MissionPanel extends StatelessWidget {
  const _MissionPanel();

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xff0d1741), Color(0xff082d50), Color(0xff006b88)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Stack(
      children: [
        PositionedDirectional(
          end: -100,
          bottom: -130,
          child: Container(
            width: 440,
            height: 440,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .08)),
            ),
          ),
        ),
        PositionedDirectional(
          end: -20,
          bottom: -50,
          child: Container(
            width: 270,
            height: 270,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Brand.gold.withValues(alpha: .07),
            ),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(64, 40, 56, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const BrandLogo(size: 62, showBorder: false),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.text(AppString.productName),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        context.l10n.text(AppString.organization),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .66),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 72),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Brand.gold.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Brand.gold.withValues(alpha: .35)),
                ),
                child: Text(
                  context.l10n.text(AppString.demoBadge),
                  style: const TextStyle(
                    color: Color(0xffffd36e),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .6,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                context.l10n.text(AppString.missionHeadline),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: Colors.white,
                  fontSize: 39,
                  height: context.l10n.isArabic ? 1.42 : 1.16,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                context.l10n.text(AppString.missionDescription),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .72),
                  fontSize: 16,
                  height: 1.65,
                ),
              ),
              const SizedBox(height: 34),
              const _MissionPoint(
                icon: Icons.health_and_safety_outlined,
                label: AppString.missionHealthcare,
              ),
              const SizedBox(height: 14),
              const _MissionPoint(
                icon: Icons.account_tree_outlined,
                label: AppString.missionGovernance,
              ),
              const SizedBox(height: 14),
              const _MissionPoint(
                icon: Icons.insights_outlined,
                label: AppString.missionIntelligence,
              ),
              const SizedBox(height: 44),
              Text(
                context.l10n.text(AppString.privacyNotice),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .55),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MissionPoint extends StatelessWidget {
  const _MissionPoint({required this.icon, required this.label});
  final IconData icon;
  final AppString label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, color: const Color(0xff70d4ee), size: 18),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          context.l10n.text(label),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

class _AccessPanel extends StatelessWidget {
  const _AccessPanel({required this.store, required this.showCompactBrand});
  final DemoStore store;
  final bool showCompactBrand;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (showCompactBrand) ...[
              const BrandLogo(size: 50, showBorder: false),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.text(AppString.productName),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ] else
              const Spacer(),
            OutlinedButton.icon(
              onPressed: store.toggleLanguage,
              icon: const Icon(Icons.language_rounded, size: 17),
              label: Text(store.isArabic ? 'English' : 'العربية'),
            ),
          ],
        ),
        const SizedBox(height: 46),
        Text(
          context.l10n.text(AppString.secureAccess).toUpperCase(),
          style: TextStyle(
            color: Brand.teal,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: context.l10n.isArabic ? 0 : 1,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          context.l10n.text(AppString.enterDemo),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 9),
        Text(
          context.l10n.text(AppString.chooseRole),
          style: TextStyle(color: context.tokens.textSecondary, height: 1.55),
        ),
        const SizedBox(height: 28),
        for (final role in AppRole.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _RoleOption(role: role, onTap: () => store.signIn(role)),
          ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: context.tokens.surfaceSubtle,
            borderRadius: BorderRadius.circular(EnterpriseRadius.control),
            border: Border.all(color: context.tokens.borderSubtle),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.science_outlined,
                color: context.tokens.warning,
                size: 18,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  context.l10n.text(AppString.environmentDescription),
                  style: TextStyle(
                    color: context.tokens.textSecondary,
                    fontSize: 11,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RoleOption extends StatefulWidget {
  const _RoleOption({required this.role, required this.onTap});
  final AppRole role;
  final VoidCallback onTap;

  @override
  State<_RoleOption> createState() => _RoleOptionState();
}

class _RoleOptionState extends State<_RoleOption> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => hovered = true),
    onExit: (_) => setState(() => hovered = false),
    child: Semantics(
      button: true,
      label: context.l10n.roleName(widget.role),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : EnterpriseMotion.fast,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: hovered
                ? Theme.of(context).colorScheme.primaryContainer
                : context.tokens.surfaceBase,
            borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
            border: Border.all(
              color: hovered
                  ? Theme.of(context).colorScheme.primary
                  : context.tokens.borderSubtle,
            ),
            boxShadow: hovered
                ? const [
                    BoxShadow(
                      color: Color(0x12007fac),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _roleIcon(widget.role),
                  color: Theme.of(context).colorScheme.primary,
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.roleName(widget.role),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.l10n.roleDescription(widget.role),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.tokens.textSecondary,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_back_rounded
                    : Icons.arrow_forward_rounded,
                size: 19,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

IconData _roleIcon(AppRole role) => switch (role) {
  AppRole.hr => Icons.medical_services_outlined,
  AppRole.manager => Icons.badge_outlined,
  AppRole.candidate => Icons.person_outline,
  AppRole.executive => Icons.insights_outlined,
};
