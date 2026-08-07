// ignore_for_file: unused_element, unused_field, unused_local_variable, unused_import, deprecated_member_use, use_build_context_synchronously
import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/design_system/document_surface.dart';
import '../../core/demo/simulation_engine.dart';
import '../../core/design_system/enterprise_tokens.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../domain/commands/enterprise_command_bus.dart';
import '../../models/domain.dart';
import '../../store/demo_store.dart';

/// Candidate-facing screens use a separate, service-oriented visual language.
/// They read only the selected in-memory demo scenario and intentionally avoid
/// recruiter score, panel, or operational ATS data.

String _c(BuildContext context, String en, String ar) => tx(context, en, ar);

bool _isArabic(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl;

String _demoLabel(BuildContext context) =>
    _c(context, 'DEMO / MOCK', 'تجريبي / محاكاة');

String _ltr(String value) => '\u2066$value\u2069';

String _departmentText(BuildContext context, String value) {
  const arabic = {
    'Clinical Services': 'الخدمات السريرية',
    'IT & Digital': 'تقنية المعلومات والتحول الرقمي',
    'Laboratory': 'المختبرات',
    'Pharmacy': 'الصيدلة',
    'Radiology': 'الأشعة',
    'Nursing': 'التمريض',
    'Finance': 'المالية',
    'Human Resources': 'الموارد البشرية',
    'Operations': 'العمليات',
    'Quality & Safety': 'الجودة والسلامة',
    'Research': 'البحوث',
    'Procurement': 'المشتريات',
    'Facilities': 'المرافق',
    'Patient Experience': 'تجربة المريض',
    'Supply Chain': 'سلسلة الإمداد',
  };
  return _isArabic(context) ? arabic[value] ?? value : value;
}

String _locationText(BuildContext context, String value) {
  const arabic = {
    'Cairo': 'القاهرة',
    'Nasr City': 'مدينة نصر',
    'New Cairo': 'القاهرة الجديدة',
    'Giza': 'الجيزة',
    'Maadi': 'المعادي',
    'Heliopolis': 'مصر الجديدة',
    'Alexandria': 'الإسكندرية',
    'Mansoura': 'المنصورة',
    'Tanta': 'طنطا',
    'Assiut': 'أسيوط',
  };
  return _isArabic(context) ? arabic[value] ?? value : value;
}

String _jobTitleText(BuildContext context, String value) {
  const arabic = {
    'Senior Oncology Nurse': 'ممرض أورام أول',
    'Clinical Data Analyst': 'محلل بيانات سريرية',
    'Laboratory Specialist': 'أخصائي مختبرات',
    'Pediatric ICU Nurse': 'ممرض عناية مركزة للأطفال',
    'Senior Pharmacist': 'صيدلي أول',
    'Radiology Technologist': 'تقني أشعة',
    'Finance Business Partner': 'شريك أعمال مالية',
    'Clinical Research Coordinator': 'منسق أبحاث سريرية',
    'Cybersecurity Analyst': 'محلل أمن سيبراني',
    'Medical Laboratory Technologist': 'تقني مختبر طبي',
    'Procurement Specialist': 'أخصائي مشتريات',
    'Facilities Engineer': 'مهندس مرافق',
  };
  return _isArabic(context) ? arabic[value] ?? value : value;
}

String _skillText(BuildContext context, String value) {
  const arabic = {
    'Oncology nursing': 'تمريض الأورام',
    'BLS': 'دعم الحياة الأساسي',
    'Patient care': 'رعاية المرضى',
    'Communication': 'التواصل',
    'Power BI': 'باور بي آي',
    'SQL': 'إس كيو إل',
    'Python': 'بايثون',
    'PCR': 'تفاعل البوليميراز المتسلسل',
    'LIMS': 'نظام إدارة معلومات المختبر',
    'Quality control': 'مراقبة الجودة',
    'ICU': 'العناية المركزة',
    'Dart': 'دارت',
    'Flutter': 'فلاتر',
    'Data analysis': 'تحليل البيانات',
  };
  return _isArabic(context) ? arabic[value] ?? value : value;
}

String _experienceText(BuildContext context, String value) {
  if (!_isArabic(context)) return value;
  final years = RegExp(r'\d+').firstMatch(value)?.group(0);
  return years == null ? value : '$years سنوات خبرة';
}

String _educationText(BuildContext context, String value) =>
    _isArabic(context) && value == 'BSc' ? 'درجة البكالوريوس' : value;

String _channelText(BuildContext context, String channel) => switch (channel) {
  'All' => _c(context, 'All', 'الكل'),
  'In-App' => _c(context, 'In-App', 'داخل التطبيق'),
  'Email' => _c(context, 'Email', 'البريد الإلكتروني'),
  'SMS' => _c(context, 'SMS', 'رسالة نصية'),
  'WhatsApp' => _c(context, 'WhatsApp', 'واتساب'),
  'Career Site' => _c(context, 'Career Site', 'موقع الوظائف'),
  'LinkedIn' => _c(context, 'LinkedIn', 'لينكدإن'),
  'Facebook' => _c(context, 'Facebook', 'فيسبوك'),
  'Instagram' => _c(context, 'Instagram', 'إنستغرام'),
  _ => channel,
};

String _localizedDate(BuildContext context, DateTime date) {
  const enMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  const arMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  final months = _isArabic(context) ? arMonths : enMonths;
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String _localizedNotificationTitle(
  BuildContext context,
  NotificationItem item,
) {
  if (!_isArabic(context)) return item.title;
  const translations = {
    'Teams meeting created': 'تم إنشاء اجتماع تيمز',
    'Candidate confirmed attendance': 'أكد المرشح الحضور',
    'Assessment passed at 84%': 'تم اجتياز التقييم بنسبة 84٪',
    'Offer sent to candidate': 'تم إرسال العرض إلى المرشح',
    'Candidate updated document': 'حدّث المرشح أحد المستندات',
    'Notification marked read': 'تم تعليم الإشعار كمقروء',
  };
  return translations[item.title] ?? 'تحديث جديد على الطلب';
}

String _localizedNotificationBody(BuildContext context, NotificationItem item) {
  if (!_isArabic(context)) return item.body;
  const translations = {
    'Meeting invitation was delivered.': 'تم تسليم دعوة الاجتماع.',
  };
  final translated = translations[item.body];
  if (translated != null) return translated;
  if (item.body.endsWith(' updated · DEMO / MOCK')) {
    final entity = item.body.replaceFirst(' updated · DEMO / MOCK', '');
    return 'تم تحديث $entity · ${_demoLabel(context)}';
  }
  return 'لديك تحديث جديد متعلق بطلبك. افتح الرسالة لمراجعة التفاصيل.';
}

String _firstName(Candidate candidate) => candidate.name.split(' ').first;

String _roleFor(
  BuildContext context,
  Candidate candidate, {
  Requisition? requisition,
}) {
  if (requisition != null) {
    return _jobTitleText(context, requisition.title);
  }
  if (candidate.id == 'CAN-102') {
    return _c(context, 'Clinical Data Analyst', 'محلل بيانات سريرية');
  }
  if (candidate.department == 'Clinical Services') {
    return _c(
      context,
      'Clinical Services opportunity',
      'فرصة في الخدمات السريرية',
    );
  }
  return _c(
    context,
    '${candidate.department} opportunity',
    'فرصة في ${_departmentText(context, candidate.department)}',
  );
}

String _applicationReference(DemoStore store, Candidate candidate) =>
    store.applicationReferenceFor(candidate);

String _stageText(BuildContext context, Candidate candidate) {
  if (candidate.stage == ApplicationStage.hired || candidate.offerAccepted) {
    return _c(context, 'Offer accepted', 'تم قبول العرض');
  }
  return switch (candidate.stage) {
    ApplicationStage.applied => _c(
      context,
      'Application received',
      'تم استلام الطلب',
    ),
    ApplicationStage.hrReview => _c(context, 'Under review', 'قيد المراجعة'),
    ApplicationStage.shortlisted => _c(
      context,
      'Shortlisted',
      'في القائمة المختصرة',
    ),
    ApplicationStage.interview =>
      candidate.confirmed
          ? _c(context, 'Interview confirmed', 'تم تأكيد المقابلة')
          : _c(context, 'Interview scheduled', 'تم تحديد المقابلة'),
    ApplicationStage.offer => _c(context, 'Offer received', 'تم استلام العرض'),
    ApplicationStage.hired => _c(context, 'Offer accepted', 'تم قبول العرض'),
    ApplicationStage.rejected => _c(
      context,
      'Application closed',
      'تم إغلاق الطلب',
    ),
  };
}

Color _stageColor(BuildContext context, Candidate candidate) =>
    switch (candidate.stage) {
      ApplicationStage.applied ||
      ApplicationStage.hrReview => context.tokens.info,
      ApplicationStage.shortlisted => Theme.of(context).colorScheme.tertiary,
      ApplicationStage.interview =>
        candidate.confirmed ? context.tokens.success : context.tokens.warning,
      ApplicationStage.offer => context.tokens.warning,
      ApplicationStage.hired => context.tokens.success,
      ApplicationStage.rejected => context.tokens.textSecondary,
    };

IconData _stageIcon(Candidate candidate) => switch (candidate.stage) {
  ApplicationStage.applied ||
  ApplicationStage.hrReview => Icons.article_outlined,
  ApplicationStage.shortlisted => Icons.workspace_premium_outlined,
  ApplicationStage.interview => Icons.event_available_outlined,
  ApplicationStage.offer => Icons.description_outlined,
  ApplicationStage.hired => Icons.verified_outlined,
  ApplicationStage.rejected => Icons.archive_outlined,
};

class CandidateContextBar extends StatelessWidget {
  const CandidateContextBar({super.key, required this.store});

  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final candidate = store.candidatePortalCandidate;
    final requisition = store.applicationRequisitionFor(candidate);
    final color = _stageColor(context, candidate);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final identity = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CandidateAvatar(name: candidate.name, size: 40),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      candidate.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_roleFor(context, candidate, requisition: requisition)} · '
                      '${_ltr(_applicationReference(store, candidate))}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          final scenario = SizedBox(
            width: box.maxWidth < 560 ? double.infinity : 232,
            child: DropdownButtonFormField<String>(
              key: ValueKey(candidate.id),
              initialValue: candidate.id,
              isExpanded: true,
              decoration: InputDecoration(
                isDense: true,
                labelText: _c(context, 'Demo application', 'طلب تجريبي'),
              ),
              items: store.candidatePortalScenarios
                  .map(
                    (item) => DropdownMenuItem(
                      value: item.id,
                      child: Text(
                        '${_firstName(item)} · ${_stageText(context, item)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) store.selectCandidatePortalScenario(value);
              },
            ),
          );
          final status = StatusPill(_stageText(context, candidate), color);

          return box.maxWidth < 760
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    identity,
                    const SizedBox(height: 12),
                    Row(children: [status, const Spacer()]),
                    const SizedBox(height: 12),
                    scenario,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: identity),
                    const SizedBox(width: 14),
                    status,
                    const SizedBox(width: 14),
                    scenario,
                  ],
                );
        },
      ),
    );
  }
}

