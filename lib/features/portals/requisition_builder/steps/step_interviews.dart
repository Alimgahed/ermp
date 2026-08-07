import 'package:flutter/material.dart';
import '../../../../core/design_system/enterprise_tokens.dart';
import '../../../../core/localization.dart';
import '../../../../store/requisition_draft_store.dart';
import '../../../../store/demo_store.dart';
import '../../../../domain/models/draft_models.dart';

class StepInterviews extends StatefulWidget {
  const StepInterviews({super.key, required this.draftStore, this.store});
  final RequisitionDraftStore draftStore;
  final DemoStore? store;

  @override
  State<StepInterviews> createState() => _StepInterviewsState();
}

class _StepInterviewsState extends State<StepInterviews> {
  @override
  Widget build(BuildContext context) {
    if (widget.store == null) return const SizedBox.shrink();
    final draft = widget.draftStore.draft;
    final rounds = draft.interviewRounds;

    return _InterviewSplit(
      children: [
        // Left Panel: Timeline Designer
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tx(
                  context,
                  'Interview Workflow Designer',
                  'مصمم مسار المقابلات',
                ),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                tx(
                  context,
                  'Design the interview journey for this position. Candidates will follow this sequence.',
                  'صمم رحلة المقابلات لهذه الوظيفة؛ سيتبع المرشحون هذا التسلسل.',
                ),
              ),
              const SizedBox(height: 32),

              if (rounds.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: context.tokens.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.tokens.borderSubtle),
                  ),
                  child: Center(
                    child: Text(
                      tx(
                        context,
                        'No interview rounds defined. Add a round to start.',
                        'لم تُحدد جولات مقابلة بعد. أضف جولة للبدء.',
                      ),
                      style: TextStyle(color: context.tokens.textSecondary),
                    ),
                  ),
                )
              else
                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: rounds.length,
                  onReorderItem: (oldIndex, newIndex) {
                    widget.draftStore.updateField((d) {
                      final item = d.interviewRounds.removeAt(oldIndex);
                      d.interviewRounds.insert(newIndex, item);
                    });
                  },
                  itemBuilder: (context, index) {
                    return _RoundCard(
                      key: ValueKey(rounds[index].id),
                      index: index,
                      round: rounds[index],
                      draftStore: widget.draftStore,
                      store: widget.store!,
                    );
                  },
                ),

              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () {
                  widget.draftStore.updateField((d) {
                    d.interviewRounds.add(
                      DraftInterviewRound(
                        id: 'RND-${DateTime.now().millisecondsSinceEpoch}',
                        name: tx(
                          context,
                          'Round ${d.interviewRounds.length + 1}',
                          'الجولة ${d.interviewRounds.length + 1}',
                        ),
                      ),
                    );
                  });
                },
                icon: const Icon(Icons.add),
                label: Text(
                  tx(context, 'Add Interview Round', 'إضافة جولة مقابلة'),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 32),

        // Right Panel: Live Summary
        Expanded(
          flex: 1,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: context.tokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.tokens.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx(context, 'Workflow Summary', 'ملخص المسار'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Divider(),
                const SizedBox(height: 16),
                _SummaryRow(
                  tx(context, 'Total Rounds', 'إجمالي الجولات'),
                  '${rounds.length}',
                ),
                _SummaryRow(
                  tx(context, 'Estimated Duration', 'المدة التقديرية'),
                  tx(
                    context,
                    '${rounds.fold<int>(0, (p, e) => p + e.durationMinutes)} mins',
                    '${rounds.fold<int>(0, (p, e) => p + e.durationMinutes)} دقيقة',
                  ),
                ),
                _SummaryRow(
                  tx(context, 'Panel Members', 'أعضاء اللجنة'),
                  tx(
                    context,
                    '${rounds.expand((r) => r.panelMemberIds).toSet().length} users',
                    '${rounds.expand((r) => r.panelMemberIds).toSet().length} مستخدمين',
                  ),
                ),
                _SummaryRow(
                  tx(context, 'Assessments', 'التقييمات'),
                  tx(
                    context,
                    '${rounds.where((r) => r.assessmentRequired).length} required',
                    '${rounds.where((r) => r.assessmentRequired).length} مطلوبة',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: context.tokens.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _RoundCard extends StatelessWidget {
  const _RoundCard({
    required super.key,
    required this.index,
    required this.round,
    required this.draftStore,
    required this.store,
  });

  final int index;
  final DraftInterviewRound round;
  final RequisitionDraftStore draftStore;
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final users = store.masterData.users.values.toList();
    final evalTemplates = store.masterData.evaluationTemplates.values.toList();
    final assessTemplates = store.masterData.assessmentTemplates.values
        .toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: context.tokens.borderSubtle),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: context.tokens.surfaceSubtle,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.drag_indicator, color: context.tokens.textSecondary),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 12,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: round.name,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: tx(context, 'Round Name', 'اسم الجولة'),
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    onChanged: (val) {
                      draftStore.updateField(
                        (d) => d.interviewRounds[index].name = val,
                      );
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  onPressed: () {
                    draftStore.updateField((d) {
                      d.interviewRounds.insert(
                        index + 1,
                        DraftInterviewRound(
                          id: 'RND-${DateTime.now().millisecondsSinceEpoch}',
                          name:
                              '${round.name} '
                              '${tx(context, '(Copy)', '(نسخة)')}',
                          type: round.type,
                          meetingType: round.meetingType,
                          durationMinutes: round.durationMinutes,
                          panelMemberIds: List.from(round.panelMemberIds),
                          evaluationTemplateId: round.evaluationTemplateId,
                          assessmentTemplateId: round.assessmentTemplateId,
                          passingScore: round.passingScore,
                          assessmentRequired: round.assessmentRequired,
                        ),
                      );
                    });
                  },
                  tooltip: tx(context, 'Duplicate Round', 'نسخ الجولة'),
                ),
                IconButton(
                  tooltip: tx(context, 'Delete Round', 'حذف الجولة'),
                  icon: Icon(
                    Icons.delete_outline,
                    color: context.tokens.danger,
                    size: 20,
                  ),
                  onPressed: () {
                    draftStore.updateField(
                      (d) => d.interviewRounds.removeAt(index),
                    );
                  },
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RoundResponsiveFields(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: round.type,
                        decoration: InputDecoration(
                          labelText: tx(context, 'Round Type', 'نوع الجولة'),
                          border: const OutlineInputBorder(),
                        ),
                        items:
                            [
                                  'HR Screening',
                                  'Technical',
                                  'Behavioral',
                                  'Managerial',
                                  'Executive',
                                  'Assessment',
                                  'Medical',
                                  'Custom',
                                ]
                                .map(
                                  (type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(_roundTypeText(context, type)),
                                  ),
                                )
                                .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            draftStore.updateField(
                              (d) => d.interviewRounds[index].type = val,
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: round.meetingType,
                        decoration: InputDecoration(
                          labelText: tx(
                            context,
                            'Meeting Type',
                            'نوع الاجتماع',
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        items:
                            [
                                  'Microsoft Teams',
                                  'Physical',
                                  'Phone Call',
                                  'Custom',
                                ]
                                .map(
                                  (type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(
                                      _meetingTypeText(context, type),
                                    ),
                                  ),
                                )
                                .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            draftStore.updateField(
                              (d) => d.interviewRounds[index].meetingType = val,
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        initialValue: round.durationMinutes.toString(),
                        decoration: InputDecoration(
                          labelText: tx(
                            context,
                            'Duration (minutes)',
                            'المدة (بالدقائق)',
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (val) {
                          final mins = int.tryParse(val) ?? 60;
                          draftStore.updateField(
                            (d) =>
                                d.interviewRounds[index].durationMinutes = mins,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Panel Members Multi Select Mockup
                Text(
                  tx(context, 'Panel Members', 'أعضاء لجنة المقابلة'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...round.panelMemberIds.map((userId) {
                      final u = store.masterData.users[userId];
                      if (u == null) return const SizedBox.shrink();
                      return Chip(
                        avatar: const CircleAvatar(
                          child: Icon(Icons.person, size: 16),
                        ),
                        label: Text(u.name),
                        onDeleted: () {
                          draftStore.updateField(
                            (d) => d.interviewRounds[index].panelMemberIds
                                .remove(userId),
                          );
                        },
                      );
                    }),
                    PopupMenuButton<String>(
                      tooltip: tx(context, 'Add Reviewer', 'إضافة مقيّم'),
                      position: PopupMenuPosition.under,
                      child: Chip(
                        avatar: const Icon(Icons.add, size: 16),
                        label: Text(tx(context, 'Add Reviewer', 'إضافة مقيّم')),
                      ),
                      onSelected: (userId) {
                        draftStore.updateField(
                          (d) => d.interviewRounds[index].panelMemberIds.add(
                            userId,
                          ),
                        );
                      },
                      itemBuilder: (context) {
                        final unselectedUsers = users
                            .where((u) => !round.panelMemberIds.contains(u.id))
                            .toList();
                        return unselectedUsers.map((u) {
                          return PopupMenuItem<String>(
                            value: u.id,
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 12,
                                  child: Icon(Icons.person, size: 12),
                                ),
                                const SizedBox(width: 8),
                                Text(u.name),
                              ],
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),

                // Evaluation Rules
                Text(
                  tx(
                    context,
                    'Evaluation & Passing Rules',
                    'قواعد التقييم والاجتياز',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _RoundResponsiveFields(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: round.evaluationTemplateId,
                        decoration: InputDecoration(
                          labelText: tx(
                            context,
                            'Evaluation Template',
                            'قالب التقييم',
                          ),
                          border: const OutlineInputBorder(),
                          hintText: tx(context, 'Select Form', 'اختر النموذج'),
                        ),
                        items: evalTemplates
                            .map(
                              (t) => DropdownMenuItem(
                                value: t.id,
                                child: Text(t.name),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            draftStore.updateField(
                              (d) =>
                                  d
                                          .interviewRounds[index]
                                          .evaluationTemplateId =
                                      val,
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        initialValue: round.passingScore.toString(),
                        decoration: InputDecoration(
                          labelText: tx(
                            context,
                            'Passing Score (%)',
                            'درجة الاجتياز (٪)',
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (val) {
                          final score = double.tryParse(val) ?? 70.0;
                          draftStore.updateField(
                            (d) =>
                                d.interviewRounds[index].passingScore = score,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _RoundResponsiveFields(
                  children: [
                    Expanded(
                      child: SwitchListTile(
                        title: Text(
                          tx(context, 'Auto Progression', 'انتقال تلقائي'),
                          style: const TextStyle(fontSize: 14),
                        ),
                        subtitle: Text(
                          tx(
                            context,
                            'Move to next round if passed',
                            'الانتقال إلى الجولة التالية عند الاجتياز',
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                        value: round.autoProgression,
                        onChanged: (val) {
                          draftStore.updateField(
                            (d) =>
                                d.interviewRounds[index].autoProgression = val,
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: SwitchListTile(
                        title: Text(
                          tx(context, 'Auto Reject', 'رفض تلقائي'),
                          style: const TextStyle(fontSize: 14),
                        ),
                        subtitle: Text(
                          tx(
                            context,
                            'Reject if below threshold',
                            'الرفض عند انخفاض النتيجة عن الحد المطلوب',
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                        value: round.autoRejectBelowThreshold,
                        onChanged: (val) {
                          draftStore.updateField(
                            (d) =>
                                d
                                        .interviewRounds[index]
                                        .autoRejectBelowThreshold =
                                    val,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                // Assessments
                Text(
                  tx(context, 'Assessments & Tests', 'التقييمات والاختبارات'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _RoundResponsiveFields(
                  children: [
                    Expanded(
                      flex: 1,
                      child: SwitchListTile(
                        title: Text(
                          tx(context, 'Require Assessment', 'يتطلب تقييمًا'),
                          style: const TextStyle(fontSize: 14),
                        ),
                        subtitle: Text(
                          tx(
                            context,
                            'Candidate must take a test',
                            'يجب على المرشح إكمال اختبار',
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                        value: round.assessmentRequired,
                        onChanged: (val) {
                          draftStore.updateField(
                            (d) => d.interviewRounds[index].assessmentRequired =
                                val,
                          );
                        },
                      ),
                    ),
                    if (round.assessmentRequired)
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          initialValue: round.assessmentTemplateId,
                          decoration: InputDecoration(
                            labelText: tx(
                              context,
                              'Assessment Template',
                              'قالب التقييم',
                            ),
                            border: const OutlineInputBorder(),
                            hintText: tx(
                              context,
                              'Select Test',
                              'اختر الاختبار',
                            ),
                          ),
                          items: assessTemplates
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t.id,
                                  child: Text('${t.name} (${t.provider})'),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              draftStore.updateField(
                                (d) =>
                                    d
                                            .interviewRounds[index]
                                            .assessmentTemplateId =
                                        val,
                              );
                            }
                          },
                        ),
                      )
                    else
                      const Expanded(flex: 2, child: SizedBox()),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _roundTypeText(BuildContext context, String value) => switch (value) {
  'HR Screening' => tx(context, 'HR Screening', 'مقابلة الموارد البشرية'),
  'Technical' => tx(context, 'Technical', 'تقنية'),
  'Behavioral' => tx(context, 'Behavioral', 'سلوكية'),
  'Managerial' => tx(context, 'Managerial', 'إدارية'),
  'Executive' => tx(context, 'Executive', 'تنفيذية'),
  'Assessment' => tx(context, 'Assessment', 'تقييم'),
  'Medical' => tx(context, 'Medical', 'طبية'),
  'Custom' => tx(context, 'Custom', 'مخصصة'),
  _ => value,
};

String _meetingTypeText(BuildContext context, String value) => switch (value) {
  'Microsoft Teams' => tx(context, 'Microsoft Teams', 'مايكروسوفت تيمز'),
  'Physical' => tx(context, 'Physical', 'حضورية'),
  'Phone Call' => tx(context, 'Phone Call', 'مكالمة هاتفية'),
  'Custom' => tx(context, 'Custom', 'مخصصة'),
  _ => value,
};

class _InterviewSplit extends StatelessWidget {
  const _InterviewSplit({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 980) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children.map((child) {
          if (child is Expanded) return child.child;
          if (child is SizedBox && child.width != null) {
            return SizedBox(height: child.width);
          }
          return child;
        }).toList(),
      );
    },
  );
}

class _RoundResponsiveFields extends StatelessWidget {
  const _RoundResponsiveFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 760) return Row(children: children);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children.map((child) {
          if (child is Expanded) return child.child;
          if (child is SizedBox && child.width != null) {
            return SizedBox(height: child.width);
          }
          return child;
        }).toList(),
      );
    },
  );
}
