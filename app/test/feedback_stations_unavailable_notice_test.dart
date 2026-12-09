import 'package:app/core/theme/app_colors.dart';
import 'package:app/core/widgets/feedback_stations_unavailable_notice.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uses the localized station data unavailable message', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(extensions: const [TransitColors.light]),
        home: const Scaffold(body: FeedbackStationsUnavailableNotice()),
      ),
    );

    expect(
      find.text(
        'بيانات محطات الرحلة دي غير متاحة، لذلك لا يمكن إرسال التقييم.',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });
}
