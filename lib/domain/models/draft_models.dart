class RequisitionDraft {
  String? id;
  String? title;
  String? positionId;
  String? departmentId;
  String? jobFamilyId;
  String? businessUnitId;
  String? locationId;
  String? hiringManagerId;
  String? recruiterId;
  String? employmentTypeId;
  String? workModeId;
  int openPositions = 1;
  String priority = 'Normal';

  // Step 2: Workforce Need
  String? reason; // Replacement, Expansion, New Position
  String? employeeBeingReplaced;
  DateTime? expectedStartDate;
  DateTime? hiringDeadline;
  String? businessJustification;

  // Step 3: Compensation & Budget
  double? minSalary;
  double? maxSalary;
  String? currencyCode;
  String? budgetCode;
  String? costCenterCode;
  String budgetStatus = 'Pending Verification';

  // Step 4: Candidate Requirements
  List<DraftSkill> skills = [];
  List<DraftLanguage> languages = [];
  List<DraftCertification> certifications = [];
  String? educationRequired;
  int minExperienceYears = 0;

  // Step 5: Screening Questions
  List<DraftScreeningQuestion> screeningQuestions = [];

  // Step 6: Publishing
  List<String> publishingChannels = [];
  DateTime? publishingDate;
  DateTime? expiryDate;
  List<DraftSocialPost> socialPosts = [];

  // Step 7: Interviews
  List<DraftInterviewRound> interviewRounds = [];

  // Step 8: AI Config
  bool enableResumeMatching = true;
  bool enableResumeSummary = true;
  bool generateInterviewQuestions = true;
  int minMatchScore = 70;
  bool autoRejectBelowThreshold = false;
  bool enableAiRanking = true;
  bool explainAiDecisions = true;

  // Step 9: Approval workflow customization
  List<String> adHocApprovers = [];

  RequisitionDraft();
}

class DraftSkill {
  String skillId;
  String? customName;
  bool isRequired;
  int weight;
  int yearsRequired;

  DraftSkill({
    required this.skillId,
    this.customName,
    this.isRequired = true,
    this.weight = 1,
    this.yearsRequired = 0,
  });
}

class DraftLanguage {
  String languageId;
  String proficiency; // Basic, Intermediate, Fluent, Native

  DraftLanguage({required this.languageId, this.proficiency = 'Fluent'});
}

class DraftCertification {
  String certificationId;
  bool isRequired;

  DraftCertification({required this.certificationId, this.isRequired = true});
}

class DraftScreeningQuestion {
  String id;
  String question;
  String type; // Yes/No, Multiple Choice, Text
  List<String> options;
  bool isRequired;
  bool autoReject;

  DraftScreeningQuestion({
    required this.id,
    required this.question,
    required this.type,
    List<String>? options,
    this.isRequired = true,
    this.autoReject = false,
  }) : options = options ?? [];
}

class DraftInterviewRound {
  String id;
  String name; // e.g. HR Interview, Technical, Medical, Panel
  String
  type; // HR Screening, Technical, Behavioral, Managerial, Executive, Assessment, Medical, Custom
  String meetingType; // Microsoft Teams, Physical, Phone Call, Custom
  int durationMinutes;
  List<String> panelMemberIds;
  String? evaluationTemplateId;
  String? assessmentTemplateId;
  double passingScore;
  bool assessmentRequired;
  String notes;
  bool autoProgression;
  bool manualReviewRequired;
  bool autoRejectBelowThreshold;

  DraftInterviewRound({
    required this.id,
    required this.name,
    this.type = 'Technical',
    this.meetingType = 'Microsoft Teams',
    this.durationMinutes = 60,
    this.evaluationTemplateId,
    this.assessmentTemplateId,
    this.passingScore = 70.0,
    this.assessmentRequired = false,
    this.notes = '',
    this.autoProgression = true,
    this.manualReviewRequired = true,
    this.autoRejectBelowThreshold = false,
    List<String>? panelMemberIds,
  }) : panelMemberIds = panelMemberIds ?? [];
}

class DraftSocialPost {
  String platform; // LinkedIn, Facebook, Instagram
  bool enabled;
  DateTime? publishDate;
  String content;

  DraftSocialPost({
    required this.platform,
    this.enabled = false,
    this.publishDate,
    this.content = '',
  });
}