class CandidateCareerHome extends StatelessWidget {
  const CandidateCareerHome({super.key, required this.store});

  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final candidate = store.candidatePortalCandidate;
    final requisition = store.applicationRequisitionFor(candidate);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
            gradient: LinearGradient(
              colors: [Brand.teal.withValues(alpha: 0.9), Brand.teal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                _c(
                  context,
                  'Welcome back, ${_firstName(candidate)}',
                  'مرحبًا بعودتك، ${_firstName(candidate)}',
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _c(
                  context,
                  'Discover your next career move at 57357.',
                  'اكتشف خطوتك المهنية التالية في 57357.',
                ),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        CandidateContextBar(store: store),
        const SizedBox(height: 24),
        _CandidateNextAction(store: store, candidate: candidate),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, box) {
            final activeApplication = Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: context.tokens.surfaceBase,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.tokens.borderSubtle),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _c(context, 'Your Active Application', 'طلبك الحالي'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: context.tokens.textPrimary,
                        ),
                      ),
                      Chip(
                        label: Text(_stageText(context, candidate)),
                        backgroundColor: _stageColor(context, candidate).withValues(alpha: 0.1),
                        labelStyle: TextStyle(
                          color: _stageColor(context, candidate),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: context.tokens.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(_stageIcon(candidate), color: Brand.teal),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _roleFor(context, candidate, requisition: requisition),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: context.tokens.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_departmentText(context, candidate.department)} · '
                              '${_locationText(context, 'Cairo')} · '
                              '${_c(context, 'Full-time', 'دوام كامل')}',
                              style: TextStyle(color: context.tokens.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _CandidateProgress(
                    candidate: candidate,
                    appliedAt: store.applicationDateFor(candidate),
                  ),
                ],
              ),
            );

            final recommendedJobs = Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: context.tokens.surfaceBase,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.tokens.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _c(context, 'Recommended for you', 'موصى به لك'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: context.tokens.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildJobCard(context, 'Clinical Data Analyst', 'Research', 'Hybrid'),
                  const Divider(),
                  _buildJobCard(context, 'Healthcare Administrator', 'Operations', 'On-site'),
                  const Divider(),
                  _buildJobCard(context, 'Senior Quality Specialist', 'Quality & Safety', 'Hybrid'),
                ],
              ),
            );

            if (box.maxWidth > 800) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: activeApplication),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: recommendedJobs),
                ],
              );
            }
            return Column(
              children: [
                activeApplication,
                const SizedBox(height: 24),
                recommendedJobs,
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildJobCard(BuildContext context, String title, String department, String location) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: context.tokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.work_outline, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _jobTitleText(context, title),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_departmentText(context, department)} • ${_locationText(context, location)}',
                  style: TextStyle(color: context.tokens.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_border, size: 20),
            onPressed: () {},
          )
        ],
      ),
    );
  }
}

class _CandidateNextAction extends StatelessWidget {
  const _CandidateNextAction({required this.store, required this.candidate});

  final DemoStore store;
  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    final needsConfirmation =
        candidate.stage == ApplicationStage.interview && !candidate.confirmed;
    final confirmed =
        candidate.stage == ApplicationStage.interview && candidate.confirmed;
    final title = needsConfirmation
        ? _c(
            context,
            'Confirm your interview attendance',
            'أكّد حضورك للمقابلة',
          )
        : confirmed
        ? _c(context, 'Your interview is confirmed', 'تم تأكيد مقابلتك')
        : candidate.stage == ApplicationStage.offer
        ? _c(context, 'Review your employment offer', 'راجع عرض العمل الخاص بك')
        : candidate.stage == ApplicationStage.hired
        ? _c(
            context,
            'Complete your onboarding documents',
            'أكمل مستندات بدء العمل',
          )
        : _c(
            context,
            'Your application is moving forward',
            'طلبك يتقدم في المسار',
          );
    final description = needsConfirmation
        ? _c(
            context,
            'Tuesday, 16 September · 10:00 AM Africa/Cairo · Microsoft Teams (Demo)',
            'الثلاثاء، 16 سبتمبر · 10:00 صباحًا بتوقيت القاهرة · مايكروسوفت تيمز (تجريبي)',
          )
        : confirmed
        ? _c(
            context,
            'Your recruitment team has your confirmation. Join five minutes before the scheduled time.',
            'فريق التوظيف استلم تأكيدك. انضم قبل الموعد بخمس دقائق.',
          )
        : _nextStepDescription(context, candidate);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Brand.navy,
        borderRadius: BorderRadius.circular(10),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _c(context, 'YOUR NEXT STEP', 'خطوتك التالية'),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: .8,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(description, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Text(
                '${_c(context, 'Recruitment support', 'دعم التوظيف')} · '
                'careers@57357.org · ${_demoLabel(context)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          );
          final action = needsConfirmation
              ? FilledButton.icon(
                  onPressed: () => store.confirm(candidate),
                  style: FilledButton.styleFrom(
                    backgroundColor: Brand.gold,
                    foregroundColor: Brand.navy,
                  ),
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                    _c(context, 'Confirm attendance', 'تأكيد الحضور'),
                  ),
                )
              : confirmed
              ? OutlinedButton.icon(
                  onPressed: () => _showDemoToast(
                    context,
                    _c(
                      context,
                      'Appointment details opened',
                      'تم فتح تفاصيل الموعد',
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.event_note_outlined),
                  label: Text(_c(context, 'View appointment', 'عرض الموعد')),
                )
              : OutlinedButton.icon(
                  onPressed: () => _showDemoToast(
                    context,
                    _c(
                      context,
                      'Application workspace opened',
                      'تم فتح مساحة الطلب',
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(
                    _c(context, 'View next step', 'عرض الخطوة التالية'),
                  ),
                );
          return box.maxWidth < 700
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [copy, const SizedBox(height: 18), action],
                )
              : Row(
                  children: [
                    Expanded(child: copy),
                    const SizedBox(width: 20),
                    action,
                  ],
                );
        },
      ),
    );
  }
}

class CandidateJobsWorkspace extends StatefulWidget {
  const CandidateJobsWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<CandidateJobsWorkspace> createState() => _CandidateJobsWorkspaceState();
}

class _CandidateJobsWorkspaceState extends State<CandidateJobsWorkspace> {
  String query = '';
  String department = 'All';
  String sort = 'Newest';

  @override
  Widget build(BuildContext context) {
    final departments = {
      'All',
      ...widget.store.requisitions.map((job) => job.department),
    }.toList();
    final jobs =
        widget.store.requisitions.where((job) {
          final matchesSearch =
              query.isEmpty ||
              '${job.title} ${_jobTitleText(context, job.title)} '
                      '${job.department} ${_departmentText(context, job.department)} '
                      '${job.location} ${_locationText(context, job.location)} '
                      '${job.skills.join(' ')} '
                      '${job.skills.map((skill) => _skillText(context, skill)).join(' ')}'
                  .toLowerCase()
                  .contains(query.toLowerCase());
          return job.stage == RequisitionStage.published &&
              matchesSearch &&
              (department == 'All' || job.department == department);
        }).toList()..sort(
          (a, b) => sort == 'Closing soon'
              ? a.expiry.compareTo(b.expiry)
              : b.id.compareTo(a.id),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CandidatePageHeader(
          eyebrow: _c(context, 'Explore opportunities', 'استكشف الفرص'),
          title: _c(context, 'Find a role with purpose', 'ابحث عن دور له معنى'),
          subtitle: _c(
            context,
            'Search opportunities supporting children and families at CCHE 57357.',
            'ابحث عن فرص تدعم الأطفال والعائلات في مستشفى 57357.',
          ),
        ),
        CandidateContextBar(store: widget.store),
        const SizedBox(height: 16),
        _CareerSearchBar(
          resultCount: jobs.length,
          query: query,
          onQueryChanged: (value) => setState(() => query = value),
          department: department,
          departments: departments,
          onDepartmentChanged: (value) => setState(() => department = value),
          sort: sort,
          onSortChanged: (value) => setState(() => sort = value),
        ),
        const SizedBox(height: 16),
        if (jobs.isEmpty)
          _CareerSurface(
            child: _InlineEmpty(
              icon: Icons.search_off_outlined,
              title: _c(
                context,
                'No roles match your search',
                'لا توجد وظائف مطابقة لبحثك',
              ),
              message: _c(
                context,
                'Try another specialty, department, or keyword.',
                'جرّب تخصصًا أو قسمًا أو كلمة مفتاحية أخرى.',
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, box) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: box.maxWidth >= 880 ? 2 : 1,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: box.maxWidth >= 880 ? 282 : 260,
              ),
              itemCount: jobs.length,
              itemBuilder: (_, index) =>
                  _JobResult(store: widget.store, job: jobs[index]),
            ),
          ),
      ],
    );
  }
}

