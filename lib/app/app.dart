import 'package:ctrlgo/app/router.dart';
import 'package:ctrlgo/core/theme/ct_theme.dart';
import 'package:ctrlgo/core/theme/theme_mode_controller.dart';
import 'package:ctrlgo/features/navigation/presentation/voice_guidance.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_feedback.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_providers.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CtrlGoApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A drive keeps being guided (and spoken) on any screen, e.g. the route
    // overview: Riverpod 3 pauses providers nobody listens to. Voice
    // guidance listens to the session. A listen, so speaking doesn't
    // rebuild the app.
    ref
      ..listen(voiceGuidanceProvider, (_, _) {})
      // Sharing publishes from any screen too.
      ..listen(locationPublisherProvider, (_, _) {})
      // A trip's ETA share follows the drive and stops on arrival.
      ..listen(tripShareProvider, (_, _) {});
    return MaterialApp.router(
      onGenerateTitle: (context) => 'ctrlGo',
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ref.watch(themeModeControllerProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
      // Over every route, so Undo shows wherever sharing was stopped.
      builder: (context, child) =>
          Stack(children: [child!, const SharingStoppedToast()]),
    );
  }
}
