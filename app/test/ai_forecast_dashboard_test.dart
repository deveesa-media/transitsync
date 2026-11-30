import 'package:app/admin/screens/ai_dashboard_screen.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dashboard identifies the experimental rule-based AI', (
    tester,
  ) async {
    await _pumpDashboard(tester, const Locale('en'));

    expect(find.textContaining('[AI تجريبي - Simulated]'), findsOneWidget);
    expect(find.textContaining('Rule-Based'), findsOneWidget);
    expect(find.textContaining('LSTM'), findsNothing);
  });

  testWidgets('dashboard explains that recent user reports drive estimates', (
    tester,
  ) async {
    await _pumpDashboard(tester, const Locale('ar'));

    expect(find.textContaining('بلاغات التأخير الفعلية'), findsOneWidget);
    expect(find.textContaining('بلاغات حديثة'), findsOneWidget);
  });

  testWidgets(
    'dashboard keeps predictions unavailable until sourced data exists',
    (tester) async {
      await _pumpDashboard(tester, const Locale('en'));

      final l10n = AppLocalizations.of(
        tester.element(find.byType(AiDashboardScreen)),
      );
      expect(find.text(l10n.aiForecastUnavailable), findsOneWidget);
      expect(find.textContaining('Predicted passengers'), findsNothing);
      expect(find.textContaining('confidence'), findsNothing);
    },
  );
}

Future<void> _pumpDashboard(WidgetTester tester, Locale locale) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: AiDashboardScreen()),
    ),
  );
  await tester.pumpAndSettle();
}
