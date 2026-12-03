part of 'package:airstream/ui/chat_screen.dart';

extension _SystemSettingsTabBuilder on _SettingsSidebarState {
  Widget _buildSystemTab(
    WidgetRef ref,
    BuildContext context,
    AppLocalizations l,
    SettingsModel s,
  ) {
    final win = ref.watch(windowStateProvider);
    final winNotifier = ref.read(windowStateProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _searchSection('diagnostics', const DiagnosticsCard()),
        _searchSection(
          'aboutHelp',
          AboutHelpCard(wrapShortcuts: _searchHeader('keyboard')),
        ),
        UiCard(
          wrapHeader: _searchHeader('window'),
          title: l.desktopWindow,
          icon: Icons.window_rounded,
          children: [
            _switchTileWithSubtitle(
              l.clickThrough,
              l.clickThroughDescription,
              win.clickThrough,
              (v) => winNotifier.setClickThrough(v),
              activeThumbColor: settingsWarningColor,
            ),
            _switchTileWithSubtitle(
              l.alwaysOnTop,
              l.alwaysOnTopDescription,
              win.alwaysOnTop,
              (v) => winNotifier.setAlwaysOnTop(v),
            ),
            _switchTileWithSubtitle(
              l.antiCapture,
              l.antiCaptureDescription,
              win.excludeFromCapture,
              (v) => winNotifier.setExcludeFromCapture(v),
              activeThumbColor: const Color(0xFFBB86FC),
            ),
          ],
        ),
        UiCard(
          wrapHeader: _searchHeader('language'),
          title: l.language,
          icon: Icons.language_rounded,
          children: [
            _dropdownRow(
              l.language,
              s.appLanguageCode,
              const ['en', 'es'],
              (v) => _saveSetting(s.copyWith(appLanguageCode: v)),
              optionLabel: (v) => v == 'es' ? l.spanish : l.english,
            ),
          ],
        ),
        UiCard(
          title: l.keyboardShortcuts,
          icon: Icons.keyboard_rounded,
          children: [
            // Labels without the keys: the key chip already shows them.
            _shortcutRow(
              'Ctrl + B',
              l.toggleSidebarShortcut,
            ),
            _shortcutRow(
              'Ctrl + F',
              l.chatSearch,
            ),
            _shortcutRow(
              'Ctrl + Shift + T',
              l.toggleTopBarShortcut,
            ),
            _shortcutRow(
              'Ctrl + Shift + P',
              l.toggleAlwaysOnTopShortcut,
            ),
            _shortcutRow(
              'Ctrl + Shift + C',
              l.toggleClickThroughShortcut,
            ),
            if (win.globalClickThroughHotKeyRegistered == false)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l.globalClickThroughShortcutUnavailable,
                  style: const TextStyle(
                    color: settingsWarningColor,
                    fontSize: 11,
                  ),
                ),
              ),
          ],
        ),
        _searchSection('globalShortcuts', const GlobalShortcutsCard()),
        UiCard(
          key: const Key('chat-log-card'),
          wrapHeader: _searchHeader('chatLog'),
          title: l.chatLogTitle,
          icon: Icons.description_outlined,
          children: [
            _switchTileWithSubtitle(
              l.chatLogSave,
              l.chatLogDescription,
              s.saveChatLog,
              (v) => _saveSetting(s.copyWith(saveChatLog: v)),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('chat-log-open-folder'),
                onPressed: () async {
                  try {
                    final directory = await ref
                        .read(appControllerProvider)
                        .chatLogDirectory();
                    await directory.create(recursive: true);
                    await io.Process.start('explorer', [directory.path]);
                  } catch (_) {
                    if (context.mounted) {
                      showLiveMessage(context, l.settingsChatLogOpenFailed);
                    }
                  }
                },
                icon: const Icon(Icons.folder_open_rounded, size: 16),
                label: Text(l.chatLogOpenFolder),
              ),
            ),
          ],
        ),
        _searchSection('profiles', const SettingsProfilesCard()),
        _searchSection('backup', const SettingsBackupCard()),
      ],
    );
  }
}
