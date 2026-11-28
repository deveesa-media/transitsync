import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/station_name_label.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Arabic fallback identifies an English-only station name', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: StationNameLabel(name: 'Sudan', englishOnly: true),
        ),
      ),
    );

    expect(find.text('Sudan'), findsOneWidget);
    expect(find.text('الاسم بالإنجليزية فقط'), findsOneWidget);
  });

  testWidgets('invalid station names use the localized placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: StationNameLabel(name: '12345', englishOnly: true),
        ),
      ),
    );

    expect(find.text('محطة بدون اسم'), findsOneWidget);
    expect(find.text('الاسم بالإنجليزية فقط'), findsNothing);
  });

  testWidgets('transport type codes become localized station labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: StationNameLabel(name: 'stationBus', englishOnly: true),
        ),
      ),
    );

    expect(find.text('محطة أتوبيس'), findsOneWidget);
    expect(find.text('stationBus'), findsNothing);
    expect(find.text('الاسم بالإنجليزية فقط'), findsNothing);
  });
}