class _CareerSearchBar extends StatelessWidget {
  const _CareerSearchBar({
    required this.resultCount,
    required this.query,
    required this.onQueryChanged,
    required this.department,
    required this.departments,
    required this.onDepartmentChanged,
    required this.sort,
    required this.onSortChanged,
  });

  final int resultCount;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final String department;
  final List<String> departments;
  final ValueChanged<String> onDepartmentChanged;
  final String sort;
  final ValueChanged<String> onSortChanged;

  @override
  Widget build(BuildContext context) => _CareerSurface(
    padding: const EdgeInsets.all(14),
    child: LayoutBuilder(
      builder: (context, box) {
        final search = TextField(
          onChanged: onQueryChanged,
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search),
            hintText: _c(
              context,
              'Search jobs, specialties or locations',
              'ابحث عن وظائف أو تخصصات أو مواقع',
            ),
          ),
        );
        final filters = Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(
              width: 180,
              child: DropdownButtonFormField<String>(
                initialValue: department,
                isExpanded: true,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: _c(context, 'Department', 'القسم'),
                ),
                items: departments
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(
                          item == 'All'
                              ? _c(context, 'All departments', 'كل الأقسام')
                              : _departmentText(context, item),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) onDepartmentChanged(value);
                },
              ),
            ),
            SizedBox(
              width: 190,
              child: DropdownButtonFormField<String>(
                initialValue: sort,
                isExpanded: true,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: _c(context, 'Sort', 'ترتيب'),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'Newest',
                    child: Text(
                      _c(context, 'Newest', 'الأحدث'),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Closing soon',
                    child: Text(
                      _c(context, 'Closing soon', 'الأقرب لانتهاء التقديم'),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) onSortChanged(value);
                },
              ),
            ),
          ],
        );
        return box.maxWidth < 760
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$resultCount ${_c(context, 'opportunities', 'فرص')}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  search,
                  const SizedBox(height: 10),
                  filters,
                ],
              )
            : Row(
                children: [
                  Text(
                    '$resultCount ${_c(context, 'opportunities', 'فرص')}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: search),
                  const SizedBox(width: 16),
                  filters,
                ],
              );
      },
    ),
  );
}

class _JobResult extends StatelessWidget {
  const _JobResult({required this.store, required this.job});

  final DemoStore store;
  final Requisition job;

  @override
  Widget build(BuildContext context) => _CareerSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _jobTitleText(context, job.title),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: () => _showDemoToast(
                context,
                _c(
                  context,
                  'Job saved to your demo list',
                  'تم حفظ الوظيفة في قائمتك التجريبية',
                ),
              ),
              tooltip: _c(context, 'Save job', 'حفظ الوظيفة'),
              icon: const Icon(Icons.bookmark_border),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${_departmentText(context, job.department)} · '
          '${_locationText(context, job.location)} · '
          '${_c(context, 'Full-time', 'دوام كامل')}',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: job.skills
              .take(3)
              .map((skill) => _SkillTag(_skillText(context, skill)))
              .toList(),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, box) => box.maxWidth < 360
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${_c(context, 'Closes', 'ينتهي التقديم')} '
                      '${_localizedDate(context, job.expiry)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.tokens.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: () => _apply(context),
                      child: Text(_c(context, 'Apply', 'قدّم الآن')),
                    ),
                    TextButton(
                      onPressed: () => _showDetails(context),
                      child: Text(
                        _c(context, 'View role details', 'عرض تفاصيل الوظيفة'),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_c(context, 'Closes', 'ينتهي التقديم')} '
                        '${_localizedDate(context, job.expiry)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: context.tokens.textSecondary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _showDetails(context),
                      child: Text(_c(context, 'View details', 'عرض التفاصيل')),
                    ),
                    const SizedBox(width: 6),
                    FilledButton(
                      onPressed: () => _apply(context),
                      child: Text(_c(context, 'Apply', 'قدّم الآن')),
                    ),
                  ],
                ),
        ),
      ],
    ),
  );

  void _showDetails(BuildContext context) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(_jobTitleText(context, job.title)),
      content: Text(
        '${_departmentText(context, job.department)} · '
        '${_locationText(context, job.location)}\n\n'
        '${job.skills.map((skill) => _skillText(context, skill)).join(' · ')}'
        '\n\n${_c(context, 'Demonstration vacancy information', 'معلومات وظيفة تجريبية')} '
        '· ${_demoLabel(context)}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_c(context, 'Close', 'إغلاق')),
        ),
      ],
    ),
  );

  Future<void> _apply(BuildContext context) async {
    final result = await showDialog<CandidateApplicationResult>(
      context: context,
      builder: (context) => _CandidateApplyDialog(store: store, job: job),
    );
    if (result == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) =>
          _CandidateApplicationResultDialog(result: result, job: job),
    );
  }
}

class _CandidateApplyDialog extends StatefulWidget {
  const _CandidateApplyDialog({required this.store, required this.job});

  final DemoStore store;
  final Requisition job;

  @override
  State<_CandidateApplyDialog> createState() => _CandidateApplyDialogState();
}

class _CandidateApplyDialogState extends State<_CandidateApplyDialog> {
  late final TextEditingController _emailController;
  bool _quickApply = false;
  String _source = 'Career Site';
  bool _submitting = false;
  String? _error;

  Candidate get _candidate => widget.store.candidatePortalCandidate;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: _candidate.email);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alreadyApplied = widget.store.hasAppliedTo(_candidate, widget.job);
    return AlertDialog(
      title: Text(
        _c(context, 'Apply for this opportunity', 'التقديم على هذه الفرصة'),
      ),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _jobTitleText(context, widget.job.title),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '${_departmentText(context, widget.job.department)} · '
                '${_locationText(context, widget.job.location)}',
                style: TextStyle(color: context.tokens.textSecondary),
              ),
              const SizedBox(height: 18),
              Text(
                _c(context, 'Choose how to apply', 'اختر طريقة التقديم'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.account_circle_outlined),
                    label: Text(_c(context, 'Use my profile', 'استخدام ملفي')),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.bolt_outlined),
                    label: Text(_c(context, 'Quick Apply', 'تقديم سريع')),
                  ),
                ],
                selected: {_quickApply},
                onSelectionChanged: (value) => setState(() {
                  _quickApply = value.first;
                  _error = null;
                }),
              ),
              const SizedBox(height: 16),
              if (_quickApply) ...[
                StateNotice(
                  title: _c(
                    context,
                    'Duplicate profile check',
                    'التحقق من تكرار الملف',
                  ),
                  message: _c(
                    context,
                    'This email matches your existing 57357 profile. The application will be linked without creating another candidate profile · DEMO / MOCK.',
                    'هذا البريد مطابق لملفك الحالي في 57357. سيتم ربط الطلب دون إنشاء ملف مرشح آخر · تجريبي.',
                  ),
                  tone: StateNoticeTone.info,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: InputDecoration(
                    labelText: _c(
                      context,
                      'Email address',
                      'البريد الإلكتروني',
                    ),
                    prefixIcon: const Icon(Icons.alternate_email),
                  ),
                ),
              ] else
                _ProfileApplySummary(candidate: _candidate),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _source,
                decoration: InputDecoration(
                  labelText: _c(
                    context,
                    'Application source (Demo)',
                    'مصدر التقديم (تجريبي)',
                  ),
                  prefixIcon: const Icon(Icons.campaign_outlined),
                ),
                items:
                    const ['Career Site', 'LinkedIn', 'Facebook', 'Instagram']
                        .map(
                          (source) => DropdownMenuItem(
                            value: source,
                            child: Text(_channelText(context, source)),
                          ),
                        )
                        .toList(growable: false),
                onChanged: (value) {
                  if (value != null) setState(() => _source = value);
                },
              ),
              if (alreadyApplied) ...[
                const SizedBox(height: 12),
                StateNotice(
                  title: _c(
                    context,
                    'Application already exists',
                    'يوجد طلب بالفعل',
                  ),
                  message: _c(
                    context,
                    'Submitting again will return your existing reference and create an auditable duplicate-detection event.',
                    'سيعرض الإرسال مرة أخرى مرجعك الحالي وينشئ حدث اكتشاف تكرار قابلًا للمراجعة.',
                  ),
                  tone: StateNoticeTone.warning,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                StateNotice(
                  title: _c(context, 'Unable to submit', 'تعذر الإرسال'),
                  message: _error!,
                  tone: StateNoticeTone.error,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const DemoBadge(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _c(
                        context,
                        'No external site, email, or document service is contacted.',
                        'لا يتم الاتصال بأي موقع أو بريد أو خدمة مستندات خارجية.',
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        color: context.tokens.textTertiary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context),
          child: Text(_c(context, 'Cancel', 'إلغاء')),
        ),
        FilledButton.icon(
          onPressed: _submitting ? null : _submit,
          icon: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_outlined),
          label: Text(
            alreadyApplied
                ? _c(context, 'Check application', 'التحقق من الطلب')
                : _c(context, 'Submit application', 'إرسال الطلب'),
          ),
        ),
      ],
    );
  }

  void _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    
    // Simulate AI parsing delay if using Quick Apply
    if (_quickApply) {
      await SimulationEngine.simulateAiProcessing(
        taskName: 'Parsing Resume and Extracting Skills',
        computation: () {},
      );
    }
    
    try {
      final result = widget.store.applyForRequisition(
        candidate: _candidate,
        requisition: widget.job,
        email: _emailController.text,
        source: _source,
        quickApply: _quickApply,
      );
      if (mounted) Navigator.pop(context, result);
    } catch (error) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = '$error';
        });
      }
    }
  }
}

