// ignore_for_file: unused_element, unused_field, unused_local_variable, unused_import, deprecated_member_use, use_build_context_synchronously
import 'package:flutter/material.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';
import 'requisition_builder/recruiter_review_screen.dart';
import 'requisition_builder/requisition_workspace.dart';

class RecruitmentInbox extends StatefulWidget {
  const RecruitmentInbox({super.key, required this.store});
  final DemoStore store;

  @override
  State<RecruitmentInbox> createState() => _RecruitmentInboxState();
}

class _RecruitmentInboxState extends State<RecruitmentInbox> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<HiringRequest> _getFilteredRequests(int index) {
    final all = widget.store.hiringRequests;
    switch (index) {
      case 0: return all.where((r) => r.stage == RequestStage.submitted || r.stage == RequestStage.draft).toList();
      case 1: return all.where((r) => r.stage == RequestStage.recruiterReview || r.stage == RequestStage.recruitmentConfiguration || r.stage == RequestStage.pendingPublish).toList();
      case 2: return all.where((r) => r.stage == RequestStage.returnedForRevision).toList();
      case 3: return all.where((r) => r.stage == RequestStage.published).toList();
      case 4: return all.where((r) => r.stage == RequestStage.closed).toList();
      default: return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          color: context.tokens.surfaceBase,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Recruitment Inbox', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: const [
                  Tab(text: 'New'),
                  Tab(text: 'Waiting Review'),
                  Tab(text: 'Returned'),
                  Tab(text: 'Published'),
                  Tab(text: 'Closed'),
                ],
              ),
            ],
          ),
        ),
        SizedBox(
          height: MediaQuery.of(context).size.height > 600 ? MediaQuery.of(context).size.height - 200 : 400,
          child: ListenableBuilder(
            listenable: widget.store,
            builder: (context, _) {
              return TabBarView(
                controller: _tabController,
                children: List.generate(5, (index) {
                  final requests = _getFilteredRequests(index);
                  if (requests.isEmpty) {
                    return Center(child: Text('No requests found', style: TextStyle(color: context.tokens.textSecondary)));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: requests.length,
                    itemBuilder: (context, i) {
                      final req = requests[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(req.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${req.department} • Priority: ${req.priority.label} • Stage: ${req.stage.label}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => RequisitionWorkspace(store: widget.store, initialRequest: req),
                            ));
                          },
                        ),
                      );
                    },
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }
}
