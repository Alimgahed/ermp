import 'package:ermp/core/brand.dart';
import 'package:ermp/domain/commands/enterprise_command_bus.dart';
import 'package:ermp/features/portals/candidate_experience.dart';
import 'package:ermp/models/domain.dart';
import 'package:ermp/store/demo_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'candidate application is source-aware, duplicate-safe, audited and synchronized',
    () {
      final store = DemoStore.seeded(seedTime: DateTime(2026, 8, 7, 9));
      final candidate = store.candidatePortalCandidate;
      final requisition = store.requisitions.firstWhere(
        (item) =>
            item.stage == RequisitionStage.published &&
            !store.hasAppliedTo(candidate, item),
      );
      final applicationCount = store.applicationsForCandidate(candidate).length;
      final notificationsBefore = store.notifications.length;
      final auditBefore = store.audit.length;
      final activityBefore = store.activityTimeline.length;
      final linkedInBefore = store.channels
          .firstWhere((item) => item.channel == 'LinkedIn')
          .applications;

      store.switchRole(AppRole.candidate);
      final result = store.applyForRequisition(
        candidate: candidate,
        requisition: requisition,
        email: candidate.email,
        source: 'LinkedIn',
        quickApply: true,
      );

      final updated = store.candidates.firstWhere(
        (item) => item.id == candidate.id,
      );
      expect(result.created, isTrue);
      expect(result.duplicateProfileDetected, isTrue);
      expect(result.source, 'LinkedIn');
      expect(
        store.applicationsForCandidate(updated),
        hasLength(applicationCount + 1),
      );
      expect(store.applicationReferenceFor(updated), result.applicationId);
      expect(store.applicationRequisitionFor(updated)?.id, requisition.id);
      expect(updated.stage, ApplicationStage.applied);
      expect(updated.department, requisition.department);
      expect(updated.source, 'LinkedIn');
      expect(store.notifications.length, notificationsBefore + 4);
      expect(store.notifications.take(4).map((item) => item.channel).toSet(), {
        'In-App',
        'Email',
        'SMS',
        'WhatsApp',
      });
      expect(store.audit.length, auditBefore + 1);
      expect(store.activityTimeline.length, activityBefore + 1);
      expect(store.audit.first.action, contains('Duplicate candidate profile'));
      expect(store.audit.first.action, contains('DEMO / MOCK'));
      expect(
        store.channels
            .firstWhere((item) => item.channel == 'LinkedIn')
            .applications,
        linkedInBefore + 1,
      );

      final duplicateNotificationsBefore = store.notifications.length;
      final duplicate = store.applyForRequisition(
        candidate: updated,
        requisition: requisition,
        email: updated.email,
        source: 'LinkedIn',
        quickApply: true,
      );
      expect(duplicate.duplicateApplication, isTrue);
      expect(duplicate.created, isFalse);
      expect(duplicate.applicationId, result.applicationId);
      expect(
        store.applicationsForCandidate(updated),
        hasLength(applicationCount + 1),
      );
      expect(store.notifications.length, duplicateNotificationsBefore + 4);
      expect(
        store.audit.first.action,
        contains('Duplicate candidate application'),
      );
    },
  );

  test(
    'candidate application command rejects a non-candidate actor atomically',
    () {
      final store = DemoStore.seeded();
      final candidate = store.candidatePortalCandidate;
      final requisition = store.requisitions.firstWhere(
        (item) => item.stage == RequisitionStage.published,
      );
      final auditBefore = store.audit.length;
      final notificationsBefore = store.notifications.length;
      final applicationsBefore = store
          .applicationsForCandidate(candidate)
          .length;

      expect(
        () => store.applyForRequisition(
          candidate: candidate,
          requisition: requisition,
          email: candidate.email,
          source: 'Career Site',
          quickApply: false,
        ),
        throwsA(isA<CandidateApplicationPermissionDenied>()),
      );
      expect(store.audit.length, auditBefore);
      expect(store.notifications.length, notificationsBefore);
      expect(
        store.applicationsForCandidate(candidate),
        hasLength(applicationsBefore),
      );
    },
  );

  testWidgets(
    'Quick Apply links a duplicate profile and exposes the canonical reference and timeline',
    (tester) async {
      _setDesktopViewport(tester);
      final store = DemoStore.seeded(seedTime: DateTime(2026, 8, 7, 9));
      final firstVisibleJob = store.requisitions
          .where((item) => item.stage == RequisitionStage.published)
          .first;
      final candidate = store.candidates.firstWhere(
        (item) => !store.hasAppliedTo(item, firstVisibleJob),
      );
      store.switchRole(AppRole.candidate);
      store.selectCandidatePortalScenario(candidate.id);
      final before = store.applicationsForCandidate(candidate).length;

      await tester.pumpWidget(
        _candidateHarness(store, () => CandidateJobsWorkspace(store: store)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final apply = find.text('Apply').first;
      await tester.ensureVisible(apply);
      await tester.tap(apply);
      await tester.pumpAndSettle();

      expect(find.text('Use my profile'), findsOneWidget);
      expect(find.text('Quick Apply'), findsOneWidget);
      await tester.tap(find.text('Quick Apply'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Duplicate profile check'), findsOneWidget);
      await tester.tap(find.text('Submit application'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('Application received'), findsWidgets);
      expect(find.text('Existing profile linked safely'), findsOneWidget);
      final updated = store.candidatePortalCandidate;
      final reference = store.applicationReferenceFor(updated);
      expect(find.textContaining(reference), findsWidgets);
      expect(store.applicationsForCandidate(updated), hasLength(before + 1));
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _candidateHarness(
          store,
          () => CandidateApplicationsWorkspace(store: store),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining(reference), findsWidgets);
      expect(find.text('Application timeline updated'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('candidate can complete the reachable mock assessment', (
    tester,
  ) async {
    _setDesktopViewport(tester);
    final store = DemoStore.seeded();
    final candidate = store.candidates.firstWhere(
      (item) => item.stage == ApplicationStage.applied,
    );
    store.scheduleInterview(candidate, assessment: true);
    store.switchRole(AppRole.candidate);
    store.selectCandidatePortalScenario(candidate.id);
    final notificationsBefore = store.notifications.length;

    await tester.pumpWidget(
      _candidateHarness(store, () => CandidateInterviewWorkspace(store: store)),
    );
    await tester.pumpAndSettle();
    final start = find.text('Complete assessment').first;
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete assessment').last);
    await tester.pumpAndSettle();

    expect(find.text('Passed · 84%'), findsOneWidget);
    expect(store.candidatePortalCandidate.assessmentScore, 84);
    expect(store.notifications.length, notificationsBefore + 4);
    expect(store.audit.first.action, contains('Assessment passed at 84%'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('candidate can decline an offer and close the journey', (
    tester,
  ) async {
    _setDesktopViewport(tester);
    final store = DemoStore.seeded();
    final candidate = store.candidates.firstWhere(
      (item) => item.stage == ApplicationStage.offer,
    );
    store.switchRole(AppRole.candidate);
    store.selectCandidatePortalScenario(candidate.id);
    final notificationsBefore = store.notifications.length;

    await tester.pumpWidget(
      _candidateHarness(store, () => CandidateOfferWorkspace(store: store)),
    );
    await tester.pumpAndSettle();
    final decline = find.text('Decline offer').first;
    await tester.ensureVisible(decline);
    await tester.tap(decline);
    await tester.pumpAndSettle();
    expect(find.text('Recorded reason'), findsOneWidget);
    await tester.tap(find.text('Decline offer').last);
    await tester.pumpAndSettle();

    expect(store.candidatePortalCandidate.stage, ApplicationStage.rejected);
    expect(store.candidatePortalCandidate.reason, 'Candidate declined offer');
    expect(find.text('No offer is available yet'), findsOneWidget);
    expect(store.notifications.length, notificationsBefore + 4);
    expect(store.audit.first.action, contains('Candidate declined offer'));
    expect(tester.takeException(), isNull);
  });
}

Widget _candidateHarness(DemoStore store, Widget Function() workspace) =>
    MaterialApp(
      theme: buildBrandTheme(Brightness.light),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ListenableBuilder(
            listenable: store,
            builder: (context, child) => workspace(),
          ),
        ),
      ),
    );

void _setDesktopViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
