import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/data_source_badge.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('hides simulated source labels but keeps official labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: Column(
            children: [
              DataSourceBadge(source: 'simulation'),
              DataSourceBadge(source: 'synthetic'),
              DataSourceBadge(source: 'official'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('مصدر رسمي'), findsOneWidget);
    expect(find.textContaining('محاكاة'), findsNothing);
    expect(find.textContaining('اصطناعية'), findsNothing);
  });
}
