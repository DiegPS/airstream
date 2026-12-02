import 'dart:async';

import 'package:airstream/application/app_controller.dart';
import 'package:airstream/application/app_providers.dart';
import 'package:airstream/application/overlay_coordinator.dart';
import 'package:airstream/application/session_summary.dart';
import 'package:airstream/l10n/app_localization_delegates.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/main.dart';
import 'package:airstream/models/chat_message.dart';
import 'package:airstream/services/overlay_server.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/widgets/diagnostics_card.dart';
import 'package:airstream/ui/widgets/global_shortcuts_card.dart';
import 'package:airstream/ui/widgets/recent_alerts_card.dart';
import 'package:airstream/ui/widgets/session_summary_dialog.dart';
import 'package:airstream/ui/widgets/settings_profiles_card.dart';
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
    expect(find.text('¿Sobrescribir el perfil guardado?'), findsOneWidget);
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
    await tester.tap(find.byTooltip('Vaciar alertas en espera'));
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
