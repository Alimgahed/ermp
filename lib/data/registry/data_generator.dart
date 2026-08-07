import 'dart:math';
import '../../models/domain.dart';
import '../../domain/models/master_data.dart' as md;
import '../../domain/models/transactional_data.dart' as td;
import 'enterprise_data_registry.dart';

class DataGenerator {
  static void populate(EnterpriseDataRegistry registry, {DateTime? now}) {
    final rand = Random(42);
    final seedNow = now ?? DateTime(2026, 8, 7, 9);

    // --- 1. Master Data ---

    final departments = [
      'Clinical Services',
      'IT & Digital',
      'Laboratory',
      'Pharmacy',
      'Radiology',
      'Nursing',
      'Finance',
      'Human Resources',
      'Operations',
      'Quality & Safety',
      'Research',
      'Procurement',
      'Facilities',
      'Patient Experience',
      'Supply Chain',
      'Legal & Compliance',
      'Public Relations',
      'Medical Records',
      'Nutrition & Dietetics',
      'Infection Control',
      'Biomedical Engineering'
    ];
    for (var i = 0; i < departments.length; i++) {
      final id = 'DEP-${i + 1}';
      registry.departments[id] = md.Department(id: id, name: departments[i]);
    }

    final locations = [
      'Cairo - Main Campus',
      'Cairo - Outpatient',
      'Nasr City Clinic',
      'New Cairo Specialized',
      'Giza - Inpatient',
      'Maadi Research Center',
      'Heliopolis HQ',
      'Alexandria Branch',
      'Mansoura Branch',
      'Tanta Satellite',
      'Assiut Regional',
      'Smart Village IT Hub',
      'Sheikh Zayed Clinic'
    ];
    for (var i = 0; i < locations.length; i++) {
      final id = 'LOC-${i + 1}';
      registry.locations[id] = md.Location(
        id: id,
        name: locations[i],
        city: locations[i].split(' - ').first,
      );
    }

    final skillNames = [
      'Oncology nursing',
      'BLS',
      'ACLS',
      'Patient care',
      'Power BI',
      'SQL',
      'Python',
      'PCR',
      'LIMS',
      'Quality control',
      'ICU',
      'Dart',
      'Flutter',
      'Data analysis',
      'Medical Coding',
      'Epic Systems',
      'Cerner',
      'Phlebotomy',
      'Infection Control Protocols',
      'Clinical Trials Coordination',
      'Kubernetes',
      'AWS',
      'Agile Project Management',
      'Financial Modeling'
    ];
    for (var i = 0; i < skillNames.length; i++) {
      final id = 'SKL-${i + 1}';
      registry.skills[id] = md.Skill(id: id, name: skillNames[i]);
    }

    final businessUnits = ['Clinical', 'Corporate', 'Research', 'Support', 'Operations', 'Technology'];
    for (var i = 0; i < businessUnits.length; i++) {
      final id = 'BU-${i + 1}';
      registry.businessUnits[id] = md.BusinessUnit(
        id: id,
        name: businessUnits[i],
      );
    }

    final jobFamilies = [
      'Nursing',
      'Physicians',
      'Allied Health',
      'IT',
      'Finance',
      'Administration',
      'Research & Data',
      'Facilities Management',
      'Executives'
    ];
    for (var i = 0; i < jobFamilies.length; i++) {
      final id = 'JF-${i + 1}';
      registry.jobFamilies[id] = md.JobFamily(id: id, name: jobFamilies[i]);
    }

    final languages = ['Arabic', 'English', 'French', 'German', 'Spanish', 'Italian'];
    for (var i = 0; i < languages.length; i++) {
      final id = 'LAN-${i + 1}';
      registry.languages[id] = md.Language(id: id, name: languages[i]);
    }

    final certifications = [
      'BLS',
      'ACLS',
      'PMP',
      'CPA',
      'CISSP',
      'Board Certified',
      'AWS Certified Solutions Architect',
      'Certified Scrum Master',
      'CFA Level 1'
    ];
    for (var i = 0; i < certifications.length; i++) {
      final id = 'CRT-${i + 1}';
      registry.certifications[id] = md.Certification(
        id: id,
        name: certifications[i],
      );
    }

    registry.currencies['EGP'] = md.Currency(code: 'EGP', symbol: 'EGP');
    registry.currencies['USD'] = md.Currency(code: 'USD', symbol: '\$');
    registry.currencies['EUR'] = md.Currency(code: 'EUR', symbol: '€');

    final costCenters = ['CC-1001', 'CC-1002', 'CC-2001', 'CC-3001', 'CC-4001', 'CC-5001'];
    for (var cc in costCenters) {
      registry.costCenters[cc] = md.CostCenter(
        code: cc,
        name: 'Cost Center $cc',
      );
    }

    final budgetCodes = ['OPEX-26', 'CAPEX-26', 'PRJ-101', 'RND-200', 'IT-300'];
    for (var bc in budgetCodes) {
      registry.budgetCodes[bc] = md.BudgetCode(code: bc, name: 'Budget $bc');
    }

    registry.employmentTypes['FT'] = md.EmploymentType(
      id: 'FT',
      name: 'Full-time',
    );
    registry.employmentTypes['PT'] = md.EmploymentType(
      id: 'PT',
      name: 'Part-time',
    );
    registry.employmentTypes['CT'] = md.EmploymentType(
      id: 'CT',
      name: 'Contract',
    );
    registry.employmentTypes['IN'] = md.EmploymentType(
      id: 'IN',
      name: 'Internship',
    );

    registry.workModes['ON'] = md.WorkMode(id: 'ON', name: 'On-site');
    registry.workModes['HY'] = md.WorkMode(id: 'HY', name: 'Hybrid');
    registry.workModes['RE'] = md.WorkMode(id: 'RE', name: 'Remote');

    // --- Enterprise Recruitment Assets ---
    registry.questionBank['QB-1'] = md.QuestionBankItem(
      id: 'QB-1',
      questionText: 'Do you have a valid Medical License in Egypt?',
      category: 'Clinical',
      type: 'Yes/No',
      knockoutRule: 'Must equal Yes',
    );
    registry.questionBank['QB-2'] = md.QuestionBankItem(
      id: 'QB-2',
      questionText: 'How many years of ICU experience do you have?',
      category: 'Clinical',
      type: 'Number',
    );
    registry.questionBank['QB-3'] = md.QuestionBankItem(
      id: 'QB-3',
      questionText: 'Are you familiar with Clean Architecture?',
      category: 'Technical',
      type: 'Yes/No',
    );
    registry.questionBank['QB-4'] = md.QuestionBankItem(
      id: 'QB-4',
      questionText: 'Which programming languages are you proficient in?',
      category: 'Technical',
      type: 'Multiple Choice',
      options: ['Dart', 'Python', 'Java', 'C#', 'TypeScript', 'Go'],
    );
    registry.questionBank['QB-5'] = md.QuestionBankItem(
      id: 'QB-5',
      questionText: 'Can you work rotating night shifts?',
      category: 'Clinical',
      type: 'Yes/No',
    );

    registry.screeningTemplates['TPL-1'] = md.ScreeningTemplate(
      id: 'TPL-1',
      name: 'Clinical Standard Template',
      category: 'Clinical',
      version: 'v1.1',
      status: 'Published',
      baseQuestionIds: ['QB-1', 'QB-2', 'QB-5'],
    );
    registry.screeningTemplates['TPL-2'] = md.ScreeningTemplate(
      id: 'TPL-2',
      name: 'Software Engineer Template',
      category: 'IT',
      version: 'v1.0',
      status: 'Published',
      baseQuestionIds: ['QB-3', 'QB-4'],
    );
    registry.screeningTemplates['TPL-3'] = md.ScreeningTemplate(
      id: 'TPL-3',
      name: 'Administrative Staff Template',
      category: 'General',
      version: 'v1.0',
      status: 'Published',
      baseQuestionIds: [],
    );

    registry.evaluationTemplates['EVAL-1'] = md.EvaluationTemplate(
      id: 'EVAL-1',
      name: 'Standard HR Evaluation',
      category: 'General',
      version: 'v1.0',
    );
    registry.evaluationTemplates['EVAL-2'] = md.EvaluationTemplate(
      id: 'EVAL-2',
      name: 'Technical Evaluation (Engineering)',
      category: 'IT',
      version: 'v2.1',
    );
    registry.evaluationTemplates['EVAL-3'] = md.EvaluationTemplate(
      id: 'EVAL-3',
      name: 'Clinical Assessment',
      category: 'Clinical',
      version: 'v1.3',
    );

    registry.assessmentTemplates['AST-1'] = md.AssessmentTemplate(
      id: 'AST-1',
      name: 'HackerRank Data Structures',
      type: 'Technical',
      provider: 'HackerRank',
      durationMinutes: 60,
    );
    registry.assessmentTemplates['AST-2'] = md.AssessmentTemplate(
      id: 'AST-2',
      name: 'MBTI Personality Test',
      type: 'Personality',
      provider: 'SHL',
      durationMinutes: 30,
    );
    registry.assessmentTemplates['AST-3'] = md.AssessmentTemplate(
      id: 'AST-3',
      name: 'Clinical Case Study',
      type: 'Clinical',
      provider: 'Internal',
      durationMinutes: 90,
    );
    registry.evaluationTemplates['EVAL-4'] = md.EvaluationTemplate(
      id: 'EVAL-4',
      name: 'Managerial & Leadership',
      category: 'Management',
      version: 'v1.0',
    );
    registry.evaluationTemplates['EVAL-5'] = md.EvaluationTemplate(
      id: 'EVAL-5',
      name: 'Behavioral Fit',
      category: 'General',
      version: 'v1.1',
    );

    registry.approvalWorkflows['AW-1'] = md.ApprovalWorkflow(
      id: 'AW-1',
      name: 'Standard 2-Tier Approval',
      description: 'Requires Manager then HR approval',
      tiers: ['Hiring Manager', 'HR Representative'],
    );
    registry.approvalWorkflows['AW-2'] = md.ApprovalWorkflow(
      id: 'AW-2',
      name: 'Executive 3-Tier Approval',
      description: 'Requires Manager, HR, and VP approval',
      tiers: ['Hiring Manager', 'HR Representative', 'VP'],
    );
    registry.approvalWorkflows['AW-3'] = md.ApprovalWorkflow(
      id: 'AW-3',
      name: 'IT Special Approval',
      description: 'Requires IT Director approval',
      tiers: ['Hiring Manager', 'IT Director', 'HR Representative'],
    );

    registry.enterpriseSkills['ES-1'] = md.EnterpriseSkill(
      id: 'ES-1',
      name: 'Flutter',
      category: 'Technical',
      description: 'Cross-platform mobile development',
    );
    registry.enterpriseSkills['ES-2'] = md.EnterpriseSkill(
      id: 'ES-2',
      name: 'Dart',
      category: 'Technical',
      description: 'Dart programming language',
    );
    registry.enterpriseSkills['ES-3'] = md.EnterpriseSkill(
      id: 'ES-3',
      name: 'ICU',
      category: 'Clinical',
      description: 'Intensive Care Unit protocols',
    );
    registry.enterpriseSkills['ES-4'] = md.EnterpriseSkill(
      id: 'ES-4',
      name: 'Patient Safety',
      category: 'Clinical',
      description: 'Standard patient safety procedures',
    );
    registry.enterpriseSkills['ES-5'] = md.EnterpriseSkill(
      id: 'ES-5',
      name: 'Phlebotomy',
      category: 'Clinical',
      description: 'Blood drawing procedures',
    );
    registry.enterpriseSkills['ES-6'] = md.EnterpriseSkill(
      id: 'ES-6',
      name: 'Data Analysis',
      category: 'Technical',
      description: 'Analyzing structured datasets',
    );

    registry.jobFamilyConfigurations['JF-1'] = md.JobFamilyConfiguration(
      jobFamilyId: 'JF-1', // Nursing
      suggestedSkillIds: ['ES-3', 'ES-4', 'ES-5'],
      defaultScreeningTemplateId: 'TPL-1',
      defaultEvaluationTemplateId: 'EVAL-3',
    );
    registry.jobFamilyConfigurations['JF-4'] = md.JobFamilyConfiguration(
      jobFamilyId: 'JF-4', // IT
      suggestedSkillIds: ['ES-1', 'ES-2', 'ES-6'],
      defaultScreeningTemplateId: 'TPL-2',
      defaultEvaluationTemplateId: 'EVAL-2',
    );
    registry.jobFamilyConfigurations['JF-6'] = md.JobFamilyConfiguration(
      jobFamilyId: 'JF-6', // Admin
      suggestedSkillIds: [],
      defaultScreeningTemplateId: 'TPL-3',
      defaultEvaluationTemplateId: 'EVAL-1',
    );

    final egyptianNames = [
      'Ahmed Youssef',
      'Sara Khaled',
      'Mohamed Tarek',
      'Nourhan Ali',
      'Omar Farouk',
      'Mona Hassan',
      'Mahmoud Ibrahim',
      'Salma Nabil',
      'Karim Magdy',
      'Hala Samir',
      'Tarek Ziad',
      'Reem Essam',
      'Hisham Mostafa',
      'Dina Fawzy',
      'Khaled Adel',
      'Amira Said',
      'Youssef Gamal',
      'Nadia Sherif',
      'Tamer Wael',
      'Rania Ezzat',
      'Amr Bahaa',
      'Hadeer Mounir',
      'Essam Hossam',
      'Laila Mourad',
      'Sherif Kamel',
      'Maha Safwat',
      'Ziad Emad',
      'Farah Ayman',
      'Hesham Fathi',
      'Mai Nader',
      'Ali Shaheen',
      'Yasmine Medhat',
      'Ibrahim Galal',
      'Nadine Magdy',
      'Mustafa Helmy',
      'Shahd Yassin',
      'Adel Karem',
      'Farida Mansour'
    ];

    int userIdx = 1;
    int nameIdx = 0;

    final recruiters = <md.User>[];
    for (var i = 0; i < 30; i++) {
      final id = 'USR-$userIdx';
      final name = egyptianNames[nameIdx % egyptianNames.length];
      nameIdx++;
      final u = md.User(
        id: id,
        name: '$name (HR)',
        email: '${name.replaceAll(' ', '.').toLowerCase()}@57357.org',
        role: AppRole.hr,
      );
      registry.users[id] = u;
      recruiters.add(u);
      userIdx++;
    }

    final hiringManagers = <md.User>[];
    for (var i = 0; i < 20; i++) {
      final id = 'USR-$userIdx';
      final name = egyptianNames[nameIdx % egyptianNames.length];
      nameIdx++;
      final u = md.User(
        id: id,
        name: '$name (Manager)',
        email: '${name.replaceAll(' ', '.').toLowerCase()}@57357.org',
        role: AppRole.manager,
      );
      registry.users[id] = u;
      hiringManagers.add(u);
      userIdx++;
    }
    
    final interviewers = <md.User>[];
    for (var i = 0; i < 30; i++) {
      final id = 'USR-$userIdx';
      final name = egyptianNames[nameIdx % egyptianNames.length];
      nameIdx++;
      final u = md.User(
        id: id,
        name: '$name (Interviewer)',
        email: '${name.replaceAll(' ', '.').toLowerCase()}@57357.org',
        role: AppRole.manager, // They login as manager role for the demo to see interviewer workspace
      );
      registry.users[id] = u;
      interviewers.add(u);
      userIdx++;
    }

    // --- 2. Transactional Data ---

    // 40 canonical requisitions
    final jobTitles = [
      'Senior Oncology Nurse',
      'Clinical Data Analyst',
      'Laboratory Specialist',
      'Pediatric ICU Nurse',
      'Senior Pharmacist',
      'Radiology Technologist',
      'Finance Business Partner',
      'Clinical Research Coordinator',
      'Cybersecurity Analyst',
      'Medical Laboratory Technologist',
      'Procurement Specialist',
      'Facilities Engineer',
    ];

    final stages = RequisitionStage.values;

    for (var i = 0; i < 40; i++) {
      final id = 'REQ-57357-${100 + i}';
      final dept = registry.departments.values.elementAt(
        rand.nextInt(registry.departments.length),
      );
      final loc = registry.locations.values.elementAt(
        rand.nextInt(registry.locations.length),
      );
      final mgr = hiringManagers[rand.nextInt(hiringManagers.length)];
      final title = jobTitles[rand.nextInt(jobTitles.length)];

      final posId = 'POS-${i + 1}';
      registry.positions[posId] = md.Position(
        id: posId,
        title: title,
        departmentId: dept.id,
      );

      final req = Requisition(
        id: id,
        title: title,
        department: dept.name,
        location: loc.name,
        salary: 'EGP ${20 + rand.nextInt(40)}k – ${40 + rand.nextInt(40)}k',
        budget: 'EGP ${200000 + rand.nextInt(500000)}',
        stage: () {
          var s = stages[rand.nextInt(stages.length)];
          return s == RequisitionStage.hrReview ? RequisitionStage.published : s;
        }(),
        expiry: seedNow.add(Duration(days: rand.nextInt(30))),
        skills: const ['Patient care', 'Communication'],
        approvals: const [],
        publishedChannels: ['Career Site', 'LinkedIn'],
      );
      registry.requisitions[id] = req;

      // Approval Route for each requisition
      final routeId = 'RTE-${i + 1}';
      registry.approvalRoutes[routeId] = td.ApprovalRoute(
        id: routeId,
        workforceRequestId: req.id,
        steps: [
          td.ApprovalRouteStep(
            id: 'STP-$i-1',
            label: 'Hiring Manager',
            approverId: mgr.id,
            status: 'Approved',
            updatedAt: seedNow.subtract(Duration(days: 2)),
          ),
          td.ApprovalRouteStep(
            id: 'STP-$i-2',
            label: 'HR Review',
            approverId: recruiters[rand.nextInt(recruiters.length)].id,
            status: req.stage == RequisitionStage.pendingApproval
                ? 'Pending'
                : 'Approved',
            updatedAt: seedNow.subtract(Duration(days: 1)),
          ),
        ],
      );
    }

    // --- Hiring Requests & Drafts ---
    final hiringRequests = [
      HiringRequest(
        id: 'REQ-001',
        title: 'Senior Frontend Engineer',
        department: 'Engineering',
        budget: '\$120,000',
        stage: RequestStage.recruiterReview,
        createdAt: seedNow.subtract(const Duration(days: 2)),
        priority: RequestPriority.high,
        draftId: 'DRAFT-001',
        assignedRecruiterId: null,
        stageHistory: [
          StageHistory(
            stage: RequestStage.submitted,
            ownerId: 'MGR-1',
            startedAt: seedNow.subtract(const Duration(days: 2)),
            completedAt: seedNow.subtract(const Duration(days: 2)),
            slaTargetHours: 24,
            isOverdue: false,
          ),
          StageHistory(
            stage: RequestStage.recruiterReview,
            ownerId: 'POOL',
            startedAt: seedNow.subtract(const Duration(days: 2)),
            slaTargetHours: 24,
            isOverdue: true,
          ),
        ],
        timeline: [
          ApprovalTimelineEvent(action: 'Created', actor: 'Hiring Manager', time: seedNow.subtract(const Duration(days: 2, hours: 2))),
          ApprovalTimelineEvent(action: 'Submitted', actor: 'Hiring Manager', time: seedNow.subtract(const Duration(days: 2))),
        ],
      ),
      HiringRequest(
        id: 'REQ-002',
        title: 'Product Marketing Manager',
        department: 'Marketing',
        budget: '\$95,000',
        stage: RequestStage.submitted,
        createdAt: seedNow.subtract(const Duration(days: 5)),
        priority: RequestPriority.medium,
        draftId: 'DRAFT-002',
        stageHistory: [
          StageHistory(
            stage: RequestStage.submitted,
            ownerId: 'MGR-2',
            startedAt: seedNow.subtract(const Duration(days: 5)),
            completedAt: seedNow.subtract(const Duration(days: 5)),
            slaTargetHours: 24,
            isOverdue: false,
          ),
        ],
        timeline: [
          ApprovalTimelineEvent(action: 'Submitted', actor: 'Hiring Manager', time: seedNow.subtract(const Duration(days: 5))),
        ],
      ),
    ];
    for (final req in hiringRequests) {
      registry.hiringRequests[req.id] = req;
      
      // We will create dynamic mock map data instead of a real DraftModel object 
      // since Draft models might not be fully accessible here without importing.
      // But we can just store an empty draft or skip storing drafts for mock and handle null in the UI.
    }


    // 250 Candidates & Applications
    final appStages = ApplicationStage.values;
    for (var i = 0; i < 250; i++) {
      final req = registry.requisitions.values.elementAt(
        rand.nextInt(registry.requisitions.length),
      );

      final candidateId = 'CAN-${1000 + i}';
      final scenarioNames = [
        'Nour Adel',
        'Mariam Hassan',
        'Omar Farouk',
        'Sarah Mostafa',
      ];
      final name = i < scenarioNames.length
          ? scenarioNames[i]
          : '${egyptianNames[i % egyptianNames.length]} '
                '${egyptianNames[(i ~/ egyptianNames.length) % egyptianNames.length].split(' ').last}';
      final stage = appStages[rand.nextInt(appStages.length)];
      final assessmentScore = stage.index >= ApplicationStage.interview.index
          ? 70 + rand.nextInt(30)
          : 0;
      final interviewScore = stage.index >= ApplicationStage.offer.index
          ? 70 + rand.nextInt(30)
          : 0;
      final candidate = Candidate(
        id: candidateId,
        name: name,
        email: 'candidate$i@example.com',
        department: req.department,
        source: ['LinkedIn', 'Career Site', 'Referral'][rand.nextInt(3)],
        stage: stage,
        matchScore: 60 + rand.nextInt(40),
        assessmentScore: assessmentScore,
        interviewScore: interviewScore,
        skills: ['Patient care'],
        experience: '${1 + rand.nextInt(10)} years',
        education: 'BSc',
      );
      registry.candidates[candidateId] = candidate;

      final appId = 'APP-${1000 + i}';
      final app = td.Application(
        id: appId,
        workforceRequestId: req.id,
        candidateId: candidateId,
        appliedAt: seedNow.subtract(Duration(days: rand.nextInt(60))),
      );
      registry.applications[appId] = app;

      // Create Interviews & Offers
      if (candidate.stage == ApplicationStage.interview ||
          candidate.stage.index > ApplicationStage.interview.index) {
        final interviewId = 'INT-$i';
        registry.interviews[interviewId] = td.Interview(
          id: interviewId,
          applicationId: app.id,
          scheduledAt: seedNow.subtract(Duration(days: rand.nextInt(10))),
          panelIds: [
            hiringManagers[rand.nextInt(hiringManagers.length)].id,
            recruiters[0].id,
          ],
          score: candidate.interviewScore,
          isConfirmed: true,
        );
      }

      if (candidate.stage == ApplicationStage.offer ||
          candidate.stage == ApplicationStage.hired) {
        final offerId = 'OFF-$i';
        registry.offers[offerId] = td.Offer(
          id: offerId,
          applicationId: app.id,
          isAccepted: candidate.stage == ApplicationStage.hired,
          issuedAt: seedNow.subtract(Duration(days: rand.nextInt(5))),
        );
      }
    }

    registry.notifications['NOT-1'] = NotificationItem(
      id: 'NOT-1',
      type: NotificationType.hiringRequest,
      title: 'HR approval required',
      body: 'Senior Oncology Nurse is ready for HR review.',
      channel: 'Email',
      status: DeliveryState.delivered,
      time: seedNow.subtract(const Duration(minutes: 35)),
    );
    registry.notifications['NOT-2'] = NotificationItem(
      id: 'NOT-2',
      type: NotificationType.interview,
      title: 'Teams meeting created',
      body: 'Meeting invitation was delivered.',
      channel: 'WhatsApp',
      status: DeliveryState.read,
      time: seedNow.subtract(const Duration(hours: 2)),
    );
    registry.notifications['NOT-3'] = NotificationItem(
      id: 'NOT-3',
      type: NotificationType.systemEvent,
      title: 'Feedback pending',
      body: 'Feedback is due today.',
      channel: 'In-App',
      status: DeliveryState.pending,
      time: seedNow.subtract(const Duration(hours: 4)),
    );
    registry.auditLogs['AUD-1'] = AuditItem(
      'Candidate shortlisted',
      'CAN-1003',
      'Sarah Mostafa · HR',
      seedNow.subtract(const Duration(hours: 2)),
    );
    const channelData = [
      ChannelMetric('Career Site', 1830, 410, 138),
      ChannelMetric('LinkedIn', 2450, 585, 192),
      ChannelMetric('Facebook', 1290, 250, 74),
      ChannelMetric('Instagram', 960, 180, 46),
    ];
    for (final metric in channelData) {
      registry.channelMetrics[metric.channel] = metric;
    }
    const slaData = [
      SlaItem('HR review · Senior Oncology Nurse', 5, SlaState.attention),
      SlaItem('Feedback · Omar Farouk', -2, SlaState.overdue),
      SlaItem('Offer acceptance · Mariam Hassan', 71, SlaState.healthy),
    ];
    for (var index = 0; index < slaData.length; index++) {
      registry.slaTrackers['SLA-${index + 1}'] = slaData[index];
    }
    registry.savedSearches.addAll({
      'Strong clinical talent',
      'Data analysts available now',
    });
  }
}
