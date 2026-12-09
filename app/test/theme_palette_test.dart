import 'dart:io';

import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/option_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrastRatio(Color first, Color second) {
  final luminances = [first.computeLuminance(), second.computeLuminance()]
    ..sort((a, b) => b.compareTo(a));
  return (luminances[0] + 0.05) / (luminances[1] + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('uses the requested palette in both themes', () {
    expect(AppColors.scaffoldLight, const Color(0xFFF5F7FA));
    expect(AppColors.tealColor, const Color(0xFF0B1626));
    expect(AppColors.scaffoldDark, const Color(0xFF0B1626));
    expect(AppColors.card, const Color(0xFFFFFFFF));
    expect(AppColors.textOnScaffoldLight, const Color(0xFF0B1626));
    expect(AppColors.textOnScaffoldDark, const Color(0xFFFFFFFF));
    expect(AppColors.textOnCard, const Color(0xFF0B1626));
    expect(AppColors.mutedOnCard, const Color(0xFF475569));
    expect(AppColors.subtitleOnCard, const Color(0xFF475569));
    expect(AppColors.cardDark, const Color(0xFF1A2A44));
    expect(AppColors.listRowDark, const Color(0xFF1A2A44));
    expect(AppColors.bottomSheetDark, const Color(0xFF22354F));
    expect(AppColors.mutedOnCardDark, const Color(0xFFCBD5E1));
    expect(AppColors.primary, const Color(0xFFFFB300));
    expect(AppColors.accentLight, const Color(0xFFFFB300));
    expect(AppColors.accentDark, const Color(0xFFFFB300));
    expect(AppColors.teal, AppColors.tealColor);
    expect(AppColors.navBar, const Color(0xFF1A2A44));
    expect(AppColors.navSelected, AppColors.primaryAction);
    expect(AppColors.navUnselected, const Color(0xFFCBD5E1));
    expect(AppColors.beige, const Color(0xFFF5F7FA));
    expect(AppColors.black, const Color(0xFF0B1626));
    expect(AppColors.tealDark, AppColors.tealColor);
    expect(AppColors.white, AppColors.card);
    expect(AppColors.background, AppColors.beige);
    expect(AppColors.darkBackground, AppColors.scaffoldDark);
    expect(AppColors.card, const Color(0xFFFFFFFF));
    expect(AppColors.text, const Color(0xFF0B1626));
    expect(AppColors.subtext, const Color(0xFF475569));
    expect(AppColors.darkText, const Color(0xFF0B1626));
    expect(AppColors.textOnScaffoldLight, AppColors.textOnCard);
    expect(AppColors.textOnScaffoldDark, const Color(0xFFFFFFFF));
    expect(AppColors.textOnCard, const Color(0xFF0B1626));
    expect(AppColors.mutedOnCard, const Color(0xFF475569));
    expect(AppColors.border, const Color(0xFFCBD5E1));
    expect(AppColors.fieldBorder, const Color(0xFFCBD5E1));
    expect(AppColors.success, const Color(0xFF2ED3A3));
    expect(AppColors.danger, const Color(0xFFDC2626));
    expect(AppColors.border, const Color(0xFFCBD5E1));
    expect(AppColors.borderDark, const Color(0xFF334155));
    expect(AppColors.progressBackground, AppColors.beige);

    expect(AppTheme.lightTheme.scaffoldBackgroundColor, AppColors.background);
    expect(AppTheme.lightTheme.cardColor, AppColors.card);
    expect(AppTheme.lightTheme.colorScheme.primary, AppColors.primaryAction);
    expect(AppTheme.darkTheme.colorScheme.primary, AppColors.primaryAction);
    expect(AppTheme.lightTheme.colorScheme.outline, const Color(0xFFCBD5E1));
    expect(AppTheme.darkTheme.colorScheme.outline, const Color(0xFF334155));
    expect(AppTheme.lightTheme.colorScheme.error, const Color(0xFFDC2626));
    expect(AppTheme.darkTheme.colorScheme.error, const Color(0xFFFF6B6B));
    expect(
      AppTheme.lightTheme.colorScheme.onPrimary,
      AppColors.primaryActionText,
    );
    expect(
      AppTheme.darkTheme.colorScheme.onPrimary,
      AppColors.primaryActionText,
    );
    expect(
      AppTheme.lightTheme.appBarTheme.backgroundColor,
      const Color(0xFFF5F7FA),
    );
    expect(
      AppTheme.darkTheme.appBarTheme.backgroundColor,
      const Color(0xFF0B1626),
    );
    expect(
      AppTheme.lightTheme.appBarTheme.foregroundColor,
      const Color(0xFF0B1626),
    );
    expect(
      AppTheme.lightTheme.appBarTheme.systemOverlayStyle?.statusBarColor,
      const Color(0xFFF5F7FA),
    );
    expect(
      AppTheme
          .lightTheme
          .appBarTheme
          .systemOverlayStyle
          ?.systemNavigationBarColor,
      const Color(0xFFF5F7FA),
    );
    expect(AppTheme.darkTheme.scaffoldBackgroundColor, AppColors.scaffoldDark);
    expect(AppTheme.darkTheme.cardColor, AppColors.cardDark);
    expect(
      AppTheme.darkTheme.scaffoldBackgroundColor,
      isNot(AppTheme.darkTheme.cardColor),
    );
    expect(
      AppTheme.darkTheme.textTheme.bodyMedium?.color,
      AppColors.bodyOnScaffoldDark,
    );
  });

  testWidgets('language option cards use readable theme-aware text', (
    tester,
  ) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      for (final selected in [false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: theme.brightness == Brightness.dark
                ? ThemeMode.dark
                : ThemeMode.light,
            home: Scaffold(
              body: OptionTile(
                label: 'English',
                selected: selected,
                onTap: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final label = tester.widget<Text>(find.text('English'));
        final unselectedForeground = theme.brightness == Brightness.dark
            ? AppColors.textOnScaffoldDark
            : AppColors.textOnCard;
        expect(
          label.style?.color,
          selected
              ? (theme.brightness == Brightness.dark
                    ? AppColors.textOnScaffoldDark
                    : AppColors.textOnCard)
              : unselectedForeground,
        );
        expect(label.style?.fontSize, 16);
        expect(label.style?.fontWeight, FontWeight.w700);

        if (selected) {
          final check = tester.widget<Icon>(find.byIcon(Icons.check_circle));
          expect(check.color, AppColors.primary);
        }

        final card = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(OptionTile),
                matching: find.byType(DecoratedBox),
              ),
            )
            .firstWhere((box) => box.decoration is BoxDecoration);
        expect(
          (card.decoration as BoxDecoration).color,
          theme.brightness == Brightness.dark
              ? AppColors.cardDark
              : AppColors.card,
        );
      }
    }
  });

  test('styles every button with a shared radius and padding', () {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      final styles = [
        theme.elevatedButtonTheme.style!,
        theme.filledButtonTheme.style!,
        theme.outlinedButtonTheme.style!,
        theme.textButtonTheme.style!,
      ];

      for (var index = 0; index < styles.length; index++) {
        final style = styles[index];
        expect(
          style.padding!.resolve(const <WidgetState>{}),
          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        );
        final minimumSize = style.minimumSize!.resolve(const <WidgetState>{});
        expect(minimumSize?.height, 52);
        final shape =
            style.shape!.resolve(const <WidgetState>{})!
                as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(16));
        expect(
          style.backgroundColor!.resolve(const <WidgetState>{}),
          index < 2 ? AppColors.primaryAction : theme.cardColor,
        );
        if (index < 2) {
          expect(
            style.foregroundColor!.resolve(const <WidgetState>{}),
            AppColors.primaryActionText,
          );
        }
      }

      expect(
        theme.bottomNavigationBarTheme.selectedItemColor,
        AppColors.primaryAction,
      );
      expect(theme.bottomNavigationBarTheme.backgroundColor, theme.cardColor);
      expect(theme.chipTheme.backgroundColor, theme.cardColor);
      expect(theme.chipTheme.selectedColor, AppColors.primaryAction);
      expect(
        theme.chipTheme.labelStyle?.color,
        theme.brightness == Brightness.dark
            ? AppColors.textOnScaffoldDark
            : AppColors.textOnCard,
      );
      expect(
        theme.chipTheme.secondaryLabelStyle?.color,
        AppColors.primaryActionText,
      );
      expect(
        theme.iconButtonTheme.style!.backgroundColor!.resolve(
          const <WidgetState>{},
        ),
        theme.cardColor,
      );
      expect(
        theme.iconButtonTheme.style!.foregroundColor!.resolve(
          const <WidgetState>{},
        ),
        theme.brightness == Brightness.dark
            ? AppColors.textOnScaffoldDark
            : AppColors.textOnCard,
      );
      expect(theme.navigationBarTheme.backgroundColor, theme.cardColor);
      expect(theme.navigationBarTheme.indicatorColor, AppColors.navSelected);
      expect(
        theme.navigationBarTheme.iconTheme!.resolve(const <WidgetState>{
          WidgetState.selected,
        })!.color,
        AppColors.primaryAction,
      );
      expect(
        theme.navigationBarTheme.iconTheme!
            .resolve(const <WidgetState>{})!
            .color,
        AppColors.navUnselected,
      );
      expect(
        theme.navigationBarTheme.labelTextStyle!.resolve(const <WidgetState>{
          WidgetState.selected,
        })!.color,
        AppColors.primaryAction,
      );
      expect(
        theme.navigationBarTheme.labelTextStyle!
            .resolve(const <WidgetState>{})!
            .color,
        AppColors.navUnselected,
      );
      expect(
        theme.navigationBarTheme.iconTheme!
            .resolve(const <WidgetState>{})!
            .size,
        22,
      );
      expect(
        theme.navigationBarTheme.labelTextStyle!
            .resolve(const <WidgetState>{})!
            .fontSize,
        11,
      );
      expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
      expect(theme.cardTheme.elevation, 1);
      final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(
        cardShape.side.color,
        theme.brightness == Brightness.dark
            ? AppColors.borderDark
            : AppColors.border,
      );
      expect(
        cardShape.side.width,
        theme.brightness == Brightness.dark ? 1 : 1.5,
      );
      expect(theme.cardTheme.color, theme.cardColor);
      expect(theme.inputDecorationTheme.fillColor, theme.cardColor);
      expect(
        theme.inputDecorationTheme.enabledBorder!.borderSide.color,
        theme.brightness == Brightness.dark
            ? AppColors.borderDark
            : AppColors.fieldBorder,
      );
      expect(
        theme.inputDecorationTheme.enabledBorder!.borderSide.width,
        theme.brightness == Brightness.dark ? 1 : 1.5,
      );
      expect(
        theme.inputDecorationTheme.focusedBorder!.borderSide.color,
        AppColors.primaryAction,
      );
      expect(
        theme.inputDecorationTheme.focusedBorder!.borderSide.width,
        theme.brightness == Brightness.dark ? 1 : 1.5,
      );
      expect(
        theme.bottomSheetTheme.backgroundColor,
        theme.brightness == Brightness.dark
            ? AppColors.bottomSheetDark
            : AppColors.card,
      );
      final sheetShape =
          theme.bottomSheetTheme.shape! as RoundedRectangleBorder;
      expect(
        sheetShape.side.color,
        theme.brightness == Brightness.dark
            ? AppColors.borderDark
            : AppColors.border,
      );
      expect(
        sheetShape.side.width,
        theme.brightness == Brightness.dark ? 1 : 1.5,
      );
    }
  });

  test('application Dart sources contain no forbidden accent color', () {
    final forbiddenHex =
        '0xFFFF'
        '8000';
    final dartFiles = [
      ...Directory('lib').listSync(recursive: true),
      ...Directory('test').listSync(recursive: true),
    ].whereType<File>().where((file) => file.path.endsWith('.dart'));

    for (final file in dartFiles) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains(forbiddenHex)), reason: file.path);
    }
  });

  test('light and dark themes meet WCAG AA contrast for text and actions', () {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      final scheme = theme.colorScheme;
      final surfaceText = theme.brightness == Brightness.dark
          ? AppColors.textOnCardDark
          : AppColors.textOnCard;
      final pairs = <(String, Color, Color)>[
        (
          'scaffold text',
          theme.brightness == Brightness.dark
              ? AppColors.textOnScaffoldDark
              : AppColors.textOnScaffoldLight,
          theme.scaffoldBackgroundColor,
        ),
        ('surface text', surfaceText, theme.cardColor),
        ('muted text', scheme.onSurfaceVariant, theme.cardColor),
        ('primary action', scheme.onPrimary, scheme.primary),
        ('secondary action', scheme.onSecondary, scheme.secondary),
        ('tertiary action', scheme.onTertiary, scheme.tertiary),
      ];

      for (final (label, foreground, background) in pairs) {
        expect(
          _contrastRatio(foreground, background),
          greaterThanOrEqualTo(4.5),
          reason: '$label must meet WCAG AA in ${theme.brightness} mode.',
        );
      }
    }
  });
}
