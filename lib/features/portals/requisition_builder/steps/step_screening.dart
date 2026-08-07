import 'package:flutter/material.dart';
import '../../../../core/design_system/enterprise_tokens.dart';
import '../../../../core/localization.dart';
import '../../../../store/requisition_draft_store.dart';
import '../../../../store/demo_store.dart';
import '../../../../domain/models/draft_models.dart';

class StepScreening extends StatelessWidget {
  const StepScreening({super.key, required this.draftStore, this.store});
  final RequisitionDraftStore draftStore;
  final DemoStore? store;

  @override
  Widget build(BuildContext context) {
    if (store == null) return const SizedBox.shrink();
    final draft = draftStore.draft;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tx(context, 'Screening Questions', 'أسئلة الفرز الأولي'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tx(
            context,
            'Configure the questions candidates must answer during application.',
            'اضبط الأسئلة التي يجب على المرشحين الإجابة عنها عند التقديم.',
          ),
        ),
        const SizedBox(height: 32),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: tx(
              context,
              'Prescreening Form Template',
              'قالب نموذج الفرز الأولي',
            ),
            border: const OutlineInputBorder(),
          ),
          items: store!.masterData.screeningTemplates.values
              .map(
                (t) => DropdownMenuItem(
                  value: t.id,
                  child: Text('${t.name} (${t.version})'),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) {
              final template = store!.masterData.screeningTemplates[val];
              if (template != null) {
                draftStore.updateField((d) {
                  d.screeningQuestions.clear();
                  for (final qId in template.baseQuestionIds) {
                    final baseQ = store!.masterData.questionBank[qId];
                    if (baseQ != null) {
                      d.screeningQuestions.add(
                        DraftScreeningQuestion(
                          id: baseQ.id,
                          question: baseQ.questionText,
                          type: baseQ.type,
                          options: List.from(baseQ.options),
                          isRequired: baseQ.isRequired,
                          autoReject: baseQ.knockoutRule != null,
                        ),
                      );
                    }
                  }
                });
              }
            }
          },
        ),
        const SizedBox(height: 32),
        Text(
          tx(context, 'Custom Questions', 'الأسئلة المخصصة'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        ...draft.screeningQuestions.asMap().entries.map((entry) {
          final index = entry.key;
          final q = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ScreeningFields(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: q.question,
                          decoration: InputDecoration(
                            labelText: tx(
                              context,
                              'Question ${index + 1}',
                              'السؤال ${index + 1}',
                            ),
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (val) {
                            draftStore.updateField((d) {
                              d.screeningQuestions[index].question = val;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 200,
                        child: DropdownButtonFormField<String>(
                          initialValue: q.type,
                          decoration: InputDecoration(
                            labelText: tx(context, 'Type', 'النوع'),
                            border: const OutlineInputBorder(),
                          ),
                          items:
                              [
                                    'Short Text',
                                    'Long Text',
                                    'Number',
                                    'Date',
                                    'Yes/No',
                                    'Single Choice',
                                    'Multiple Choice',
                                    'File Upload',
                                  ]
                                  .map(
                                    (type) => DropdownMenuItem(
                                      value: type,
                                      child: Text(
                                        _questionTypeText(context, type),
                                      ),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              draftStore.updateField((d) {
                                d.screeningQuestions[index].type = val;
                              });
                            }
                          },
                        ),
                      ),
                      IconButton(
                        tooltip: tx(context, 'Remove question', 'إزالة السؤال'),
                        icon: Icon(
                          Icons.delete_outline,
                          color: context.tokens.danger,
                        ),
                        onPressed: () {
                          draftStore.updateField((d) {
                            d.screeningQuestions.removeAt(index);
                          });
                        },
                      ),
                    ],
                  ),
                  if (q.type == 'Multiple Choice') ...[
                    const SizedBox(height: 16),
                    Text(
                      tx(context, 'Options', 'الخيارات'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    ...q.options.asMap().entries.map((optEntry) {
                      final optIndex = optEntry.key;
                      final optText = optEntry.value;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: optText,
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (val) {
                                  draftStore.updateField((d) {
                                    d
                                            .screeningQuestions[index]
                                            .options[optIndex] =
                                        val;
                                  });
                                },
                              ),
                            ),
                            IconButton(
                              tooltip: tx(
                                context,
                                'Remove option',
                                'إزالة الخيار',
                              ),
                              icon: Icon(
                                Icons.remove_circle_outline,
                                color: context.tokens.danger,
                              ),
                              onPressed: () {
                                draftStore.updateField((d) {
                                  d.screeningQuestions[index].options.removeAt(
                                    optIndex,
                                  );
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                    TextButton.icon(
                      onPressed: () {
                        draftStore.updateField((d) {
                          // Make sure options is a modifiable list
                          if (d.screeningQuestions[index].options.isEmpty) {
                            d.screeningQuestions[index].options = [];
                          }
                          d.screeningQuestions[index].options.add('');
                        });
                      },
                      icon: const Icon(Icons.add),
                      label: Text(tx(context, 'Add Option', 'إضافة خيار')),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: q.isRequired,
                            onChanged: (val) {
                              draftStore.updateField((d) {
                                d.screeningQuestions[index].isRequired =
                                    val ?? false;
                              });
                            },
                          ),
                          Text(tx(context, 'Required', 'مطلوب')),
                        ],
                      ),
                      if (q.type == 'Yes/No' || q.type == 'Multiple Choice')
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: q.autoReject,
                              onChanged: (val) {
                                draftStore.updateField((d) {
                                  d.screeningQuestions[index].autoReject =
                                      val ?? false;
                                });
                              },
                            ),
                            Text(
                              tx(
                                context,
                                'Auto-reject on wrong answer',
                                'رفض تلقائي عند الإجابة الخاطئة',
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {
            draftStore.updateField((d) {
              d.screeningQuestions.add(
                DraftScreeningQuestion(
                  id: DateTime.now().toIso8601String(),
                  question: '',
                  type: 'Text',
                ),
              );
            });
          },
          icon: const Icon(Icons.add),
          label: Text(tx(context, 'Add Custom Question', 'إضافة سؤال مخصص')),
        ),
      ],
    );
  }
}

String _questionTypeText(BuildContext context, String value) => switch (value) {
  'Short Text' => tx(context, 'Short Text', 'نص قصير'),
  'Long Text' => tx(context, 'Long Text', 'نص طويل'),
  'Number' => tx(context, 'Number', 'رقم'),
  'Date' => tx(context, 'Date', 'تاريخ'),
  'Yes/No' => tx(context, 'Yes/No', 'نعم / لا'),
  'Single Choice' => tx(context, 'Single Choice', 'اختيار واحد'),
  'Multiple Choice' => tx(context, 'Multiple Choice', 'اختيارات متعددة'),
  'File Upload' => tx(context, 'File Upload', 'رفع ملف'),
  _ => value,
};

class _ScreeningFields extends StatelessWidget {
  const _ScreeningFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 780) return Row(children: children);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children.map((child) {
          if (child is Expanded) return child.child;
          if (child is SizedBox && child.child != null) {
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: child.child!,
            );
          }
          if (child is SizedBox && child.width != null) {
            return SizedBox(height: child.width);
          }
          return Align(alignment: AlignmentDirectional.centerEnd, child: child);
        }).toList(),
      );
    },
  );
}
