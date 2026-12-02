import 'package:ctrlgo/core/theme/ct_theme.dart';
import 'package:ctrlgo/features/map/presentation/ct_map.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('no Maps key: a notice, never a map (dark: $dark)', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [mapsAvailableProvider.overrideWithValue(false)],
          child: MaterialApp(
            theme: dark ? buildDarkTheme() : buildLightTheme(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: CtMap()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Creating a GoogleMap without a key aborts the app on iOS.
      expect(find.byType(GoogleMap), findsNothing);
      expect(find.textContaining('needs a Google Maps key'), findsOneWidget);
    });
  }
}
