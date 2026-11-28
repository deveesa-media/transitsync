import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/app_list_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('list rows keep their card colors in both themes', (
    tester,
  ) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Theme(
            data: theme,
            child: const Scaffold(
              body: AppListRow(
                title: 'Station',
                subtitle: 'Bus · 2 km',
                icon: Icons.directions_bus_outlined,
              ),
            ),
          ),
        ),
      );

      final title = tester.widget<Text>(find.text('Station'));
      final subtitle = tester.widget<Text>(find.text('Bus · 2 km'));
      final isDark = theme.brightness == Brightness.dark;
      expect(
        title.style?.color,
        isDark ? AppColors.textOnScaffoldDark : AppColors.textOnCard,
      );
      expect(title.style?.fontSize, 15);
      expect(title.style?.fontWeight, FontWeight.w600);
      expect(
        subtitle.style?.color,
        isDark ? AppColors.mutedOnCardDark : AppColors.subtitleOnCard,
      );
      expect(subtitle.style?.fontSize, 14);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.directions_bus_outlined)).color,
        AppColors.textOnCard,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.chevron_right)).color,
        isDark ? AppColors.textOnScaffoldDark : AppColors.textOnCard,
      );
      // Updated: old expectation violated WCAG AA / dark palette
      final card = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(AppListRow),
              matching: find.byType(DecoratedBox),
            ),
          )
          .firstWhere((box) => box.decoration is BoxDecoration);
      expect(
        (card.decoration as BoxDecoration).color,
        isDark ? AppColors.cardDark : AppColors.card,
      );
      final iconCircle = tester.widgetList<Container>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).shape == BoxShape.circle,
        ),
      );
      expect(
        iconCircle.single.decoration is BoxDecoration
            ? (iconCircle.single.decoration as BoxDecoration).color
            : null,
        AppColors.accent(theme.brightness),
      );
      expect(tester.takeException(), isNull);
    }
  });
}
