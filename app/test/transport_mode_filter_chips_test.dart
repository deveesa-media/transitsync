import 'package:app/core/models/enums.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/mode_ui.dart';
import 'package:app/core/widgets/transport_mode_filter_chips.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('light transport chips use light and selected palettes', (
    tester,
  ) async {
    TransitMode? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TransportModeFilterChips(
            selectedMode: TransitMode.train,
            onSelected: (mode) => selected = mode,
            themeAwareStyle: true,
          ),
        ),
      ),
    );

    final trainChip = find.byKey(
      const ValueKey<String>('transport-mode-filter-train'),
    );
    final trainDecoration =
        tester
                .widget<Container>(
                  find.descendant(
                    of: trainChip,
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;
    expect(trainDecoration.color, AppColors.primary);
    expect(trainDecoration.border!.top.color, AppColors.primary);
    final trainText = tester.widget<Text>(
      find.descendant(of: trainChip, matching: find.byType(Text)),
    );
    expect(trainText.style!.color, AppColors.textOnScaffoldLight);
    expect(
      find.descendant(of: trainChip, matching: find.byIcon(Icons.check_circle)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('transport-mode-filter-metro')),
        matching: find.byIcon(Icons.radio_button_unchecked),
      ),
      findsOneWidget,
    );
    final metroChip = find.byKey(
      const ValueKey<String>('transport-mode-filter-metro'),
    );
    final metroDecoration =
        tester
                .widget<Container>(
                  find.descendant(
                    of: metroChip,
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;
    expect(metroDecoration.color, AppColors.surface);
    expect(metroDecoration.border!.top.color, AppColors.outlineLight);

    await tester.tap(metroChip);
    expect(selected, TransitMode.metro);
  });

  testWidgets('dark transport chips keep their navy palette', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TransportModeFilterChips(
            selectedMode: TransitMode.train,
            themeAwareStyle: true,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    final trainChip = find.byKey(
      const ValueKey<String>('transport-mode-filter-train'),
    );
    final decoration =
        tester
                .widget<Container>(
                  find.descendant(
                    of: trainChip,
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;
    expect(decoration.color, AppColors.cardDark);
    expect(decoration.border!.top.color, AppColors.primary);
  });

  testWidgets('train icon is front-facing, yellow on navy', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: ModeIcon(mode: TransitMode.train, size: 40)),
      ),
    );

    final badge = tester.widget<Container>(find.byType(Container));
    expect(
      (badge.decoration! as BoxDecoration).color,
      AppColors.darkBackground,
    );
    final icon = tester.widget<Icon>(find.byIcon(Icons.subway));
    expect(icon.color, AppColors.primary);
  });
}
