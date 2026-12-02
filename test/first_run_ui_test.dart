import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:airstream/application/app_controller.dart';
import 'package:airstream/application/app_providers.dart';
import 'package:airstream/l10n/app_localization_delegates.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/main.dart';
import 'package:airstream/models/chat_session_state.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';
import 'package:airstream/ui/widgets/styled_slider_row.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Spanish first run opens Connections and Esc restores its opener',
      (tester) async {
    await _pumpApp(tester);

    bool focused(Finder finder) =>
        tester
            .getSemantics(finder)
            .getSemanticsData()
            .flagsCollection
            .isFocused ==
        Tristate.isTrue;

    final action = find.byKey(const Key('configure-channels-button'));
    final menu = find.bySemanticsLabel(RegExp('Mostrar menú lateral'));
    expect(menu, findsOneWidget);
    expect(find.textContaining('OBS y las superposiciones después'),
        findsOneWidget);
    expect(action.hitTestable(), findsOneWidget);
    final button = tester.widget<ElevatedButton>(action);
    button.focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('Conexiones'), findsWidgets);
    expect(
        tester
            .widgetList<EditableText>(find.byType(EditableText))
            .any((field) => field.focusNode.hasPrimaryFocus),
        isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
    expect(button.focusNode!.hasPrimaryFocus, isTrue);

    await tester.tap(find.byTooltip('Mostrar menú lateral (Ctrl+B)'));
    await tester.pumpAndSettle();
    final search = find.descendant(
        of: find.byKey(const Key('settings-search')),
        matching: find.byType(TextField));
    expect(tester.widget<TextField>(search).focusNode!.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(find.byTooltip('Cerrar ajustes')), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(find.byTooltip('Conexiones')), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(focused(menu), isTrue);
    final l = AppLocalizations.of(tester.element(action))!;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
        focused(find.bySemanticsLabel(l.alwaysOnTopInactiveTooltip)), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('configured and connected chat waits for its first message',
      (tester) async {
    await _pumpApp(tester, twitchChannel: 'streamer', overrides: [
      chatSessionPhaseProvider.overrideWith((_) => ChatSessionPhase.connected),
    ]);
    expect(find.text('Chat conectado. Esperando el primer mensaje.'),
        findsOneWidget);
    expect(find.byKey(const Key('configure-channels-button')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('window query and Silence TTS failures show localized notices',
      (tester) async {
    final app = _FailingSilenceController();
    addTearDown(() => unawaited(app.dispose()));
    await _pumpApp(tester, failWindowQuery: true, overrides: [
      appControllerProvider.overrideWithValue(app),
      ttsBusyProvider.overrideWith((_) => Stream.value(true)),
    ]);
    expect(find.text('No se pudo comprobar si la ventana está maximizada.'),
        findsOneWidget);
    await tester.tap(find.byKey(const Key('silence-tts-button')));
    await tester.pumpAndSettle();
    expect(
        find.text('No se pudo silenciar el lector de voz. Inténtalo de nuevo.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('copy failure is visible and a long slider label fits',
      (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        throw PlatformException(code: 'clipboard-busy');
      }
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final label = 'Duración de la animación de los mensajes destacados ' * 3;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SizedBox(
          width: 260,
          child: Column(children: [
            const PageUrlRow(url: 'http://localhost:8080'),
            StyledSliderRow(
                label: label, value: 2, min: 0, max: 10, onChanged: (_) {}),
          ]),
        ),
      ),
    ));
    expect(
        tester.widget<Text>(find.text(label)).overflow, TextOverflow.ellipsis);
    expect(find.byTooltip(label), findsOneWidget);
    await tester.tap(find.byTooltip('Copy URL'));
    await tester.pumpAndSettle();
    expect(
        find.text(AppLocalizations.of(tester.element(find.byType(PageUrlRow)))!
            .liveCopyFailed),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
  bool failWindowQuery = false,
  String twitchChannel = '',
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 600);
  addTearDown(tester.view.reset);
  const channel = MethodChannel('window_manager');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    if (failWindowQuery && call.method == 'isMaximized') {
      throw PlatformException(code: 'unavailable');
    }
    return false;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      settingsProvider.overrideWith((_) => _FirstRunSettings(twitchChannel)),
      ...overrides,
    ],
    child: const AirstreamApp(),
  ));
  await tester.pumpAndSettle();
}

class _FailingSilenceController extends AppController {
  @override
  Future<void> silenceTts() async => throw StateError('audio unavailable');
}

class _FirstRunSettings extends SettingsNotifier {
  _FirstRunSettings(String twitchChannel)
      : super(systemLanguageCode: () => '') {
    state = SettingsModel(
      appLanguageCode: 'es',
      overlayEnabled: false,
      twitchChannel: twitchChannel,
    );
  }
}
