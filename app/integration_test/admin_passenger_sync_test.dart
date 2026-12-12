import 'dart:async';

import 'package:app/admin/admin_app.dart';
import 'package:app/admin/auth_provider.dart';
import 'package:app/admin/router.dart';
import 'package:app/core/config/firebase_options.dart';
import 'package:app/core/data/firestore_transit_service.dart';
import 'package:app/core/data/transit_report_store.dart';
import 'package:app/core/providers/firestore_fares_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/firestore_transit_reports_provider.dart';
import 'package:app/passenger/passenger_app.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _expectedProjectId = 'transitsync-bd4f3';
const _adminEmail = String.fromEnvironment('SYNC_TEST_ADMIN_EMAIL');
const _adminPassword = String.fromEnvironment('SYNC_TEST_ADMIN_PASSWORD');
const _allowLiveWrites = bool.fromEnvironment('SYNC_TEST_ALLOW_LIVE_WRITES');
const _fareFrom = String.fromEnvironment(
  'SYNC_TEST_FARE_FROM',
  defaultValue: 'Minya',
);
const _fareTo = String.fromEnvironment(
  'SYNC_TEST_FARE_TO',
  defaultValue: 'University',
);
const _fareDocumentId = String.fromEnvironment('SYNC_TEST_FARE_ID');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Admin fare updates reach Passenger without restarting', (
    tester,
  ) async {
    _requireLiveConfiguration();
    await _initializeFirebase();
    final container = await _createProviderContainer();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await FirebaseAuth.instance.signOut();
      container.dispose();
    });

    await _signInAsAdmin(container);
    final firestore = FirebaseFirestore.instance;
    final fare = await _findTargetFare(firestore);
    expect(
      fare.price,
      isNot(99),
      reason:
          'Firestore collection "prices" already has the test price for '
          '${fare.fromNameAr} to ${fare.toNameAr}; choose a different test '
          'price before running.',
    );

    final updatedForPassenger = Completer<void>();
    final passengerFareSubscription = container.listen(
      passengerTransitFaresProvider,
      (_, state) {
        final updatedFare = _fareById(state.value, fare.id);
        if (updatedFare?.price == 99 && !updatedForPassenger.isCompleted) {
          updatedForPassenger.complete();
        }
      },
      fireImmediately: true,
    );
    addTearDown(passengerFareSubscription.close);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const AdminApp()),
    );
    container.read(adminRouterProvider).go('/prices');
    await tester.pump();

    final amountField = find.byKey(
      ValueKey<String>('admin_price_amount_${fare.id}'),
    );
    await _pumpUntil(
      tester,
      () => amountField.evaluate().isNotEmpty,
      reason: 'Admin did not load Firestore collection "prices".',
    );
    await tester.ensureVisible(amountField);
    await tester.enterText(amountField, '99');
    await tester.tap(
      find.byKey(ValueKey<String>('admin_price_save_${fare.id}')),
    );

    try {
      await updatedForPassenger.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () => fail(
          'Passenger fare stream did not receive the update from Firestore '
          'collection "prices".',
        ),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const PassengerApp(),
        ),
      );
      final passengerFares = await container
          .read(passengerTransitFaresProvider.future)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () =>
                fail('Passenger could not load Firestore collection "prices".'),
          );
      expect(
        _fareById(passengerFares, fare.id)?.price,
        99,
        reason:
            'Passenger fare stream did not receive the update from Firestore '
            'collection "prices" without an app restart.',
      );
    } finally {
      await _restoreFareIfStillOwnedByTest(firestore, container, fare);
    }
  });

  testWidgets('Passenger test report appears in Admin Reports', (tester) async {
    _requireLiveConfiguration();
    await _initializeFirebase();
    final container = await _createProviderContainer();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await FirebaseAuth.instance.signOut();
      container.dispose();
    });

    await _signInAsAdmin(container);
    await container.read(adminAuthProvider.notifier).signOut();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PassengerApp(),
      ),
    );

    final scheduleId =
        'integration-test-${DateTime.now().microsecondsSinceEpoch}';
    try {
      await FirebaseTransitReportStore().submit(
        scheduleId: scheduleId,
        reportType: 'delay',
        delayMinutes: 5,
        note: 'Test delay',
      );
    } on TransitReportSubmissionException catch (error) {
      fail(
        'Passenger could not write Firestore collection "reports": '
        '${error.code}.',
      );
    }
    expect(
      FirebaseAuth.instance.currentUser?.isAnonymous,
      isTrue,
      reason: 'The report should be submitted as a Passenger, not as Admin.',
    );

    await _signInAsAdmin(container);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const AdminApp()),
    );
    container.read(adminRouterProvider).go('/reports');

    final testReport = find.text('Test delay');
    await _pumpUntil(
      tester,
      () => testReport.evaluate().isNotEmpty,
      reason: 'Admin did not receive the report from Firestore collection "reports".',
    );
    expect(
      testReport,
      findsOneWidget,
      reason:
          'Admin Reports did not receive the Passenger report from Firestore '
          'collection "reports". Live rules do not allow deleting reports, '
          'so this test report remains in that collection.',
    );
    expect(
      container.read(firestoreTransitReportsProvider).value,
      isNotNull,
      reason: 'Firestore collection "reports" did not load for Admin.',
    );
  });
}

