import 'package:airstream/application/app_controller.dart';
import 'package:airstream/application/app_providers.dart';
import 'package:airstream/application/chat_coordinator.dart';
import 'package:airstream/application/overlay_coordinator.dart';
import 'package:airstream/main.dart';
import 'package:airstream/models/chat_session_state.dart';
import 'package:airstream/services/kick_service.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'application/coordinator_fakes.dart';

Finder field(String hint) => find.widgetWithText(TextField, hint);
Finder action(String platform) => find.byKey(Key('channel-action-$platform'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the target understood from each pasted URL',
      (tester) async {
    await pumpChannels(tester);
    expect(find.text('Paste a channel name or link.'), findsOneWidget);
    for (final (hint, url, preview) in [
      ('channel_name', 'https://twitch.tv/creator', 'Twitch: creator'),
      ('channel_identifier', 'kick.com/creator-one', 'Kick: creator-one'),
      for (final (url, value) in [
        ('youtube.com/@creator', '@creator'),
        ('/channel/UCabcdefghijklmnopqrstuv', 'UCabcdefghijklmnopqrstuv'),
        ('/watch?v=dQw4w9WgXcQ', 'dQw4w9WgXcQ'),
        ('https://youtu.be/dQw4w9WgXcQ?t=2', 'dQw4w9WgXcQ'),
      ])
        ('@handle, channel ID, or video ID', url, 'YouTube: $value'),
    ]) {
      await tester.enterText(field(hint), url);
      await tester.pump();
      expect(find.text(preview), findsOneWidget);
    }
  });

  testWidgets('rejects the wrong platform inline before Start', (tester) async {
    final (_, twitch, _) = await pumpChannels(tester);
    await tester.enterText(field('channel_name'), 'https://kick.com/creator');
    await tester.pump();
    expect(
        find.text('Use a Twitch channel name or a link to its channel page.'),
        findsOneWidget);
    expect(tester.widget<OutlinedButton>(action('twitch')).onPressed, isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 400));
    expect(twitch.connectCount, 0);
  });

  testWidgets('shows channel save failures inline and allows retry',
      (tester) async {
    await pumpChannels(tester, failFirstSave: true);
    await tester.enterText(field('channel_name'), 'creator');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    final error = find.text('Could not save changes to disk. Try again.');
    expect(error.hitTestable(), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Retry'));
    await tester.pumpAndSettle();
    expect(error, findsNothing);
  });

  testWidgets(
      'Enter starts only Twitch, fast clicks start Kick once, Stop isolates Kick',
      (tester) async {
    final (youtube, twitch, kick) = await pumpChannels(tester,
        settings: const SettingsModel(
            overlayEnabled: false, youtubeHandle: '@creator'));
    await tester.enterText(field('channel_name'), 'twitch.tv/streamer');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(twitch.lastChannel, 'streamer');
    expect(twitch.connectCount, 1);
    expect(youtube.connectCount, 0);
    expect(find.text('Twitch: connecting…'), findsOneWidget);

    await tester.enterText(
        field('channel_identifier'), 'https://kick.com/creator');
    await tester.pump();
    await tester.tap(action('kick'));
    await tester.tap(action('kick'));
    await tester.pumpAndSettle();
    expect(kick.lastChannel, 'creator');
    expect(kick.connectCount, 1);
    final disconnects = kick.disconnectCount;
    await tester.tap(action('kick'));
    await tester.pumpAndSettle();
    expect(kick.disconnectCount, disconnects + 1);
    expect(twitch.connectCount, 1);
    expect(find.text('Stop Twitch'), findsOneWidget);

    await tester.enterText(field('channel_name'), 'renamed_creator');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(twitch.lastChannel, 'renamed_creator');
    expect(twitch.connectCount, 2);
  });

  testWidgets('clears the error on restart and distinguishes waiting for live',
      (tester) async {
    final (youtube, _, _) = await pumpChannels(tester);
    await tester.enterText(
        field('@handle, channel ID, or video ID'), '@creator');
    await tester.pump();
    await tester.tap(action('youtube'));
    await tester.pumpAndSettle();
    youtube.statusController.add((ServiceStatus.error, 'HTTP 404'));
    await tester.pumpAndSettle();
    final error = find.textContaining('Could not connect to YouTube.');
    expect(error, findsOneWidget);
    expect(find.text('Retry YouTube'), findsOneWidget);
    await tester.tap(action('youtube'));
    await tester.tap(action('youtube'));
    await tester.pumpAndSettle();
    expect(youtube.connectCount, 2);
    expect(error, findsNothing);
    expect(find.text('YouTube: connecting…'), findsOneWidget);
    youtube.statusController
        .add((ServiceStatus.connecting, youtubeWaitingForLiveStatus));
    await tester.pumpAndSettle();
    expect(find.textContaining('30 seconds'), findsOneWidget);
    expect(find.text('Retry YouTube'), findsOneWidget);
  });

  testWidgets('Spanish at 360×600 keeps Start reachable by keyboard',
      (tester) async {
    final (_, twitch, _) = await pumpChannels(tester,
        settings: const SettingsModel(
          appLanguageCode: 'es',
          overlayEnabled: false,
        ));
    final input = field('nombre_del_canal');
    await tester.ensureVisible(input);
    await tester.enterText(input, 'https://twitch.tv/streamer');
    await tester.pumpAndSettle();
    final textField = tester.widget<TextField>(input);
    expect(textField.focusNode!.hasPrimaryFocus, isTrue);
    expect(
        (textField.decoration!.focusedBorder! as OutlineInputBorder)
            .borderSide
            .width,
        2);
    expect(find.text('Twitch: streamer').hitTestable(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab); // Clear.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Cancelar'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(textField.controller!.text, contains('streamer'));
    textField.focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab); // Clear.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab); // Include in chat.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab); // Start Twitch.
    await tester.pumpAndSettle();
    expect(find.text('Iniciar Twitch').hitTestable(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(twitch.connectCount, 1);
    expect(find.text('Detener Twitch').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<(FakeYouTubeChatClient, FakeChannelChatClient, FakeChannelChatClient)>
    pumpChannels(
  WidgetTester tester, {
  SettingsModel settings = const SettingsModel(overlayEnabled: false),
  bool failFirstSave = false,
}) async {
  final narrow = settings.appLanguageCode == 'es';
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize =
      narrow ? const Size(360, 600) : const Size(1200, 900);
  addTearDown(tester.view.reset);
  final youtube = FakeYouTubeChatClient();
  final twitch = FakeChannelChatClient();
  final kick = FakeChannelChatClient();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      settingsProvider
          .overrideWith((_) => _ChannelSettings(settings, failFirstSave)),
      appControllerProvider.overrideWith((ref) {
        final app = AppController(
          chatCoordinator: ChatCoordinator(
              youtube: youtube,
              twitch: twitch,
              kick: kick,
              youtubeHorizontal: FakeYouTubeChatClient(),
              youtubeVertical: FakeYouTubeChatClient()),
          overlayCoordinator: OverlayCoordinator(overlay: FakeOverlayClient()),
        );
        void apply() => app.applySettings(ref.read(settingsProvider),
            connectChats: ref.read(chatConnectionProvider));
        ref.listen(settingsProvider, (_, __) => apply());
        ref.listen(chatConnectionProvider, (_, __) => apply());
        apply();
        ref.onDispose(app.dispose);
        return app;
      }),
    ],
    child: const AirstreamApp(),
  ));
  await tester.pumpAndSettle();
  if (narrow) {
    await tester.tap(find.byTooltip('Mostrar menú lateral (Ctrl+B)'));
    await tester.pumpAndSettle();
  }
  return (youtube, twitch, kick);
}

class _ChannelSettings extends SettingsNotifier {
  _ChannelSettings(SettingsModel settings, this.failNextSave)
      : super(systemLanguageCode: () => settings.appLanguageCode) {
    state = settings;
  }

  bool failNextSave;

  @override
  Future<void> update(SettingsModel settings) async {
    state = settings;
    if (failNextSave) {
      failNextSave = false;
      throw StateError('disk full');
    }
  }
}
