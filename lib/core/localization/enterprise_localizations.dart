import 'package:flutter/material.dart';

import '../../models/domain.dart';

enum AppString {
  appTitle,
  productName,
  organization,
  productArea,
  demoEnvironment,
  globalSearch,
  openSearch,
  commandShortcut,
  notificationHub,
  unreadNotifications,
  language,
  theme,
  role,
  account,
  switchRole,
  lightTheme,
  darkTheme,
  systemTheme,
  resetDemo,
  signOut,
  demoBadge,
  environmentDescription,
  enterDemo,
  chooseRole,
  privacyNotice,
  secureAccess,
  missionHeadline,
  missionDescription,
  missionHealthcare,
  missionGovernance,
  missionIntelligence,
  currentWorkspace,
  status,
  loading,
  closeNavigation,
  openNavigation,
  navOverview,
  navRequisitions,
  navPublishing,
  navCandidates,
  navInterviews,
  navMyInterviews,
  navOffers,
  navTalent,
  navMessages,
  navAnalytics,
  navWorkflow,
  navAdministration,
  navAudit,
  navJobs,
  navApplications,
  navProfile,
  groupWorkforce,
  groupTalent,
  groupDecision,
  groupCommunication,
  groupGovernance,
  groupMyWork,
  groupMyCareer,
  groupLeadership,
  groupDiscover,
  groupAccount,
  navSavedJobs,
  navDocuments,
  navSettings,
  navWorkforce,
}

class EnterpriseLocalizations {
  const EnterpriseLocalizations(this.locale);

  final Locale locale;
  bool get isArabic => locale.languageCode == 'ar';

  static EnterpriseLocalizations of(BuildContext context) =>
      EnterpriseLocalizations(Localizations.localeOf(context));

  String text(AppString key) {
    final pair = _copy[key]!;
    return isArabic ? pair.$2 : pair.$1;
  }

  String roleName(AppRole role) => switch ((role, isArabic)) {
    (AppRole.hr, false) => 'HR & Recruitment',
    (AppRole.hr, true) => 'الموارد البشرية والتوظيف',
    (AppRole.manager, false) => 'Hiring Manager',
    (AppRole.manager, true) => 'مدير التوظيف',
    (AppRole.candidate, false) => 'Candidate',
    (AppRole.candidate, true) => 'المرشح',
    (AppRole.executive, false) => 'Executive',
    (AppRole.executive, true) => 'الإدارة التنفيذية',
  };

  String roleDescription(AppRole role) => switch ((role, isArabic)) {
    (AppRole.hr, false) =>
      'Operate requisitions, candidates, interviews, and offers',
    (AppRole.hr, true) => 'إدارة الطلبات والمرشحين والمقابلات والعروض',
    (AppRole.manager, false) => 'Review talent and complete hiring decisions',
    (AppRole.manager, true) => 'مراجعة المواهب واستكمال قرارات التوظيف',
    (AppRole.candidate, false) =>
      'Manage your applications, interviews, and offer',
    (AppRole.candidate, true) => 'إدارة طلباتك ومقابلاتك وعرضك الوظيفي',
    (AppRole.executive, false) =>
      'Monitor workforce performance, risk, and outcomes',
    (AppRole.executive, true) => 'متابعة أداء القوى العاملة والمخاطر والنتائج',
  };

  String unreadCount(BuildContext context, int count) {
    final number = MaterialLocalizations.of(context).formatDecimal(count);
    if (!isArabic) {
      return count == 1
          ? '1 unread notification'
          : '$number unread notifications';
    }
    if (count == 0) return 'لا توجد إشعارات غير مقروءة';
    if (count == 1) return 'إشعار واحد غير مقروء';
    if (count == 2) return 'إشعاران غير مقروءين';
    return '$number إشعارات غير مقروءة';
  }

  String get switchLanguageAction =>
      isArabic ? 'تبديل اللغة إلى الإنجليزية' : 'Switch language to Arabic';

  String navLabel(String page) => text(
    {
          'overview': AppString.navOverview,
          'requisitions': AppString.navRequisitions,
          'publishing': AppString.navPublishing,
          'candidates': AppString.navCandidates,
          'interviews': AppString.navInterviews,
          'offers': AppString.navOffers,
          'talent': AppString.navTalent,
          'messages': AppString.navMessages,
          'analytics': AppString.navAnalytics,
          'workflow': AppString.navWorkflow,
          'administration': AppString.navAdministration,
          'audit': AppString.navAudit,
          'jobs': AppString.navJobs,
          'applications': AppString.navApplications,
          'workforce': AppString.groupWorkforce,
          'my_interviews': AppString.navMyInterviews,
          'profile': AppString.navProfile,
          'saved_jobs': AppString.navSavedJobs,
          'documents': AppString.navDocuments,
          'settings': AppString.navSettings,
        }[page] ??
        AppString.currentWorkspace,
  );
}

extension EnterpriseLocalizationContext on BuildContext {
  EnterpriseLocalizations get l10n => EnterpriseLocalizations.of(this);
}

