import 'dart:io';

import 'package:app/core/models/governorate.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/connectivity_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/option_tile.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/home_screen.dart';
import 'package:app/passenger/screens/map_screen.dart';
import 'package:app/passenger/screens/search_screen.dart';
import 'package:app/passenger/screens/settings_screen.dart';
import 'package:app/passenger/widgets/passenger_navigation_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late TransitDataset dataset;

  setUpAll(() {
    dataset = parseTransitDataset(
      File('assets/data/egypt_transit_FINAL.json').readAsStringSync(),
    );
  });

  // Updated: old expectation violated WCAG AA / dark palette
  testWidgets(
    'home, map, settings, and trip planning text contrasts in light and dark',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      for (final isDark in [false, true]) {
        final theme = isDark ? AppTheme.darkTheme : AppTheme.lightTheme;
        final regularScreens = <Widget Function()>[
          HomeScreen.new,
          MapScreen.new,
          SearchScreen.new,
        ];

        for (final screenBuilder in regularScreens) {
          final screen = screenBuilder();
          await _pumpScreen(
            tester,
            preferences: preferences,
            dataset: dataset,
            theme: theme,
            locale: const Locale('en'),
            screen: screen,
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(Scaffold)),
          );
          if (screen is HomeScreen) {
            if (isDark) {
              final homeScaffold = tester.widget<Scaffold>(
                find.byType(Scaffold).first,
              );
              expect(homeScaffold.backgroundColor, AppColors.scaffoldDark);
              expect(
                _contrastRatio(
                  AppColors.textOnScaffoldDark,
                  AppColors.scaffoldDark,
                ),
                greaterThanOrEqualTo(4.5),
              );
            } else {
              final homeScaffold = tester.widget<Scaffold>(
                find.byType(Scaffold).first,
              );
              expect(homeScaffold.backgroundColor, isNull);
              expect(
                Theme.of(tester.element(find.byType(HomeScreen)))
                    .scaffoldBackgroundColor,
                AppColors.scaffoldLight,
              );
            }
            expect(find.text(l10n.savedItemsTitle), findsOneWidget);
            for (final title in [
              l10n.savedPlacesTitle,
              l10n.recentTripsTitle,
              l10n.appName,
            ]) {
              final text = tester.widget<Text>(find.text(title));
              expect(
                text.style?.color,
                isDark ? AppColors.textOnScaffoldDark : AppColors.tealColor,
              );
              if (title != l10n.appName) {
                expect(text.style?.fontSize, 18);
                expect(text.style?.fontWeight, FontWeight.bold);
              }
            }
          }
          if (screen is MapScreen) {
            expect(find.text(l10n.mapStationPromptTitle), findsOneWidget);
            expect(find.text(l10n.mapStationPromptSubtitle), findsOneWidget);
            final stationCardTitle = tester.widget<Text>(
              find.text(l10n.mapStationPromptTitle),
            );
            expect(
              stationCardTitle.style?.color,
              isDark ? AppColors.textOnScaffoldDark : AppColors.textOnCard,
            );
            expect(stationCardTitle.style?.fontSize, 15);
            expect(stationCardTitle.style?.fontWeight, FontWeight.w700);
            final stationCardSubtitle = tester.widget<Text>(
              find.text(l10n.mapStationPromptSubtitle),
            );
            expect(
              stationCardSubtitle.style?.color,
              isDark ? AppColors.mutedOnCardDark : AppColors.subtitleOnCard,
            );
            final stationDots = tester
                .widgetList<DecoratedBox>(
                  find.byWidgetPredicate(
                    (widget) =>
                        widget is DecoratedBox &&
                        widget.child is SizedBox &&
                        (widget.child as SizedBox).width == 8 &&
                        (widget.child as SizedBox).height == 8,
                  ),
                )
                .map((dot) => (dot.decoration as BoxDecoration).color)
                .toList();
            expect(
              stationDots
                  .where((color) => color == AppColors.primaryAction)
                  .length,
              2,
            );
            expect(
              stationDots
                  .where(
                    (color) =>
                        color ==
                        (isDark
                            ? AppColors.textOnScaffoldDark
                            : AppColors.textOnCard),
                  )
                  .length,
              1,
            );
            final locationButton = find.widgetWithIcon(
              IconButton,
              Icons.place_outlined,
            );
            final actionStyle = IconButtonTheme.of(
              tester.element(locationButton),
            ).style!;
            expect(
              actionStyle.backgroundColor!.resolve(const <WidgetState>{}),
              AppColors.tealColor,
            );
            expect(
              actionStyle.foregroundColor!.resolve(const <WidgetState>{}),
              Colors.white,
            );
          }
          if (screen is SearchScreen) {
            expect(
              tester.widget<Text>(find.text(l10n.leaveAt)).style?.color,
              isDark ? AppColors.textOnCardDark : AppColors.textOnCard,
            );
          }
          _expectReadableText(tester, isDark: isDark);
          expect(tester.takeException(), isNull);
        }

        for (final locale in [const Locale('en'), const Locale('ar')]) {
          await _pumpScreen(
            tester,
            preferences: preferences,
            dataset: dataset,
            theme: theme,
            locale: locale,
            screen: const SettingsScreen(),
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(SettingsScreen)),
          );
          final semantics = tester.ensureSemantics();
          expect(find.bySemanticsLabel(l10n.settings), findsWidgets);
          semantics.dispose();
          final inheritedHeader = DefaultTextStyle.of(
            tester.element(find.text('${l10n.appName} · ${l10n.settings}')),
          );
          expect(
            inheritedHeader.style.color,
            isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0B1626),
          );
          expect(inheritedHeader.style.fontSize, 20);
          expect(inheritedHeader.style.fontWeight, FontWeight.w700);
          expect(find.text(l10n.savedItemsTitle), findsOneWidget);
          expect(find.text(l10n.trustedContactsTitle), findsWidgets);
          expect(find.text(l10n.appearance), findsWidgets);
          expect(find.text(l10n.language), findsWidgets);
          expect(find.text(l10n.onboardingPlacesTitle), findsOneWidget);
          expect(find.text(l10n.feedbackMenuTitle), findsOneWidget);
          expect(find.text(l10n.moreTitle), findsOneWidget);
          final optionTiles = tester.widgetList<OptionTile>(
            find.byType(OptionTile),
          );
          expect(optionTiles, isNotEmpty);
          for (final tile in optionTiles) {
            final label = tester.widget<Text>(
              find
                  .descendant(
                    of: find.byWidget(tile),
                    matching: find.byType(Text),
                  )
                  .first,
            );
            expect(
              label.style?.color,
              tile.selected
                  ? (isDark
                        ? AppColors.textOnScaffoldDark
                        : AppColors.textOnCard)
                  : isDark
                  ? AppColors.textOnScaffoldDark
                  : AppColors.textOnCard,
            );
            expect(label.data?.trim(), isNotEmpty);
          }
          final arrowElements = tester.elementList(
            find.byIcon(Icons.chevron_right),
          );
          expect(arrowElements, isNotEmpty);
          for (final element in arrowElements) {
            final arrow = element.widget as Icon;
            expect(
              arrow.color ?? IconTheme.of(element).color,
              isDark ? AppColors.textOnScaffoldDark : AppColors.textOnCard,
            );
          }
          final emptyContacts = tester.widget<Text>(
            find.text(l10n.trustedContactsEmpty),
          );
          expect(
            emptyContacts.style?.color,
            isDark ? AppColors.mutedOnCardDark : AppColors.mutedOnCard,
          );
          _expectReadableText(tester, isDark: isDark);
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets('empty option titles show a localized card-safe fallback', (
    tester,
  ) async {
    for (final locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: OptionTile(label: ' ', selected: false, onTap: _emptyTap),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final expected = AppLocalizations.of(
        tester.element(find.byType(OptionTile)),
      ).optionTileMissingTitle;
      final fallback = tester.widget<Text>(find.text(expected));
      expect(fallback.style?.color, AppColors.textOnScaffoldDark);
      expect(fallback.style?.fontSize, 16);
      expect(fallback.style?.fontWeight, FontWeight.w700);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('passenger navigation uses teal with an orange selected pill', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              PassengerNavigationShell(navigationShell: navigationShell),
          branches: [
            for (final (index, path) in [
              (0, '/'),
              (1, '/map'),
              (2, '/plan'),
              (3, '/settings'),
            ])
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: path,
                    builder: (context, state) =>
                        Scaffold(body: Text('Branch $index')),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.darkTheme,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(PassengerNavigationShell)),
    );
    expect(
      tester.widget<Text>(find.text(l10n.navigationHome)).style?.color,
      Colors.white,
    );
    expect(
      tester.widget<Text>(find.text(l10n.navigationMap)).style?.color,
      AppColors.navUnselected,
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.home)).color, Colors.white);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.map_outlined)).color,
      AppColors.navUnselected,
    );

    final bar = tester.widget<SizedBox>(
      find.byKey(const ValueKey('passenger-navigation-bar')),
    );
    expect(bar.height, 72);
    final navigationBackground = tester.widget<Material>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('passenger-navigation-bar')),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(
      navigationBackground.color,
      Theme.of(
        tester.element(find.byKey(const ValueKey('passenger-navigation-bar'))),
      ).colorScheme.surface,
    );
    final safeArea = tester.widget<SafeArea>(
      find.ancestor(
        of: find.byKey(const ValueKey('passenger-navigation-bar')),
        matching: find.byType(SafeArea),
      ),
    );
    expect(safeArea.bottom, isTrue);
    expect(find.byType(Divider), findsNothing);
    final indicator = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .singleWhere(
          (item) =>
              (item.decoration as BoxDecoration?)?.color ==
              AppColors.navSelected,
        );
    expect(
      (indicator.decoration as BoxDecoration).color,
      AppColors.navSelected,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'plan_trip_ar_dark - Arabic dark settings and trip planning screenshots',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      for (final screen in <Widget>[
        const SettingsScreen(),
        const SearchScreen(),
      ]) {
        await _pumpScreen(
          tester,
          preferences: preferences,
          dataset: dataset,
          theme: AppTheme.darkTheme,
          locale: const Locale('ar'),
          screen: screen,
        );
        _expectReadableText(tester, isDark: true);
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            screen is SettingsScreen
                ? 'goldens/settings_ar_dark.png'
                : 'goldens/plan_trip_ar_dark.png',
          ),
        );
      }
    },
  );
}

