import 'package:flutter/material.dart';

import '../../../core/design_system/enterprise_tokens.dart';
import '../../../core/localization.dart';
import '../../../store/demo_store.dart';
import '../enterprise_workspaces.dart';

String _adminTx(BuildContext context, String value) {
  const arabic = <String, String>{
    'Platform governance': 'حوكمة المنصة',
    'HR & Recruitment / Administration': 'الموارد البشرية والتوظيف / الإدارة',
    'Recruitment administration': 'إدارة منصة التوظيف',
    'Govern reusable catalogue data, evaluation standards, and approval controls.':
        'أدر بيانات الكتالوج القابلة لإعادة الاستخدام ومعايير التقييم وضوابط الموافقات.',
    'Skills Library': 'مكتبة المهارات',
    'Job Family Config': 'إعداد العائلات الوظيفية',
    'Question Bank': 'بنك الأسئلة',
    'Screening Templates': 'قوالب الفرز الأولي',
    'Interview Templates': 'قوالب المقابلات',
    'Assessment Templates': 'قوالب التقييمات',
    'Approval Workflows': 'مسارات الموافقات',
    'Security & Integrations': 'الأمان والتكاملات',
    'Controlled assets': 'الأصول الخاضعة للحوكمة',
    '7 libraries': '7 مكتبات',
    'Published versions': 'الإصدارات المنشورة',
    'Pending governance review': 'بانتظار مراجعة الحوكمة',
    'Administration area': 'قسم الإدارة',
    'Configuration changes are session-only · Oracle Fusion master data DEMO / MOCK':
        'تغييرات الإعدادات خاصة بالجلسة الحالية · بيانات Oracle Fusion الرئيسية تجريبية / محاكاة',
    'ORACLE FUSION · DEMO / MOCK': 'ORACLE FUSION · تجريبي / محاكاة',
    'Enterprise Skills Library': 'مكتبة المهارات المؤسسية',
    'Add Skill': 'إضافة مهارة',
    'Skill Name': 'اسم المهارة',
    'Category': 'الفئة',
    'Version': 'الإصدار',
    'Status': 'الحالة',
    'Actions': 'الإجراءات',
    'Centralized Question Bank': 'بنك الأسئلة المركزي',
    'Add Question': 'إضافة سؤال',
    'Question': 'السؤال',
    'Type': 'النوع',
    'Knockout': 'شرط الاستبعاد',
    'Search Job Families...': 'ابحث في العائلات الوظيفية...',
    'Select a Job Family to configure': 'اختر عائلة وظيفية لإعدادها',
    'Configuration': 'الإعداد',
    'Preview Requisition': 'معاينة طلب التوظيف',
    'Clone': 'نسخ',
    'Import/Export': 'استيراد / تصدير',
    '1. Skills & Competencies': '1. المهارات والكفاءات',
    'Skills Library (Select Multiple)': 'مكتبة المهارات (اختيار متعدد)',
    'Search skills...': 'ابحث عن المهارات...',
    'Competency Library (Select Multiple)': 'مكتبة الكفاءات (اختيار متعدد)',
    'Search competencies...': 'ابحث عن الكفاءات...',
    '2. Screening & Assessments': '2. الفرز الأولي والتقييمات',
    'Screening Template': 'قالب الفرز الأولي',
    'Standard IT Screening': 'الفرز القياسي لتقنية المعلومات',
    '3. Interview Workflow & Evaluations': '3. مسار المقابلات والتقييمات',
    'Interview Workflow': 'مسار المقابلات',
    'Standard 3-Round IT Process': 'المسار القياسي من 3 جولات لتقنية المعلومات',
    'Evaluation Template': 'قالب التقييم',
    'IT Competency Evaluation': 'تقييم كفاءات تقنية المعلومات',
    '4. Offer & Onboarding': '4. العرض وبدء العمل',
    'Offer Template': 'قالب العرض',
    'Standard Tech Offer Package': 'حزمة العرض التقني القياسية',
    'Onboarding Template': 'قالب بدء العمل',
    'IT Department Onboarding': 'بدء العمل في قسم تقنية المعلومات',
    '5. Workflows & AI Configuration':
        '5. مسارات العمل وإعدادات الذكاء الاصطناعي',
    'Approval Workflow': 'مسار الموافقات',
    'IT Director -> HRVP': 'مدير تقنية المعلومات ← نائب رئيس الموارد البشرية',
    'Enable AI Auto-Screening': 'تفعيل الفرز الآلي بالذكاء الاصطناعي',
    'Automatically score and rank candidates':
        'تقييم المرشحين وترتيبهم تلقائيًا',
    'Auto-Reject Below Threshold': 'الرفض التلقائي دون الحد المطلوب',
    'Automatically reject candidates below 50% match score':
        'رفض المرشحين تلقائيًا عند انخفاض المطابقة عن 50٪',
    'Save Configuration': 'حفظ الإعداد',
    'Add Template': 'إضافة قالب',
    'Template Name': 'اسم القالب',
    'Questions': 'الأسئلة',
    'Interview & Evaluation Templates': 'قوالب المقابلات والتقييم',
    'Assessment Tests': 'اختبارات التقييم',
    'Add Assessment': 'إضافة تقييم',
    'Assessment Name': 'اسم التقييم',
    'Provider': 'المزوّد',
    'Duration': 'المدة',
    'Add Workflow': 'إضافة مسار موافقات',
    'Workflow Name': 'اسم المسار',
    'Tiers': 'المستويات',
    'Description': 'الوصف',
    'Edit': 'تعديل',
    'Delete': 'حذف',
    'Duplicate': 'إنشاء نسخة',
    'Demo action completed': 'تم تنفيذ الإجراء التجريبي',
    'No persistent changes were made · DEMO / MOCK':
        'لم يتم حفظ أي تغييرات دائمة · تجريبي / محاكاة',
    'Security and integration control center':
        'مركز التحكم في الأمان والتكاملات',
    'Read-only architecture evidence for the enterprise demonstration.':
        'عرض توضيحي للمعمارية بصلاحية قراءة فقط.',
    'Role-based access control': 'التحكم في الوصول حسب الدور',
    'HR, Hiring Manager, Candidate, and Executive permission matrix':
        'مصفوفة صلاحيات الموارد البشرية ومدير التوظيف والمرشح والإدارة التنفيذية',
    'SSO and multi-factor authentication':
        'تسجيل الدخول الموحد والمصادقة متعددة العوامل',
    'Enterprise identity policy simulation': 'محاكاة سياسة الهوية المؤسسية',
    'Data protection': 'حماية البيانات',
    'TLS in transit and encryption-at-rest indicators':
        'مؤشرات تشفير البيانات أثناء النقل والتخزين',
    'Privacy and retention': 'الخصوصية والاحتفاظ بالبيانات',
    'GDPR-ready consent and configurable retention policy preview':
        'معاينة الموافقة وسياسة الاحتفاظ القابلة للضبط والمتوافقة مع GDPR',
    'Immutable audit trail': 'سجل مراجعة غير قابل للتعديل',
    'Every demo mutation is attributed to a user and role':
        'يُنسب كل تغيير تجريبي إلى مستخدم ودور',
    'Integration registry': 'سجل التكاملات',
    'INTEGRATION': 'التكامل',
    'PURPOSE': 'الغرض',
    'STATUS': 'الحالة',
    'DATA POLICY': 'سياسة البيانات',
    'Master data and new-hire handoff':
        'البيانات الرئيسية وتسليم بيانات الموظف الجديد',
    'Single sign-on and role mapping': 'الدخول الموحد وربط الأدوار',
    'Interview meetings and invitations': 'اجتماعات المقابلات ودعواتها',
    'Communication gateway': 'بوابة الاتصالات',
    'Email, SMS, and WhatsApp delivery':
        'تسليم البريد الإلكتروني والرسائل النصية وواتساب',
    'Document storage': 'تخزين المستندات',
    'CV, certificates, offers, and onboarding files':
        'السير الذاتية والشهادات والعروض وملفات بدء العمل',
    'Synthetic demo data only': 'بيانات تجريبية مصطنعة فقط',
    'Connected · DEMO / MOCK': 'متصل · تجريبي / محاكاة',
    'Configured · DEMO / MOCK': 'مُعدّ · تجريبي / محاكاة',
    'Operational · DEMO / MOCK': 'يعمل · تجريبي / محاكاة',
    'Encrypted · DEMO / MOCK': 'مشفّر · تجريبي / محاكاة',
    'Active': 'نشط',
    'Technical': 'تقنية',
    'Clinical': 'سريرية',
    'General': 'عامة',
    'Management': 'إدارية',
    'Internal': 'داخلي',
  };
  if (Directionality.of(context) != TextDirection.rtl) return value;
  return arabic[value] ?? enterpriseTx(context, value);
}

