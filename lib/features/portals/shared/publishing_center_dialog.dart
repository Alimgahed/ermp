import 'package:flutter/material.dart';

import '../../../core/demo/simulation_engine.dart';
import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';
import '../../../models/domain.dart';
import '../../../store/demo_store.dart';

class PublishingCenterDialog extends StatefulWidget {
  const PublishingCenterDialog({super.key, required this.store, required this.requisition});
  final DemoStore store;
  final Requisition requisition;

  @override
  State<PublishingCenterDialog> createState() => _PublishingCenterDialogState();
}

class _PublishingCenterDialogState extends State<PublishingCenterDialog> {
  bool _isPublishing = false;
  final Set<String> _selectedChannels = {'linkedin', 'internal'};

  void _publish() async {
    setState(() => _isPublishing = true);

    await SimulationEngine.simulateIntegration(
      integrationName: 'LinkedIn API',
      action: 'Publishing Job Post',
      computation: () {
        widget.store.approveAndPublish(widget.requisition);
      },
    );

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tx(context, 'Successfully published to ${_selectedChannels.length} channels.', 'تم النشر بنجاح على ${_selectedChannels.length} قنوات.')),
          backgroundColor: Theme.of(context).extension<EnterpriseTokens>()!.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<EnterpriseTokens>()!;
    
    return Dialog(
      backgroundColor: t.surfaceBase,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        height: 500,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tx(context, 'Publishing Center', 'مركز النشر'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.requisition.title} (${widget.requisition.id})',
              style: TextStyle(fontSize: 16, color: t.textSecondary),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _isPublishing
                  ? _buildLoadingState(context, t)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx(context, 'Select Channels:', 'اختر القنوات:'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        _buildChannelToggle(t, 'linkedin', 'LinkedIn', Icons.work),
                        _buildChannelToggle(t, 'internal', 'Internal Portal', Icons.account_balance),
                        _buildChannelToggle(t, 'indeed', 'Indeed', Icons.search),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(tx(context, 'Cancel', 'إلغاء')),
                            ),
                            const SizedBox(width: 16),
                            FilledButton.icon(
                              onPressed: _selectedChannels.isEmpty ? null : _publish,
                              icon: const Icon(Icons.publish),
                              label: Text(tx(context, 'Publish Now', 'نشر الآن')),
                              style: FilledButton.styleFrom(
                                backgroundColor: t.info,
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChannelToggle(EnterpriseTokens t, String id, String name, IconData icon) {
    final isSelected = _selectedChannels.contains(id);
    return CheckboxListTile(
      value: isSelected,
      onChanged: (val) {
        setState(() {
          if (val == true) {
            _selectedChannels.add(id);
          } else {
            _selectedChannels.remove(id);
          }
        });
      },
      title: Row(
        children: [
          Icon(icon, size: 20, color: t.textSecondary),
          const SizedBox(width: 12),
          Text(name, style: TextStyle(color: t.textPrimary)),
        ],
      ),
      activeColor: t.info,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _buildLoadingState(BuildContext context, EnterpriseTokens t) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: t.info),
          const SizedBox(height: 24),
          Text(
            tx(context, 'Publishing Job Post...', 'جاري نشر الوظيفة...'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            tx(context, 'Connecting to LinkedIn API...', 'جاري الاتصال بـ LinkedIn API...'),
            style: TextStyle(fontSize: 14, color: t.textSecondary),
          ),
        ],
      ),
    );
  }
}
