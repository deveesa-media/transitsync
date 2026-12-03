import 'package:app/admin/admin_settings_provider.dart';
import 'package:app/admin/admin_strings.dart';
import 'package:app/admin/screens/admin_settings_screen.dart';
import 'package:app/admin/screens/admin_shell.dart';
import 'package:app/admin/screens/overview_screen.dart';
import 'package:app/admin/screens/stations_screen.dart';
import 'package:app/admin/stations_provider.dart';
import 'package:app/core/app/transit_material_app.dart';
import 'package:app/core/localization/app_languages.dart';
import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/widgets/language_picker_options.dart';
import 'package:app/core/widgets/option_tile.dart';
import 'package:app/core/widgets/settings_panel.dart';
import 'package:app/data/real_stations.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('admin Arabic strings and station names are fully localized', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: _AdminStringsProbe(),
      ),
    );
    final strings = AdminStrings.of(
      tester.element(find.byType(_AdminStringsProbe)),
    );

    expect(strings.overview, 'نظرة عامة');
    expect(strings.stations, 'المحطات');
    expect(strings.users, 'المستخدمون');
    expect(strings.cairoMetroStations, 'محطات مترو القاهرة');
    expect(strings.addRealStation, 'إضافة محطة حقيقية');
    expect(strings.realStationCount(84), '84 محطة حقيقية');
    expect(strings.cairoMetroThreeLines, 'مترو القاهرة - 3 خطوط');
    expect(strings.lineName('m1'), 'الخط الأول');
    expect(strings.lineName('m2'), 'الخط الثاني');
    expect(strings.lineName('m3'), 'الخط الثالث');
    expect(strings.stationCount(35), '35 محطة');
    expect(strings.noUsers, 'لم تُربط حسابات المستخدمين بالخادم بعد.');
    expect(
      realCairoMetroStations.every(
        (station) => arabicStationNames.containsKey(station.name),
      ),
      isTrue,
    );
    expect(strings.stationName(realCairoMetroStations.first), 'حلوان');
  });

  testWidgets('admin labels are localized in every Passenger language', (
    tester,
  ) async {
    const expectedUsers = {
      'es': 'Usuarios',
      'fr': 'Utilisateurs',
      'de': 'Benutzer',
      'it': 'Utenti',
    };
    for (final entry in expectedUsers.entries) {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(entry.key),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const _AdminStringsProbe(),
        ),
      );
      await tester.pumpAndSettle();
      final strings = AdminStrings.of(
        tester.element(find.byType(_AdminStringsProbe)),
      );
      expect(strings.users, entry.value);
      expect(strings.title, isNot('TransitSync Admin'));
    }
  });

  testWidgets('admin shell uses passenger theme colors and Arabic RTL', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          home: const AdminShell(
            location: '/overview',
            child: SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Directionality &&
            widget.textDirection == TextDirection.rtl,
      ),
      findsWidgets,
    );
    expect(
      find.byKey(const ValueKey<String>('logo-mark-circle')),
      findsOneWidget,
    );
    for (final icon in [Icons.settings_outlined, Icons.logout]) {
      expect(
        IconTheme.of(tester.element(find.byIcon(icon))).color,
        AppTheme.lightTheme.iconTheme.color,
      );
    }
    final bottomNavUsersIcon = find.descendant(
      of: find.byKey(const ValueKey<String>('admin-navigation-bar')),
      matching: find.byIcon(Icons.people_outline),
    );
    expect(
      tester.widget<Icon>(bottomNavUsersIcon).color,
      AppColors.navUnselected,
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppColors.scaffoldLight,
    );
    expect(
      AppTheme.lightTheme.scaffoldBackgroundColor,
      AppColors.scaffoldLight,
    );
    expect(AppTheme.darkTheme.scaffoldBackgroundColor, AppColors.scaffoldDark);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: const AdminShell(
            location: '/overview',
            child: SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppColors.scaffoldDark,
    );
  });

  testWidgets('Arabic station list uses passenger card and icon styling', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          adminStationsProvider.overrideWith(
            (ref) => Stream.value(_cairoMetroStations()),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          home: const StationsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('المحطات'), findsOneWidget);
    expect(find.text('حلوان'), findsOneWidget);
    expect(find.text('Helwan'), findsNothing);
    expect(
      Theme.of(tester.element(find.text('حلوان'))).colorScheme.onSurface,
      AppColors.textOnCard,
    );
    final firstStationId = realCairoMetroStations.first.id;
    final editIcon = find.descendant(
      of: find.byKey(ValueKey<String>('admin_station_edit_$firstStationId')),
      matching: find.byType(Icon),
    );
    final hideIcon = find.descendant(
      of: find.byKey(ValueKey<String>('admin_station_hide_$firstStationId')),
      matching: find.byType(Icon),
    );
    expect(IconTheme.of(tester.element(editIcon)).color, AppColors.textOnCard);
    expect(IconTheme.of(tester.element(hideIcon)).color, AppColors.textOnCard);
  });

  testWidgets('Arabic Admin overview text remains visible in both themes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            adminStationsProvider.overrideWith(
              (ref) => Stream.value(_cairoMetroStations()),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: theme,
            home: const AdminShell(
              location: '/overview',
              child: OverviewScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('84 محطة'), findsOneWidget);
      expect(find.text('المستخدمون'), findsWidgets);
      expect(find.text('84'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('الخطوط'), findsOneWidget);
      expect(find.text('35 محطة'), findsOneWidget);

      for (final text in [
        '84 محطة',
        'المستخدمون',
        '84',
        '0',
        'الخطوط',
        '35 محطة',
      ]) {
        final expectedColor = text == 'الخطوط'
            ? theme.colorScheme.onSurface
            : theme.brightness == Brightness.dark
            ? AppColors.textOnCardDark
            : AppColors.textOnCard;
        expect(
          tester.widget<Text>(find.text(text).first).style?.color,
          expectedColor,
          reason: '$text must use the active theme foreground.',
        );
      }
    }
  });

  testWidgets(
    'admin language picker matches Passenger locales and language list',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(child: SettingsPanel()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final passengerPicker = find.byType(LanguagePickerOptions);
      final passengerTiles = find.descendant(
        of: passengerPicker,
        matching: find.byType(OptionTile),
      );
      final passengerLanguageCount =
          tester.widgetList<OptionTile>(passengerTiles).length - 1;
      expect(passengerLanguageCount, appLanguages.length);
      expect(appSupportedLocales.length, passengerLanguageCount);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(child: AdminSettingsScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final languagePicker = find.byKey(
        const ValueKey<String>('admin_language_picker'),
      );
      final languageTiles = find.descendant(
        of: languagePicker,
        matching: find.byType(OptionTile),
      );
      expect(languageTiles, findsNWidgets(passengerLanguageCount + 1));
      expect(find.text('Sign out'), findsOneWidget);
      expect(find.textContaining('Walking'), findsNothing);
      expect(find.textContaining('Text size'), findsNothing);
      for (final language in appLanguages) {
        expect(
          find.descendant(
            of: languagePicker,
            matching: find.text(language.name),
          ),
          findsOneWidget,
        );
      }
    },
  );

  test(
    'admin language preference is independent of passenger language',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);

      await container
          .read(adminSettingsProvider.notifier)
          .setLocale(const Locale('fr'));

      expect(container.read(adminSettingsProvider).locale, const Locale('fr'));
      expect(container.read(settingsProvider).locale, isNull);
      expect(preferences.getString('admin.settings.locale'), 'fr');
      expect(preferences.getString('settings.locale'), isNull);
    },
  );

  testWidgets(
    'passenger locale changes update the current screen immediately',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);
      await container
          .read(settingsProvider.notifier)
          .setLocale(const Locale('en'));

      final router = GoRouter(
        initialLocation: '/map',
        routes: [
          GoRoute(
            path: '/map',
            builder: (context, state) => Scaffold(
              body: Column(
                children: [
                  Text(AppLocalizations.of(context).nearestStationsTitle),
                  Text(AppLocalizations.of(context).aiChatTitle),
                ],
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TransitMaterialApp(router: router, showSplashOverlay: false),
        ),
      );
      await tester.pumpAndSettle();
      const localizedTitles = {
        'ar': ('محطات قريبة مني', 'مساعد الرحلات'),
        'en': ('Stations near me', 'Trip assistant'),
        'es': ('Estaciones cercanas', 'Asistente de viajes'),
        'fr': ('Stations à proximité', 'Assistant de trajet'),
        'de': ('Haltestellen in meiner Nähe', 'Fahrtenassistent'),
        'it': ('Stazioni vicino a me', 'Assistente di viaggio'),
      };
      for (final entry in localizedTitles.entries) {
        await container
            .read(settingsProvider.notifier)
            .setLocale(Locale(entry.key));
        await tester.pumpAndSettle();

        expect(find.text(entry.value.$1), findsOneWidget);
        expect(find.text(entry.value.$2), findsOneWidget);
      }
      expect(find.text('Stations near me'), findsNothing);
    },
  );
}

List<Station> _cairoMetroStations() => [
  for (final station in realCairoMetroStations)
    Station(
      id: station.id,
      name: LocalizedText({
        'en': station.name,
        'ar': arabicStationNames[station.name]!,
      }),
      governorateId: 'cairo',
      city: 'Cairo',
      metroLines: [station.lineId],
      modes: const [TransitMode.metro],
      source: DataSource.openData,
    ),
];

class _AdminStringsProbe extends StatelessWidget {
  const _AdminStringsProbe();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
