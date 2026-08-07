import 'package:ermp/core/brand.dart';

import 'package:flutter/material.dart';
import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';
import '../../../models/domain.dart';
import '../../../store/demo_store.dart';
import '../../shell/shell_navigation.dart';

class NotificationHubDialog extends StatefulWidget {
  const NotificationHubDialog({super.key, required this.store, this.onNavigate});
  final DemoStore store;
  final ValueChanged<String>? onNavigate;

  @override
  State<NotificationHubDialog> createState() => _NotificationHubDialogState();
}

class _NotificationHubDialogState extends State<NotificationHubDialog> {
  @override
  void initState() {
    super.initState();
    // Mark as read after a short delay so UI can render the new state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.store.markAllNotificationsRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final notifications = widget.store.notifications;

    return Dialog(
      backgroundColor: t.surfaceBase,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      alignment: Alignment.topRight,
      insetPadding: const EdgeInsets.only(top: 80, right: 24, bottom: 24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 450, maxHeight: 800),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: t.surfaceSubtle,
                border: Border(bottom: BorderSide(color: t.borderSubtle)),
              ),
              child: Row(
                children: [
                  Icon(Icons.notifications_active, color: Brand.teal),
                  const SizedBox(width: 12),
                  Text(
                    tx(context, 'Notification Hub', 'مركز الإشعارات'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: t.textPrimary),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: notifications.isEmpty
                  ? Center(
                      child: Text(
                        tx(context, 'You are all caught up!', 'ليس لديك إشعارات جديدة!'),
                        style: TextStyle(color: t.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: notifications.length,
                      separatorBuilder: (context, index) => const Divider(height: 32),
                      itemBuilder: (context, index) {
                        return _buildNotificationCard(context, notifications[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, NotificationItem item) {
    final t = context.tokens;
    IconData icon;
    Color color;

    switch (item.type) {
      case NotificationType.hiringRequest:
        icon = Icons.assignment;
        color = Colors.blue;
        break;
      case NotificationType.candidate:
      case NotificationType.interview:
        icon = Icons.person;
        color = Colors.green;
        break;
      case NotificationType.offer:
        icon = Icons.handshake;
        color = Colors.purple;
        break;
      case NotificationType.systemEvent:
      case NotificationType.reminder:
        icon = Icons.bolt;
        color = t.warning;
        break;
    }

    return InkWell(
      onTap: () {
        if (item.type == NotificationType.hiringRequest) {
          if (widget.onNavigate != null) {
            widget.onNavigate!('inbox');
          } else {
            Navigator.of(context).pop(); // Close dialog
            // Then navigate using Shell notification
            ShellNavigateNotification('inbox').dispatch(context);
          }
        } else {
          Navigator.of(context).pop();
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: color.withValues(alpha: 0.1),
                  child: Icon(icon, size: 16, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                Text(
                  _formatTime(item.time),
                  style: TextStyle(color: t.textTertiary, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.surfaceSubtle,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: t.borderSubtle),
              ),
              child: Text(
                item.body,
                style: TextStyle(fontSize: 13, color: t.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }
}
