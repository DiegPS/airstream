import 'dart:async';
import 'dart:io';

import 'package:airstream/application/app_controller.dart';
import 'package:airstream/application/app_providers.dart';
import 'package:airstream/application/chat_coordinator.dart';
import 'package:airstream/application/overlay_coordinator.dart';
import 'package:airstream/application/session_summary.dart';
import 'package:airstream/l10n/app_localization_delegates.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/main.dart';
import 'package:airstream/models/chat_message.dart';
import 'package:airstream/models/chat_session_state.dart';
import 'package:airstream/services/media_library.dart';
import 'package:airstream/services/overlay_server.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/settings/settings_profiles.dart';
import 'package:airstream/settings/settings_repository.dart';
import 'package:airstream/ui/widgets/diagnostics_card.dart';
import 'package:airstream/ui/widgets/global_shortcuts_card.dart';
import 'package:airstream/ui/widgets/recent_alerts_card.dart';
import 'package:airstream/ui/widgets/session_summary_dialog.dart';
import 'package:airstream/ui/widgets/settings_profiles_card.dart';
import 'package:airstream/ui/widgets/sidebar_tab_bar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'application/coordinator_fakes.dart';

const _es = Locale('es');

Widget _host(Widget child) => MaterialApp(
      locale: _es,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  void narrow(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('sidebar exposes distinct connection states at 360 px',
      (tester) async {
    narrow(tester);
    final settings = SettingsNotifier(systemLanguageCode: () => 'es');
    await settings.ready;
    final phase = StateProvider((_) => ChatSessionPhase.idle);
    final container = ProviderContainer(overrides: [
      settingsProvider.overrideWith((_) => settings),
      chatSessionPhaseProvider.overrideWith((ref) => ref.watch(phase)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const AirstreamApp(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mostrar menú lateral (Ctrl+B)'));
    await tester.pumpAndSettle();

    final bar = find.byType(SidebarTabBar);
    final idleSize = tester.getSize(bar);
    expect(idleSize.width, lessThanOrEqualTo(360));
    for (final (state, icon, description) in [
      (
        ChatSessionPhase.connecting,
        Icons.schedule_rounded,
        'Conectando al chat…'
      ),
      (
        ChatSessionPhase.partiallyConnected,
        Icons.warning_amber_rounded,
        'Conexión parcial',
      ),
      (ChatSessionPhase.connected, Icons.check_rounded, 'Conexión activa'),
      (ChatSessionPhase.failed, Icons.close_rounded, 'Error de conexión'),
    ]) {
      container.read(phase.notifier).state = state;
      await tester.pumpAndSettle();
      final label = 'Conexiones · $description';
      final tab = find.byTooltip(label);
      final badge = find.descendant(of: tab, matching: find.byIcon(icon));
      expect(badge, findsOneWidget);
      expect(tester.getRect(tab).contains(tester.getCenter(badge)), isTrue);
      expect(find.bySemanticsLabel(label), findsOneWidget);
      expect(tester.getSize(bar), idleSize);
      expect(tester.takeException(), isNull);
    }
  }, semanticsEnabled: true);

  testWidgets('empty channel fields explain their disabled switches at 360 px',
      (tester) async {
    narrow(tester);
    final settings = SettingsNotifier(systemLanguageCode: () => 'es');
    await settings.ready;
    await tester.pumpWidget(ProviderScope(
      overrides: [settingsProvider.overrideWith((_) => settings)],
      child: const AirstreamApp(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mostrar menú lateral (Ctrl+B)'));
    await tester.pumpAndSettle();

    final help = find.text('Escribe un canal para empezar.');
    final start = find.byKey(const Key('channels-chat-action'));
    Finder toggle(String platform) => find.descendant(
          of: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && widget.properties.label == platform,
          ),
          matching: find.byType(Switch),
        );

    await tester.ensureVisible(start);
    expect(help, findsOneWidget);
    expect(tester.widget<ElevatedButton>(start).onPressed, isNull);
    for (final platform in ['YouTube', 'Twitch', 'Kick']) {
      expect(tester.widget<Switch>(toggle(platform)).onChanged, isNull);
    }
    final twitch = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText == 'nombre_del_canal',
    );
    await tester.ensureVisible(twitch);
    await tester.enterText(twitch, '   ');
    await tester.pump();
    expect(tester.widget<Switch>(toggle('Twitch')).onChanged, isNull);
    expect(help, findsOneWidget);

    await tester.enterText(twitch, 'canal');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(settings.state.twitchChannel, 'canal');
    expect(tester.widget<Switch>(toggle('Twitch')).onChanged, isNotNull);
    expect(tester.widget<Switch>(toggle('Twitch')).value, isTrue);
    expect(help, findsNothing);
    expect(tester.widget<ElevatedButton>(start).onPressed, isNotNull);
    final container =
        ProviderScope.containerOf(tester.element(find.byType(AirstreamApp)));
    expect(container.read(chatConnectionProvider), isFalse);
    await tester.pump(const Duration(seconds: 11));
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile submit works and overwrite and delete can be cancelled',
      (tester) async {
    narrow(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: _host(const SettingsProfilesCard()),
    ));
    await tester.pumpAndSettle();
    const name = 'Partidas con nombres muy largos para cada perfil';
    final field = find.byKey(const Key('profile-name'));
    Future<void> submit() async {
      await tester.enterText(field, name);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    await submit();
    expect(container.read(settingsProvider).profiles.keys, [name]);
    await submit();
    expect(find.text('¿Reemplazar el perfil guardado?'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-delete-$name')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).profiles.keys, [name]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('JSON import reviews before writes and keeps an opted-in profile',
      (tester) async {
    narrow(tester);
    final folder = Directory.systemTemp.createTempSync('settings-import-');
    final file = File('${folder.path}/settings.json');
    const channel = MethodChannel('plugins.flutter.io/file_selector');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => [file.path]);
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      file.deleteSync();
      folder.deleteSync();
    });
    final settings = SettingsNotifier(systemLanguageCode: () => 'es');
    await settings.ready;
    await settings.updateLatest((s) => s.copyWith(fontSize: 26, profiles: {
          for (var i = 0; i < SettingsProfiles.maxProfiles; i++)
            'Perfil $i': {'fontSize': 24},
        }));
    expect(settings.state.profiles, hasLength(SettingsProfiles.maxProfiles));
    final repository = SharedPreferencesSettingsRepository();
    final original = await repository.read();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        settingsProvider.overrideWith((_) => settings),
        mediaLibraryProvider
            .overrideWith((_) async => MediaLibrary(folder, () => {})),
      ],
      child: _host(const SettingsBackupCard()),
    ));
    await tester.pumpAndSettle();
    final l = lookupAppLocalizations(_es);
    final review = find.byKey(const Key('settings-import-review'));
    final keep = find.byKey(const Key('settings-import-save-profile'));
    final replace = find.byKey(const Key('settings-import-confirm'));

    Future<void> pick(String contents, Finder outcome) async {
      file.writeAsStringSync(contents);
      await tester.tap(find.byKey(const Key('settings-import')));
      for (var i = 0; i < 50 && outcome.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)));
      }
      await tester.pump(const Duration(milliseconds: 250));
      expect(outcome, findsOneWidget);
    }

    await pick('invalid JSON', find.text(l.settingsImportFailed));
    expect(review, findsNothing);
    const backup = '{"schemaVersion":1,"settings":{'
        '"fontSize":18,"twitchChannel":"incoming",'
        '"profiles":{"Antes de importar":{"fontSize":20}}}}';
    await pick(backup, review);
    expect(
        find.text(
            'Campos de ajustes: 2\nPerfiles: 1\nCanales: Incluidos\nOBS: No incluido'),
        findsOneWidget);
    expect(replace.hitTestable(), findsOneWidget);
    await tester.ensureVisible(keep);
    await tester.tap(keep);
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(keep).value, isTrue);
    expect(await repository.read(), original);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(review, findsNothing);
    expect(await repository.read(), original);

    await pick(backup, review);
    await tester.tap(find.text(l.cancel));
    await tester.pumpAndSettle();
    expect(await repository.read(), original);

    await pick(backup, review);
    await tester.ensureVisible(keep);
    await tester.tap(keep);
    await tester.pump();
    await tester.tap(replace);
    await tester.pumpAndSettle();
    expect(find.text(l.settingsImported), findsOneWidget);
    expect(settings.state.fontSize, 18);
    expect(settings.state.twitchChannel, 'incoming');
    expect(settings.state.profiles['Antes de importar']?['fontSize'], 20);
    expect(settings.state.profiles['Antes de importar (2)']?['fontSize'], 26);
    expect(settings.state.profiles, hasLength(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shortcut capture shows listening and Esc preserves the value',
      (tester) async {
    narrow(tester);
    await tester
        .pumpWidget(ProviderScope(child: _host(const GlobalShortcutsCard())));
    await tester.pumpAndSettle();
    final record = find.byKey(const Key('shortcut-record-toggleTts'));
    expect(find.descendant(of: record, matching: find.text('Sin asignar')),
        findsOneWidget);
    await tester.tap(record);
    await tester.pump();
    expect(find.text('Esperando teclas. Pulsa Esc para cancelar.'),
        findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.descendant(of: record, matching: find.text('Sin asignar')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shortcut recording receives Ctrl+B without closing the drawer',
      (tester) async {
    narrow(tester);
    final settings = SettingsNotifier(systemLanguageCode: () => 'es');
    await settings.ready;
    await settings.updateLatest((s) => s.copyWith(overlayEnabled: false));
    await tester.pumpWidget(ProviderScope(
      overrides: [settingsProvider.overrideWith((_) => settings)],
      child: const AirstreamApp(),
    ));
    await tester.pumpAndSettle();
    final l = lookupAppLocalizations(_es);
    await tester.tap(find.byTooltip(l.showSidebarTooltip));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l.systemTab));
    await tester.pumpAndSettle();
    final record = find.byKey(const Key('shortcut-record-toggleTts'));
    await tester.ensureVisible(record);
    await tester.tap(record);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(settings.state.shortcutToggleTts, isNotEmpty);
    expect(record.hitTestable(), findsOneWidget);
    expect(find.byType(Drawer), findsOneWidget);
  });

  testWidgets('Tab leaves shortcut recording without a validation error',
      (tester) async {
    narrow(tester);
    await tester
        .pumpWidget(ProviderScope(child: _host(const GlobalShortcutsCard())));
    await tester.pumpAndSettle();
    final l = lookupAppLocalizations(_es);
    await tester.tap(find.byKey(const Key('shortcut-record-silenceTts')));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(find.text(l.shortcutRecording), findsNothing);
    expect(find.text(l.globalShortcutNeedsModifier), findsNothing);
  });

  testWidgets('a Start write cannot restart chat after Connections is disposed',
      (tester) async {
    narrow(tester);
    final settings = _PendingWriteSettings();
    await settings.ready;
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith((_) => settings),
        appControllerProvider.overrideWith((ref) {
          final app = AppController(
            chatCoordinator: ChatCoordinator(
              youtube: FakeYouTubeChatClient(),
              youtubeHorizontal: FakeYouTubeChatClient(),
              youtubeVertical: FakeYouTubeChatClient(),
              twitch: FakeChannelChatClient(),
              kick: FakeChannelChatClient(),
            ),
            overlayCoordinator:
                OverlayCoordinator(overlay: FakeOverlayClient()),
          );
          ref.onDispose(app.dispose);
          return app;
        }),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const AirstreamApp(),
    ));
    await tester.pumpAndSettle();
    final l = lookupAppLocalizations(_es);
    await tester.tap(find.byTooltip(l.showSidebarTooltip));
    await tester.pumpAndSettle();
    final start = find.ancestor(
      of: find.text(l.startChat),
      matching: find.byWidgetPredicate((widget) => widget is ElevatedButton),
    );
    await tester.ensureVisible(start);
    final twitch = find.widgetWithText(TextField, 'canal');
    await tester.ensureVisible(twitch);
    await tester.enterText(twitch, 'nuevo');
    // Invoke Start before the focus-loss save runs.
    final write = settings.pending = Completer<void>();
    tester.widget<ElevatedButton>(start).onPressed!();
    expect(settings.state.twitchChannel, 'nuevo');
    expect(container.read(chatConnectionProvider), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    container.read(chatConnectionProvider.notifier).state = false;
    write.complete();
    await tester.pump();
    expect(container.read(chatConnectionProvider), isFalse);
    expect(tester.takeException(), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a clipboard failure is visible in diagnostics', (tester) async {
    narrow(tester);
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        throw PlatformException(code: 'unavailable');
      }
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester
        .pumpWidget(ProviderScope(child: _host(const DiagnosticsCard())));
    await tester.pumpAndSettle();
    final copy = find.byKey(const Key('diagnostics-copy'));
    await tester.ensureVisible(copy);
    await tester.tap(copy);
    await tester.pumpAndSettle();
    expect(find.text('No se pudo copiar al portapapeles. Inténtalo de nuevo.'),
        findsOneWidget);
  });

  testWidgets('clearing waiting alerts requires confirmation', (tester) async {
    narrow(tester);
    final overlay = FakeOverlayClient();
    final app =
        AppController(overlayCoordinator: OverlayCoordinator(overlay: overlay));
    addTearDown(() => unawaited(app.dispose()));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appControllerProvider.overrideWithValue(app),
        alertQueueStatusProvider.overrideWith((ref) =>
            Stream.value((paused: false, pending: 2, active: true, pages: 1))),
      ],
      child: _host(const RecentAlertsCard()),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Vaciar alertas pendientes'));
    await tester.pumpAndSettle();
    expect(overlay.alertQueueOperations, isEmpty);
    await tester.tap(find.text('Limpiar'));
    await tester.pumpAndSettle();
    expect(overlay.alertQueueOperations, [AlertQueueOperation.clear]);
    expect(overlay.clearRecentCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'a tall summary scrolls and shows export failure inside the modal',
      (tester) async {
    narrow(tester);
    final now = DateTime(2026, 12, 2, 12);
    await tester.pumpWidget(_host(Builder(
      builder: (context) => TextButton(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => SessionSummaryDialog(
            summary: SessionSummary(
              startedAt: now,
              endedAt: now.add(const Duration(hours: 1, minutes: 5)),
              messagesByPlatform: const {Platform.twitch: 12345},
              topChatters: [
                for (var i = 0; i < 30; i++)
                  SessionChatter(Platform.twitch, 'Viewer $i', 12345),
              ],
            ),
            chat: [
              ChatMessage(
                platform: Platform.twitch,
                id: '1',
                author: const ChatAuthor(name: 'Ana', channelId: 'ana'),
                timestamp: now,
                items: const [MessageItem.text('Hola')],
              ),
            ],
            listSeparator: () async => ',',
            saveCsv: (_, __) async => throw StateError('Write failed'),
          ),
        ),
        child: const Text('Open'),
      ),
    )));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('session-export-chat')));
    await tester.pumpAndSettle();
    expect(find.textContaining('No se pudo guardar el archivo CSV'),
        findsOneWidget);
    expect(find.text('1 h 5 min'), findsOneWidget);
    expect(find.text('12.345'), findsNWidgets(2));
    final scroll = find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(Scrollable));
    expect(tester.state<ScrollableState>(scroll).position.maxScrollExtent,
        greaterThan(0));
    expect(tester.takeException(), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('settings search arrows select and Enter jumps to the result',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: AirstreamApp()));
    await tester.pumpAndSettle();
    final search = find.descendant(
      of: find.byKey(const Key('settings-search')),
      matching: find.byType(TextField),
    );
    await tester.enterText(search, 'shortcuts');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    final result =
        find.byKey(const Key('settings-search-result-globalShortcuts'));
    expect(tester.widget<ListTile>(result).selected, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(result, findsNothing);
    expect(find.byKey(const Key('global-shortcuts-card')).hitTestable(),
        findsOneWidget);
  });

  testWidgets(
      'overlay search explains unavailable controls before and after opening',
      (tester) async {
    narrow(tester);
    final settings = SettingsNotifier(systemLanguageCode: () => 'es');
    await settings.ready;
    await settings.update(settings.state.copyWith(overlayEnabled: false));
    await tester.pumpWidget(ProviderScope(
      overrides: [settingsProvider.overrideWith((_) => settings)],
      child: const AirstreamApp(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mostrar menú lateral (Ctrl+B)'));
    await tester.pumpAndSettle();
    final search = find.descendant(
      of: find.byKey(const Key('settings-search')),
      matching: find.byType(TextField),
    );
    await tester.enterText(search, 'Transformación 3D');
    await tester.pumpAndSettle();
    final result = find.byKey(const Key('settings-search-result-transform'));
    const notice =
        'Activa el servidor de superposición para usar estos controles.';
    expect(find.descendant(of: result, matching: find.text(notice)),
        findsOneWidget);
    await tester.tap(result);
    await tester.pumpAndSettle();
    expect(
        find.text('Servidor de superposición').hitTestable(), findsOneWidget);
    expect(find.text(notice).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _PendingWriteSettings extends SettingsNotifier {
  _PendingWriteSettings() : super(systemLanguageCode: () => 'es') {
    state = const SettingsModel(
        appLanguageCode: 'es', overlayEnabled: false, twitchChannel: 'canal');
  }

  Completer<void>? pending;

  @override
  Future<void> update(SettingsModel settings) async {
    state = settings;
    await pending?.future;
  }
}
