import 'dart:async';

import 'package:airstream/application/app_providers.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/main.dart';
import 'package:airstream/models/chat_message.dart';
import 'package:airstream/models/chat_provider_event.dart';
import 'package:airstream/models/chat_session_state.dart';
import 'package:airstream/models/youtube_live_metadata.dart';
import 'package:airstream/services/kick_service.dart' show ServiceStatus;
import 'package:airstream/services/obs_service.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/widgets/chat_bubble.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('three configured platforms fit inline at 600x400',
      (tester) async {
    await _pumpChat(
      tester,
      const SettingsModel(
        appLanguageCode: 'en',
        overlayEnabled: false,
        youtubeHandle: '@creator',
        twitchChannel: 'creator',
        kickSlug: 'creator',
      ),
      [],
      size: const Size(600, 400),
    );
    final start = find.byTooltip('Start');
    _expectPlatformStatusRow(tester, height: 38, action: start);

    var startedDragging = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      (call) async {
        if (call.method == 'startDragging') startedDragging = true;
        return false;
      },
    );
    final emptyCaption = Offset(
      (tester.getTopRight(find.text('KK')).dx + tester.getTopLeft(start).dx) /
          2,
      tester.getCenter(start).dy,
    );
    await tester.dragFrom(emptyCaption, const Offset(30, 0));
    await tester.pump(const Duration(milliseconds: 300));
    expect(startedDragging, isTrue);
  });

  for (final language in ['en', 'es']) {
    testWidgets('title bar fits all controls across widths in $language',
        (tester) async {
      await _pumpChat(
        tester,
        SettingsModel(
          appLanguageCode: language,
          overlayEnabled: false,
          youtubeHandle: '@creator',
          twitchChannel: 'creator',
          kickSlug: 'creator',
        ),
        [
          chatSessionPhaseProvider.overrideWith((_) => ChatSessionPhase.failed),
          ttsBusyProvider.overrideWith((_) => Stream.value(true)),
        ],
        size: const Size(360, 400),
      );

      final scaffold = find.byType(Scaffold).first;
      final context = tester.element(scaffold);
      final l = AppLocalizations.of(context)!;
      expect(Localizations.localeOf(context).languageCode, language);
      final retry = find.byTooltip(l.retry);
      final actions = [
        retry,
        find.byTooltip(l.stop),
        find.byKey(const Key('silence-tts-button')),
        find.byTooltip(l.close),
      ];
      _expectPlatformStatusRow(tester, height: 62, action: retry);

      for (final width in [360.0, 480.0, 600.0, 900.0, 1280.0]) {
        tester.view.physicalSize = Size(width, 400);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$width px');
        for (final action in actions) {
          expect(action.hitTestable(), findsOneWidget, reason: '$width px');
          final bounds = tester.getRect(action);
          expect(bounds.left, greaterThanOrEqualTo(0), reason: '$width px');
          expect(bounds.right, lessThanOrEqualTo(width), reason: '$width px');
        }
        if (width >= 900) {
          _expectPlatformStatusRow(tester, height: 38, action: retry);
        }
      }
    });
  }

  testWidgets('Spanish title bar keeps statuses and actions visible on resize',
      (tester) async {
    await _pumpChat(
        tester,
        const SettingsModel(
          appLanguageCode: 'es',
          overlayEnabled: false,
          youtubeHandle: '@creator',
          twitchChannel: 'creator',
          kickSlug: 'creator',
        ),
        [
          chatSessionPhaseProvider.overrideWith((_) => ChatSessionPhase.failed),
          connectionStatusProvider.overrideWith((_) => Stream.value(const {
                'youtube': (ServiceStatus.connected, null),
                'twitch': (ServiceStatus.connecting, null),
                'kick': (ServiceStatus.error, 'private error'),
              })),
          youtubeMetadataProvider.overrideWith((_) => Stream.value(
                const YoutubeLiveMetadataSummary(
                  primary:
                      YoutubeLiveMetadata(liveId: 'live', viewerCount: 1234),
                ),
              )),
          platformMetadataProvider.overrideWith((_) => Stream.value({
                Platform.kick: PlatformLiveMetadata(
                  platform: Platform.kick,
                  channel: 'creator',
                  isLive: true,
                  viewerCount: 987654321,
                  title: '',
                  updatedAt: DateTime.utc(2026, 5, 9),
                ),
              })),
          overlayUrlProvider.overrideWithValue('http://localhost:9456'),
          ttsBusyProvider.overrideWith((_) => Stream.value(true)),
        ]);

    for (final width in [360.0, 560.0, 740.0, 741.0, 800.0, 900.0, 1200.0]) {
      tester.view.physicalSize = Size(width, 600);
      await tester.pumpAndSettle();
      for (final label in ['YT', 'TW', 'KK', '1,2K', '988M']) {
        expect(find.text(label).hitTestable(), findsOneWidget,
            reason: '$label at $width px');
      }
      for (final action in [
        find.byTooltip('Reintentar'),
        find.byTooltip('Detener'),
        find.byKey(const Key('silence-tts-button')),
        find.byTooltip('Cerrar'),
      ]) {
        expect(action.hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull, reason: '$width px');
      if (width == 800) {
        _expectPlatformStatusRow(
          tester,
          height: 38,
          action: find.byTooltip('Reintentar'),
        );
        expect(find.text('AIRSTREAM'), findsNothing);
      }
      if (width == 1200) expect(find.text('AIRSTREAM'), findsOneWidget);
    }
  });

  testWidgets('wrapped OBS metrics stay outside the chat viewport',
      (tester) async {
    final obs = StreamController<ObsState>();
    addTearDown(obs.close);
    await _pumpChat(
        tester,
        const SettingsModel(
          appLanguageCode: 'es',
          overlayEnabled: false,
          obsEnabled: true,
          obsShowRecordingSize: true,
        ),
        [
          chatProvider.overrideWith((_) => Stream.value([_message(0)])),
          obsStateProvider.overrideWith((_) => obs.stream),
        ]);
    obs.add(ObsState(
      connected: true,
      outputActive: true,
      recordingActive: true,
      recordingPaused: true,
      currentScene: 'Escena principal ' * 15,
      droppedFrames: 1234567,
      dropPercentage: 25.6,
      dropTrend: ObsDropTrend.rising,
      bitrateKbps: 12345,
      fps: 60,
      recordingDurationMs: 4321000,
      recordingBytes: 4000000000,
    ));
    await tester.pump();
    final title = find.text('OBS: en vivo · grabación en pausa');
    final viewport = tester.getRect(find.byType(ListView));
    expect(tester.getTopLeft(title).dy, greaterThan(viewport.bottom));
    expect(tester.getTopLeft(find.byTooltip('Tasa de bits')).dy,
        greaterThan(tester.getTopLeft(title).dy));
    expect(find.byTooltip('Tasa de bits').hitTestable(), findsOneWidget);
    expect(find.byType(ChatBubble).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);

    obs.add(const ObsState(error: 'private error'));
    await tester.pumpAndSettle();
    expect(find.text('OBS: error de conexión'), findsOneWidget);
    expect(find.textContaining('private error'), findsNothing);
  });

  testWidgets('paused chat counts incoming messages and resumes in one click',
      (tester) async {
    final chat = StreamController<List<ChatMessage>>();
    addTearDown(chat.close);
    await _pumpChat(
        tester,
        const SettingsModel(
          appLanguageCode: 'es',
          overlayEnabled: false,
          maxMessages: 43,
        ),
        [chatProvider.overrideWith((_) => chat.stream)]);

    final messages = List.generate(40, _message);
    chat.add(messages);
    await tester.pumpAndSettle();
    final lastBubble = find.ancestor(
      of: find.text('Mensaje 39'),
      matching: find.byType(ChatBubble),
    );
    final rendered = tester.widget<ChatBubble>(lastBubble);
    final live = [...messages, _message(40)];
    chat.add(live);
    await tester.pumpAndSettle();
    expect(tester.widget<ChatBubble>(lastBubble), same(rendered));

    await tester.drag(find.byType(ListView), const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(find.text('Chat en pausa'), findsOneWidget);
    chat.add([...live, _message(41), _message(42)]);
    await tester.pumpAndSettle();
    expect(find.text('2 mensajes nuevos'), findsOneWidget);
    expect(find.text('Mensaje 42'), findsNothing);

    await tester.tap(find.byKey(const Key('chat-resume-button')));
    await tester.pumpAndSettle();
    expect(find.text('Chat en pausa'), findsNothing);
    expect(find.text('Mensaje 42').hitTestable(), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 350));
    await tester.pumpAndSettle();
    final afterChurn = List.generate(43, (index) => _message(44 + index));
    chat.add(afterChurn);
    await tester.pumpAndSettle();
    expect(find.text('Al menos 43 mensajes nuevos'), findsOneWidget);
    expect(find.text('Mensaje 86'), findsNothing);

    chat.add(afterChurn.skip(2).toList());
    await tester.pumpAndSettle();
    expect(find.text('Al menos 43 mensajes nuevos'), findsOneWidget);
    await tester.tap(find.byKey(const Key('chat-resume-button')));
    await tester.pumpAndSettle();
    expect(find.text('Mensaje 86').hitTestable(), findsOneWidget);
    expect(find.text('Al menos 43 mensajes nuevos'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clipboard failure is visible after the source row disappears',
      (tester) async {
    final chat = StreamController<List<ChatMessage>>();
    addTearDown(chat.close);
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        throw PlatformException(code: 'clipboard-busy');
      }
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await _pumpChat(
        tester,
        const SettingsModel(
          appLanguageCode: 'es',
          overlayEnabled: false,
        ),
        [chatProvider.overrideWith((_) => chat.stream)]);

    chat.add([_message(0)]);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ChatBubble));
    await tester.pumpAndSettle();
    chat.add([]);
    await tester.pumpAndSettle();
    expect(find.byType(ChatBubble, skipOffstage: false), findsNothing);
    await tester.tap(find.byKey(const Key('message-copy')));
    await tester.pumpAndSettle();
    expect(find.text('No se pudo copiar al portapapeles. Inténtalo de nuevo.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard selects a chat row and reuses bubbles on append',
      (tester) async {
    final chat = StreamController<List<ChatMessage>>();
    addTearDown(chat.close);
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await _pumpChat(tester, const SettingsModel(overlayEnabled: false),
        [chatProvider.overrideWith((_) => chat.stream)]);
    final messages = List.generate(30, _message);
    chat.add(messages);
    await tester.pumpAndSettle();
    final selected = find.byWidgetPredicate(
        (widget) => widget is ChatBubble && widget.keyboardSelected);
    for (var i = 0; i < 20 && selected.evaluate().isEmpty; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(tester.widget<ChatBubble>(selected).message, same(messages.last));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    final active = tester.widget<ChatBubble>(selected);
    expect(active.message, same(messages[28]));
    chat.add([...messages, _message(30)]);
    await tester.pumpAndSettle();
    expect(tester.widget<ChatBubble>(selected), same(active));

    final copy = find.byKey(const Key('message-copy'));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.f10);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(copy, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(copy, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await tester.pumpAndSettle();
    expect(copy, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(copied, 'Ana: Mensaje 28');
  });

  testWidgets('Ctrl+F focuses search during loading and after focus moves',
      (tester) async {
    final chat = StreamController<List<ChatMessage>>();
    addTearDown(chat.close);
    await _pumpChat(tester, const SettingsModel(overlayEnabled: false),
        [chatProvider.overrideWith((_) => chat.stream)]);
    final field = find.byKey(const Key('chat-search-field'));
    Future<void> openSearch() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    await openSearch();
    final focus = tester.widget<TextField>(field).focusNode!;
    expect(focus.hasPrimaryFocus, isTrue);
    chat.add([_message(0)]);
    await tester.pumpAndSettle();
    expect(focus.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focus.hasPrimaryFocus, isFalse);
    await openSearch();
    expect(focus.hasPrimaryFocus, isTrue);
  });

  testWidgets('dismissing a Spanish event keeps its queue across resize',
      (tester) async {
    final events = StreamController<ChatProviderEvent>();
    addTearDown(events.close);
    await _pumpChat(
      tester,
      const SettingsModel(
        appLanguageCode: 'es',
        overlayEnabled: false,
        providerEventBannerKinds: ['raid'],
      ),
      [chatProviderEventProvider.overrideWith((_) => events.stream)],
    );
    for (final id in ['primero', 'segundo']) {
      events.add(ChatProviderEvent(
        platform: Platform.twitch,
        kind: ChatProviderEventKind.raid,
        id: id,
        authorName: '$id ${'A' * 200}',
        count: 1234567,
        data:
            id == 'segundo' ? const {'amount': 1234.5, 'currency': 'EUR'} : {},
        timestamp: DateTime.utc(2026),
      ));
      await tester.pumpAndSettle();
    }
    final dismiss = find.byTooltip('Cerrar aviso del chat');
    expect(find.textContaining('primero'), findsOneWidget);
    expect(find.textContaining('segundo'), findsNothing);
    tester.view.physicalSize = const Size(900, 600);
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(360, 600);
    await tester.pumpAndSettle();
    expect(find.textContaining('1.234.567'), findsOneWidget);
    await tester.tap(dismiss);
    await tester.pumpAndSettle();
    expect(find.textContaining('primero'), findsNothing);
    expect(find.textContaining('segundo'), findsOneWidget);
    expect(find.textContaining('1.234,50'), findsOneWidget);
    await tester.tap(dismiss);
    await tester.pumpAndSettle();
    expect(dismiss, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RTL text, long URLs and failed emotes fit the narrow chat',
      (tester) async {
    final text = 'مرحبا! https://example.com/${'a' * 90}';
    await _pumpChat(
        tester,
        const SettingsModel(
          overlayEnabled: false,
          chatHorizontalPadding: 64,
          chatMaxMessageWidth: 0.4,
          showAvatars: true,
        ),
        [
          chatProvider.overrideWith((_) => Stream.value([
                ChatMessage(
                  platform: Platform.twitch,
                  id: 'rtl',
                  author: const ChatAuthor(
                    name: 'Ana Medina',
                    channelId: 'ana',
                    avatarUrl: 'invalid-avatar',
                    badge:
                        AuthorBadge(label: 'Custom badge', imageUrl: 'invalid'),
                  ),
                  items: [
                    MessageItem.text(text),
                    for (var i = 0; i < 18; i++)
                      const MessageItem.emoji(
                        EmojiItem(url: 'invalid-emote', alt: 'wave'),
                      ),
                  ],
                  timestamp: DateTime.utc(2026, 5, 9),
                ),
              ])),
        ]);
    final richText = find.byWidgetPredicate(
      (widget) =>
          widget is RichText && widget.text.toPlainText().startsWith(text),
    );
    final paragraph = tester.renderObject<RenderParagraph>(richText.last);
    expect(paragraph.textDirection, TextDirection.rtl);
    expect(
        paragraph
            .getBoxesForSelection(TextSelection(
              baseOffset: text.indexOf('https'),
              extentOffset: text.length,
            ))
            .map((box) => box.top)
            .toSet()
            .length,
        greaterThan(1));
    final emotes = find.byKey(const Key('emoji-cluster'));
    expect(emotes, findsNWidgets(18));
    expect(tester.getTopLeft(emotes.last).dy,
        greaterThan(tester.getTopLeft(emotes.first).dy));
    expect(find.text('wave'), findsNWidgets(18));
    expect(find.text('AM'), findsOneWidget);
    expect(find.byIcon(Icons.verified_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('native command failure displays a localized message',
      (tester) async {
    await _pumpChat(
        tester,
        const SettingsModel(
          appLanguageCode: 'es',
          overlayEnabled: false,
        ),
        []);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      (call) async {
        if (call.method == 'minimize') throw PlatformException(code: 'denied');
        return false;
      },
    );
    await tester.tap(find.byTooltip('Minimizar'));
    await tester.pumpAndSettle();
    expect(
        find.text('Windows no pudo completar la acción de la ventana. '
            'Inténtalo de nuevo.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _expectPlatformStatusRow(
  WidgetTester tester, {
  required double height,
  required Finder action,
}) {
  final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
  final appBar = scaffold.appBar!;
  expect(appBar.preferredSize.height, height);
  expect(tester.getSize(find.byWidget(appBar)).height, height);
  final actionCenter = tester.getCenter(action);
  for (final label in ['YT', 'TW', 'KK']) {
    final chip = find.text(label);
    expect(chip.hitTestable(), findsOneWidget);
    if (height == 38) {
      expect(tester.getCenter(chip).dy, closeTo(actionCenter.dy, 1));
      expect(
          tester.getTopRight(chip).dx, lessThan(tester.getTopLeft(action).dx));
    } else {
      expect(tester.getTopLeft(chip).dy, greaterThan(38));
    }
  }
  expect(tester.takeException(), isNull);
}

Future<void> _pumpChat(
  WidgetTester tester,
  SettingsModel model,
  List<Override> overrides, {
  Size size = const Size(360, 600),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  const channel = MethodChannel('window_manager');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (_) async => false);
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      settingsProvider.overrideWith((_) => _ChatTestSettings(model)),
      ...overrides,
    ],
    child: const AirstreamApp(),
  ));
  await tester.pump();
}

ChatMessage _message(int index) => ChatMessage(
      platform: Platform.twitch,
      id: '$index',
      author: const ChatAuthor(name: 'Ana', channelId: 'ana'),
      items: [MessageItem.text('Mensaje $index')],
      timestamp: DateTime.utc(2026, 5, 9, 12, 0, index),
    );

class _ChatTestSettings extends SettingsNotifier {
  _ChatTestSettings(SettingsModel model) : super(systemLanguageCode: () => '') {
    state = model;
  }
}
