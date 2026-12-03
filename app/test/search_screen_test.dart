import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('search mode chips show train, metro, monorail, then BRT', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          metroStationsProvider.overrideWith((ref) async => const []),
          governoratesProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SearchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(SearchScreen)));
    expect(find.text(l10n.mapFilterTrain), findsOneWidget);
    expect(find.text(l10n.mapFilterMetro), findsOneWidget);
    expect(find.text(l10n.mapFilterMonorail), findsOneWidget);
    expect(find.text(l10n.mapFilterBrt), findsOneWidget);

    final modeKeys = tester
        .widgetList<ChoiceChip>(find.byType(ChoiceChip))
        .map((chip) => chip.key)
        .whereType<ValueKey<String>>()
        .map((key) => key.value)
        .toList();
    expect(modeKeys, [
      'search-mode-train',
      'search-mode-metro',
      'search-mode-monorail',
      'search-mode-brt',
      'search-mode-electricTrain',
    ]);
  });

  testWidgets('transport chips are mutually exclusive with All', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          stationsProvider.overrideWith((ref) async => const []),
          metroStationsProvider.overrideWith((ref) async => const []),
          governoratesProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SearchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .every((chip) => chip.showCheckmark == false),
      isTrue,
    );
    ChoiceChip chip(String key) =>
        tester.widget<ChoiceChip>(find.byKey(ValueKey('search-mode-$key')));
    final allChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'الكل').first,
    );
    expect(allChip.selected, isTrue);
    expect(chip('train').selected, isFalse);
    expect(chip('metro').selected, isFalse);

    await tester.tap(find.byKey(const ValueKey('search-mode-train')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .every((chip) => chip.showCheckmark == false),
      isTrue,
    );
    expect(chip('train').selected, isTrue);
    expect(chip('metro').selected, isFalse);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'الكل').first)
          .selected,
      isFalse,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'الكل').first);
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .every((chip) => chip.showCheckmark == false),
      isTrue,
    );
    expect(chip('train').selected, isFalse);
    expect(chip('metro').selected, isFalse);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'الكل').first)
          .selected,
      isTrue,
    );
  });
}
