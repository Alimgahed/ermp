import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:ermp/core/brand.dart';
import 'package:ermp/core/design_system/document_surface.dart';
import 'package:ermp/core/design_system/enterprise_tokens.dart';
import 'package:ermp/core/permissions.dart';
import 'package:ermp/domain/commands/enterprise_command_bus.dart';
import 'package:ermp/main.dart';
import 'package:ermp/models/domain.dart';
import 'package:ermp/store/demo_store.dart';
import 'package:ermp/features/shell/app_shell.dart' show RoleMenu;
import 'package:ermp/features/shell/enterprise_navigation.dart';

void main() {
  testWidgets('login opens the HR enterprise shell and requisition workspace', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const InfoHireApp());
    await tester.tap(find.text('HR & Recruitment').first);
    await tester.pumpAndSettle();
    expect(find.text('Recruitment operations'), findsOneWidget);
    final navTarget = find.ancestor(
      of: find.text('Requisitions'),
      matching: find.byType(InkWell),
    );
    await tester.tap(navTarget.first);
    await tester.pumpAndSettle();
    expect(find.text('Requisition control center'), findsOneWidget);
  });

  test(
    'demo sessions are isolated and commands update the canonical registry',
    () {
      final first = DemoStore.seeded();
      final second = DemoStore.seeded();
      final before = second.requisitions.length;

      first.createRequisition(
        'Clinical Pharmacist',
        'Pharmacy',
        'EGP 50,000 – 70,000',
        'EGP 350,000',
      );

      expect(first.requisitions.first.title, 'Clinical Pharmacist');
      expect(
        first.masterData.requisitions[first.requisitions.first.id]?.stage,
        RequisitionStage.pendingApproval,
      );
      expect(second.requisitions.length, before);
    },
  );

  test('domain commands replace immutable records and invalidate once', () {
    final store = DemoStore.seeded();
    final before = store.candidates.firstWhere(
      (candidate) => candidate.stage != ApplicationStage.rejected,
    );
    final auditCount = store.audit.length;
    final activityCount = store.activityTimeline.length;
    final notificationCount = store.notifications.length;
    var invalidations = 0;
    store.addListener(() => invalidations++);

    store.moveCandidate(before, ApplicationStage.rejected, reason: 'Demo');

    final after = store.candidates.firstWhere(
      (candidate) => candidate.id == before.id,
    );
    expect(identical(before, after), isFalse);
    expect(before.stage, isNot(ApplicationStage.rejected));
    expect(after.stage, ApplicationStage.rejected);
    expect(store.audit.length, auditCount + 1);
    expect(store.activityTimeline.length, activityCount + 1);
    expect(store.notifications.length, notificationCount + 4);
    expect(invalidations, 1);
  });

  test(
    'candidate rejection retains a talent-pool candidate and creates audit state',
    () {
      final store = DemoStore.seeded();
      final candidate = store.candidates.firstWhere(
        (c) => c.name == 'Nour Adel',
      );
      store.moveCandidate(
        candidate,
        ApplicationStage.rejected,
        reason: 'Experience gap',
      );
      final updated = store.candidates.firstWhere(
        (item) => item.id == candidate.id,
      );
      expect(updated.talentPool, isTrue);
      expect(store.audit.first.action, contains('Rejected'));
    },
  );

  test('executive commands are denied before registry mutation', () {
    final store = DemoStore.seeded();
    store.switchRole(AppRole.executive);
    final before = store.requisitions.length;
    final auditBefore = store.audit.length;
    final notificationsBefore = store.notifications.length;
    var invalidations = 0;
    store.addListener(() => invalidations++);

    expect(
      () => store.createRequisition('Blocked', 'Finance', 'EGP 1', 'EGP 1'),
      throwsA(isA<PermissionDenied>()),
    );
    expect(store.requisitions.length, before);
    expect(store.audit.length, auditBefore);
    expect(store.notifications.length, notificationsBefore);
    expect(invalidations, 0);
  });

  test('validation failure commits no partial canonical state', () {
    final store = DemoStore.seeded();
    final requisitionCount = store.requisitions.length;
    final positionCount = store.masterData.positions.length;
    final auditCount = store.audit.length;
    var invalidations = 0;
    store.addListener(() => invalidations++);

    expect(
      () => store.createRequisition('', 'Finance', 'EGP 1', 'EGP 1'),
      throwsA(isA<CommandValidationError>()),
    );

    expect(store.requisitions.length, requisitionCount);
    expect(store.masterData.positions.length, positionCount);
    expect(store.audit.length, auditCount);
    expect(invalidations, 0);
  });

  test('requisition approval matrix inserts finance only above thresholds', () {
    final store = DemoStore.seeded(seedTime: DateTime(2026, 8, 7, 9));

    store.createRequisition(
      'Clinical Pharmacist',
      'Pharmacy',
      'EGP 55,000 – 70,000',
      'EGP 350,000',
    );
    final highValue = store.requisitions.first;
    expect(
      highValue.approvals.map((step) => step.label),
      containsAllInOrder([
        'Hiring Manager',
        'Department Director',
        'Finance Approval',
        'HR Approval',
      ]),
    );
    expect(highValue.approvals.first.status, 'Approved');
    expect(
      highValue.approvals.skip(1).every((step) => step.status == 'Pending'),
      isTrue,
    );

    store.createRequisition(
      'Staff Nurse',
      'Nursing',
      'EGP 25,000 – 35,000',
      'EGP 180,000',
    );
    final standard = store.requisitions.first;
    expect(
      standard.approvals.map((step) => step.label),
      isNot(contains('Finance Approval')),
    );
  });

  test('publishing completes approvals and records all mock channels', () {
    final store = DemoStore.seeded();
    store.createRequisition(
      'Radiology Specialist',
      'Radiology',
      'EGP 45,000',
      'EGP 250,000',
    );
    final request = store.requisitions.first;

    store.approveAndPublish(request);

    final published = store.requisitions.firstWhere(
      (item) => item.id == request.id,
    );
    expect(published.stage, RequisitionStage.published);
    expect(
      published.approvals.every((step) => step.status == 'Approved'),
      isTrue,
    );
    expect(
      published.publishedChannels,
      containsAll(['Career Site', 'LinkedIn', 'Facebook', 'Instagram']),
    );
  });

  test('major workflow events fan out through the notification hub', () {
    final store = DemoStore.seeded();
    final before = store.notifications.length;
    final candidate = store.candidates.firstWhere(
      (item) => item.stage == ApplicationStage.applied,
    );

    store.moveCandidate(candidate, ApplicationStage.shortlisted);

    final created = store.notifications.take(4).toList();
    expect(store.notifications.length, before + 4);
    expect(created.map((notification) => notification.channel).toSet(), {
      'In-App',
      'Email',
      'SMS',
      'WhatsApp',
    });
    expect(
      created.every(
        (notification) => notification.body.contains('DEMO / MOCK'),
      ),
      isTrue,
    );
    expect(
      created.any(
        (notification) => notification.status == DeliveryState.pending,
      ),
      isTrue,
    );
  });

  test(
    'assessment scoring and interview confirmation update shared profile state',
    () {
      final store = DemoStore.seeded();
      final candidate = store.candidates.firstWhere(
        (item) => item.stage == ApplicationStage.applied,
      );

      store.scheduleInterview(candidate, assessment: true);
      store.switchRole(AppRole.candidate);
      var updated = store.candidates.firstWhere(
        (item) => item.id == candidate.id,
      );
      store.confirm(updated);
      updated = store.candidates.firstWhere((item) => item.id == candidate.id);
      store.completeAssessment(updated);
      updated = store.candidates.firstWhere((item) => item.id == candidate.id);

      expect(updated.stage, ApplicationStage.interview);
      expect(updated.confirmed, isTrue);
      expect(updated.assessmentScore, 84);
      expect(store.audit.first.action, contains('Assessment'));
    },
  );

  test('onboarding checklist progress is immutable and audited', () {
    final store = DemoStore.seeded();
    store.switchRole(AppRole.candidate);
    final candidate = store.candidates.firstWhere(
      (item) => item.stage == ApplicationStage.hired,
    );
    final before = candidate.documents.where((item) => item).length;

    store.toggleDocument(candidate, 1);

    final updated = store.candidates.firstWhere(
      (item) => item.id == candidate.id,
    );
    expect(identical(candidate, updated), isFalse);
    expect(updated.documents.where((item) => item).length, before + 1);
    expect(store.audit.first.action, contains('document'));
  });

  test(
    'overall hiring score exposes components and redistributes missing assessment weight',
    () {
      final store = DemoStore.seeded();
      final candidateWithoutAssessment = store.candidates.firstWhere(
        (item) => item.assessmentScore == 0,
      );
      final score = candidateWithoutAssessment.hiringScore;

      expect(
        score.components.keys,
        containsAll([
          'CV Match',
          'Assessment',
          'Interview / Panel',
          'Experience',
          'Skills',
        ]),
      );
      expect(score.appliedWeights['Assessment'], 0);
      expect(
        score.appliedWeights.values.reduce((left, right) => left + right),
        closeTo(1, .0001),
      );
      expect(score.finalScore, candidateWithoutAssessment.overallScore);
      expect(['Proceed', 'Hold', 'Reject'], contains(score.recommendation));
    },
  );

  test('offer acceptance completes mock hiring handoff', () {
    final store = DemoStore.seeded();
    store.switchRole(AppRole.candidate);
    final candidate = store.candidates.firstWhere(
      (c) => c.name == 'Mariam Hassan',
    );
    store.acceptOffer(candidate);
    final updated = store.candidates.firstWhere(
      (item) => item.id == candidate.id,
    );
    expect(updated.stage, ApplicationStage.hired);
    expect(updated.offerAccepted, isTrue);
    expect(store.audit.first.action, contains('Oracle Fusion'));
  });

  test('candidate demo context persists a selected journey scenario', () {
    final store = DemoStore.seeded();
    expect(
      store.candidatePortalScenarios
          .where(
            (candidate) => candidate.id == store.candidatePortalCandidate.id,
          )
          .length,
      1,
    );
    final offerScenario = store.candidatePortalScenarios.firstWhere(
      (candidate) => candidate.stage == ApplicationStage.offer,
    );

    store.selectCandidatePortalScenario(offerScenario.id);

    expect(store.candidatePortalCandidate.id, offerScenario.id);
    expect(store.candidatePortalCandidate.stage, ApplicationStage.offer);
  });

  test('feedback submission locks scorecard and HR unlock is audited', () {
    final store = DemoStore.seeded();
    final candidate = store.candidates.firstWhere(
      (item) => item.stage == ApplicationStage.interview,
    );

    store.switchRole(AppRole.manager);
    store.submitFeedback(candidate, 86);
    var updated = store.candidates.firstWhere(
      (item) => item.id == candidate.id,
    );
    expect(updated.feedbackLocked, isTrue);
    expect(store.audit.first.action, contains('locked'));

    store.switchRole(AppRole.hr);
    store.unlockFeedback(candidate);
    updated = store.candidates.firstWhere((item) => item.id == candidate.id);
    expect(updated.feedbackLocked, isFalse);
    expect(store.audit.first.action, contains('unlocked'));
  });

  test('manager offer approval routes the candidate to HR offer review', () {
    final store = DemoStore.seeded();
    final candidate = store.candidates.firstWhere(
      (item) => item.stage == ApplicationStage.interview,
    );
    store.switchRole(AppRole.manager);
    final auditBefore = store.audit.length;

    store.requestOffer(candidate);

    expect(
      store.candidates.firstWhere((item) => item.id == candidate.id).stage,
      ApplicationStage.offer,
    );
    expect(store.audit.length, auditBefore + 1);
    expect(store.audit.first.action, 'Offer drafting requested');
    expect(store.audit.first.actor, 'manager');
  });

  testWidgets('Arabic mode switches the enterprise shell into RTL copy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const InfoHireApp());
    await tester.tap(find.text('العربية').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('الموارد البشرية والتوظيف').first);
    await tester.pumpAndSettle();

    final recruitment = find.text('عمليات التوظيف');
    expect(recruitment, findsWidgets);
    expect(
      Directionality.of(tester.element(recruitment.first)),
      TextDirection.rtl,
    );
  });

  testWidgets(
    'HR candidate navigation opens the enterprise intelligence workspace',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const InfoHireApp());
      await tester.tap(find.text('HR & Recruitment').first);
      await tester.pumpAndSettle();
      final target = find.ancestor(
        of: find.text('Candidates'),
        matching: find.byType(InkWell),
      );
      await tester.tap(target.first);
      await tester.pumpAndSettle();

      expect(find.text('Candidate intelligence'), findsOneWidget);
      expect(find.text('Candidate directory'), findsOneWidget);
      expect(find.text('Filters'), findsOneWidget);
      expect(find.byTooltip('Kanban view'), findsOneWidget);
    },
  );

  testWidgets('candidate portal opens with one selected demo journey', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const InfoHireApp());
    await tester.tap(find.text('Candidate').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Welcome back'), findsOneWidget);
    expect(find.text('Demo application'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('executive source filter updates accessible trend data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const InfoHireApp());
    await tester.tap(find.text('HR & Recruitment').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RoleMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Executive').last);
    await tester.pumpAndSettle();

    expect(find.text('Workforce performance & hiring risk'), findsOneWidget);
    await tester.tap(find.text('All sources').first);
    await tester.pumpAndSettle();
    final linkedInOption = find.ancestor(
      of: find.text('LinkedIn'),
      matching: find.byType(CheckedPopupMenuItem<String>),
    );
    expect(linkedInOption, findsOneWidget);
    await tester.tap(linkedInOption);
    await tester.pumpAndSettle();
    expect(find.text('Career Site'), findsNothing);
    expect(find.text('192'), findsNWidgets(2));

    final tableToggle = find.byTooltip('Show data table');
    await tester.ensureVisible(tableToggle);
    await tester.pumpAndSettle();
    await tester.tap(tableToggle);
    await tester.pumpAndSettle();
    expect(find.text('PERIOD'), findsOneWidget);
  });

  testWidgets('role switcher opens the dedicated manager decision center', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const InfoHireApp());
    await tester.tap(find.text('HR & Recruitment').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RoleMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hiring Manager').last);
    await tester.pumpAndSettle();

    expect(find.text('Decisions waiting for you'), findsOneWidget);
    expect(find.text('Panel readiness'), findsOneWidget);
    expect(find.text('SLA watchlist'), findsOneWidget);
  });

  testWidgets('manager requisitions enforce assigned read-only HR scope', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const InfoHireApp());
    await tester.tap(find.text('Hiring Manager').first);
    await tester.pumpAndSettle();
    final navTarget = find.ancestor(
      of: find.text('Requisitions'),
      matching: find.byType(InkWell),
    );
    await tester.tap(navTarget.first);
    await tester.pumpAndSettle();

    expect(find.text('Hiring Manager / Requisitions'), findsOneWidget);
    expect(
      find.textContaining('publishing and final HR actions are read-only'),
      findsOneWidget,
    );
    expect(find.text('Approve & publish'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    '1024 shell keeps labeled navigation discoverable without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(1024, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const InfoHireApp());
      await tester.tap(find.text('HR & Recruitment').first);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.menu_open_rounded), findsOneWidget);
      expect(find.text('Overview'), findsWidgets);
      await tester.tap(find.byIcon(Icons.menu_open_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Administration'), findsOneWidget);
    },
  );

  testWidgets('Arabic 1024 shell mirrors rail and drawer without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const InfoHireApp());
    await tester.tap(find.text('العربية').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('الموارد البشرية والتوظيف').first);
    await tester.pumpAndSettle();

    final rail = find.byType(EnterpriseNavigation).first;
    expect(Directionality.of(tester.element(rail)), TextDirection.rtl);
    expect(tester.getTopLeft(rail).dx, greaterThan(900));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'تبديل اللغة إلى الإنجليزية',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.menu_open_rounded));
    await tester.pumpAndSettle();
    expect(find.text('الإدارة'), findsOneWidget);
  });

  testWidgets('enterprise shell renders at all approved desktop breakpoints', (
    tester,
  ) async {
    for (final width in [1920.0, 1600.0, 1440.0, 1280.0, 1024.0]) {
      tester.view.physicalSize = Size(width, 960);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const InfoHireApp());
      await tester.tap(find.text('HR & Recruitment').first);
      await tester.pumpAndSettle();
      expect(find.text('Recruitment operations'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('global search is reachable from the compact shell', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const InfoHireApp());
    await tester.tap(find.text('HR & Recruitment').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open global search'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText ==
                'Search people, requisitions, or commands',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('REQ-57357-'), findsWidgets);
  });

  test('light and dark themes expose semantic enterprise tokens', () {
    final light = buildBrandTheme(
      Brightness.light,
    ).extension<EnterpriseTokens>()!;
    final dark = buildBrandTheme(
      Brightness.dark,
    ).extension<EnterpriseTokens>()!;

    expect(light.canvas, isNot(light.surfaceBase));
    expect(dark.documentPaper, Colors.white);
    expect(dark.textSecondary, isNot(Brand.slate));
  });

  testWidgets('document surfaces isolate light action tokens in dark mode', (
    tester,
  ) async {
    late EnterpriseTokens documentTokens;
    late Color documentPrimary;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBrandTheme(Brightness.dark),
        home: Scaffold(
          body: DocumentSurface(
            child: Builder(
              builder: (context) {
                documentTokens = context.tokens;
                documentPrimary = Theme.of(context).colorScheme.primary;
                return const OutlinedButton(
                  onPressed: null,
                  child: Text('Document action'),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(documentTokens.info, EnterpriseTokens.light.info);
    expect(documentPrimary, EnterpriseTokens.light.info);
  });
}