const _copy = <AppString, (String, String)>{
  AppString.appTitle: (
    'Infohire360 | CCHF 57357',
    'إنفوهير 360 | مستشفى 57357',
  ),
  AppString.productName: ('Infohire360', 'إنفوهير 360'),
  AppString.organization: ('CCHF 57357', 'مستشفى 57357'),
  AppString.productArea: ('Talent Operations', 'عمليات المواهب'),
  AppString.demoEnvironment: ('Demo environment', 'بيئة تجريبية'),
  AppString.globalSearch: (
    'Search people, requisitions, or commands',
    'ابحث عن المرشحين أو طلبات التوظيف أو الأوامر',
  ),
  AppString.openSearch: ('Open global search', 'فتح البحث الشامل'),
  AppString.commandShortcut: ('Command K', 'اختصار الأوامر K'),
  AppString.notificationHub: ('Notification Hub', 'مركز الإشعارات'),
  AppString.unreadNotifications: ('Unread notifications', 'إشعارات غير مقروءة'),
  AppString.language: ('Language', 'اللغة'),
  AppString.theme: ('Theme', 'المظهر'),
  AppString.role: ('Demo role', 'الدور التجريبي'),
  AppString.account: ('Account', 'الحساب'),
  AppString.switchRole: ('Switch role', 'تبديل الدور'),
  AppString.lightTheme: ('Light theme', 'المظهر الفاتح'),
  AppString.darkTheme: ('Dark theme', 'المظهر الداكن'),
  AppString.systemTheme: ('System theme', 'حسب النظام'),
  AppString.resetDemo: ('Reset demo data', 'إعادة ضبط البيانات التجريبية'),
  AppString.signOut: ('Sign out', 'تسجيل الخروج'),
  AppString.demoBadge: ('DEMO / MOCK', 'DEMO / MOCK'),
  AppString.environmentDescription: (
    'All integrations and delivery states are simulated.',
    'جميع التكاملات وحالات الإرسال محاكاة تجريبية.',
  ),
  AppString.enterDemo: (
    'Enter the enterprise demo',
    'الدخول إلى العرض المؤسسي',
  ),
  AppString.chooseRole: (
    'Select a role to open its dedicated operating workspace.',
    'اختر دورًا لفتح مساحة العمل التشغيلية الخاصة به.',
  ),
  AppString.privacyNotice: (
    'Synthetic data only. No patient or employee records are used.',
    'بيانات مصطنعة فقط. لا تُستخدم أي سجلات مرضى أو موظفين.',
  ),
  AppString.secureAccess: ('Secure demo access', 'دخول تجريبي آمن'),
  AppString.missionHeadline: (
    'Enterprise talent operations built for the mission of 57357.',
    'منصة توظيف مؤسسية مصممة لدعم رسالة 57357.',
  ),
  AppString.missionDescription: (
    'One operating view of demand, talent, interviews, and decisions—from workforce planning through onboarding.',
    'رؤية موحدة للطلبات والمواهب والمقابلات والقرارات، من التخطيط حتى بدء العمل.',
  ),
  AppString.missionHealthcare: (
    'Healthcare-specific recruitment operations',
    'عمليات توظيف مخصصة لقطاع الرعاية الصحية',
  ),
  AppString.missionGovernance: (
    'Connected approvals, SLAs, and governance',
    'موافقات ومستويات خدمة وحوكمة مترابطة',
  ),
  AppString.missionIntelligence: (
    'Decision intelligence for leaders and teams',
    'ذكاء قرارات للقيادات وفرق العمل',
  ),
  AppString.currentWorkspace: ('Workspace', 'مساحة العمل'),
  AppString.status: ('Status', 'الحالة'),
  AppString.loading: ('Loading content', 'جارٍ تحميل المحتوى'),
  AppString.closeNavigation: ('Close navigation', 'إغلاق التنقل'),
  AppString.openNavigation: ('Open navigation', 'فتح التنقل'),
  AppString.navOverview: ('Overview', 'نظرة عامة'),
  AppString.navRequisitions: ('Requisitions', 'طلبات التوظيف'),
  AppString.navPublishing: ('Publishing', 'النشر'),
  AppString.navCandidates: ('Candidates', 'المرشحون'),
  AppString.navInterviews: ('Interviews', 'المقابلات'),
  AppString.navMyInterviews: ('My interviews', 'مقابلاتي'),
  AppString.navOffers: ('Offers & onboarding', 'العروض وبدء العمل'),
  AppString.navTalent: ('Talent pool', 'بنك المواهب'),
  AppString.navMessages: ('Communications', 'التواصل'),
  AppString.navAnalytics: ('Analytics', 'التحليلات'),
  AppString.navWorkflow: ('Workflow', 'مسار العمل'),
  AppString.navAdministration: ('Administration', 'الإدارة'),
  AppString.navAudit: ('Audit log', 'سجل المراجعة'),
  AppString.navJobs: ('Explore jobs', 'استكشاف الوظائف'),
  AppString.navApplications: ('Applications', 'التقديمات'),
  AppString.navProfile: ('Profile', 'الملف الشخصي'),
  AppString.groupWorkforce: ('Workforce planning', 'تخطيط القوى العاملة'),
  AppString.groupTalent: ('Talent acquisition', 'استقطاب المواهب'),
  AppString.groupDecision: ('Interviews & decisions', 'المقابلات والقرارات'),
  AppString.groupCommunication: ('Communications', 'التواصل'),
  AppString.groupGovernance: ('Intelligence & governance', 'الذكاء والحوكمة'),
  AppString.groupMyWork: ('My work', 'مهامي'),
  AppString.groupMyCareer: ('My Journey', 'رحلتي'),
  AppString.groupLeadership: ('Leadership', 'القيادة'),
  AppString.groupDiscover: ('Discover', 'اكتشف'),
  AppString.groupAccount: ('Account', 'الحساب'),
  AppString.navSavedJobs: ('Saved Jobs', 'الوظائف المحفوظة'),
  AppString.navDocuments: ('Documents', 'المستندات'),
  AppString.navSettings: ('Settings', 'الإعدادات'),
  AppString.navWorkforce: ('Workforce planning', 'تخطيط القوى العاملة'),
};
