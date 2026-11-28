import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/bordered_card.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/trip_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a missing trip shows a readable empty-state card', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tripDetailProvider('missing').overrideWith((ref) async => null),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TripDetailScreen(tripId: 'missing'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(TripDetailScreen)),
    );
    expect(find.text(l10n.noTrips), findsOneWidget);
    expect(find.byType(BorderedCard), findsOneWidget);
    expect(
      tester.widget<Text>(find.text(l10n.noTrips)).style?.color,
      AppColors.textOnScaffoldDark,
    );
    expect(tester.takeException(), isNull);
  });
}
