import '../../models/domain.dart';

class Department {
  const Department({required this.id, required this.name});
  final String id;
  final String name;
}

class Location {
  const Location({required this.id, required this.name, required this.city});
  final String id;
  final String name;
  final String city;
}

class Skill {
  const Skill({required this.id, required this.name});
  final String id;
  final String name;
}

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });
  final String id;
  final String name;
  final String email;
  final AppRole role;
}

class Position {
  const Position({
    required this.id,
    required this.title,
    required this.departmentId,
  });
  final String id;
  final String title;
  final String departmentId;
}

class BusinessUnit {
  const BusinessUnit({required this.id, required this.name});
  final String id;
  final String name;
}

class JobFamily {
  const JobFamily({required this.id, required this.name});
  final String id;
  final String name;
}

class Language {
  const Language({required this.id, required this.name});
  final String id;
  final String name;
}

class Certification {
  const Certification({required this.id, required this.name});
  final String id;
  final String name;
}

class Currency {
  const Currency({required this.code, required this.symbol});
  final String code;
  final String symbol;
}

class CostCenter {
  const CostCenter({required this.code, required this.name});
  final String code;
  final String name;
}

class BudgetCode {
  const BudgetCode({required this.code, required this.name});
  final String code;
  final String name;
}

class EmploymentType {
  const EmploymentType({required this.id, required this.name});
  final String id;
  final String name;
}

class WorkMode {
  const WorkMode({required this.id, required this.name});
  final String id;
  final String name;
}

class QuestionBankItem {
  QuestionBankItem({
    required this.id,
    required this.questionText,
    required this.category,
    required this.type,
    List<String> options = const [],
    this.isRequired = true,
    this.knockoutRule,
    this.helpText,
    this.status = 'Active',
    this.version = 'v1.0',
  }) : options = List.unmodifiable(options);
  final String id;
  final String questionText;
  final String category; // e.g. Clinical, Technical, Behavioral
  final String type; // Yes/No, Multiple Choice, Text
  final List<String> options;
  final bool isRequired;
  final String? knockoutRule;
  final String? helpText;
  final String status;
  final String version;
}

class ScreeningTemplate {
  ScreeningTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.version,
    required this.status,
    List<String> baseQuestionIds = const [],
    this.allowCustomQuestions = true,
    List<String> defaultKnockoutRules = const [],
  }) : baseQuestionIds = List.unmodifiable(baseQuestionIds),
       defaultKnockoutRules = List.unmodifiable(defaultKnockoutRules);
  final String id;
  final String name;
  final String category;
  final String version;
  final String status;
  final List<String> baseQuestionIds;
  final bool allowCustomQuestions;
  final List<String> defaultKnockoutRules;
}

class AssessmentTemplate {
  AssessmentTemplate({
    required this.id,
    required this.name,
    required this.type,
    required this.provider,
    required this.durationMinutes,
  });
  final String id;
  final String name;
  final String type; // e.g. Technical, Personality, Cognitive
  final String provider; // e.g. HackerRank, SHL, Internal
  final int durationMinutes;
}

class EvaluationTemplate {
  EvaluationTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.version,
    this.status = 'Published',
  });
  final String id;
  final String name;
  final String category;
  final String version;
  final String status;
}

class ApprovalWorkflow {
  ApprovalWorkflow({
    required this.id,
    required this.name,
    required this.description,
    this.status = 'Active',
    List<String> tiers = const [],
  }) : tiers = List.unmodifiable(tiers);
  final String id;
  final String name;
  final String description;
  final String status;
  final List<String> tiers; // List of role names or user IDs
}

class EnterpriseSkill {
  EnterpriseSkill({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.status = 'Active',
    this.version = 'v1.0',
    List<String> synonyms = const [],
    List<String> relatedJobFamilies = const [],
  }) : synonyms = List.unmodifiable(synonyms),
       relatedJobFamilies = List.unmodifiable(relatedJobFamilies);
  final String id;
  final String name;
  final String category;
  final String description;
  final String status;
  final String version;
  final List<String> synonyms;
  final List<String> relatedJobFamilies;
}

class AIConfiguration {
  AIConfiguration({
    this.enableAutoScreening = true,
    this.autoRejectThreshold = 50.0,
    this.matchScoreThreshold = 75.0,
    this.enableInterviewAnalysis = true,
  });
  final bool enableAutoScreening;
  final double autoRejectThreshold;
  final double matchScoreThreshold;
  final bool enableInterviewAnalysis;
}

class JobFamilyConfiguration {
  JobFamilyConfiguration({
    required this.jobFamilyId,
    List<String> suggestedSkillIds = const [],
    List<String> suggestedCompetencyIds = const [],
    this.defaultScreeningTemplateId,
    this.defaultInterviewWorkflowId,
    this.defaultEvaluationTemplateId,
    this.defaultApprovalWorkflowId,
    this.defaultPublishingTemplateId,
    this.defaultOfferTemplateId,
    this.defaultOnboardingTemplateId,
    AIConfiguration? aiConfig,
  }) : suggestedSkillIds = List.unmodifiable(suggestedSkillIds),
       suggestedCompetencyIds = List.unmodifiable(suggestedCompetencyIds),
       aiConfiguration = aiConfig ?? AIConfiguration();

  final String jobFamilyId;
  final List<String> suggestedSkillIds;
  final List<String> suggestedCompetencyIds;
  final String? defaultScreeningTemplateId;
  final String? defaultInterviewWorkflowId;
  final String? defaultEvaluationTemplateId;
  final String? defaultApprovalWorkflowId;
  final String? defaultPublishingTemplateId;
  final String? defaultOfferTemplateId;
  final String? defaultOnboardingTemplateId;
  final AIConfiguration aiConfiguration;
}
