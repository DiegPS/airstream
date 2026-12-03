import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/ui/widgets/global_shortcuts_card.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';
import 'package:airstream/window/global_shortcuts.dart';
import 'package:material_ui/material_ui.dart';

class KeyboardShortcutsDialog extends StatelessWidget {
  const KeyboardShortcutsDialog({super.key, required this.settings});

  final SettingsModel settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final foreground =
        scheme.brightness == Brightness.light ? scheme.onSurface : null;
    final bodyStyle = settingsBodyStyle.copyWith(color: foreground);
    final keyStyle = settingsItemTitleStyle.copyWith(color: foreground);
    final arrows = l.shortcutArrowKeys;
    final enter = l.shortcutEnterKeys;
    final groups = [
      (
        l.desktopWindow,
        [
          (l.toggleSidebarShortcut, 'Ctrl + B'),
          (l.toggleTopBarShortcut, 'Ctrl + Shift + T'),
          (l.toggleAlwaysOnTopShortcut, 'Ctrl + Shift + P'),
          (l.toggleClickThroughShortcut, 'Ctrl + Shift + C'),
        ]
      ),
      (
        l.shortcutChatGroup,
        [
          (l.chatSearch, 'Ctrl + F'),
          (l.chatSearchClose, 'Esc'),
          (l.shortcutSelectMessage, arrows),
          (
            l.shortcutMessageActions,
            '$enter / Shift + F10 / ${l.shortcutMenuKey}'
          ),
        ]
      ),
      (
        l.shortcutSettingsGroup,
        [
          (l.shortcutCloseSettingsDrawer, 'Esc'),
          (l.shortcutSelectSetting, arrows),
          (l.shortcutOpenSetting, enter),
          (l.shortcutSaveTemplate, 'Ctrl + S'),
          (l.shortcutCloseEditors, 'Esc'),
          (l.shortcutCancelRecording, 'Esc'),
          (l.shortcutLeaveRecording, 'Tab / Shift + Tab'),
        ]
      ),
      (
        l.globalShortcutsTitle,
        [
          for (final action in GlobalShortcutAction.values)
            (
              switch (action) {
                GlobalShortcutAction.silenceTts => l.globalShortcutSilenceTts,
                GlobalShortcutAction.toggleTts => l.globalShortcutToggleTts,
              },
              _assignedShortcut(l, action),
            ),
        ]
      ),
    ];
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      title: Text(l.keyboardShortcuts),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (title, shortcuts)) in groups.indexed) ...[
            if (index > 0) const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(title, style: bodyStyle),
              ),
            ),
            for (final (description, keys) in shortcuts)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        flex: 3, child: Text(description, style: bodyStyle)),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child:
                          Text(keys, textAlign: TextAlign.end, style: keyStyle),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
      actions: [
        OutlinedButton(
          autofocus: true,
          style: dialogSecondaryStyle().copyWith(
            foregroundColor:
                foreground == null ? null : WidgetStatePropertyAll(foreground),
          ),
          onPressed: () => Navigator.pop(context),
          child: Text(l.close),
        ),
      ],
    );
  }

  String _assignedShortcut(AppLocalizations l, GlobalShortcutAction action) {
    final value = shortcutSettingOf(settings, action);
    if (value.isEmpty) return l.globalShortcutNone;
    return GlobalShortcut.parse(value)?.label ?? l.shortcutInvalid;
  }
}
