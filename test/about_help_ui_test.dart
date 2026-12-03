import 'package:airstream/application/app_providers.dart';
import 'package:airstream/l10n/app_localization_delegates.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/main.dart';
import 'package:airstream/services/obs_service.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/widgets/about_help_card.dart';
import 'package:airstream/ui/widgets/keyboard_shortcuts_dialog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestSettings extends SettingsNotifier {
  _TestSettings(SettingsModel settings) : super(systemLanguageCode: () => '') {
    state = settings;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final language in ['en', 'es']) {
    final l = lookupAppLocalizations(Locale(language));
    test('falls back when Flutter supplies no build version ($language)', () {
      expect(AboutHelpCard.versionLabel(l, buildName: '', buildNumber: ''),
          l.aboutDevelopmentBuild);
      expect(
          AboutHelpCard.versionLabel(l, buildName: '1.2.3', buildNumber: '4'),
          l.aboutVersion('1.2.3 (4)'));
    });

    testWidgets(
        'finds About and opens the shortcut reference at 360x600 ($language)',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          settingsProvider.overrideWith((_) => _TestSettings(SettingsModel(
                appLanguageCode: language,
                overlayEnabled: false,
                shortcutSilenceTts: 'control+alt+M',
              ))),
        ],
        child: const AirstreamApp(),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l.showSidebarTooltip));
      await tester.pumpAndSettle();

      final search = find.descendant(
        of: find.byKey(const Key('settings-search')),
        matching: find.byType(TextField),
      );
      Future<void> openResult(String query, String id) async {
        await tester.enterText(search, query);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key('settings-search-result-$id')));
        await tester.pumpAndSettle();
      }

      await openResult('version', 'aboutHelp');
      final card = find.byType(AboutHelpCard);
      expect(find.descendant(of: card, matching: find.text('Airstream')),
          findsOneWidget);
      expect(find.text(AboutHelpCard.versionLabel(l)).hitTestable(),
          findsOneWidget);
      expect(
          find
              .widgetWithText(OutlinedButton, l.aboutCopyDiagnostics)
              .hitTestable(),
          findsOneWidget);

      await openResult(l.shortcutReference, 'keyboard');
      final shortcutsButton =
          find.widgetWithText(OutlinedButton, l.keyboardShortcuts);
      expect(shortcutsButton.hitTestable(), findsOneWidget);
      await tester.tap(shortcutsButton);
      await tester.pumpAndSettle();

      final dialog = find.byType(KeyboardShortcutsDialog);
      Finder inDialog(String label) =>
          find.descendant(of: dialog, matching: find.text(label));
      final alert =
          find.descendant(of: dialog, matching: find.byType(AlertDialog));
      expect(tester.getSize(alert).width, lessThanOrEqualTo(360));
      expect(tester.getSize(alert).height, lessThanOrEqualTo(600));
      for (final label in [
        l.desktopWindow,
        l.shortcutChatGroup,
        l.shortcutSettingsGroup,
        l.globalShortcutsTitle,
        'Ctrl + B',
        'Ctrl + F',
        'Ctrl + Shift + T',
        'Ctrl + Shift + P',
        'Ctrl + Shift + C',
        'Ctrl + S',
        '${l.shortcutEnterKeys} / Shift + F10 / ${l.shortcutMenuKey}',
        'Tab / Shift + Tab',
        'Ctrl + Alt + M',
        l.globalShortcutNone,
      ]) {
        expect(inDialog(label), findsOneWidget, reason: label);
      }
      expect(inDialog(l.shortcutArrowKeys), findsNWidgets(2));
      expect(inDialog('Esc'), findsNWidgets(4));
      final unset = inDialog(l.globalShortcutNone);
      expect(unset.hitTestable(), findsNothing);
      await tester.ensureVisible(unset);
      await tester.pumpAndSettle();
      expect(unset.hitTestable(), findsOneWidget);
      expect(inDialog(l.close).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(shortcutsButton.hitTestable(), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('shortcut dialog text contrasts in $brightness',
        (tester) async {
      final theme = ThemeData(brightness: brightness, useMaterial3: true);
      const l = Locale('es');
      final strings = lookupAppLocalizations(l);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 600);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        locale: l,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const KeyboardShortcutsDialog(settings: SettingsModel()),
      ));
      final dialog = find.byType(AlertDialog);
      final material = tester.widget<Material>(
          find.descendant(of: dialog, matching: find.byType(Material)).first);
      final background = material.color!;
      final context = tester.element(dialog);
      for (final label in [
        strings.desktopWindow,
        strings.chatSearch,
        'Ctrl + B',
        strings.close
      ]) {
        final element = tester.element(find.text(label));
        final text = element.widget as Text;
        final foreground =
            DefaultTextStyle.of(element).style.merge(text.style).color!;
        final fg =
            Color.alphaBlend(foreground, background).computeLuminance() + .05;
        final bg = background.computeLuminance() + .05;
        expect(fg > bg ? fg / bg : bg / fg, greaterThanOrEqualTo(4.5),
            reason: '$label on ${Theme.of(context).brightness}');
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('copies redacted diagnostics and shows clipboard feedback',
      (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    String? copied;
    var fail = false;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        if (fail) throw PlatformException(code: 'unavailable');
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        settingsProvider.overrideWith((_) => _TestSettings(const SettingsModel(
              obsEnabled: true,
              obsHost: 'private-host.example:4455',
              obsPassword: 'private-password',
            ))),
        obsStateProvider.overrideWith((_) => Stream.value(
              const ObsState(error: 'private-host.example private-password'),
            )),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(builder: (context, ref, child) {
          ref.watch(obsStateProvider);
          return const Scaffold(body: AboutHelpCard());
        }),
      ),
    ));
    await tester.pumpAndSettle();
    final copy =
        find.widgetWithText(OutlinedButton, 'Copy diagnostics for support');
    await tester.tap(copy);
    await tester.pumpAndSettle();
    expect(copied, startsWith('Airstream diagnostics\n'));
    expect(copied, contains('obs: ERROR'));
    expect(copied, isNot(contains('private-host')));
    expect(copied, isNot(contains('private-password')));
    expect(find.text('Report copied'), findsOneWidget);

    fail = true;
    await tester.tap(copy);
    await tester.pumpAndSettle();
    expect(find.text('Could not copy to the clipboard. Try again.'),
        findsOneWidget);
  });
}
