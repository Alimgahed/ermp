import 'package:flutter/material.dart';

import '../../../core/demo/simulation_engine.dart';
import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';
import '../../../models/domain.dart';
import '../../../store/demo_store.dart';

class ScheduleInterviewDialog extends StatefulWidget {
  const ScheduleInterviewDialog({super.key, required this.store, required this.candidate});
  final DemoStore store;
  final Candidate candidate;

  @override
  State<ScheduleInterviewDialog> createState() => _ScheduleInterviewDialogState();
}

class _ScheduleInterviewDialogState extends State<ScheduleInterviewDialog> {
  bool _isScheduling = false;
  String _interviewType = 'MS Teams (Video)';

  void _schedule() async {
    setState(() => _isScheduling = true);

    await SimulationEngine.simulateIntegration(
      integrationName: 'Microsoft Graph (Teams)',
      action: 'Generating Meeting Link & Invites',
      computation: () {
        widget.store.scheduleInterview(widget.candidate);
      },
    );

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tx(context, 'Interview scheduled and invites sent.', 'تم جدولة المقابلة وإرسال الدعوات.')),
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
        width: 500,
        height: 450,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tx(context, 'Schedule Interview', 'جدولة مقابلة'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.candidate.name} - ${widget.candidate.department}',
              style: TextStyle(fontSize: 16, color: t.textSecondary),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _isScheduling
                  ? _buildLoadingState(context, t)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _interviewType,
                          decoration: InputDecoration(
                            labelText: tx(context, 'Interview Type', 'نوع المقابلة'),
                            prefixIcon: const Icon(Icons.video_call),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'MS Teams (Video)', child: Text('MS Teams (Video)')),
                            DropdownMenuItem(value: 'Onsite', child: Text('Onsite')),
                            DropdownMenuItem(value: 'Phone Screen', child: Text('Phone Screen')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _interviewType = val);
                          },
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          decoration: InputDecoration(
                            labelText: tx(context, 'Select Panel Members', 'اختر أعضاء اللجنة'),
                            hintText: 'e.g. HR Manager, Tech Lead',
                            prefixIcon: const Icon(Icons.group),
                          ),
                        ),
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
                              onPressed: _schedule,
                              icon: const Icon(Icons.calendar_today),
                              label: Text(tx(context, 'Generate Booking Request', 'إنشاء طلب حجز')),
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

  Widget _buildLoadingState(BuildContext context, EnterpriseTokens t) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: t.info),
          const SizedBox(height: 24),
          Text(
            tx(context, 'Creating Teams Meeting...', 'جاري إنشاء اجتماع Teams...'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            tx(context, 'Syncing calendars via MS Graph...', 'مزامنة التقاويم عبر MS Graph...'),
            style: TextStyle(fontSize: 14, color: t.textSecondary),
          ),
        ],
      ),
    );
  }
}
