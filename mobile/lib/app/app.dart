import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pace/app/router.dart';
import 'package:pace/app/theme/pace_theme.dart';
import 'package:pace/l10n/app_localizations.dart';

class PaceApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: PaceTheme.light(),
      darkTheme: PaceTheme.dark(),
      // Neon HUD is the default look; user_settings.theme_mode wires in later.
      themeMode: ThemeMode.dark,
      locale: const Locale('id'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      debugShowCheckedModeBanner: false,
    );
  }
}
