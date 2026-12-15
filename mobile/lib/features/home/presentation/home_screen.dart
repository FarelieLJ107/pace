import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pace/app/providers.dart';
import 'package:pace/app/theme/pace_colors.dart';
import 'package:pace/app/theme/pace_theme.dart';
import 'package:pace/l10n/app_localizations.dart';

/// Phase 0 placeholder. The real Home (CLAUDE.md "Layar Home") is Phase 1.
class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.paceColors;
    final backendReady = ref.watch(backendReadyProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appTitle,
                style: PaceText.panelLabel.copyWith(
                  fontSize: 22,
                  color: colors.neonCyan,
                ),
              ),
              const Spacer(),
              Text(
                l10n.foundationReady,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.foundationBody,
                style: TextStyle(color: colors.textSecondary),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Icon(
                    backendReady ? Icons.cloud_done : Icons.cloud_off,
                    size: 18,
                    color: backendReady ? colors.income : colors.warning,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    backendReady ? l10n.backendConfigured : l10n.backendOffline,
                    style: TextStyle(color: colors.textSecondary),
                  ),
                ],
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