void _showAdminDemoAction(BuildContext context, String action) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        '${_adminTx(context, action)} · '
        '${_adminTx(context, 'No persistent changes were made · DEMO / MOCK')}',
      ),
    ),
  );
}

class EnterpriseAdministrationWorkspace extends StatefulWidget {
  const EnterpriseAdministrationWorkspace({super.key, required this.store});
  final DemoStore store;

  @override
  State<EnterpriseAdministrationWorkspace> createState() =>
      _EnterpriseAdministrationWorkspaceState();
}

class _EnterpriseAdministrationWorkspaceState
    extends State<EnterpriseAdministrationWorkspace> {
  int _activeTab = 0;

  static const _sections = <({String title, IconData icon})>[
    (title: 'Skills Library', icon: Icons.psychology_outlined),
    (title: 'Job Family Config', icon: Icons.account_tree_outlined),
    (title: 'Question Bank', icon: Icons.quiz_outlined),
    (title: 'Screening Templates', icon: Icons.rule_folder_outlined),
    (title: 'Interview Templates', icon: Icons.groups_2_outlined),
    (title: 'Assessment Templates', icon: Icons.assignment_outlined),
    (title: 'Approval Workflows', icon: Icons.verified_user_outlined),
    (title: 'Security & Integrations', icon: Icons.security_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EnterprisePageContext(
          eyebrow: _adminTx(context, 'Platform governance'),
          path: _adminTx(context, 'HR & Recruitment / Administration'),
          title: _adminTx(context, 'Recruitment administration'),
          subtitle: _adminTx(
            context,
            'Govern reusable catalogue data, evaluation standards, and approval controls.',
          ),
        ),
        _governanceSummary(context),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final useRail = constraints.maxWidth >= 1120;
            final navigation = useRail
                ? _sectionRail(context)
                : _sectionPicker(context);
            final content = Container(
              height: 850,
              padding: EdgeInsets.all(constraints.maxWidth < 720 ? 16 : 24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _activeTab <= 6 && _activeTab != 1
                  ? _AdminTableViewport(child: _buildActiveTab())
                  : _buildActiveTab(),
            );
            if (!useRail) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [navigation, const SizedBox(height: 12), content],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 250, child: navigation),
                const SizedBox(width: 16),
                Expanded(child: content),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          _adminTx(
            context,
            'Configuration changes are session-only · Oracle Fusion master data DEMO / MOCK',
          ),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _governanceSummary(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: context.tokens.info.withValues(alpha: .07),
      border: Border.all(color: context.tokens.info.withValues(alpha: .22)),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Wrap(
      spacing: 24,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _summaryItem(context, 'Controlled assets', '7 libraries'),
        _summaryItem(context, 'Published versions', '24'),
        _summaryItem(context, 'Pending governance review', '3'),
        Chip(
          avatar: const Icon(Icons.cloud_sync_outlined, size: 16),
          label: Text(_adminTx(context, 'ORACLE FUSION · DEMO / MOCK')),
        ),
      ],
    ),
  );

  Widget _summaryItem(BuildContext context, String label, String value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        _adminTx(context, value),
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(width: 6),
      Text(
        _adminTx(context, label),
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );

  Widget _sectionRail(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: Theme.of(context).dividerColor),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < _sections.length; index++)
          _NavTile(
            title: _sections[index].title,
            icon: _sections[index].icon,
            active: _activeTab == index,
            onTap: () => setState(() => _activeTab = index),
          ),
      ],
    ),
  );

  Widget _sectionPicker(BuildContext context) => DropdownButtonFormField<int>(
    initialValue: _activeTab,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: _adminTx(context, 'Administration area'),
      prefixIcon: Icon(_sections[_activeTab].icon),
    ),
    items: [
      for (var index = 0; index < _sections.length; index++)
        DropdownMenuItem(
          value: index,
          child: Text(_adminTx(context, _sections[index].title)),
        ),
    ],
    onChanged: (value) {
      if (value != null) setState(() => _activeTab = value);
    },
  );

  Widget _buildActiveTab() {
    switch (_activeTab) {
      case 0:
        return _SkillsLibraryTab(store: widget.store);
      case 1:
        return _JobFamilyConfigurationTab(store: widget.store);
      case 2:
        return _QuestionBankTab(store: widget.store);
      case 3:
        return _ScreeningTemplatesTab(store: widget.store);
      case 4:
        return _InterviewTemplatesTab(store: widget.store);
      case 5:
        return _AssessmentTemplatesTab(store: widget.store);
      case 6:
        return _ApprovalWorkflowsTab(store: widget.store);
      case 7:
        return const _SecurityIntegrationsTab();
      default:
        return const SizedBox.shrink();
    }
  }
}

