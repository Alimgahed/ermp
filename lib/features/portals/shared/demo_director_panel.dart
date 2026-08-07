import 'package:ermp/core/brand.dart';

import 'package:flutter/material.dart';
import '../../../core/design_system/enterprise_tokens.dart';

class DemoDirectorPanel extends StatelessWidget {
  const DemoDirectorPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: 600,
        decoration: BoxDecoration(
          color: t.surfaceBase,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 40,
              offset: const Offset(0, 10),
            )
          ],
          border: Border.all(color: t.borderSubtle),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: t.surfaceStrong,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                border: Border(bottom: BorderSide(color: t.borderSubtle)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Brand.teal.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.movie_creation, color: Brand.teal),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Demo Director Mode',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: t.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Hidden controls for presenting the enterprise demo.',
                          style: TextStyle(color: t.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildAction(context, Icons.group_add, 'Generate Candidates', Colors.blue),
                  _buildAction(context, Icons.auto_awesome, 'Run AI Analysis', Colors.purple),
                  _buildAction(context, Icons.check_circle, 'Auto Approve', Colors.green),
                  _buildAction(context, Icons.public, 'Publish Job', Colors.orange),
                  _buildAction(context, Icons.video_call, 'Create Teams Meeting', Colors.indigo),
                  _buildAction(context, Icons.notifications_active, 'Send Notifications', Colors.teal),
                  _buildAction(context, Icons.request_quote, 'Generate Offer', Colors.red),
                  _buildAction(context, Icons.fast_forward, 'Advance Workflow', Colors.black87),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: t.surfaceSubtle,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                border: Border(top: BorderSide(color: t.borderSubtle)),
              ),
              child: Center(
                child: Text(
                  'These actions instantly mutate the global DemoStore state without UI delays.',
                  style: TextStyle(color: t.textTertiary, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAction(BuildContext context, IconData icon, String label, Color color) {
    final t = context.tokens;
    return InkWell(
      onTap: () {
        // Mock action execution
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Executed: $label'), duration: const Duration(seconds: 1)),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: t.borderSubtle),
          borderRadius: BorderRadius.circular(8),
          color: t.canvas,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: t.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