void _emptyTap() {}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required SharedPreferences preferences,
  required TransitDataset dataset,
  required ThemeData theme,
  required Locale locale,
  required Widget screen,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        stationDatasetProvider.overrideWith((ref) async => dataset),
        transitDatasetProvider.overrideWith((ref) async => dataset),
        localTransitDatasetProvider.overrideWith((ref) async => dataset),
        mapTransitDatasetProvider.overrideWith((ref) async => dataset),
        mapReferenceDatasetProvider.overrideWith((ref) async => dataset),
        connectivityProvider.overrideWith((ref) => Stream.value(true)),
        stationsProvider.overrideWith((ref) async => <Station>[]),
        governoratesProvider.overrideWith((ref) async => <Governorate>[]),
      ],
      child: MaterialApp(
        theme: theme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectReadableText(WidgetTester tester, {required bool isDark}) {
  // Updated: old expectation violated WCAG AA / dark palette
  for (final element in tester.elementList(find.byType(Text))) {
    final text = element.widget as Text;
    final resolvedStyle = DefaultTextStyle.of(element).style.merge(text.style);
    final color =
        resolvedStyle.color ??
        Theme.of(element).textTheme.bodyMedium?.color ??
        (isDark ? AppColors.textOnScaffoldDark : AppColors.textOnScaffoldLight);
    final isHeader = element.findAncestorWidgetOfExactType<AppBar>() != null;
    if (isHeader) {
      final appBar = element.findAncestorWidgetOfExactType<AppBar>()!;
      final l10n = AppLocalizations.of(element);
      expect(color, Colors.white);
      expect(
        appBar.backgroundColor ?? Theme.of(element).appBarTheme.backgroundColor,
        text.data == '${l10n.appName} · ${l10n.settings}'
            ? AppColors.scaffoldDark
            : AppColors.tealColor,
      );
      continue;
    }
    final background = _nearestBackground(element);
    expect(
      _contrastRatio(_composite(color, background), background),
      greaterThanOrEqualTo(4.5),
      reason:
          'Text "${text.data}" must meet WCAG AA against $background '
          'in ${isDark ? Brightness.dark : Brightness.light} mode.',
    );
  }
}

Color _nearestBackground(Element element) {
  final scaffoldColor = Theme.of(element).scaffoldBackgroundColor;
  Element? current = element;
  while (current != null) {
    final widget = current.widget;
    Color? color;
    if (widget is Material) {
      color = widget.color;
    } else if (widget is ActionChip) {
      color =
          widget.backgroundColor ?? Theme.of(current).chipTheme.backgroundColor;
    } else if (widget is FilterChip) {
      color = widget.selected
          ? widget.selectedColor ?? Theme.of(current).chipTheme.selectedColor
          : widget.backgroundColor ??
                Theme.of(current).chipTheme.backgroundColor;
    } else if (widget is ChoiceChip) {
      color = widget.selected
          ? widget.selectedColor ?? Theme.of(current).chipTheme.selectedColor
          : widget.backgroundColor ??
                Theme.of(current).chipTheme.backgroundColor;
    } else if (widget is Card) {
      color = widget.color ?? Theme.of(current).cardColor;
    } else if (widget is Scaffold) {
      color = widget.backgroundColor ?? scaffoldColor;
    } else if (widget is BottomSheet) {
      color =
          widget.backgroundColor ??
          Theme.of(current).bottomSheetTheme.backgroundColor;
    } else if (widget is ColoredBox) {
      color = widget.color;
    } else if (widget is DecoratedBox && widget.decoration is BoxDecoration) {
      color = (widget.decoration as BoxDecoration).color;
    } else if (widget is Container) {
      color = widget.color;
      if (color == null && widget.decoration is BoxDecoration) {
        color = (widget.decoration as BoxDecoration).color;
      }
    } else if (widget is InputDecorator && widget.decoration.filled == true) {
      color =
          widget.decoration.fillColor ??
          Theme.of(current).inputDecorationTheme.fillColor;
    }

    if (color != null && color.a > 0) {
      return _composite(color, scaffoldColor);
    }
    Element? parent;
    current.visitAncestorElements((ancestor) {
      parent = ancestor;
      return false;
    });
    current = parent;
  }
  return scaffoldColor;
}

Color _composite(Color foreground, Color background) =>
    foreground.a == 1 ? foreground : Color.alphaBlend(foreground, background);

double _contrastRatio(Color first, Color second) {
  final firstLuminance = first.computeLuminance();
  final secondLuminance = second.computeLuminance();
  final lighter = firstLuminance > secondLuminance
      ? firstLuminance
      : secondLuminance;
  final darker = firstLuminance > secondLuminance
      ? secondLuminance
      : firstLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}