class _AdminTableViewport extends StatelessWidget {
  const _AdminTableViewport({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final contentWidth = constraints.maxWidth < 920
          ? 920.0
          : constraints.maxWidth;
      return Scrollbar(
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: contentWidth, child: child),
          ),
        ),
      );
    },
  );
}

class _AdminTabHeader extends StatelessWidget {
  const _AdminTabHeader({required this.title, required this.actionLabel});

  final String title;
  final String actionLabel;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        _adminTx(context, title),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      FilledButton.icon(
        onPressed: () => _showAdminDemoAction(context, actionLabel),
        icon: const Icon(Icons.add),
        label: Text(_adminTx(context, actionLabel)),
      ),
    ],
  );
}

class _AdminRowActions extends StatelessWidget {
  const _AdminRowActions({this.allowDuplicate = false});

  final bool allowDuplicate;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: _adminTx(context, 'Edit'),
        icon: const Icon(Icons.edit_outlined, size: 18),
        onPressed: () => _showAdminDemoAction(context, 'Edit'),
      ),
      if (allowDuplicate)
        IconButton(
          tooltip: _adminTx(context, 'Duplicate'),
          icon: const Icon(Icons.copy, size: 18),
          onPressed: () => _showAdminDemoAction(context, 'Duplicate'),
        ),
      IconButton(
        tooltip: _adminTx(context, 'Delete'),
        icon: Icon(
          Icons.delete_outline,
          size: 18,
          color: context.tokens.danger,
        ),
        onPressed: () => _showAdminDemoAction(context, 'Delete'),
      ),
    ],
  );
}

