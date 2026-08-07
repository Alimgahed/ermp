import 'package:flutter/material.dart';

import '../../../core/demo/simulation_engine.dart';
import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';
import '../../../models/domain.dart';
import '../../../store/demo_store.dart';

class NewHiringRequestWizard extends StatefulWidget {
  const NewHiringRequestWizard({super.key, required this.store});
  final DemoStore store;

  @override
  State<NewHiringRequestWizard> createState() => _NewHiringRequestWizardState();
}

class _NewHiringRequestWizardState extends State<NewHiringRequestWizard> {
  int _currentStep = 0;
  bool _isSubmitting = false;

  final _titleCtrl = TextEditingController();
  final _departmentCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();

  void _submit() async {
    setState(() => _isSubmitting = true);

    await SimulationEngine.simulate(
      actionName: 'Submitting Hiring Request for Approval Workflow',
      minSeconds: 2,
      maxSeconds: 4,
      computation: () {
        widget.store.addHiringRequest(
          HiringRequest(
            id: 'REQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
            title: _titleCtrl.text.isEmpty ? 'Untitled Role' : _titleCtrl.text,
            department: _departmentCtrl.text.isEmpty ? 'Operations' : _departmentCtrl.text,
            budget: _budgetCtrl.text.isEmpty ? 'TBD' : _budgetCtrl.text,
            stage: RequestStage.submitted,
            priority: RequestPriority.medium,
            stageHistory: [],
            timeline: [],
            comments: [],
            createdAt: DateTime.now(),
          ),
        );
      },
    );

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tx(context, 'Hiring Request submitted for Department Approval.', 'تم إرسال طلب التوظيف لموافقة القسم.')),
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
              tx(context, 'New Hiring Request', 'طلب توظيف جديد'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _isSubmitting
                  ? _buildLoadingState(context, t)
                  : Stepper(
                      type: StepperType.horizontal,
                      currentStep: _currentStep,
                      onStepContinue: () {
                        if (_currentStep < 1) {
                          setState(() => _currentStep += 1);
                        } else {
                          _submit();
                        }
                      },
                      onStepCancel: () {
                        if (_currentStep > 0) {
                          setState(() => _currentStep -= 1);
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      steps: [
                        Step(
                          title: Text(tx(context, 'Job Details', 'تفاصيل الوظيفة')),
                          content: Column(
                            children: [
                              TextField(
                                controller: _titleCtrl,
                                decoration: InputDecoration(labelText: tx(context, 'Job Title', 'المسمى الوظيفي')),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _departmentCtrl,
                                decoration: InputDecoration(labelText: tx(context, 'Department', 'القسم')),
                              ),
                            ],
                          ),
                          isActive: _currentStep >= 0,
                        ),
                        Step(
                          title: Text(tx(context, 'Financials', 'الماليات')),
                          content: Column(
                            children: [
                              TextField(
                                controller: _budgetCtrl,
                                decoration: InputDecoration(labelText: tx(context, 'Approved Budget', 'الميزانية المعتمدة')),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                tx(context, 'This request will be routed to Finance for final approval before HR processing.', 'سيتم توجيه هذا الطلب إلى المالية للموافقة النهائية قبل معالجة الموارد البشرية.'),
                                style: TextStyle(color: t.textSecondary, fontSize: 12),
                              )
                            ],
                          ),
                          isActive: _currentStep >= 1,
                        ),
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
            tx(context, 'Initiating Workflow Engine...', 'بدء محرك مسارات العمل...'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            tx(context, 'Routing to Department Head for approval (Simulation)', 'توجيه الطلب لرئيس القسم للموافقة (محاكاة)'),
            style: TextStyle(fontSize: 14, color: t.textSecondary),
          ),
        ],
      ),
    );
  }
}
