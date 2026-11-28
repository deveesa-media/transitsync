import 'package:app/passenger/screens/my_places_screen.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows empty custom places state and add action', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        home: const MyPlacesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لسه مفيش أماكن مخصصة'), findsOneWidget);
    expect(find.text('ضيف الجيم، الدرس، بيت جدتك...'), findsOneWidget);
    expect(find.text('إضافة مكان'), findsOneWidget);
  });
}