class _ProfileApplySummary extends StatelessWidget {
  const _ProfileApplySummary({required this.candidate});
  final Candidate candidate;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.tokens.surfaceSubtle,
      border: Border.all(color: context.tokens.borderSubtle),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        CandidateAvatar(name: candidate.name, size: 38),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                candidate.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                '${candidate.email} · ${_c(context, 'CV attached', 'السيرة الذاتية مرفقة')}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: context.tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
        StatusPill(
          _c(context, 'Profile ready', 'الملف جاهز'),
          context.tokens.success,
        ),
      ],
    ),
  );
}

class _CandidateApplicationResultDialog extends StatelessWidget {
  const _CandidateApplicationResultDialog({
    required this.result,
    required this.job,
  });

  final CandidateApplicationResult result;
  final Requisition job;

  @override
  Widget build(BuildContext context) {
    final duplicateApplication = result.duplicateApplication;
    final duplicateProfile = result.duplicateProfileDetected;
    return AlertDialog(
      icon: Icon(
        duplicateApplication ? Icons.info_outline : Icons.check_circle_outline,
        size: 40,
        color: duplicateApplication
            ? context.tokens.info
            : context.tokens.success,
      ),
      title: Text(
        duplicateApplication
            ? _c(context, 'Application already on file', 'الطلب مسجل بالفعل')
            : _c(context, 'Application received', 'تم استلام الطلب'),
      ),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              duplicateApplication
                  ? _c(
                      context,
                      'We found your existing application for ${_jobTitleText(context, job.title)}. No duplicate application was created.',
                      'وجدنا طلبك الحالي لوظيفة ${_jobTitleText(context, job.title)}. لم يتم إنشاء طلب مكرر.',
                    )
                  : _c(
                      context,
                      'Your application for ${_jobTitleText(context, job.title)} is now visible across your timeline and the recruitment workspace.',
                      'أصبح طلبك لوظيفة ${_jobTitleText(context, job.title)} ظاهرًا في مسارك الزمني ومساحة التوظيف.',
                    ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: context.tokens.borderSubtle),
              ),
              child: Column(
                children: [
                  Text(
                    _c(context, 'Application reference', 'مرجع الطلب'),
                    style: TextStyle(
                      fontSize: 11,
                      color: context.tokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    _ltr(result.applicationId),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_c(context, 'Source', 'المصدر')} · ${_channelText(context, result.source)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            if (duplicateProfile) ...[
              const SizedBox(height: 12),
              StateNotice(
                title: _c(
                  context,
                  'Existing profile linked safely',
                  'تم ربط الملف الحالي بأمان',
                ),
                message: _c(
                  context,
                  'Duplicate email detection prevented another candidate profile. HR can see the auditable demo event.',
                  'منع اكتشاف البريد المكرر إنشاء ملف مرشح آخر. يمكن للموارد البشرية رؤية الحدث التجريبي في سجل المراجعة.',
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_c(context, 'Done', 'تم')),
        ),
      ],
    );
  }
}

class _SkillTag extends StatelessWidget {
  const _SkillTag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: context.tokens.surfaceStrong,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 12, color: context.tokens.textPrimary),
    ),
  );
}

class CandidateApplicationsWorkspace extends StatelessWidget {
  const CandidateApplicationsWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final candidate = store.candidatePortalCandidate;
    final requisition = store.applicationRequisitionFor(candidate);
    final recentApplicationEvent = store.activityTimeline
        .where(
          (item) =>
              item.entity == candidate.id &&
              item.action.toLowerCase().contains('application'),
        )
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CandidatePageHeader(
          eyebrow: _c(context, 'My applications', 'طلباتي'),
          title: _c(context, 'Application activity', 'نشاط الطلب'),
          subtitle: _c(
            context,
            'Follow each opportunity and complete any requested next step.',
            'تابع كل فرصة وأكمل أي خطوة مطلوبة منك.',
          ),
        ),
        CandidateContextBar(store: store),
        const SizedBox(height: 16),
        _CareerSurface(
          title: _c(context, 'Active application', 'الطلب الحالي'),
          subtitle: _c(
            context,
            'One selected demo application · details update as you change the context above',
            'طلب تجريبي محدد · تتغير التفاصيل عند تغيير السياق أعلاه',
          ),
          child: _ApplicationCard(store: store, candidate: candidate),
        ),
        if (recentApplicationEvent != null) ...[
          const SizedBox(height: 12),
          StateNotice(
            title: _c(
              context,
              'Application timeline updated',
              'تم تحديث المسار الزمني للطلب',
            ),
            message:
                '${recentApplicationEvent.action} · ${_localizedDate(context, recentApplicationEvent.time)} · ${_demoLabel(context)}',
          ),
        ],
        const SizedBox(height: 16),
        _CareerSurface(
          title: _roleFor(context, candidate, requisition: requisition),
          subtitle:
              '${_departmentText(context, candidate.department)} · '
              '${_locationText(context, 'Cairo')} · '
              '${_c(context, 'application timeline', 'المسار الزمني للطلب')}',
          child: _CandidateProgress(
            candidate: candidate,
            appliedAt: store.applicationDateFor(candidate),
            detailed: true,
          ),
        ),
      ],
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.store, required this.candidate});

  final DemoStore store;
  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    final next =
        candidate.stage == ApplicationStage.interview && !candidate.confirmed
        ? _c(context, 'Confirm attendance', 'تأكيد الحضور')
        : candidate.stage == ApplicationStage.offer
        ? _c(context, 'Review offer', 'مراجعة العرض')
        : candidate.stage == ApplicationStage.hired
        ? _c(context, 'Complete documents', 'إكمال المستندات')
        : _c(context, 'View update', 'عرض التحديث');
    return LayoutBuilder(
      builder: (context, box) {
        final details = [
          _ApplicationFact(
            _c(context, 'Status', 'الحالة'),
            StatusPill(
              _stageText(context, candidate),
              _stageColor(context, candidate),
            ),
          ),
          _ApplicationFact(
            _c(context, 'Submitted', 'تاريخ التقديم'),
            Text(
              store.applicationDateFor(candidate) == null
                  ? _c(context, 'Not available', 'غير متاح')
                  : _localizedDate(
                      context,
                      store.applicationDateFor(candidate)!,
                    ),
            ),
          ),
          _ApplicationFact(
            _c(context, 'Reference', 'المرجع'),
            Text(
              _ltr(_applicationReference(store, candidate)),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ];
        final action = FilledButton.icon(
          onPressed: () =>
              _showDemoToast(context, '$next · ${_demoLabel(context)}'),
          icon: Icon(_stageIcon(candidate), size: 18),
          label: Text(next),
        );
        return box.maxWidth < 1180
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _roleFor(
                      context,
                      candidate,
                      requisition: store.applicationRequisitionFor(candidate),
                    ),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  ...details.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: item,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(width: double.infinity, child: action),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      _roleFor(
                        context,
                        candidate,
                        requisition: store.applicationRequisitionFor(candidate),
                      ),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  ...details.map((item) => Expanded(flex: 2, child: item)),
                  const SizedBox(width: 12),
                  action,
                ],
              );
      },
    );
  }
}

class _ApplicationFact extends StatelessWidget {
  const _ApplicationFact(this.label, this.value);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 12, color: context.tokens.textSecondary),
      ),
      const SizedBox(height: 5),
      value,
    ],
  );
}

