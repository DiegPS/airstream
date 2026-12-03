import 'dart:async';

import 'package:airstream/application/app_controller.dart';
import 'package:airstream/application/app_providers.dart';
import 'package:airstream/application/audio_coordinator.dart';
import 'package:airstream/application/chat_coordinator.dart';
import 'package:airstream/application/overlay_coordinator.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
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

ProviderContainer appContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(AirstreamApp)));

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

  testWidgets('can stop the last platform while its start is saving',
      (tester) async {
    final save = Completer<void>();
    final (_, twitch, _) = await pumpChannels(tester,
        settings: const SettingsModel(
          overlayEnabled: false,
          twitchChannel: 'streamer',
          twitchEnabled: false,
        ),
        holdFirstSave: save);
    final container = appContainer(tester);
    await tester.tap(action('twitch'));
    await tester.pumpAndSettle();
    expect(find.text('Stop Twitch'), findsOneWidget);
    expect(twitch.connectCount, 1);
    await tester.tap(action('twitch'));
    await tester.pumpAndSettle();
    expect(container.read(chatConnectionProvider), isFalse);
    expect(container.read(settingsProvider).twitchEnabled, isFalse);
    save.complete();
    await tester.pumpAndSettle();
    expect(container.read(chatConnectionProvider), isFalse);
    expect(twitch.connectCount, 1);
  });

  testWidgets('a pending idle debounce cannot retarget the chat after Start',
      (tester) async {
    final save = Completer<void>();
    final (_, twitch, _) = await pumpChannels(tester,
        settings: const SettingsModel(
          overlayEnabled: false,
          twitchEnabled: false,
        ),
        holdFirstSave: save);
    await tester.enterText(field('channel_name'), 'streamer');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.enterText(field('channel_name'), 'other_creator');
    await tester.pump(const Duration(milliseconds: 400));
    save.complete();
    await tester.pumpAndSettle();
    expect(twitch.lastChannel, 'streamer');
    expect(twitch.connectCount, 1);
    expect(tester.widget<TextField>(field('channel_name')).controller!.text,
        'other_creator');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(twitch.lastChannel, 'other_creator');
    expect(twitch.connectCount, 2);
  });

  testWidgets('closing the drawer during Start preserves the action and retry',
      (tester) async {
    final save = Completer<void>();
    final (_, twitch, _) = await pumpChannels(tester,
        settings: const SettingsModel(
          overlayEnabled: false,
          appLanguageCode: 'es',
          twitchChannel: 'streamer',
          twitchEnabled: false,
        ),
        holdFirstSave: save);
    final l = AppLocalizations.of(tester.element(action('twitch')))!;
    await tester.ensureVisible(action('twitch'));
    await tester.tap(action('twitch'));
    await tester.pump();
    await tester.tap(find.byTooltip(l.closeSettings));
    await tester.pumpAndSettle();
    expect(action('twitch'), findsNothing);
    save.completeError(StateError('disk full'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(l.liveSaveFailed), findsOneWidget);
    await tester.tap(find.byTooltip(l.showSidebarTooltip));
    await tester.pumpAndSettle();
    expect(twitch.connectCount, 1);
    final retry = find.widgetWithText(OutlinedButton, l.retry);
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(retry, findsNothing);
  });

  testWidgets('an invalid draft yields to an external update after blur',
      (tester) async {
    await pumpChannels(tester,
        settings: const SettingsModel(
            overlayEnabled: false, twitchChannel: 'saved_creator'));
    final container = appContainer(tester);
    final input = field('channel_name');
    await tester.enterText(input, 'https://kick.com/wrong');
    await tester.pump(const Duration(milliseconds: 400));
    final settings = container.read(settingsProvider);
    expect(settings.twitchChannel, 'saved_creator');
    tester.widget<TextField>(input).focusNode!.unfocus();
    await tester.pump();
    await container
        .read(settingsProvider.notifier)
        .update(settings.copyWith(twitchChannel: 'restored_creator'));
    await tester.pumpAndSettle();
    expect(
        tester.widget<TextField>(input).controller!.text, 'restored_creator');
    expect(find.text('Twitch: restored_creator'), findsOneWidget);
  });

  testWidgets('invalid draft does not block global Start for saved channels',
      (tester) async {
    final (youtube, twitch, kick) = await pumpChannels(tester,
        settings: const SettingsModel(
          overlayEnabled: false,
          youtubeHandle: '@creator',
          twitchChannel: 'saved_creator',
          kickSlug: 'other_creator',
        ));
    await tester.enterText(field('channel_name'), 'https://kick.com/wrong');
    await tester.pump();
    final start = find.widgetWithText(ElevatedButton, 'Start chat');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(twitch.lastChannel, 'saved_creator');
    expect(twitch.connectCount, 1);
    expect(kick.connectCount, 1);
    expect(youtube.connectCount, 1);
  });

  testWidgets(
      'a dual URL cannot duplicate the saved URL behind an invalid draft',
      (tester) async {
    const horizontal = 'https://youtu.be/dQw4w9WgXcQ';
    const vertical = 'https://youtu.be/abcdefghijk';
    await pumpChannels(tester,
        settings: const SettingsModel(
          overlayEnabled: false,
          youtubeDualStreamEnabled: true,
          youtubeHorizontalUrl: horizontal,
          youtubeVerticalUrl: vertical,
        ));
    final streams = field('https://youtube.com/watch?v=...');
    await tester.ensureVisible(streams.last);
    await tester.enterText(streams.last, 'bad link');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(streams.first);
    await tester.enterText(streams.first, vertical);
    await tester.pump(const Duration(milliseconds: 400));
    final settings = appContainer(tester).read(settingsProvider);
    expect(settings.youtubeHorizontalUrl, horizontal);
    expect(settings.youtubeVerticalUrl, vertical);
  });

  testWidgets('an identical retry error cannot leave Twitch connecting',
      (tester) async {
    final (_, twitch, _) = await pumpChannels(tester,
        settings: const SettingsModel(
          overlayEnabled: false,
          connectChatOnLaunch: true,
          twitchChannel: 'streamer',
        ));
    const error = (ServiceStatus.error, 'HTTP 403');
    twitch.statusController.add(error);
    await tester.pumpAndSettle();
    await tester.tap(action('twitch'));
    await tester.pumpAndSettle();
    expect(twitch.connectCount, 2);
    twitch.statusController.add(error);
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Retry Twitch'), findsOneWidget);
    expect(find.text('Twitch: connecting…'), findsNothing);
  });

  testWidgets('isolated Start shows and saves the other switches turning off',
      (tester) async {
    await pumpChannels(tester,
        settings: const SettingsModel(
          overlayEnabled: false,
          youtubeHandle: '@creator',
          twitchChannel: 'streamer',
          kickSlug: 'other_creator',
        ));
    final hint = find.text(
        'Starting one platform while chat is stopped turns off the others.');
    Finder include(String platform) => find.descendant(
          of: find.byTooltip('Include $platform when starting chat'),
          matching: find.byType(Switch),
        );
    expect(tester.widget<Switch>(include('YouTube')).value, isTrue);
    expect(tester.widget<Switch>(include('Kick')).value, isTrue);
    expect(hint, findsOneWidget);
    await tester.tap(action('twitch'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(include('YouTube')).value, isFalse);
    expect(tester.widget<Switch>(include('Kick')).value, isFalse);
    final notifier = appContainer(tester).read(settingsProvider.notifier)
        as _ChannelSettings;
    expect(notifier.lastSaved!.youtubeEnabled, isFalse);
    expect(notifier.lastSaved!.kickEnabled, isFalse);
    expect(notifier.lastSaved!.twitchEnabled, isTrue);
  });

  testWidgets('launch starts every enabled saved channel', (tester) async {
    final (youtube, twitch, kick) = await pumpChannels(tester,
        settings: const SettingsModel(
          overlayEnabled: false,
          connectChatOnLaunch: true,
          youtubeHandle: '@creator',
          twitchChannel: 'streamer',
          kickSlug: 'other_creator',
          kickEnabled: false,
        ));
    expect(youtube.connectCount, 1);
    expect(twitch.connectCount, 1);
    expect(kick.connectCount, 0);
  });

  testWidgets('confirming Clear removes a freshly pasted channel link',
      (tester) async {
    await pumpChannels(tester,
        settings: const SettingsModel(
            overlayEnabled: false, twitchChannel: 'saved_creator'));
    final container = appContainer(tester);
    final input = field('channel_name');
    final l = AppLocalizations.of(tester.element(input))!;
    await tester.enterText(input, 'https://twitch.tv/creator');
    await tester.pump();
    final clear = find.descendant(of: input, matching: find.byType(IconButton));
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog, skipOffstage: false), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.text(l.remove)));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).twitchChannel, isEmpty);
    expect(tester.widget<TextField>(input).controller!.text, isEmpty);
  });

  testWidgets(
      'shared debounce still saves filters, overlay colors and wake word',
      (tester) async {
    await pumpChannels(tester,
        settings: const SettingsModel(
          blockedUsers: ['previous'],
          voiceCommandsEnabled: true,
          liveCaptionsEnabled: true,
          overlayEnabled: true,
          overlayChromaMode: true,
          overlayTextStroke: 1,
        ));
    final container = appContainer(tester);
    final notifier =
        container.read(settingsProvider.notifier) as _ChannelSettings;
    final l = AppLocalizations.of(tester.element(field('channel_name')))!;

    Future<void> verify<T>(
      String hint,
      String input,
      T Function(SettingsModel) read,
      T expected,
    ) async {
      final target = find.byWidgetPredicate((widget) =>
          widget is TextField && widget.decoration?.hintText == hint);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      final previous = read(container.read(settingsProvider));
      await tester.enterText(target, input);
      await tester.pump(const Duration(milliseconds: 299));
      expect(read(container.read(settingsProvider)), previous);
      await tester.pump(const Duration(milliseconds: 1));
      expect(read(notifier.lastSaved!), expected);
    }

    final invalid = field('channel_name');
    await tester.enterText(invalid, 'https://kick.com/wrong');
    await tester.pump();
    await verify(l.blockedUsersHint, 'Bot, bot\nSecond', (s) => s.blockedUsers,
        ['Bot', 'Second']);
    await verify(l.blockedWordsHint, 'spam; SPAM, bad phrase',
        (s) => s.blockedWords, ['spam', 'bad phrase']);
    final highlights = find.text(l.highlights);
    await tester.ensureVisible(highlights);
    await tester.tap(highlights);
    await tester.pumpAndSettle();
    await verify(l.highlightWordsHint, 'alert\nwatch now',
        (s) => s.highlightWords, ['alert', 'watch now']);
    expect(container.read(settingsProvider).twitchChannel, isEmpty);

    await tester.tap(find.byTooltip('${l.ttsAndVoice} · ${l.enabled}'));
    await tester.pumpAndSettle();
    await verify('airstream', '  hello chat  ', (s) => s.voiceCommandsWakeWord,
        'hello chat');

    await tester.tap(find.byTooltip(l.obsAndOverlay));
    await tester.pumpAndSettle();
    await verify('#00FF00', '12ab34', (s) => s.overlayChromaColor, '#12AB34');
    await verify(
        '#000000', 'ab3421', (s) => s.overlayTextStrokeColor, '#AB3421');
    await verify(
        '#1DE9B6', '123abc', (s) => s.overlaySuperChatBarColor, '#123ABC');
  });
}

Future<(FakeYouTubeChatClient, FakeChannelChatClient, FakeChannelChatClient)>
    pumpChannels(
  WidgetTester tester, {
  SettingsModel settings = const SettingsModel(overlayEnabled: false),
  bool failFirstSave = false,
  Completer<void>? holdFirstSave,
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
      settingsProvider.overrideWith(
          (_) => _ChannelSettings(settings, failFirstSave, holdFirstSave)),
      appControllerProvider.overrideWith((ref) {
        final app = AppController(
          audioCoordinator: AudioCoordinator(
              tts: FakeTtsClient(), captions: FakeCaptionsClient()),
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
  _ChannelSettings(SettingsModel settings, this.failNextSave, this.saveGate)
      : super(systemLanguageCode: () => settings.appLanguageCode) {
    state = settings;
  }

  bool failNextSave;
  Completer<void>? saveGate;
  SettingsModel? lastSaved;

  @override
  Future<void> update(SettingsModel settings) async {
    state = settings;
    final gate = saveGate;
    saveGate = null;
    if (gate != null) await gate.future;
    if (failNextSave) {
      failNextSave = false;
      throw StateError('disk full');
    }
    lastSaved = settings;
  }
}
