import 'package:ermp/core/brand.dart';

import 'package:flutter/material.dart';
import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';
import '../../../store/demo_store.dart';

class GlobalActivityTimeline extends StatelessWidget {
  const GlobalActivityTimeline({super.key, required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final activities = store.activityTimeline;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: t.surfaceBase,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tx(
              context,
              'Global Activity Feed',
              'سجل النشاطات العام',
            ),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: t.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          if (activities.isEmpty)
            Center(
              child: Text(
                tx(context, 'No activities recorded.', 'لم يتم تسجيل نشاطات.'),
                style: TextStyle(color: t.textSecondary),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activities.length,
              itemBuilder: (context, index) {
                final activity = activities[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          CircleAvatar(
                            radius: 6,
                            backgroundColor: Brand.teal,
                          ),
                          if (index != activities.length - 1)
                            Container(
                              width: 2,
                              height: 40,
                              color: t.borderSubtle,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                            ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    activity.action,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: t.textPrimary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Text(
                                  _formatTime(activity.time),
                                  style: TextStyle(
                                    color: t.textTertiary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${activity.entity} · ${activity.actor}',
                              style: TextStyle(
                                color: t.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