class _AdminStatusText extends StatelessWidget {
  const _AdminStatusText(this.value);

  final String value;

  @override
  Widget build(BuildContext context) => Text(
    _adminTx(context, value),
    style: TextStyle(
      color: context.tokens.success,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.title,
    required this.icon,
    required this.active,
    required this.onTap,
  });
  final String title;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return ListTile(
      minLeadingWidth: 22,
      leading: Icon(icon, color: color, size: 20),
      title: Text(
        _adminTx(context, title),
        style: TextStyle(
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          color: active ? color : Theme.of(context).colorScheme.onSurface,
        ),
      ),
      selected: active,
      selectedTileColor: color.withValues(alpha: .08),
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: Colors.transparent),
      ),
      onTap: onTap,
    );
  }
}

class _SkillsLibraryTab extends StatelessWidget {
  const _SkillsLibraryTab({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final skills = store.masterData.enterpriseSkills.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AdminTabHeader(
          title: 'Enterprise Skills Library',
          actionLabel: 'Add Skill',
        ),
        const SizedBox(height: 24),
        DataTable(
          columns: [
            DataColumn(
              label: Text(
                _adminTx(context, 'Skill Name'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Category'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Version'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Status'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(label: Text(_adminTx(context, 'Actions'))),
          ],
          rows: skills
              .map(
                (s) => DataRow(
                  cells: [
                    DataCell(
                      Text(
                        _adminTx(context, s.name),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(
                      Chip(
                        label: Text(
                          _adminTx(context, s.category),
                          style: const TextStyle(fontSize: 12),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    DataCell(Text(s.version)),
                    DataCell(_AdminStatusText(s.status)),
                    const DataCell(_AdminRowActions()),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _QuestionBankTab extends StatelessWidget {
  const _QuestionBankTab({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final questions = store.masterData.questionBank.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AdminTabHeader(
          title: 'Centralized Question Bank',
          actionLabel: 'Add Question',
        ),
        const SizedBox(height: 24),
        DataTable(
          columns: [
            DataColumn(
              label: Text(
                _adminTx(context, 'Question'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Category'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Type'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Knockout'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(label: Text(_adminTx(context, 'Actions'))),
          ],
          rows: questions
              .map(
                (q) => DataRow(
                  cells: [
                    DataCell(
                      SizedBox(
                        width: 300,
                        child: Text(
                          q.questionText,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),
                    DataCell(
                      Chip(
                        label: Text(
                          _adminTx(context, q.category),
                          style: const TextStyle(fontSize: 12),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    DataCell(Text(_adminTx(context, q.type))),
                    DataCell(Text(q.knockoutRule ?? '-')),
                    const DataCell(_AdminRowActions()),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _JobFamilyConfigurationTab extends StatefulWidget {
  const _JobFamilyConfigurationTab({required this.store});
  final DemoStore store;

  @override
  State<_JobFamilyConfigurationTab> createState() =>
      _JobFamilyConfigurationTabState();
}

class _JobFamilyConfigurationTabState
    extends State<_JobFamilyConfigurationTab> {
  String? _selectedJobFamilyId;
  String _familyQuery = '';

  @override
  void initState() {
    super.initState();
    final allFamilies = widget.store.masterData.jobFamilies.values.toList();
    final families = allFamilies
        .where(
          (family) => family.name.toLowerCase().contains(
            _familyQuery.trim().toLowerCase(),
          ),
        )
        .toList();
    if (families.isNotEmpty) {
      _selectedJobFamilyId = families.first.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final families = widget.store.masterData.jobFamilies.values.toList();
    // final config = widget.store.masterData.jobFamilyConfigurations[_selectedJobFamilyId];

    return _AdminMasterDetail(
      children: [
        // Master: Job Family List
        SizedBox(
          width: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                onChanged: (value) => setState(() => _familyQuery = value),
                decoration: InputDecoration(
                  hintText: _adminTx(context, 'Search Job Families...'),
                  prefixIcon: const Icon(Icons.search, size: 20),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: families.isEmpty
                    ? Center(
                        child: Text(
                          tx(
                            context,
                            'No job families match your search.',
                            'لا توجد عائلات وظيفية مطابقة لبحثك.',
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: families.length,
                        itemBuilder: (context, index) {
                          final jf = families[index];
                          final isSelected = jf.id == _selectedJobFamilyId;
                          return ListTile(
                            title: Text(
                              enterpriseTx(context, jf.name),
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            selected: isSelected,
                            selectedTileColor: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: .10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            onTap: () {
                              setState(() => _selectedJobFamilyId = jf.id);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),

        const VerticalDivider(width: 32),

        // Detail: Configuration Workspace
        if (_selectedJobFamilyId == null)
          Expanded(
            child: Center(
              child: Text(
                _adminTx(context, 'Select a Job Family to configure'),
              ),
            ),
          )
        else
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header & Actions
                _JobFamilyHeader(
                  familyName: enterpriseTx(
                    context,
                    widget
                            .store
                            .masterData
                            .jobFamilies[_selectedJobFamilyId!]
                            ?.name ??
                        '',
                  ),
                ),
                const SizedBox(height: 24),

                // Form Workspace
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _ConfigSection(
                          title: _adminTx(context, '1. Skills & Competencies'),
                          icon: Icons.psychology,
                          children: [
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: _adminTx(
                                  context,
                                  'Skills Library (Select Multiple)',
                                ),
                                border: const OutlineInputBorder(),
                                hintText: _adminTx(context, 'Search skills...'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: _adminTx(
                                  context,
                                  'Competency Library (Select Multiple)',
                                ),
                                border: const OutlineInputBorder(),
                                hintText: _adminTx(
                                  context,
                                  'Search competencies...',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _ConfigSection(
                          title: _adminTx(
                            context,
                            '2. Screening & Assessments',
                          ),
                          icon: Icons.fact_check_outlined,
                          children: [
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: _adminTx(
                                  context,
                                  'Screening Template',
                                ),
                                border: const OutlineInputBorder(),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: '1',
                                  child: Text(
                                    _adminTx(context, 'Standard IT Screening'),
                                  ),
                                ),
                              ],
                              onChanged: (_) => _showAdminDemoAction(
                                context,
                                'Screening Template',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _ConfigSection(
                          title: _adminTx(
                            context,
                            '3. Interview Workflow & Evaluations',
                          ),
                          icon: Icons.people_outline,
                          children: [
                            _AdminResponsiveFields(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    decoration: InputDecoration(
                                      labelText: _adminTx(
                                        context,
                                        'Interview Workflow',
                                      ),
                                      border: const OutlineInputBorder(),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: '1',
                                        child: Text(
                                          _adminTx(
                                            context,
                                            'Standard 3-Round IT Process',
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (_) => _showAdminDemoAction(
                                      context,
                                      'Interview Workflow',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    decoration: InputDecoration(
                                      labelText: _adminTx(
                                        context,
                                        'Evaluation Template',
                                      ),
                                      border: const OutlineInputBorder(),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: '1',
                                        child: Text(
                                          _adminTx(
                                            context,
                                            'IT Competency Evaluation',
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (_) => _showAdminDemoAction(
                                      context,
                                      'Evaluation Template',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _ConfigSection(
                          title: _adminTx(context, '4. Offer & Onboarding'),
                          icon: Icons.handshake_outlined,
                          children: [
                            _AdminResponsiveFields(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    decoration: InputDecoration(
                                      labelText: _adminTx(
                                        context,
                                        'Offer Template',
                                      ),
                                      border: const OutlineInputBorder(),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: '1',
                                        child: Text(
                                          _adminTx(
                                            context,
                                            'Standard Tech Offer Package',
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (_) => _showAdminDemoAction(
                                      context,
                                      'Offer Template',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    decoration: InputDecoration(
                                      labelText: _adminTx(
                                        context,
                                        'Onboarding Template',
                                      ),
                                      border: const OutlineInputBorder(),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: '1',
                                        child: Text(
                                          _adminTx(
                                            context,
                                            'IT Department Onboarding',
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (_) => _showAdminDemoAction(
                                      context,
                                      'Onboarding Template',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _ConfigSection(
                          title: _adminTx(
                            context,
                            '5. Workflows & AI Configuration',
                          ),
                          icon: Icons.smart_toy_outlined,
                          children: [
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: _adminTx(
                                  context,
                                  'Approval Workflow',
                                ),
                                border: const OutlineInputBorder(),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: '1',
                                  child: Text(
                                    _adminTx(context, 'IT Director -> HRVP'),
                                  ),
                                ),
                              ],
                              onChanged: (_) => _showAdminDemoAction(
                                context,
                                'Approval Workflow',
                              ),
                            ),
                            const SizedBox(height: 16),
                            SwitchListTile(
                              title: Text(
                                _adminTx(context, 'Enable AI Auto-Screening'),
                              ),
                              subtitle: Text(
                                _adminTx(
                                  context,
                                  'Automatically score and rank candidates',
                                ),
                              ),
                              value: true,
                              onChanged: (_) => _showAdminDemoAction(
                                context,
                                'Enable AI Auto-Screening',
                              ),
                            ),
                            SwitchListTile(
                              title: Text(
                                _adminTx(
                                  context,
                                  'Auto-Reject Below Threshold',
                                ),
                              ),
                              subtitle: Text(
                                _adminTx(
                                  context,
                                  'Automatically reject candidates below 50% match score',
                                ),
                              ),
                              value: true,
                              onChanged: (_) => _showAdminDemoAction(
                                context,
                                'Auto-Reject Below Threshold',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: FilledButton.icon(
                            onPressed: () => _showAdminDemoAction(
                              context,
                              'Save Configuration',
                            ),
                            icon: const Icon(Icons.save),
                            label: Text(
                              _adminTx(context, 'Save Configuration'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AdminMasterDetail extends StatelessWidget {
  const _AdminMasterDetail({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 960) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children.map((child) {
          if (child is Expanded) return child;
          if (child is SizedBox && child.child != null) {
            return SizedBox(height: 190, child: child.child);
          }
          if (child is VerticalDivider) return const Divider(height: 24);
          return child;
        }).toList(),
      );
    },
  );
}

class _JobFamilyHeader extends StatelessWidget {
  const _JobFamilyHeader({required this.familyName});

  final String familyName;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final title = Text(
        '${_adminTx(context, 'Configuration')}: $familyName',
        style: Theme.of(context).textTheme.headlineSmall,
      );
      final actions = Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: () =>
                _showAdminDemoAction(context, 'Preview Requisition'),
            icon: const Icon(Icons.preview, size: 18),
            label: Text(_adminTx(context, 'Preview Requisition')),
          ),
          OutlinedButton.icon(
            onPressed: () => _showAdminDemoAction(context, 'Clone'),
            icon: const Icon(Icons.copy, size: 18),
            label: Text(_adminTx(context, 'Clone')),
          ),
          OutlinedButton.icon(
            onPressed: () => _showAdminDemoAction(context, 'Import/Export'),
            icon: const Icon(Icons.import_export, size: 18),
            label: Text(_adminTx(context, 'Import/Export')),
          ),
        ],
      );
      if (constraints.maxWidth < 760) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [title, const SizedBox(height: 12), actions],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: title),
          const SizedBox(width: 16),
          Flexible(child: actions),
        ],
      );
    },
  );
}

class _AdminResponsiveFields extends StatelessWidget {
  const _AdminResponsiveFields({required this.children});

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
          return child;
        }).toList(),
      );
    },
  );
}

class _ConfigSection extends StatelessWidget {
  const _ConfigSection({
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: context.tokens.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: context.tokens.info),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ScreeningTemplatesTab extends StatelessWidget {
  const _ScreeningTemplatesTab({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final templates = store.masterData.screeningTemplates.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AdminTabHeader(
          title: 'Screening Templates',
          actionLabel: 'Add Template',
        ),
        const SizedBox(height: 24),
        DataTable(
          columns: [
            DataColumn(
              label: Text(
                _adminTx(context, 'Template Name'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Category'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Version'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Questions'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Status'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(label: Text(_adminTx(context, 'Actions'))),
          ],
          rows: templates
              .map(
                (t) => DataRow(
                  cells: [
                    DataCell(
                      Text(
                        enterpriseTx(context, t.name),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(
                      Chip(
                        label: Text(
                          _adminTx(context, t.category),
                          style: const TextStyle(fontSize: 12),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    DataCell(Text(t.version)),
                    DataCell(
                      Text(
                        tx(
                          context,
                          '${t.baseQuestionIds.length} questions',
                          '${t.baseQuestionIds.length} أسئلة',
                        ),
                      ),
                    ),
                    DataCell(_AdminStatusText(t.status)),
                    const DataCell(_AdminRowActions(allowDuplicate: true)),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _InterviewTemplatesTab extends StatelessWidget {
  const _InterviewTemplatesTab({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final templates = store.masterData.evaluationTemplates.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AdminTabHeader(
          title: 'Interview & Evaluation Templates',
          actionLabel: 'Add Template',
        ),
        const SizedBox(height: 24),
        DataTable(
          columns: [
            DataColumn(
              label: Text(
                _adminTx(context, 'Template Name'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Category'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Version'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Status'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(label: Text(_adminTx(context, 'Actions'))),
          ],
          rows: templates
              .map(
                (t) => DataRow(
                  cells: [
                    DataCell(
                      Text(
                        enterpriseTx(context, t.name),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(
                      Chip(
                        label: Text(
                          _adminTx(context, t.category),
                          style: const TextStyle(fontSize: 12),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    DataCell(Text(t.version)),
                    DataCell(_AdminStatusText(t.status)),
                    const DataCell(_AdminRowActions(allowDuplicate: true)),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _AssessmentTemplatesTab extends StatelessWidget {
  const _AssessmentTemplatesTab({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final templates = store.masterData.assessmentTemplates.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AdminTabHeader(
          title: 'Assessment Tests',
          actionLabel: 'Add Assessment',
        ),
        const SizedBox(height: 24),
        DataTable(
          columns: [
            DataColumn(
              label: Text(
                _adminTx(context, 'Assessment Name'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Type'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Provider'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Duration'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(label: Text(_adminTx(context, 'Actions'))),
          ],
          rows: templates
              .map(
                (t) => DataRow(
                  cells: [
                    DataCell(
                      Text(
                        enterpriseTx(context, t.name),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(
                      Chip(
                        label: Text(
                          _adminTx(context, t.type),
                          style: const TextStyle(fontSize: 12),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    DataCell(Text(_adminTx(context, t.provider))),
                    DataCell(
                      Text(
                        tx(
                          context,
                          '${t.durationMinutes} mins',
                          '${t.durationMinutes} دقيقة',
                        ),
                      ),
                    ),
                    const DataCell(_AdminRowActions()),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _ApprovalWorkflowsTab extends StatelessWidget {
  const _ApprovalWorkflowsTab({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final workflows = store.masterData.approvalWorkflows.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _AdminTabHeader(
          title: 'Approval Workflows',
          actionLabel: 'Add Workflow',
        ),
        const SizedBox(height: 24),
        DataTable(
          columns: [
            DataColumn(
              label: Text(
                _adminTx(context, 'Workflow Name'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Tiers'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Description'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                _adminTx(context, 'Status'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(label: Text(_adminTx(context, 'Actions'))),
          ],
          rows: workflows
              .map(
                (w) => DataRow(
                  cells: [
                    DataCell(
                      Text(
                        enterpriseTx(context, w.name),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(
                      Text(
                        tx(
                          context,
                          '${w.tiers.length} tiers: ${w.tiers.join(' → ')}',
                          '${w.tiers.length} مستويات: '
                              '${w.tiers.map((tier) => enterpriseTx(context, tier)).join(' ← ')}',
                        ),
                      ),
                    ),
                    DataCell(Text(enterpriseTx(context, w.description))),
                    DataCell(_AdminStatusText(w.status)),
                    const DataCell(_AdminRowActions(allowDuplicate: true)),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _SecurityIntegrationsTab extends StatelessWidget {
  const _SecurityIntegrationsTab();

  @override
  Widget build(BuildContext context) {
    final integrations = <({String name, String purpose, String status})>[
      (
        name: 'Oracle Fusion HCM',
        purpose: 'Master data and new-hire handoff',
        status: 'Connected · DEMO / MOCK',
      ),
      (
        name: 'Microsoft Entra ID',
        purpose: 'Single sign-on and role mapping',
        status: 'Configured · DEMO / MOCK',
      ),
      (
        name: 'Microsoft Teams',
        purpose: 'Interview meetings and invitations',
        status: 'Connected · DEMO / MOCK',
      ),
      (
        name: 'Zoom',
        purpose: 'Alternative video interview meetings',
        status: 'Available · DEMO / MOCK',
      ),
      (
        name: 'Digital signature',
        purpose: 'Offer-letter signature and acceptance evidence',
        status: 'Configured · DEMO / MOCK',
      ),
      (
        name: 'Communication gateway',
        purpose: 'Email, SMS, and WhatsApp delivery',
        status: 'Operational · DEMO / MOCK',
      ),
      (
        name: 'Candidate assistant',
        purpose: '24/7 vacancy FAQ and application guidance chatbot',
        status: 'Available · DEMO / MOCK',
      ),
      (
        name: 'Document storage',
        purpose: 'CV, certificates, offers, and onboarding files',
        status: 'Encrypted · DEMO / MOCK',
      ),
    ];
    final controls = <({IconData icon, String title, String detail})>[
      (
        icon: Icons.admin_panel_settings_outlined,
        title: 'Role-based access control',
        detail:
            'HR, Hiring Manager, Candidate, and Executive permission matrix',
      ),
      (
        icon: Icons.phonelink_lock_outlined,
        title: 'SSO and multi-factor authentication',
        detail: 'Enterprise identity policy simulation',
      ),
      (
        icon: Icons.enhanced_encryption_outlined,
        title: 'Data protection',
        detail: 'TLS in transit and encryption-at-rest indicators',
      ),
      (
        icon: Icons.policy_outlined,
        title: 'Privacy and retention',
        detail: 'GDPR-ready consent and configurable retention policy preview',
      ),
      (
        icon: Icons.history_outlined,
        title: 'Immutable audit trail',
        detail: 'Every demo mutation is attributed to a user and role',
      ),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _adminTx(context, 'Security and integration control center'),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            _adminTx(
              context,
              'Read-only architecture evidence for the enterprise demonstration.',
            ),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth >= 850 ? 2 : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: columns == 2 ? 138 : 126,
                ),
                itemCount: controls.length,
                itemBuilder: (context, index) {
                  final item = controls[index];
                  return Semantics(
                    container: true,
                    label:
                        '${_adminTx(context, item.title)}. '
                        '${_adminTx(context, item.detail)}. '
                        '${_adminTx(context, 'Configured · DEMO / MOCK')}',
                    child: ExcludeSemantics(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerLow,
                          border: Border.all(
                            color: Theme.of(context).dividerColor,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(item.icon, color: context.tokens.info),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _adminTx(context, item.title),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _adminTx(context, item.detail),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: context.tokens.success,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            _adminTx(context, 'Integration registry'),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(_adminTx(context, 'INTEGRATION'))),
                DataColumn(label: Text(_adminTx(context, 'PURPOSE'))),
                DataColumn(label: Text(_adminTx(context, 'STATUS'))),
                DataColumn(label: Text(_adminTx(context, 'DATA POLICY'))),
              ],
              rows: [
                for (final item in integrations)
                  DataRow(
                    cells: [
                      DataCell(
                        Text(
                          _adminTx(context, item.name),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      DataCell(Text(_adminTx(context, item.purpose))),
                      DataCell(
                        Text(
                          _adminTx(context, item.status),
                          style: TextStyle(
                            color: context.tokens.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(_adminTx(context, 'Synthetic demo data only')),
                      ),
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