class CandidateInterviewWorkspace extends StatelessWidget {
  const CandidateInterviewWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final candidate = store.candidatePortalCandidate;
    final hasInterview =
        candidate.stage.index >= ApplicationStage.interview.index &&
        candidate.stage != ApplicationStage.rejected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CandidatePageHeader(
          eyebrow: _c(context, 'Your appointment', 'موعدك'),
          title: hasInterview
              ? _c(context, 'Prepare for your interview', 'استعد لمقابلتك')
              : _c(context, 'Interview updates', 'تحديثات المقابلة'),
          subtitle: _c(
            context,
            'Everything you need for a respectful, well-prepared appointment.',
            'كل ما تحتاجه لموعد واضح ومريح.',
          ),
        ),
        CandidateContextBar(store: store),
        const SizedBox(height: 16),
        if (!hasInterview)
          _CareerSurface(
            child: _InlineEmpty(
              icon: Icons.event_available_outlined,
              title: _c(
                context,
                'No interview is scheduled yet',
                'لم يتم تحديد مقابلة بعد',
              ),
              message: _c(
                context,
                'We will notify you when your application reaches this step.',
                'سنبلغك عند وصول طلبك إلى هذه المرحلة.',
              ),
            ),
          )
        else ...[
          _InterviewAppointment(store: store, candidate: candidate),
          const SizedBox(height: 16),
          _CandidateAssessmentCard(store: store, candidate: candidate),
          const SizedBox(height: 16),
          _CareerSurface(
            title: _c(context, 'Before you join', 'قبل الانضمام'),
            subtitle: _c(
              context,
              'A short checklist helps your conversation run smoothly.',
              'قائمة قصيرة تساعد على سير المقابلة بسلاسة.',
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CheckLine(
                  _c(
                    context,
                    'Check your camera, microphone, and internet connection.',
                    'تأكد من الكاميرا والميكروفون واتصال الإنترنت.',
                  ),
                ),
                _CheckLine(
                  _c(
                    context,
                    'Join five minutes before your scheduled time.',
                    'انضم قبل الموعد بخمس دقائق.',
                  ),
                ),
                _CheckLine(
                  _c(
                    context,
                    'Prepare examples relevant to the role and your experience.',
                    'حضّر أمثلة مرتبطة بالدور وخبرتك.',
                  ),
                ),
                _CheckLine(
                  _c(
                    context,
                    'Contact recruitment if you need accessibility support.',
                    'تواصل مع التوظيف إذا احتجت إلى دعم لإتاحة الوصول.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _InterviewAppointment extends StatelessWidget {
  const _InterviewAppointment({required this.store, required this.candidate});

  final DemoStore store;
  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    final completed = candidate.stage.index > ApplicationStage.interview.index;
    final dateTile = Container(
      width: 112,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: context.tokens.surfaceSubtle,
        border: Border.all(color: context.tokens.borderSubtle),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            _c(context, 'TUE', 'الثلاثاء'),
            style: TextStyle(
              fontSize: 11,
              color: context.tokens.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '16',
            style: TextStyle(
              fontSize: 30,
              color: context.tokens.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _c(context, 'SEP 2026', 'سبتمبر 2026'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: context.tokens.textSecondary),
          ),
        ],
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _roleFor(context, candidate),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 5),
        Text(
          completed
              ? _c(
                  context,
                  'Interview completed · feedback is under review',
                  'اكتملت المقابلة · الملاحظات قيد المراجعة',
                )
              : _c(
                  context,
                  '10:00 AM Africa/Cairo · 45 minutes',
                  '10:00 صباحًا بتوقيت القاهرة · 45 دقيقة',
                ),
        ),
        const SizedBox(height: 12),
        _MeetingFact(
          Icons.person_outline,
          _c(context, 'Recruitment host', 'منسقة المقابلة'),
          _c(
            context,
            'Nadia Adel · Talent Acquisition',
            'نادية عادل · استقطاب المواهب',
          ),
        ),
        const SizedBox(height: 8),
        _MeetingFact(
          Icons.videocam_outlined,
          _c(context, 'Format', 'النوع'),
          _c(
            context,
            'Microsoft Teams · DEMO / MOCK',
            'مايكروسوفت تيمز · تجريبي',
          ),
        ),
        const SizedBox(height: 8),
        _MeetingFact(
          Icons.accessibility_new_outlined,
          _c(context, 'Accessibility', 'إتاحة الوصول'),
          _c(
            context,
            'Request support from recruitment',
            'اطلب الدعم من فريق التوظيف',
          ),
        ),
      ],
    );

    return _CareerSurface(
      title: _c(context, 'Interview appointment', 'موعد المقابلة'),
      subtitle: completed
          ? _c(context, 'Appointment record', 'سجل الموعد')
          : _c(
              context,
              'Please confirm or request assistance',
              'يرجى التأكيد أو طلب المساعدة',
            ),
      action: StatusPill(
        completed
            ? _c(context, 'Completed', 'اكتملت')
            : candidate.confirmed
            ? _c(context, 'Confirmed', 'تم التأكيد')
            : _c(context, 'Response needed', 'تأكيد مطلوب'),
        completed || candidate.confirmed
            ? context.tokens.success
            : context.tokens.warning,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final actions = completed
              ? OutlinedButton.icon(
                  onPressed: () => _showDemoToast(
                    context,
                    _c(
                      context,
                      'Interview record opened',
                      'تم فتح سجل المقابلة',
                    ),
                  ),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: Text(_c(context, 'View appointment', 'عرض الموعد')),
                )
              : candidate.confirmed
              ? OutlinedButton.icon(
                  onPressed: () => _showDemoToast(
                    context,
                    _c(
                      context,
                      'Calendar invitation opened · DEMO / MOCK',
                      'تم فتح دعوة التقويم · تجريبي',
                    ),
                  ),
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(_c(context, 'Add to calendar', 'إضافة للتقويم')),
                )
              : FilledButton.icon(
                  onPressed: () => store.confirm(candidate),
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                    _c(context, 'Confirm attendance', 'تأكيد الحضور'),
                  ),
                );
          return box.maxWidth < 720
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    dateTile,
                    const SizedBox(height: 18),
                    details,
                    const SizedBox(height: 20),
                    actions,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    dateTile,
                    const SizedBox(width: 20),
                    Expanded(child: details),
                    const SizedBox(width: 20),
                    actions,
                  ],
                );
        },
      ),
    );
  }
}

class _CandidateAssessmentCard extends StatelessWidget {
  const _CandidateAssessmentCard({
    required this.store,
    required this.candidate,
  });

  final DemoStore store;
  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    final completed = candidate.assessmentScore > 0;
    return _CareerSurface(
      title: _c(context, 'Online assessment', 'التقييم الإلكتروني'),
      subtitle: _c(
        context,
        'Clinical and role-readiness assessment · DEMO / MOCK',
        'تقييم الاستعداد السريري والوظيفي · تجريبي / محاكاة',
      ),
      action: StatusPill(
        completed
            ? _c(context, 'Passed · 84%', 'اجتاز · 84٪')
            : _c(context, 'Ready to start', 'جاهز للبدء'),
        completed ? context.tokens.success : context.tokens.info,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final summary = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                completed
                    ? _c(
                        context,
                        'Assessment completed successfully',
                        'تم إكمال التقييم بنجاح',
                      )
                    : _c(
                        context,
                        'General Aptitude & Clinical Safety',
                        'القدرات العامة والسلامة السريرية',
                      ),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                completed
                    ? _c(
                        context,
                        'Your score is stored in your candidate profile and is included in the final hiring evaluation.',
                        'تم حفظ درجتك في ملف المرشح وإدراجها ضمن التقييم النهائي للتوظيف.',
                      )
                    : _c(
                        context,
                        '12 mock questions · 20 minutes · one attempt in this demo session',
                        '12 سؤالًا تجريبيًا · 20 دقيقة · محاولة واحدة في جلسة العرض',
                      ),
                style: TextStyle(color: context.tokens.textSecondary),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SkillTag(_c(context, 'Patient safety', 'سلامة المرضى')),
                  _SkillTag(_c(context, 'Reasoning', 'الاستدلال')),
                  _SkillTag(_c(context, 'Role scenarios', 'مواقف وظيفية')),
                ],
              ),
            ],
          );
          final action = completed
              ? OutlinedButton.icon(
                  onPressed: () => _showDemoToast(
                    context,
                    _c(
                      context,
                      'Assessment result opened · DEMO / MOCK',
                      'تم فتح نتيجة التقييم · تجريبي / محاكاة',
                    ),
                  ),
                  icon: const Icon(Icons.analytics_outlined),
                  label: Text(_c(context, 'View result', 'عرض النتيجة')),
                )
              : FilledButton.icon(
                  onPressed: () => _confirmAssessment(context),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(
                    _c(context, 'Complete assessment', 'إكمال التقييم'),
                  ),
                );
          return box.maxWidth < 680
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [summary, const SizedBox(height: 18), action],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: summary),
                    const SizedBox(width: 24),
                    action,
                  ],
                );
        },
      ),
    );
  }

  void _confirmAssessment(BuildContext context) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.fact_check_outlined),
      title: Text(
        _c(context, 'Complete mock assessment?', 'إكمال التقييم التجريبي؟'),
      ),
      content: Text(
        _c(
          context,
          'The demo assessment will be auto-scored at 84% (Pass). No external assessment provider is contacted.',
          'سيتم احتساب نتيجة التقييم التجريبي تلقائيًا بنسبة 84٪ (اجتاز). لن يتم الاتصال بأي مزود تقييم خارجي.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(_c(context, 'Cancel', 'إلغاء')),
        ),
        FilledButton(
          onPressed: () {
            store.completeAssessment(candidate);
            Navigator.pop(dialogContext);
          },
          child: Text(_c(context, 'Complete assessment', 'إكمال التقييم')),
        ),
      ],
    ),
  );
}

class _MeetingFact extends StatelessWidget {
  const _MeetingFact(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 17, color: Theme.of(context).colorScheme.tertiary),
      const SizedBox(width: 8),
      Expanded(
        child: RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style.copyWith(fontSize: 13),
            children: [
              TextSpan(
                text: '$label · ',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: value),
            ],
          ),
        ),
      ),
    ],
  );
}

class _CheckLine extends StatelessWidget {
  const _CheckLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check_circle_outline,
          size: 18,
          color: context.tokens.success,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class CandidateOfferWorkspace extends StatelessWidget {
  const CandidateOfferWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final candidate = store.candidatePortalCandidate;
    final hasOffer =
        candidate.stage == ApplicationStage.offer || candidate.offerAccepted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CandidatePageHeader(
          eyebrow: _c(context, 'Offer and onboarding', 'العرض وبدء العمل'),
          title: hasOffer
              ? _c(context, 'Your employment offer', 'عرض العمل الخاص بك')
              : _c(context, 'Offer status', 'حالة العرض'),
          subtitle: hasOffer
              ? _c(
                  context,
                  'Review your offer securely and complete the next steps.',
                  'راجع عرضك بأمان وأكمل الخطوات التالية.',
                )
              : _c(
                  context,
                  'We will notify you when an offer is available.',
                  'سنبلغك عندما يتوفر عرض لك.',
                ),
        ),
        CandidateContextBar(store: store),
        const SizedBox(height: 16),
        if (!hasOffer)
          _CareerSurface(
            child: _InlineEmpty(
              icon: Icons.description_outlined,
              title: _c(
                context,
                'No offer is available yet',
                'لا يتوفر عرض بعد',
              ),
              message: _c(
                context,
                'Your application is progressing. You will receive an update through Messages & updates.',
                'طلبك يتقدم. ستصلك أي تحديثات عبر الرسائل.',
              ),
            ),
          )
        else ...[
          _CandidateOfferDocument(store: store, candidate: candidate),
          const SizedBox(height: 16),
          _CandidateOnboarding(store: store, candidate: candidate),
        ],
      ],
    );
  }
}

