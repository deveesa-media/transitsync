import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/station_name_label.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('station labels use only the selected locale script', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: StationNameLabel(name: 'مغاغة')),
      ),
    );
    expect(find.text(''), findsOneWidget);
    expect(find.text('مغاغة'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: StationNameLabel(name: 'مغاغة')),
      ),
    );
    expect(find.text('مغاغة'), findsOneWidget);
    expect(find.text('Maghagheh'), findsNothing);
  });

  testWidgets('Arabic locale does not fall back to an English station name', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: StationNameLabel(name: 'Sudan')),
      ),
    );

    expect(find.text(''), findsOneWidget);
  });

  testWidgets('missing station names do not show a placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: StationNameLabel(name: '')),
      ),
    );

    expect(find.text(''), findsOneWidget);
  });

  testWidgets(
    'invalid station names are hidden instead of showing a placeholder',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: StationNameLabel(name: '12345')),
        ),
      );

      expect(find.text(''), findsOneWidget);
    },
  );

  testWidgets('legacy bus station labels are shown as metro', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: StationNameLabel(name: 'stationBus')),
      ),
    );

    expect(find.text('محطة مترو'), findsOneWidget);
    expect(find.text('stationBus'), findsNothing);
  });

  testWidgets('semicolons and Cyrillic are never shown as station names', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: Column(
            children: [
              StationNameLabel(name: 'луксор;Luxor'),
              StationNameLabel(name: 'موقف صقر قريش;Saqr Quraish'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('луксор;Luxor'), findsNothing);
    expect(find.text('موقف صقر قريش;Saqr Quraish'), findsNothing);
    expect(find.text('موقف صقر قريش'), findsOneWidget);
  });

  testWidgets('all Latin-script locales choose only the Latin name part', (
    tester,
  ) async {
    for (final languageCode in ['en', 'fr', 'de', 'it']) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: Locale(languageCode),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: StationNameLabel(name: 'луксор;Luxor;الأقصر'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Luxor'), findsOneWidget, reason: languageCode);
      expect(find.textContaining(';'), findsNothing, reason: languageCode);
      expect(find.textContaining('луксор'), findsNothing, reason: languageCode);
      expect(find.textContaining('الأقصر'), findsNothing, reason: languageCode);
    }
  });
}
