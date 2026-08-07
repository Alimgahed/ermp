import 'package:flutter/material.dart';
import '../../../../core/design_system/enterprise_tokens.dart';
import '../../../../core/localization.dart';
import '../../../../store/requisition_draft_store.dart';
import '../../../../store/demo_store.dart';
import '../../../../domain/models/draft_models.dart';

class StepRequirements extends StatelessWidget {
  const StepRequirements({super.key, required this.draftStore, this.store});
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
          tx(context, 'Candidate Requirements', 'متطلبات المرشح'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tx(
            context,
            'Build the ideal candidate profile using modular requirements.',
            'كوّن ملف المرشح المثالي باستخدام متطلبات مرنة وقابلة للتخصيص.',
          ),
        ),
        const SizedBox(height: 32),
        _RequirementsFields(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: '${draft.minExperienceYears}',
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: tx(
                    context,
                    'Minimum Years of Experience',
                    'الحد الأدنى لسنوات الخبرة',
                  ),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => draftStore.updateField(
                  (item) => item.minExperienceYears = int.tryParse(value) ?? 0,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: draft.educationRequired,
                decoration: InputDecoration(
                  labelText: tx(context, 'Education Level', 'المستوى التعليمي'),
                  border: const OutlineInputBorder(),
                ),
                items: ["Bachelor's", "Master's", "PhD", "Diploma"]
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(_educationText(context, value)),
                      ),
                    )
                    .toList(),
                onChanged: (value) => draftStore.updateField(
                  (item) => item.educationRequired = value,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          tx(
            context,
            'Enterprise Skills (loaded automatically from Job Family)',
            'المهارات المؤسسية (تُحمّل تلقائيًا من العائلة الوظيفية)',
          ),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        if (draft.skills.isEmpty)
          Text(
            tx(
              context,
              'No skills loaded. Select a Job Family in step 1.',
              'لم يتم تحميل مهارات. اختر العائلة الوظيفية في الخطوة الأولى.',
            ),
            style: TextStyle(color: context.tokens.textSecondary),
          ),
        ...draft.skills.asMap().entries.map((entry) {
          final index = entry.key;
          final draftSkill = entry.value;
          final isCustom = draftSkill.skillId == 'custom';
          final enterpriseSkill =
              store!.masterData.enterpriseSkills[draftSkill.skillId];

          if (!isCustom && enterpriseSkill == null) {
            return const SizedBox.shrink();
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _RequirementsFields(
                children: [
                  Expanded(
                    flex: 2,
                    child: isCustom
                        ? TextFormField(
                            initialValue: draftSkill.customName,
                            decoration: InputDecoration(
                              labelText: tx(
                                context,
                                'Custom Skill Name',
                                'اسم المهارة المخصصة',
                              ),
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                            onChanged: (val) {
                              draftStore.updateField(
                                (d) => d.skills[index].customName = val,
                              );
                            },
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                enterpriseTx(context, enterpriseSkill!.name),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                enterpriseTx(
                                  context,
                                  enterpriseSkill.description,
                                ),
                                style: TextStyle(
                                  color: context.tokens.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: CheckboxListTile(
                      title: Text(tx(context, 'Required', 'مطلوبة')),
                      value: draftSkill.isRequired,
                      onChanged: (val) {
                        draftStore.updateField(
                          (d) => d.skills[index].isRequired = val ?? false,
                        );
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    tooltip: tx(context, 'Remove skill', 'إزالة المهارة'),
                    icon: Icon(
                      Icons.delete_outline,
                      color: context.tokens.danger,
                    ),
                    onPressed: () {
                      draftStore.updateField((d) => d.skills.removeAt(index));
                    },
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
              d.skills.add(
                DraftSkill(
                  skillId: 'custom',
                  customName: '',
                  isRequired: false,
                ),
              );
            });
          },
          icon: const Icon(Icons.add),
          label: Text(tx(context, 'Add Custom Skill', 'إضافة مهارة مخصصة')),
        ),
      ],
    );
  }
}

String _educationText(BuildContext context, String value) => switch (value) {
  "Bachelor's" => tx(context, "Bachelor's", 'بكالوريوس'),
  "Master's" => tx(context, "Master's", 'ماجستير'),
  'PhD' => tx(context, 'PhD', 'دكتوراه'),
  'Diploma' => tx(context, 'Diploma', 'دبلوم'),
  _ => value,
};

class _RequirementsFields extends StatelessWidget {
  const _RequirementsFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 720) return Row(children: children);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children.map((child) {
          if (child is Expanded) return child.child;
          if (child is SizedBox && child.width != null) {
            return SizedBox(height: child.width);
          }
          return Align(alignment: AlignmentDirectional.centerEnd, child: child);
        }).toList(),
      );
    },
  );
}
