import 'package:flutter/material.dart';
import '../../../core/design_system/enterprise_tokens.dart';
import '../../../models/domain.dart';
import '../../../store/demo_store.dart';
import 'requisition_workspace.dart';

class RecruiterReviewScreen extends StatefulWidget {
  const RecruiterReviewScreen({super.key, required this.store, required this.requestId});
  final DemoStore store;
  final String requestId;

  @override
  State<RecruiterReviewScreen> createState() => _RecruitmentReviewState();
}

class _RecruitmentReviewState extends State<RecruiterReviewScreen> {
  final _commentController = TextEditingController();

  HiringRequest get _request => widget.store.hiringRequests.firstWhere((r) => r.id == widget.requestId);

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _assignToMe() {
    widget.store.assignRecruiter(_request.id, 'Current Recruiter');
  }

  void _approveAndContinue() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => RequisitionWorkspace(
        store: widget.store,
        initialRequest: _request,
      ),
    ));
  }

  void _returnToManager() {
    showDialog<void>(
      context: context,
      builder: (context) {
        final reasonCtrl = TextEditingController();
        final changesCtrl = TextEditingController();
        return AlertDialog(
          title: const Text('Return for Revision'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(labelText: 'Reason for return'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: changesCtrl,
                decoration: const InputDecoration(labelText: 'Requested Changes'),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                widget.store.returnHiringRequest(_request.id, reasonCtrl.text, changesCtrl.text);
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // close screen
              },
              child: const Text('Return'),
            ),
          ],
        );
      },
    );
  }

  void _closeRequest() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Request'),
        content: const Text('Are you sure you want to close this request without publishing?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              widget.store.closeRequest(_request.id);
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // close screen
            },
            child: const Text('Close Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final req = _request;
        final isAssignedToMe = req.assignedRecruiterId == 'Current Recruiter';
        
        return Scaffold(
          appBar: AppBar(
            title: Text('Review: ${req.title}'),
            actions: [
              if (!isAssignedToMe)
                FilledButton.icon(
                  onPressed: _assignToMe,
                  icon: const Icon(Icons.person_add),
                  label: const Text('Assign to Me'),
                ),
              if (isAssignedToMe && req.stage == RequestStage.recruiterReview) ...[
                OutlinedButton(onPressed: _closeRequest, child: const Text('Close Request')),
                const SizedBox(width: 8),
                OutlinedButton(onPressed: _returnToManager, child: const Text('Return for Revision')),
                const SizedBox(width: 8),
                FilledButton(onPressed: _approveAndContinue, child: const Text('Approve & Continue')),
              ],
              const SizedBox(width: 16),
            ],
          ),
          body: Row(
            children: [
              Expanded(
                flex: 2,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text('Business Information', style: Theme.of(context).textTheme.titleLarge),
                    const Divider(),
                    ListTile(title: const Text('Department'), subtitle: Text(req.department)),
                    ListTile(title: const Text('Budget'), subtitle: Text(req.budget)),
                    ListTile(title: const Text('Priority'), subtitle: Text(req.priority.label)),
                    const SizedBox(height: 24),
                    Text('Timeline', style: Theme.of(context).textTheme.titleLarge),
                    const Divider(),
                    ...req.timeline.map((event) => ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(event.action),
                          subtitle: Text('${event.actor} • ${event.time.toString()}'),
                        )),
                  ],
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                flex: 1,
                child: Container(
                  color: context.tokens.surfaceSubtle,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('Conversation', style: Theme.of(context).textTheme.titleMedium),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: req.comments.length,
                          itemBuilder: (context, i) {
                            final comment = req.comments[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(comment.author, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(comment.message),
                                    const SizedBox(height: 4),
                                    Text(comment.timestamp.toString(), style: TextStyle(fontSize: 10, color: context.tokens.textSecondary)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
