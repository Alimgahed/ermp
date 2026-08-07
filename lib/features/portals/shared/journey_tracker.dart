import 'package:flutter/material.dart';

import '../../../core/design_system/enterprise_tokens.dart';

class JourneyTracker extends StatelessWidget {
  const JourneyTracker({
    super.key,
    required this.stages,
    required this.currentStageIndex,
    required this.entityName,
    this.currentOwner,
    this.currentSla,
    this.nextAction,
    this.businessStatus,
    this.isOverdue = false,
  });

  final List<String> stages;
  final int currentStageIndex;
  final String entityName;
  final String? currentOwner;
  final String? currentSla;
  final String? nextAction;
  final String? businessStatus;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<EnterpriseTokens>()!;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: t.surfaceBase,
        border: Border(bottom: BorderSide(color: t.borderSubtle)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Journey: $entityName',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Row(
            children: List.generate(stages.length, (index) {
              final isCompleted = index < currentStageIndex;
              final isCurrent = index == currentStageIndex;
              
              Color color = t.borderStrong;
              if (isCompleted) color = t.success;
              if (isCurrent) color = t.info;

              return Expanded(
                child: Row(
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCompleted ? t.success : (isCurrent ? t.info : Colors.transparent),
                            border: Border.all(color: color, width: 2),
                          ),
                          child: isCompleted
                              ? const Icon(Icons.check, size: 14, color: Colors.white)
                              : (isCurrent
                                  ? const Icon(Icons.circle, size: 10, color: Colors.white)
                                  : null),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          stages[index],
                          style: TextStyle(
                            fontSize: 10,
                            color: isCurrent ? t.textPrimary : t.textSecondary,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                    if (index < stages.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: isCompleted ? t.success : t.borderSubtle,
                          margin: const EdgeInsets.only(bottom: 24, left: 8, right: 8),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
          if (currentOwner != null || currentSla != null || nextAction != null || businessStatus != null) ...[
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (currentOwner != null) _MetaItem(label: 'Owner', value: currentOwner!),
                if (businessStatus != null) _MetaItem(label: 'Status', value: businessStatus!),
                if (currentSla != null) _MetaItem(label: 'SLA', value: currentSla!, color: isOverdue ? t.danger : t.success),
                if (nextAction != null) _MetaItem(label: 'Next Action', value: nextAction!),
              ],
            ),
          ]
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<EnterpriseTokens>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: t.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color ?? t.textPrimary)),
      ],
    );
  }
}