void _requireLiveConfiguration() {
  final missing = [
    if (_adminEmail.isEmpty) 'SYNC_TEST_ADMIN_EMAIL',
    if (_adminPassword.isEmpty) 'SYNC_TEST_ADMIN_PASSWORD',
  ];
  if (missing.isNotEmpty) {
    fail(
      'Live integration test credentials are missing: ${missing.join(', ')}. '
      'Provide them through an untracked --dart-define-from-file config.',
    );
  }
  if (!_allowLiveWrites) {
    fail(
      'Live Firestore writes are disabled. Set '
      'SYNC_TEST_ALLOW_LIVE_WRITES=true only when you intend to run this '
      'test against the configured Firebase project.',
    );
  }
}

Future<void> _initializeFirebase() async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  expect(
    Firebase.app().options.projectId,
    _expectedProjectId,
    reason:
        'Refusing live integration writes outside Firebase project '
        '"$_expectedProjectId".',
  );
}

Future<ProviderContainer> _createProviderContainer() async {
  SharedPreferences.setMockInitialValues({'isOnboardingDone_v2': true});
  final preferences = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      adminFirebaseInitializationProvider.overrideWithValue(
        const AsyncData<void>(null),
      ),
    ],
  );
}

Future<void> _signInAsAdmin(ProviderContainer container) async {
  await container
      .read(adminAuthProvider.notifier)
      .signIn(_adminEmail, _adminPassword);
  expect(container.read(adminAuthProvider), isTrue);
  expect(container.read(adminDemoModeProvider), isFalse);
}

Future<TransitFare> _findTargetFare(FirebaseFirestore firestore) async {
  final fares = await firestore.collection('prices').get();
  final matches = fares.docs
      .where((document) {
        if (_fareDocumentId.isNotEmpty && document.id != _fareDocumentId) {
          return false;
        }
        final data = document.data();
        if (data['is_deleted'] == true) return false;
        final fromId = _stringField(
          data,
          'from_governorate_id',
          'fromGovernorateId',
        );
        final toId = _stringField(data, 'to_governorate_id', 'toGovernorateId');
        final fromName = _stringField(data, 'from_name_ar', 'from') ?? '';
        final toName = _stringField(data, 'to_name_ar', 'to') ?? '';
        return _matches(fromId, fromName, _fareFrom) &&
            _matches(toId, toName, _fareTo);
      })
      .toList(growable: false);

  if (matches.length != 1) {
    fail(
      'Expected exactly one active fare matching "$_fareFrom" to "$_fareTo" '
      'in Firestore collection "prices", found ${matches.length}. '
      'Set SYNC_TEST_FARE_ID to the intended document ID if multiple records '
      'match, or adjust SYNC_TEST_FARE_FROM/SYNC_TEST_FARE_TO.',
    );
  }
  final document = matches.single;
  return TransitFare.fromFirestore(document.id, document.data());
}

bool _matches(String? id, String name, String target) {
  final normalizedName = name.trim().toLowerCase();
  final normalizedId = id?.trim().toLowerCase() ?? '';
  final normalizedTarget = target.trim().toLowerCase();
  if (normalizedTarget == 'minya') {
    return normalizedId == 'minya' ||
        normalizedName.contains('minya') ||
        normalizedName.contains('المنيا');
  }
  if (normalizedTarget == 'university') {
    return normalizedName.contains('university') ||
        normalizedName.contains('جامعة') ||
        normalizedName.contains('الجامعة');
  }
  return normalizedId == normalizedTarget ||
      normalizedName.contains(normalizedTarget);
}

String? _stringField(
  Map<String, dynamic> data,
  String key,
  String alternateKey,
) {
  final value = data[key] ?? data[alternateKey];
  return value is String ? value : null;
}

TransitFare? _fareById(List<TransitFare>? fares, String id) {
  if (fares == null) return null;
  for (final fare in fares) {
    if (fare.id == id) return fare;
  }
  return null;
}

Future<void> _restoreFareIfStillOwnedByTest(
  FirebaseFirestore firestore,
  ProviderContainer container,
  TransitFare original,
) async {
  final reference = firestore.collection('prices').doc(original.id);
  final current = await reference.get();
  final data = current.data();
  final adminLabel = container
      .read(adminAuthProvider.notifier)
      .currentAdminLabel;
  if (data?['price'] != 99 ||
      data?['updated_by'] != adminLabel ||
      data?['previous_price'] != original.price) {
    return;
  }

  await container
      .read(firestoreTransitServiceProvider)
      .saveFare(
        id: original.id,
        fromGovernorateId: original.fromGovernorateId,
        toGovernorateId: original.toGovernorateId,
        fromNameAr: original.fromNameAr,
        toNameAr: original.toNameAr,
        mode: original.mode,
        grade: original.grade,
        price: original.price,
        fareDate: original.fareDate ?? original.updatedAt ?? DateTime.now(),
        sourceUrl: original.sourceUrl,
        changedBy: adminLabel,
      );
}

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  required String reason,
  Duration timeout = const Duration(seconds: 30),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition() && DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(condition(), isTrue, reason: reason);
}
