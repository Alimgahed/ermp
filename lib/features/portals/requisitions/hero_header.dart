// ignore_for_file: unused_element, unused_field, unused_local_variable, unused_import, deprecated_member_use, use_build_context_synchronously
import 'package:flutter/material.dart';

import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';

enum RequisitionKpiType {
  hiringHealth,
  budgetUtilization,
  activeApprovals,
  expiringRequisitions,
}

class RequisitionHeroHeader extends StatelessWidget {
  const RequisitionHeroHeader({
    super.key,
    required this.totalRequisitions,
    required this.expiringCount,
    required this.approvalCount,
    required this.onKpiTapped,
    this.primaryAction,
    this.primaryLabel,
  });

  final int totalRequisitions;
  final int expiringCount;
  final int approvalCount;
  final ValueChanged<RequisitionKpiType> onKpiTapped;
  final VoidCallback? primaryAction;
  final String? primaryLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx(context, 'Workforce planning / Requisitions', 'تخطيط القوى العاملة / طلبات التوظيف'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tx(context, 'Requisition Control Center', 'مركز التحكم في طلبات التوظيف'),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: context.tokens.textPrimary,
                      height: 1.1,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tx(
                      context,
                      'Govern demand, monitor budget utilization, and accelerate publishing readiness.',
                      'أدر الاحتياج وراقب استخدام الميزانية وسرّع من جاهزية النشر.',
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      color: context.tokens.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.sync, size: 14, color: context.tokens.textTertiary),
                      const SizedBox(width: 6),
                      Text(
                        tx(context, 'Synced just now', 'تمت المزامنة للتو'),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.tokens.textTertiary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (primaryAction != null)
              FilledButton.icon(
                onPressed: primaryAction,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(
                  primaryLabel ?? '',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
          ],
        ),
        const SizedBox(height: 32),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 48) / 4;
            final isCompact = constraints.maxWidth < 800;
            if (isCompact) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    SizedBox(
                      width: 260,
                      child: _PremiumKpiCard(
                        type: RequisitionKpiType.hiringHealth,
                        title: tx(context, 'Hiring Health', 'صحة التوظيف'),
                        value: '94%',
                        trend: '+2.4%',
                        isPositive: true,
                        icon: Icons.monitor_heart_outlined,
                        color: context.tokens.success,
                        onTap: () => onKpiTapped(RequisitionKpiType.hiringHealth),
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 260,
                      child: _PremiumKpiCard(
                        type: RequisitionKpiType.budgetUtilization,
                        title: tx(context, 'Budget Utilization', 'استخدام الميزانية'),
                        value: '68%',
                        trend: '-5.1%',
                        isPositive: true,
                        icon: Icons.account_balance_wallet_outlined,
                        color: context.tokens.info,
                        onTap: () => onKpiTapped(RequisitionKpiType.budgetUtilization),
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 260,
                      child: _PremiumKpiCard(
                        type: RequisitionKpiType.activeApprovals,
                        title: tx(context, 'Active Approvals', 'الموافقات النشطة'),
                        value: approvalCount.toString(),
                        trend: 'Pending',
                        isPositive: false,
                        icon: Icons.fact_check_outlined,
                        color: context.tokens.warning,
                        onTap: () => onKpiTapped(RequisitionKpiType.activeApprovals),
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 260,
                      child: _PremiumKpiCard(
                        type: RequisitionKpiType.expiringRequisitions,
                        title: tx(context, 'Expiring Soon', 'تنتهي قريباً'),
                        value: expiringCount.toString(),
                        trend: '+3',
                        isPositive: false,
                        icon: Icons.timer_outlined,
                        color: context.tokens.danger,
                        onTap: () => onKpiTapped(RequisitionKpiType.expiringRequisitions),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Row(
              children: [
                Expanded(
                  child: _PremiumKpiCard(
                    type: RequisitionKpiType.hiringHealth,
                    title: tx(context, 'Hiring Health', 'صحة التوظيف'),
                    value: '94%',
                    trend: '+2.4%',
                    isPositive: true,
                    icon: Icons.monitor_heart_outlined,
                    color: context.tokens.success,
                    onTap: () => onKpiTapped(RequisitionKpiType.hiringHealth),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _PremiumKpiCard(
                    type: RequisitionKpiType.budgetUtilization,
                    title: tx(context, 'Budget Utilization', 'استخدام الميزانية'),
                    value: '68%',
                    trend: '-5.1%',
                    isPositive: true,
                    icon: Icons.account_balance_wallet_outlined,
                    color: context.tokens.info,
                    onTap: () => onKpiTapped(RequisitionKpiType.budgetUtilization),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _PremiumKpiCard(
                    type: RequisitionKpiType.activeApprovals,
                    title: tx(context, 'Active Approvals', 'الموافقات النشطة'),
                    value: approvalCount.toString(),
                    trend: 'Action needed',
                    isPositive: false,
                    icon: Icons.fact_check_outlined,
                    color: context.tokens.warning,
                    onTap: () => onKpiTapped(RequisitionKpiType.activeApprovals),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _PremiumKpiCard(
                    type: RequisitionKpiType.expiringRequisitions,
                    title: tx(context, 'Expiring Soon', 'تنتهي قريباً'),
                    value: expiringCount.toString(),
                    trend: '< 7 days',
                    isPositive: false,
                    icon: Icons.timer_outlined,
                    color: context.tokens.danger,
                    onTap: () => onKpiTapped(RequisitionKpiType.expiringRequisitions),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PremiumKpiCard extends StatefulWidget {
  const _PremiumKpiCard({
    required this.type,
    required this.title,
    required this.value,
    required this.trend,
    required this.isPositive,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final RequisitionKpiType type;
  final String title;
  final String value;
  final String trend;
  final bool isPositive;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_PremiumKpiCard> createState() => _PremiumKpiCardState();
}

class _PremiumKpiCardState extends State<_PremiumKpiCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _hovering ? widget.color.withValues(alpha: 0.5) : Colors.grey.shade200,
              width: 1,
            ),
            boxShadow: [
              if (_hovering)
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                )
              else
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 20),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: widget.isPositive ? context.tokens.success.withValues(alpha: 0.1) : context.tokens.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.isPositive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                          size: 12,
                          color: widget.isPositive ? context.tokens.success : context.tokens.danger,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.trend,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: widget.isPositive ? context.tokens.success : context.tokens.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                child: Text(
                  widget.value,
                  key: ValueKey(widget.value),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: context.tokens.textPrimary,
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
