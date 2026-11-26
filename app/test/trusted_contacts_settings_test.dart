import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/trusted_contacts_settings.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('requires consent and supports editing and deleting contacts', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SingleChildScrollView(child: TrustedContactsSettings()),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Add contact'));
    await tester.pumpAndSettle();
    expect(find.text('Consent to store contacts'), findsOneWidget);
    expect(find.byKey(const ValueKey('trusted-contact-name')), findsNothing);

    await tester.tap(find.text('I agree'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('trusted-contact-name')),
      'Trusted person',
    );
    await tester.enterText(
      find.byKey(const ValueKey('trusted-contact-phone')),
      '+201234567890',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Trusted person'), findsOneWidget);
    expect(find.text('201234567890'), findsOneWidget);
    expect(preferences.getBool('safety.trustedContactsConsent'), isTrue);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('trusted-contact-name')),
      'Updated person',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Updated person'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete contact?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Updated person'), findsNothing);
    expect(preferences.getString('safety.trustedContacts'), '[]');
  });
}
