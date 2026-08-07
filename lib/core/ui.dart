// Complex nullable header/action slots are intentionally kept explicit for
// readability across the shared enterprise component library.
// ignore_for_file: use_null_aware_elements

import 'package:flutter/material.dart';

import '../models/domain.dart';
import 'brand.dart';
import 'design_system/enterprise_tokens.dart';
import 'localization.dart';
import 'localization/enterprise_localizations.dart';

class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.text(AppString.demoBadge),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.tokens.warning.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.tokens.warning.withValues(alpha: .28),
        ),
      ),
      child: Text(
        'DEMO / MOCK',
        style: TextStyle(
          color: context.tokens.warning,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.eyebrow,
    this.contextLabel,
  });
  final String title, subtitle;
  final Widget? trailing;
  final String? eyebrow;
  final String? contextLabel;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (contextLabel != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
              contextLabel!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 620;
            final heading = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  Text(
                    context.l10n.isArabic ? eyebrow! : eyebrow!.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: context.l10n.isArabic ? 0 : .9,
                      fontWeight: FontWeight.w700,
                      color: context.tokens.info,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.tokens.textSecondary,
                  ),
                ),
              ],
            );
            if (compact && trailing != null) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [heading, const SizedBox(height: 14), trailing!],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: heading),
                if (trailing != null) ...[const SizedBox(width: 16), trailing!],
              ],
            );
          },
        ),
      ],
    ),
  );
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.action,
    this.subtitle,
  });
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          subtitle!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
              if (action != null) action!,
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    ),
  );
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.label, this.color, {super.key});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final text = enterpriseTx(context, label);
    final semanticColor = _themeStatusColor(context, color);
    final icon = color == Brand.danger
        ? Icons.error_outline
        : color == Brand.warning || color == Brand.gold
        ? Icons.warning_amber_outlined
        : color == Brand.success
        ? Icons.check_circle_outline
        : Icons.info_outline;
    return Semantics(
      label: '${context.l10n.text(AppString.status)}: $text',
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 5, 10, 5),
        decoration: BoxDecoration(
          color: semanticColor.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: semanticColor.withValues(alpha: .26)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: semanticColor, size: 13),
            const SizedBox(width: 5),
            Text(
              text,
              style: TextStyle(
                color: semanticColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.delta,
  });
  final String label, value;
  final IconData icon;
  final Color color;
  final String? delta;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 210,
    child: TweenAnimationBuilder<double>(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : EnterpriseMotion.standard,
      tween: Tween(begin: .96, end: 1),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 18),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(label),
              if (delta != null)
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Text(
                    delta!,
                    style: TextStyle(
                      fontSize: 11,
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class EnterpriseToolbar extends StatelessWidget {
  const EnterpriseToolbar({
    super.key,
    required this.child,
    this.label,
    this.trailing,
  });
  final Widget child;
  final String? label;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.tokens.surfaceBase,
      borderRadius: BorderRadius.circular(EnterpriseRadius.panel),
      border: Border.all(color: context.tokens.borderSubtle),
      boxShadow: [
        BoxShadow(
          color: Theme.of(context).shadowColor.withValues(alpha: .05),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (label != null)
          Text(label!, style: const TextStyle(fontWeight: FontWeight.w800)),
        child,
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class CandidateAvatar extends StatelessWidget {
  const CandidateAvatar({super.key, required this.name, this.size = 34});
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\\s+'));
    final initials = parts
        .take(2)
        .map((item) => item.isEmpty ? '' : item[0])
        .join();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [Brand.blue, Brand.teal]),
      ),
      child: Text(
        initials.toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: size * .31,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });
  final String title, message;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: '$title. $message',
    child: Padding(
      padding: const EdgeInsets.all(36),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: context.tokens.info, size: 42),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}

/// A deliberate state surface for the in-memory demo: consumers can use it
/// for permission, error, and loading-adjacent messaging instead of leaving a
/// blank data region. It is also announced by assistive technology.
class StateNotice extends StatelessWidget {
  const StateNotice({
    super.key,
    required this.title,
    required this.message,
    this.tone = StateNoticeTone.info,
    this.action,
  });

  final String title;
  final String message;
  final StateNoticeTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (tone) {
      StateNoticeTone.info => (context.tokens.info, Icons.info_outline),
      StateNoticeTone.warning => (
        context.tokens.warning,
        Icons.warning_amber_outlined,
      ),
      StateNoticeTone.error => (context.tokens.danger, Icons.error_outline),
      StateNoticeTone.permission => (context.tokens.info, Icons.lock_outline),
    };
    return Semantics(
      liveRegion: true,
      label: '$title. $message',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .09),
          border: Border.all(color: color.withValues(alpha: .26)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(message),
                ],
              ),
            ),
            if (action != null) ...[const SizedBox(width: 12), action!],
          ],
        ),
      ),
    );
  }
}

enum StateNoticeTone { info, warning, error, permission }

class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.lines = 4});
  final int lines;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: context.l10n.text(AppString.loading),
    child: ExcludeSemantics(
      child: Column(
        children: List.generate(
          lines,
          (index) => Container(
            height: index == 0 ? 56 : 42,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: context.tokens.surfaceStrong,
              borderRadius: BorderRadius.circular(EnterpriseRadius.control),
            ),
          ),
        ),
      ),
    ),
  );
}

class SlaChip extends StatelessWidget {
  const SlaChip(this.item, {super.key});
  final SlaItem item;
  @override
  Widget build(BuildContext context) {
    final color = switch (item.state) {
      SlaState.healthy => Brand.success,
      SlaState.attention => Brand.warning,
      SlaState.critical || SlaState.overdue => Brand.danger,
    };
    final value = item.remainingHours < 0
        ? '${item.remainingHours.abs()}h overdue'
        : '${item.remainingHours}h remaining';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.timer_outlined, color: color),
      title: Text(item.label),
      trailing: StatusPill(value, color),
    );
  }
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({
    super.key,
    required this.isArabic,
    required this.onPressed,
  });
  final bool isArabic;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    icon: const Icon(Icons.language, size: 18),
    label: Text(isArabic ? 'English' : 'العربية'),
  );
}

Color applicationColor(ApplicationStage value) => switch (value) {
  ApplicationStage.hired => Brand.success,
  ApplicationStage.rejected => Brand.danger,
  ApplicationStage.offer => const Color(0xff7557b6),
  ApplicationStage.interview => Brand.blue,
  ApplicationStage.shortlisted => Brand.teal,
  _ => Brand.warning,
};
Color requisitionColor(RequisitionStage value) => switch (value) {
  RequisitionStage.published => Brand.success,
  RequisitionStage.expired || RequisitionStage.closed => Colors.blueGrey,
  RequisitionStage.draft => Colors.grey,
  _ => Brand.warning,
};
String dateLabel(DateTime value) => '${value.day}/${value.month}/${value.year}';

Color _themeStatusColor(BuildContext context, Color requested) {
  if (requested == Brand.danger) return context.tokens.danger;
  if (requested == Brand.warning || requested == Brand.gold) {
    return context.tokens.warning;
  }
  if (requested == Brand.success) return context.tokens.success;
  if (requested == Brand.teal || requested == Brand.blue) {
    return context.tokens.info;
  }
  return requested;
}
