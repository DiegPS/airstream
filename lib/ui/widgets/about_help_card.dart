import 'dart:io' as io;

import 'package:airstream/application/app_providers.dart';
import 'package:airstream/application/diagnostics_report.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/models/app_notice.dart';
import 'package:airstream/services/obs_service.dart';
import 'package:airstream/services/speech/live_captions_service.dart';
import 'package:airstream/services/tts_service.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/widgets/keyboard_shortcuts_dialog.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';
import 'package:airstream/ui/widgets/ui_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AboutHelpCard extends ConsumerWidget {
  const AboutHelpCard({super.key, this.wrapShortcuts});

  final Widget Function(Widget)? wrapShortcuts;

  static String versionLabel(
    AppLocalizations l, {
    String buildName = const String.fromEnvironment('FLUTTER_BUILD_NAME'),
    String buildNumber = const String.fromEnvironment('FLUTTER_BUILD_NUMBER'),
  }) =>
      switch ((buildName, buildNumber)) {
        ('', '') => l.aboutDevelopmentBuild,
        ('', _) => l.aboutBuildNumber(buildNumber),
        (_, '') => l.aboutVersion(buildName),
        _ => l.aboutVersion('$buildName ($buildNumber)'),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final shortcutsButton = OutlinedButton.icon(
      onPressed: () {
        final settings = ref.read(settingsProvider);
        showDialog<void>(
          context: context,
          builder: (_) => KeyboardShortcutsDialog(settings: settings),
        );
      },
      style: secondarySettingsStyle(),
      icon: const Icon(Icons.keyboard_rounded, size: 16),
      label: Text(l.keyboardShortcuts),
    );
    return UiCard(
      title: l.aboutHelpTitle,
      icon: Icons.info_outline_rounded,
      children: [
        const Text('Airstream', style: settingsItemTitleStyle),
        Text(versionLabel(l), style: settingsBodyStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            wrapShortcuts?.call(shortcutsButton) ?? shortcutsButton,
            OutlinedButton.icon(
              onPressed: () => _copyDiagnostics(context, ref, l),
              style: secondarySettingsStyle(),
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: Text(l.aboutCopyDiagnostics),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _copyDiagnostics(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
  ) {
    // Read current values only on demand so this card adds no subscriptions.
    final snapshot = DiagnosticsSnapshot(
      settings: ref.read(settingsProvider),
      connections: ref.read(connectionStatusProvider).valueOrNull ?? const {},
      chatPhase: ref.read(chatSessionPhaseProvider),
      obs: ref.read(obsStateProvider).valueOrNull ?? const ObsState(),
      server: ref.read(overlayServerStateProvider).valueOrNull ??
          const OverlayServerState(),
      pages: ref.read(overlayViewCountsProvider).valueOrNull ?? const {},
      tts: ref.read(ttsLoadStateProvider).valueOrNull ?? const TtsLoadState(),
      captions: ref.read(liveCaptionsStateProvider).valueOrNull ??
          const LiveCaptionsState(),
      shortcutFailures: ref.read(globalShortcutsProvider),
    );
    return copyLiveText(
      context,
      diagnosticsReport(
        snapshot,
        dateTime: DateTime.now(),
        operatingSystemVersion: io.Platform.operatingSystemVersion,
      ),
      success: l.diagnosticsCopied,
    );
  }
}