class _CandidateOfferDocument extends StatelessWidget {
  const _CandidateOfferDocument({required this.store, required this.candidate});

  final DemoStore store;
  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    final accepted = candidate.offerAccepted;
    return _CareerSurface(
      title: _c(context, 'Offer document', 'وثيقة العرض'),
      subtitle: _c(
        context,
        'Secure document preview · DEMO / MOCK',
        'معاينة وثيقة آمنة · تجريبي',
      ),
      action: StatusPill(
        accepted
            ? _c(context, 'Accepted', 'تم القبول')
            : _c(context, 'Response due 21 Sep', 'الرد قبل 21 سبتمبر'),
        accepted ? context.tokens.success : context.tokens.warning,
      ),
      child: DocumentSurface(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const BrandLogo(size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _c(
                          context,
                          'CHILDREN’S CANCER HOSPITAL EGYPT 57357',
                          'مستشفى سرطان الأطفال مصر 57357',
                        ),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Brand.navy,
                        ),
                      ),
                      Text(
                        '${_c(context, 'Employment offer', 'عرض عمل')} · '
                        '${_c(context, 'Version 1.0', 'الإصدار 1.0')} · '
                        '${_demoLabel(context)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Brand.slate,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Text(
              _c(context, 'Employment Offer', 'عرض عمل'),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Brand.navy,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${_c(context, 'Prepared for', 'مُعَد لـ')} ${candidate.name}',
            ),
            const SizedBox(height: 10),
            Text(
              _c(
                context,
                'We are pleased to offer you the role of ${_roleFor(context, candidate)} within ${_departmentText(context, candidate.department)}.',
                'يسرّنا أن نقدم لك دور ${_roleFor(context, candidate)} ضمن '
                    '${_departmentText(context, candidate.department)}.',
              ),
            ),
            const SizedBox(height: 18),
            _OfferDocumentFact(
              _c(context, 'Monthly salary', 'الراتب الشهري'),
              _c(context, 'EGP 52,000', '52,000 جنيه مصري'),
            ),
            _OfferDocumentFact(
              _c(context, 'Work location', 'موقع العمل'),
              _locationText(context, 'Cairo'),
            ),
            _OfferDocumentFact(
              _c(context, 'Proposed start date', 'تاريخ البدء المقترح'),
              _c(context, '1 October 2026', '1 أكتوبر 2026'),
            ),
            _OfferDocumentFact(
              _c(context, 'Response deadline', 'آخر موعد للرد'),
              _c(context, '21 September 2026', '21 سبتمبر 2026'),
            ),
            const Divider(height: 32),
            Text(
              _c(
                context,
                'Authorized by HR Operations · This is a demonstration document and creates no legal obligation.',
                'مصرح به من عمليات الموارد البشرية · هذه وثيقة تجريبية ولا تنشئ أي التزام قانوني.',
              ),
              style: const TextStyle(fontSize: 12, color: Brand.slate),
            ),
            const SizedBox(height: 18),
            if (accepted)
              Row(
                children: [
                  const Icon(Icons.verified_outlined, color: Brand.success),
                  const SizedBox(width: 8),
                  Text(
                    _c(
                      context,
                      'Offer accepted · Oracle handoff queued (Mock)',
                      'تم قبول العرض · تم تجهيز التحويل إلى أوراكل (تجريبي)',
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              )
            else
              LayoutBuilder(
                builder: (context, box) => box.maxWidth < 600
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _showDemoToast(
                              context,
                              _c(
                                context,
                                'Document print preview opened · DEMO / MOCK',
                                'تم فتح معاينة الطباعة · تجريبي',
                              ),
                            ),
                            icon: const Icon(Icons.print_outlined),
                            label: Text(
                              _c(context, 'Print preview', 'معاينة الطباعة'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            onPressed: () => _confirmAccept(context),
                            icon: const Icon(Icons.check_circle_outline),
                            label: Text(
                              _c(context, 'Accept offer', 'قبول العرض'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () => _confirmDecline(context),
                            icon: const Icon(Icons.close_rounded),
                            label: Text(
                              _c(context, 'Decline offer', 'رفض العرض'),
                            ),
                          ),
                        ],
                      )
                    : Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _showDemoToast(
                              context,
                              _c(
                                context,
                                'Document print preview opened · DEMO / MOCK',
                                'تم فتح معاينة الطباعة · تجريبي',
                              ),
                            ),
                            icon: const Icon(Icons.print_outlined),
                            label: Text(
                              _c(context, 'Print preview', 'معاينة الطباعة'),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: () => _confirmAccept(context),
                            icon: const Icon(Icons.check_circle_outline),
                            label: Text(
                              _c(context, 'Accept offer', 'قبول العرض'),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _confirmDecline(context),
                            icon: const Icon(Icons.close_rounded),
                            label: Text(
                              _c(context, 'Decline offer', 'رفض العرض'),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _showDemoToast(
                              context,
                              _c(
                                context,
                                'Recruitment team notified about your decision request',
                                'تم إخطار فريق التوظيف بطلبك',
                              ),
                            ),
                            child: Text(
                              _c(
                                context,
                                'Need to discuss?',
                                'تحتاج للمناقشة؟',
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
          ],
        ),
      ),
    );
  }

  void _confirmAccept(BuildContext context) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(_c(context, 'Accept this offer?', 'هل تقبل هذا العرض؟')),
      content: Text(
        _c(
          context,
          'Please confirm that you have reviewed this demonstration offer. Your onboarding checklist will then become available.',
          'يرجى تأكيد مراجعتك لهذا العرض التجريبي. ستصبح قائمة مستندات بدء العمل متاحة بعدها.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_c(context, 'Cancel', 'إلغاء')),
        ),
        FilledButton(
          onPressed: () {
            store.acceptOffer(candidate);
            Navigator.pop(context);
          },
          child: Text(_c(context, 'Accept offer', 'قبول العرض')),
        ),
      ],
    ),
  );

  void _confirmDecline(BuildContext context) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: context.tokens.warning),
      title: Text(_c(context, 'Decline this offer?', 'هل تريد رفض هذا العرض؟')),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _c(
                context,
                'This will close the current application and notify the recruitment team through the demo Notification Hub.',
                'سيؤدي ذلك إلى إغلاق الطلب الحالي وإخطار فريق التوظيف عبر مركز الإشعارات التجريبي.',
              ),
            ),
            const SizedBox(height: 14),
            StateNotice(
              title: _c(context, 'Recorded reason', 'السبب المسجل'),
              message: _c(
                context,
                'Candidate declined offer · all delivery channels are DEMO / MOCK.',
                'رفض المرشح العرض · جميع قنوات الإرسال تجريبية / محاكاة.',
              ),
              tone: StateNoticeTone.warning,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(_c(context, 'Keep reviewing', 'متابعة المراجعة')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: context.tokens.danger),
          onPressed: () {
            store.candidateDecline(candidate);
            Navigator.pop(dialogContext);
          },
          child: Text(_c(context, 'Decline offer', 'رفض العرض')),
        ),
      ],
    ),
  );
}

