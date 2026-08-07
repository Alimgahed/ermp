import 'package:ermp/core/brand.dart';

import 'package:flutter/material.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';
// To reuse _ManagerScorecardDialog etc. if needed
import 'shared/outlook_calendar.dart';

class MyInterviewsWorkspace extends StatefulWidget {
  const MyInterviewsWorkspace({super.key, required this.store});
  final DemoStore store;

  @override
  State<MyInterviewsWorkspace> createState() => _MyInterviewsWorkspaceState();
}

class _MyInterviewsWorkspaceState extends State<MyInterviewsWorkspace> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Candidate> get _assignedInterviews {
    final query = _query.trim().toLowerCase();
    return widget.store.candidates.where((candidate) {
      if (candidate.stage != ApplicationStage.interview) return false;
      if (query.isEmpty) return true;
      return candidate.name.toLowerCase().contains(query) ||
             candidate.department.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  Future<void> _openScorecard(Candidate candidate) async {
    // Assuming ManagerScorecardDialog is public or we duplicate it, let's just show a snackbar for now.
    // In a real scenario we would extract the scorecard into a shared component.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tx(
            context,
            'Opening Scorecard for ${candidate.name} · DEMO',
            'فتح بطاقة تقييم ${candidate.name} · تجريبي',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final interviews = _assignedInterviews;

    return Material(
      color: context.tokens.canvas,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              eyebrow: tx(
                context,
                'Interviewer Portal',
                'بوابة المقابِل',
              ),
              contextLabel: tx(
                context,
                'My Interviews',
                'مقابلاتي',
              ),
              title: tx(context, 'Assigned Interviews', 'المقابلات المعينة'),
              subtitle: tx(
                context,
                'Review candidate profiles and submit your interview scorecards.',
                'راجع ملفات المرشحين وقدم بطاقات تقييم المقابلة.',
              ),
              trailing: const DemoBadge(),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, box) {
                final calendar = const SizedBox(
                  height: 600,
                  child: OutlookCalendar(),
                );
                
                final list = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        isDense: true,
                        prefixIcon: const Icon(Icons.search, size: 20),
                        hintText: tx(
                          context,
                          'Search assigned candidates...',
                          'ابحث في المرشحين المعينين...',
                        ),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (interviews.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text('No interviews found.'),
                        ),
                      )
                    else
                      ...interviews.map((c) => _buildInterviewCard(c)),
                  ],
                );

                if (box.maxWidth > 800) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: calendar),
                      const SizedBox(width: 24),
                      Expanded(flex: 2, child: list),
                    ],
                  );
                }

                return Column(
                  children: [
                    calendar,
                    const SizedBox(height: 24),
                    list,
                  ],
                );
              },
            ),
          ],
        )));
    
  }

  Widget _buildInterviewCard(Candidate candidate) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: context.tokens.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  candidate.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                if (!candidate.confirmed)
                  const Chip(
                    label: Text('Awaiting Confirmation', style: TextStyle(fontSize: 10)),
                    backgroundColor: Colors.orange,
                  )
                else
                  const Chip(
                    label: Text('Confirmed', style: TextStyle(fontSize: 10)),
                    backgroundColor: Colors.green,
                  )
              ],
            ),
            const SizedBox(height: 8),
            Text('${candidate.department} • Scheduled for Today'),
            const SizedBox(height: 16),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.description, size: 16),
                  label: Text(tx(context, 'View CV', 'عرض السيرة الذاتية')),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => _openScorecard(candidate),
                  icon: const Icon(Icons.star, size: 16),
                  label: Text(tx(context, 'Scorecard', 'بطاقة التقييم')),
                  style: FilledButton.styleFrom(
                    backgroundColor: Brand.teal,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
