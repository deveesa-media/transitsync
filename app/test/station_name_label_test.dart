import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/station_name_label.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('station labels remain Arabic without English subtitles', (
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
    expect(find.text('مغاغة'), findsOneWidget);
    expect(find.text('Maghagheh'), findsNothing);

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

  testWidgets('English-only station names use the missing-name placeholder', (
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

    expect(find.text('محطة بدون اسم'), findsOneWidget);
    expect(find.text('Sudan'), findsNothing);
  });

  testWidgets('missing Arabic names do not fall back to English', (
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

    expect(find.text('محطة بدون اسم'), findsOneWidget);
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
        home: const Scaffold(body: StationNameLabel(name: '12345')),
      ),
    );

    expect(find.text('محطة بدون اسم'), findsOneWidget);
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
        home: const Scaffold(body: StationNameLabel(name: 'stationBus')),
      ),
    );

    expect(find.text('محطة أتوبيس'), findsOneWidget);
    expect(find.text('stationBus'), findsNothing);
  });
}