class _OfferDocumentFact extends StatelessWidget {
  const _OfferDocumentFact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        SizedBox(
          width: 160,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Brand.slate),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _CandidateOnboarding extends StatelessWidget {
  const _CandidateOnboarding({required this.store, required this.candidate});

  final DemoStore store;
  final Candidate candidate;

  @override
  Widget build(BuildContext context) {
    final complete = candidate.documents.where((item) => item).length;
    final labels = [
      _c(context, 'National ID', 'الهوية الوطنية'),
      _c(context, 'Certificates', 'الشهادات'),
      _c(context, 'Professional licenses', 'التراخيص المهنية'),
      _c(context, 'Other required documents', 'مستندات مطلوبة أخرى'),
      _c(context, 'Equipment request', 'طلب تجهيزات العمل'),
      _c(context, 'Orientation activity', 'نشاط التعريف وبدء العمل'),
    ];
    return _CareerSurface(
      title: _c(context, 'Onboarding documents', 'مستندات بدء العمل'),
      subtitle: _c(
        context,
        '$complete of 4 requirements complete',
        'اكتمل $complete من أصل 4 متطلبات',
      ),
      child: Column(
        children: labels.asMap().entries.map((entry) {
          final done = candidate.documents[entry.key];
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: context.tokens.surfaceSubtle,
              border: Border.all(color: context.tokens.borderSubtle),
              borderRadius: BorderRadius.circular(7),
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final body = Row(
                  children: [
                    Icon(
                      done ? Icons.check_circle : Icons.upload_file_outlined,
                      color: done
                          ? context.tokens.success
                          : context.tokens.warning,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.value,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            done
                                ? _c(
                                    context,
                                    'Uploaded · Under HR review',
                                    'تم الرفع · قيد مراجعة الموارد البشرية',
                                  )
                                : _c(
                                    context,
                                    'Required before your start date',
                                    'مطلوب قبل تاريخ بدء العمل',
                                  ),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
                final action = OutlinedButton(
                  onPressed: () => store.toggleDocument(candidate, entry.key),
                  child: Text(
                    done
                        ? _c(context, 'Replace', 'استبدال')
                        : _c(context, 'Upload', 'رفع'),
                  ),
                );
                return box.maxWidth < 500
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [body, const SizedBox(height: 10), action],
                      )
                    : Row(
                        children: [
                          Expanded(child: body),
                          const SizedBox(width: 10),
                          action,
                        ],
                      );
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

class CandidateProfileWorkspace extends StatefulWidget {
  const CandidateProfileWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<CandidateProfileWorkspace> createState() =>
      _CandidateProfileWorkspaceState();
}

class _CandidateProfileWorkspaceState extends State<CandidateProfileWorkspace> {
  int selectedSection = 0;

  @override
  Widget build(BuildContext context) {
    final candidate = widget.store.candidatePortalCandidate;
    final sections = [
      _ProfileSection(
        _c(context, 'Personal information', 'المعلومات الشخصية'),
        true,
        _c(
          context,
          'Name, email, and mobile number',
          'الاسم والبريد الإلكتروني ورقم الهاتف',
        ),
      ),
      _ProfileSection(
        _c(context, 'Experience', 'الخبرة'),
        true,
        _experienceText(context, candidate.experience),
      ),
      _ProfileSection(
        _c(context, 'Education', 'التعليم'),
        true,
        _educationText(context, candidate.education),
      ),
      _ProfileSection(
        _c(context, 'Skills & languages', 'المهارات واللغات'),
        true,
        candidate.skills.map((skill) => _skillText(context, skill)).join(' · '),
      ),
      _ProfileSection(
        _c(context, 'Certifications', 'الشهادات المهنية'),
        true,
        _c(context, 'BLS · verified', 'شهادة دعم الحياة الأساسي · موثقة'),
      ),
      _ProfileSection(
        _c(context, 'Resume / CV', 'السيرة الذاتية'),
        true,
        _c(context, 'resume.pdf · uploaded', 'resume.pdf · تم الرفع'),
      ),
      _ProfileSection(
        _c(context, 'Documents', 'المستندات'),
        candidate.documents.any((item) => item),
        _c(context, 'Complete the required uploads', 'أكمل الملفات المطلوبة'),
      ),
      _ProfileSection(
        _c(context, 'Privacy preferences', 'تفضيلات الخصوصية'),
        false,
        _c(context, 'Review consent settings', 'راجع إعدادات الموافقة'),
      ),
    ];
    final complete = sections.where((item) => item.complete).length;
    final selected = sections[selectedSection];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CandidatePageHeader(
          eyebrow: _c(context, 'My profile', 'ملفي الشخصي'),
          title: _c(context, 'Profile and documents', 'الملف والمستندات'),
          subtitle: _c(
            context,
            'Keep your information current to support your application.',
            'حافظ على تحديث معلوماتك لدعم طلبك.',
          ),
        ),
        CandidateContextBar(store: widget.store),
        const SizedBox(height: 16),
        _CareerSurface(
          title: _c(context, 'Profile completion', 'اكتمال الملف'),
          subtitle: _c(
            context,
            '$complete of 8 sections complete',
            'اكتمل $complete من أصل 8 أقسام',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: complete / sections.length,
                color: Theme.of(context).colorScheme.tertiary,
                minHeight: 8,
              ),
              const SizedBox(height: 8),
              Text(
                '${(complete / sections.length * 100).round()}% ${_c(context, 'complete', 'مكتمل')}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final navigation = _ProfileNavigation(
              sections: sections,
              selected: selectedSection,
              onSelected: (value) => setState(() => selectedSection = value),
            );
            final detail = _ProfileSectionDetail(section: selected);
            return box.maxWidth >= 900
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 280, child: navigation),
                      const SizedBox(width: 16),
                      Expanded(child: detail),
                    ],
                  )
                : Column(
                    children: [navigation, const SizedBox(height: 16), detail],
                  );
          },
        ),
      ],
    );
  }
}

class _ProfileSection {
  const _ProfileSection(this.label, this.complete, this.preview);

  final String label;
  final bool complete;
  final String preview;
}

class _ProfileNavigation extends StatelessWidget {
  const _ProfileNavigation({
    required this.sections,
    required this.selected,
    required this.onSelected,
  });

  final List<_ProfileSection> sections;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => _CareerSurface(
    title: _c(context, 'Profile sections', 'أقسام الملف'),
    padding: const EdgeInsets.all(8),
    child: Column(
      children: sections.asMap().entries.map((entry) {
        final item = entry.value;
        final active = entry.key == selected;
        return InkWell(
          onTap: () => onSelected(entry.key),
          borderRadius: BorderRadius.circular(7),
          child: Container(
            margin: const EdgeInsets.only(bottom: 3),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            decoration: BoxDecoration(
              color: active ? context.tokens.surfaceStrong : null,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(
              children: [
                Icon(
                  item.complete ? Icons.check_circle : Icons.info_outline,
                  color: item.complete
                      ? context.tokens.success
                      : context.tokens.warning,
                  size: 18,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (active)
                  Icon(
                    _isArabic(context)
                        ? Icons.chevron_left
                        : Icons.chevron_right,
                    size: 18,
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    ),
  );
}

class _ProfileSectionDetail extends StatelessWidget {
  const _ProfileSectionDetail({required this.section});

  final _ProfileSection section;

  @override
  Widget build(BuildContext context) => _CareerSurface(
    title: section.label,
    subtitle: section.complete
        ? _c(
            context,
            'Complete · last saved in this demo session',
            'مكتمل · تم الحفظ في هذه الجلسة التجريبية',
          )
        : _c(context, 'Action recommended', 'يوصى باتخاذ إجراء'),
    action: StatusPill(
      section.complete
          ? _c(context, 'Complete', 'مكتمل')
          : _c(context, 'Needs attention', 'يحتاج متابعة'),
      section.complete ? context.tokens.success : context.tokens.warning,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(section.preview, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Text(
          _c(
            context,
            'Review this information and update it if anything has changed. Your recruitment team will only use it for your selected application in this demo.',
            'راجع هذه المعلومات وحدّثها إذا تغير أي شيء. سيستخدمها فريق التوظيف فقط للطلب المحدد في هذه النسخة التجريبية.',
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () => _showDemoToast(
            context,
            _c(
              context,
              'Section editor opened · DEMO / MOCK',
              'تم فتح محرر القسم · تجريبي',
            ),
          ),
          icon: const Icon(Icons.edit_outlined),
          label: Text(
            section.complete
                ? _c(context, 'Review section', 'مراجعة القسم')
                : _c(context, 'Complete section', 'إكمال القسم'),
          ),
        ),
      ],
    ),
  );
}

class CandidateMessagesWorkspace extends StatefulWidget {
  const CandidateMessagesWorkspace({super.key, required this.store});

  final DemoStore store;

  @override
  State<CandidateMessagesWorkspace> createState() =>
      _CandidateMessagesWorkspaceState();
}

class _CandidateMessagesWorkspaceState
    extends State<CandidateMessagesWorkspace> {
  String filter = 'All';
  NotificationItem? selected;

  @override
  Widget build(BuildContext context) {
    final candidate = widget.store.candidatePortalCandidate;
    final items = _candidateNotifications(
      widget.store,
      candidate,
    ).where((item) => filter == 'All' || item.channel == filter).toList();
    if (selected == null || !items.contains(selected)) {
      selected = items.isEmpty ? null : items.first;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CandidatePageHeader(
          eyebrow: _c(context, 'Messages and updates', 'الرسائل والتحديثات'),
          title: _c(
            context,
            'Messages about your applications',
            'رسائل تخص طلباتك',
          ),
          subtitle: _c(
            context,
            'Interview, application, and offer updates in one private inbox.',
            'تحديثات المقابلات والطلبات والعروض في صندوق بريد خاص واحد.',
          ),
        ),
        CandidateContextBar(store: widget.store),
        const SizedBox(height: 16),
        _CareerSurface(
          padding: const EdgeInsets.all(10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'In-App', 'Email', 'SMS', 'WhatsApp'].map((
                item,
              ) {
                final active = filter == item;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(_channelText(context, item)),
                    selected: active,
                    onSelected: (_) => setState(() => filter = item),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, box) {
            final list = _CandidateMessageList(
              items: items,
              selected: selected,
              onSelect: (item) {
                if (item.status == DeliveryState.delivered) {
                  widget.store.markRead(item);
                }
                setState(() => selected = item);
              },
            );
            final detail = _CandidateMessageDetail(item: selected);
            return box.maxWidth >= 1000
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: list),
                      const SizedBox(width: 16),
                      Expanded(flex: 4, child: detail),
                    ],
                  )
                : Column(children: [list, const SizedBox(height: 16), detail]);
          },
        ),
      ],
    );
  }
}

class _CandidateMessageList extends StatelessWidget {
  const _CandidateMessageList({
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  final List<NotificationItem> items;
  final NotificationItem? selected;
  final ValueChanged<NotificationItem> onSelect;

  @override
  Widget build(BuildContext context) => _CareerSurface(
    title: _c(context, 'Inbox', 'صندوق البريد'),
    subtitle: _c(
      context,
      '${items.length} application updates',
      '${items.length} تحديثات للطلب',
    ),
    padding: EdgeInsets.zero,
    child: items.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(20),
            child: _InlineEmpty(
              icon: Icons.mark_email_read_outlined,
              title: _c(context, 'No messages here', 'لا توجد رسائل هنا'),
              message: _c(
                context,
                'Try another channel filter.',
                'جرّب فلتر قناة أخرى.',
              ),
            ),
          )
        : Column(
            children: items.map((item) {
              final active = identical(selected, item);
              final unread = item.status != DeliveryState.read;
              final title = _localizedNotificationTitle(context, item);
              final body = _localizedNotificationBody(context, item);
              return Semantics(
                button: true,
                selected: active,
                label:
                    '$title. '
                    '${unread ? _c(context, 'Unread', 'غير مقروءة') : _c(context, 'Read', 'مقروءة')}. '
                    '${_channelText(context, item.channel)}.',
                child: ExcludeSemantics(
                  child: InkWell(
                    onTap: () => onSelect(item),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      color: active ? context.tokens.surfaceStrong : null,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            margin: const EdgeInsets.only(top: 5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: unread
                                  ? Theme.of(context).colorScheme.tertiary
                                  : Colors.transparent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _messageIcon(item.title),
                            color: Theme.of(context).colorScheme.tertiary,
                            size: 19,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontWeight: unread
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${_channelText(context, item.channel)} · '
                                  '${_localizedDate(context, item.time)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: context.tokens.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
  );
}

class _CandidateMessageDetail extends StatelessWidget {
  const _CandidateMessageDetail({required this.item});

  final NotificationItem? item;

  @override
  Widget build(BuildContext context) => _CareerSurface(
    title: _c(context, 'Message details', 'تفاصيل الرسالة'),
    subtitle: _c(
      context,
      'Private application communication',
      'مراسلة خاصة بالطلب',
    ),
    child: item == null
        ? _InlineEmpty(
            icon: Icons.mail_outline,
            title: _c(context, 'Select a message', 'اختر رسالة'),
            message: _c(
              context,
              'Choose an update to read it in full.',
              'اختر تحديثًا لقراءته بالكامل.',
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _localizedNotificationTitle(context, item!),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(_localizedNotificationBody(context, item!)),
              const Divider(height: 30),
              _MessageDetailFact(
                _c(context, 'From', 'من'),
                _c(context, '57357 Recruitment', 'توظيف 57357'),
              ),
              _MessageDetailFact(
                _c(context, 'Channel', 'القناة'),
                _channelText(context, item!.channel),
              ),
              _MessageDetailFact(
                _c(context, 'Delivery', 'التسليم'),
                _deliveryText(context, item!.status),
              ),
              _MessageDetailFact(
                _c(context, 'Related to', 'مرتبط بـ'),
                _c(context, 'Your selected application', 'طلبك المحدد'),
              ),
            ],
          ),
  );
}

class _MessageDetailFact extends StatelessWidget {
  const _MessageDetailFact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      children: [
        SizedBox(
          width: 95,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: context.tokens.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

String _deliveryText(BuildContext context, DeliveryState status) =>
    switch (status) {
      DeliveryState.delivered => _c(context, 'Delivered', 'تم التسليم'),
      DeliveryState.pending => _c(context, 'Pending', 'قيد الإرسال'),
      DeliveryState.failed => _c(context, 'Failed', 'فشل'),
      DeliveryState.read => _c(context, 'Read', 'تمت القراءة'),
    };

class _CandidatePageHeader extends StatelessWidget {
  const _CandidatePageHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isArabic(context) ? eyebrow : eyebrow.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            letterSpacing: _isArabic(context) ? 0 : 1,
            color: Theme.of(context).colorScheme.tertiary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 5),
        Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}

class _CareerSurface extends StatelessWidget {
  const _CareerSurface({
    required this.child,
    this.title,
    this.subtitle,
    this.action,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? action;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: Theme.of(context).dividerColor),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            LayoutBuilder(
              builder: (context, box) {
                final heading = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title!,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                );
                if (action == null) return heading;
                if (box.maxWidth < 520) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [heading, const SizedBox(height: 10), action!],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: heading),
                    const SizedBox(width: 12),
                    action!,
                  ],
                );
              },
            ),
          if (title != null) const SizedBox(height: 18),
          child,
        ],
      ),
    ),
  );
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.tokens.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(message),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CandidateStatus extends StatelessWidget {
  const _CandidateStatus(this.title, this.subtitle, this.color, this.icon);

  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Brand.teal.withValues(alpha: .09),
      border: Border.all(color: Brand.teal.withValues(alpha: .25)),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(subtitle, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CandidateProgress extends StatelessWidget {
  const _CandidateProgress({
    required this.candidate,
    this.appliedAt,
    this.detailed = false,
  });

  final Candidate candidate;
  final DateTime? appliedAt;
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final offersReached = candidate.stage.index >= ApplicationStage.offer.index;
    final interviewReached =
        candidate.stage.index >= ApplicationStage.interview.index;
    final completed = candidate.stage.index > ApplicationStage.interview.index;
    final stages = [
      _ProgressStage(
        _c(context, 'Application received', 'تم استلام الطلب'),
        true,
        appliedAt == null
            ? _c(context, 'Recorded', 'تم التسجيل')
            : _localizedDate(context, appliedAt!),
      ),
      _ProgressStage(
        _c(context, 'Under review', 'قيد المراجعة'),
        candidate.stage.index >= ApplicationStage.hrReview.index,
        _c(context, '5 Sep 2026', '5 سبتمبر 2026'),
      ),
      _ProgressStage(
        _c(context, 'Interview scheduled', 'تم تحديد المقابلة'),
        interviewReached,
        _c(context, '11 Sep 2026', '11 سبتمبر 2026'),
      ),
      _ProgressStage(
        _c(context, 'Interview confirmed', 'تم تأكيد المقابلة'),
        candidate.confirmed || completed,
        candidate.confirmed || completed ? 'Confirmed' : 'Action required',
      ),
      _ProgressStage(
        _c(context, 'Interview completed', 'اكتملت المقابلة'),
        completed,
        completed ? 'Completed' : 'Upcoming',
      ),
      _ProgressStage(
        _c(context, 'Decision pending', 'القرار قيد الانتظار'),
        offersReached,
        offersReached ? 'Completed' : 'Upcoming',
      ),
      _ProgressStage(
        _c(context, 'Offer received', 'تم استلام العرض'),
        offersReached,
        offersReached ? 'Received' : 'Upcoming',
      ),
      _ProgressStage(
        _c(
          context,
          candidate.offerAccepted ? 'Hired' : 'Closed',
          candidate.offerAccepted ? 'تم التعيين' : 'مغلق',
        ),
        candidate.offerAccepted || candidate.stage == ApplicationStage.rejected,
        candidate.offerAccepted
            ? 'Accepted'
            : candidate.stage == ApplicationStage.rejected
            ? 'Closed'
            : 'Upcoming',
      ),
    ];
    return Column(
      children: stages.asMap().entries.map((entry) {
        final stage = entry.value;
        final isAction = stage.meta == 'Action required';
        final color = stage.complete
            ? context.tokens.success
            : isAction
            ? context.tokens.warning
            : context.tokens.borderStrong;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Icon(
                  stage.complete
                      ? Icons.check_circle
                      : isAction
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: color,
                  size: 20,
                ),
                if (entry.key < stages.length - 1)
                  Container(
                    width: 2,
                    height: detailed ? 35 : 24,
                    color: context.tokens.borderSubtle,
                  ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: detailed ? 16 : 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stage.label,
                      style: TextStyle(
                        fontWeight: stage.complete
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    if (detailed)
                      Text(
                        _progressMetaText(context, stage.meta),
                        style: TextStyle(
                          fontSize: 12,
                          color: isAction
                              ? context.tokens.warning
                              : context.tokens.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}

class _ProgressStage {
  const _ProgressStage(this.label, this.complete, this.meta);

  final String label;
  final bool complete;
  final String meta;
}

String _progressMetaText(BuildContext context, String value) => switch (value) {
  'Confirmed' => _c(context, 'Confirmed', 'تم التأكيد'),
  'Action required' => _c(context, 'Action required', 'إجراء مطلوب'),
  'Completed' => _c(context, 'Completed', 'مكتملة'),
  'Upcoming' => _c(context, 'Upcoming', 'قادمة'),
  'Received' => _c(context, 'Received', 'تم الاستلام'),
  'Accepted' => _c(context, 'Accepted', 'تم القبول'),
  'Closed' => _c(context, 'Closed', 'مغلقة'),
  _ => value,
};

List<NotificationItem> _candidateNotifications(
  DemoStore store,
  Candidate candidate,
) {
  final name = candidate.name.toLowerCase();
  final candidateSafe = store.notifications
      .where((item) {
        final content = '${item.title} ${item.body}'.toLowerCase();
        return content.contains(name) ||
            content.contains('interview') ||
            content.contains('application') ||
            content.contains('offer') ||
            content.contains('assessment');
      })
      .where(
        (item) =>
            !item.title.toLowerCase().contains('approval') &&
            !item.title.toLowerCase().contains('feedback'),
      );
  return candidateSafe.toList();
}

String _nextStepDescription(BuildContext context, Candidate candidate) =>
    switch (candidate.stage) {
      ApplicationStage.applied || ApplicationStage.hrReview => _c(
        context,
        'Our recruitment team is reviewing your information.',
        'فريق التوظيف يراجع معلوماتك.',
      ),
      ApplicationStage.shortlisted => _c(
        context,
        'You have been shortlisted; we are preparing your next step.',
        'تم وضعك في القائمة المختصرة ونجري التحضير للخطوة التالية.',
      ),
      ApplicationStage.interview =>
        candidate.confirmed
            ? _c(
                context,
                'Your appointment is confirmed with the Digital Health team.',
                'تم تأكيد موعدك مع فريق الصحة الرقمية.',
              )
            : _c(
                context,
                'Please confirm attendance by 15 September 2026.',
                'يرجى تأكيد الحضور قبل 15 سبتمبر 2026.',
              ),
      ApplicationStage.offer => _c(
        context,
        'Your employment offer is ready for review.',
        'عرض العمل الخاص بك جاهز للمراجعة.',
      ),
      ApplicationStage.hired => _c(
        context,
        'Welcome to 57357. Complete your onboarding checklist.',
        'مرحبًا بك في 57357. أكمل قائمة بدء العمل.',
      ),
      ApplicationStage.rejected => _c(
        context,
        'This application is now closed.',
        'تم إغلاق هذا الطلب.',
      ),
    };

IconData _messageIcon(String title) {
  final lower = title.toLowerCase();
  if (lower.contains('interview') || lower.contains('meeting')) {
    return Icons.event_outlined;
  }
  if (lower.contains('offer')) {
    return Icons.description_outlined;
  }
  if (lower.contains('assessment')) {
    return Icons.quiz_outlined;
  }
  return Icons.mail_outline;
}

void _showDemoToast(BuildContext context, String message) =>
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
