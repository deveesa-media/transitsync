import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/widgets/nearby_station_coverage_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('warns only beyond 10 km and exposes manual selection', (
    tester,
  ) async {
    var choseManually = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Column(
            children: [
              NearbyStationCoverageNotice(
                distanceMeters: 10000,
                onChooseManually: () => choseManually = true,
              ),
              NearbyStationCoverageNotice(
                distanceMeters: 10001,
                onChooseManually: () => choseManually = true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('اختار محطة يدوياً'), findsOneWidget);
    expect(find.text('ساعدنا نضيف محطتك'), findsNothing);
    expect(find.textContaining('10.0 كم'), findsOneWidget);

    await tester.tap(find.text('اختار محطة يدوياً'));
    expect(choseManually, isTrue);
  });
}
