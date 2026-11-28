import 'package:app/core/theme/app_button.dart';
import 'package:app/core/widgets/app_map.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/map_picker_screen.dart';
import 'package:app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('map picker has a shared map and spaced search controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ar'),
          home: const MapPickerScreen(),
        ),
      ),
    );
    await tester.pump();

    final searchRow = tester.widget<Row>(
      find
          .ancestor(of: find.byIcon(Icons.search), matching: find.byType(Row))
          .first,
    );
    expect(searchRow.children, hasLength(3));
    expect(searchRow.children.first, isA<Expanded>());
    expect((searchRow.children[1] as SizedBox).width, 12);
    final searchButton = searchRow.children.last as AppButton;
    expect(searchButton.width, 48);
    expect(searchButton.height, 48);
    expect(find.byType(AppMap), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
