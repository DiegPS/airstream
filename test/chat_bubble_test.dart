import 'package:airstream/l10n/app_localization_delegates.dart';
import 'package:airstream/application/name_colors.dart';
import 'package:airstream/models/chat_message.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/name_color_mode.dart';
import 'package:airstream/services/overlay/overlay_payload_encoder.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/widgets/chat_alignment.dart';
import 'package:airstream/ui/widgets/chat_bubble.dart';
import 'package:airstream/ui/widgets/author_avatar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uses the payload name colors and the selected installed font',
      (tester) async {
    const settings = SettingsModel(
      chatFontFamily: 'Georgia',
      nameColorMode: NameColorMode.platformThenGenerated,
      showAvatars: false,
    );
    final messages = [
      _message(),
      for (final (platform, name, color, moderator) in [
        (Platform.twitch, 'Moderator', '#FF5566', true),
        (Platform.kick, 'Dark name', '#08002B', false),
      ])
        ChatMessage(
          platform: platform,
          id: name,
          author: ChatAuthor(name: name, channelId: name, color: color),
          items: const [MessageItem.text('Hello')],
          timestamp: DateTime.utc(2026),
          isModerator: moderator,
        ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider
              .overrideWith((ref) => _TestSettingsNotifier(settings)),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: messages
                  .map((message) => ChatBubble(message: message))
                  .toList(),
            ),
          ),
        ),
      ),
    );
    for (final message in messages) {
      final style = tester.widget<Text>(find.text(message.author.name)).style!;
      final payload = OverlayPayloadEncoder.message(message, settings);
      expect(payload['nameColor'], nameColorHex(style.color!));
      expect(payload['color'], message.author.color);
      expect(style.fontFamily, 'Georgia');
      expect(style.fontFamilyFallback, ['Segoe UI']);
    }
  });

  test('maps chat position to horizontal alignment', () {
    expect(chatHorizontalAlignment('left'), Alignment.centerLeft);
    expect(chatHorizontalAlignment('center'), Alignment.center);
    expect(chatHorizontalAlignment('right'), Alignment.centerRight);
  });

  testWidgets(
      'uses available chat width, aligns right, and does not duplicate emojis',
      (tester) async {
    final notifier = _TestSettingsNotifier(
      const SettingsModel(
        chatTextAlign: 'right',
        chatMaxMessageWidth: 0.5,
        chatTextStroke: 2,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith((ref) => notifier),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              width: 500,
              child: ChatBubble(message: _message()),
            ),
          ),
        ),
      ),
    );

    final bubbleConstraint = tester
        .widgetList<ConstrainedBox>(find.byType(ConstrainedBox))
        .map((widget) => widget.constraints.maxWidth)
        .where((width) => width.isFinite)
        .singleWhere((width) => width == 250);
    expect(bubbleConstraint, 250);

    expect(
      tester.widgetList<Align>(find.byType(Align)).any(
            (widget) => widget.alignment == Alignment.centerRight,
          ),
      isTrue,
    );
    final avatar = tester.element(find.byType(AuthorAvatar));
    final messageRow = avatar.findAncestorWidgetOfExactType<Row>()!;
    expect(messageRow.children.last, isA<AuthorAvatar>());
    expect(find.text(':wave:'), findsOneWidget);
  });

  testWidgets('keeps the avatar before content when alignment is left',
      (tester) async {
    final notifier = _TestSettingsNotifier(
      const SettingsModel(chatTextAlign: 'left'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: _message())),
        ),
      ),
    );

    final avatar = tester.element(find.byType(AuthorAvatar));
    final messageRow = avatar.findAncestorWidgetOfExactType<Row>()!;
    expect(messageRow.children.first, isA<AuthorAvatar>());
  });

  testWidgets('keeps the avatar before content when alignment is centered',
      (tester) async {
    final notifier = _TestSettingsNotifier(
      const SettingsModel(chatTextAlign: 'center'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: _message())),
        ),
      ),
    );

    final avatar = tester.element(find.byType(AuthorAvatar));
    final messageRow = avatar.findAncestorWidgetOfExactType<Row>()!;
    expect(messageRow.children.first, isA<AuthorAvatar>());
  });

  testWidgets('right alignment renders no avatar spacing when avatars are off',
      (tester) async {
    final notifier = _TestSettingsNotifier(
      const SettingsModel(
        chatTextAlign: 'right',
        showAvatars: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: _message())),
        ),
      ),
    );

    expect(find.byType(AuthorAvatar), findsNothing);
    expect(find.text('Tester'), findsOneWidget);
    expect(find.text(':wave:'), findsOneWidget);
  });

  testWidgets('localizes built-in badges and membership events to Spanish',
      (tester) async {
    final notifier = _TestSettingsNotifier(
      const SettingsModel(showBadges: true),
    );
    final message = ChatMessage(
      platform: Platform.youtube,
      id: 'membership',
      author: const ChatAuthor(name: 'Ana', channelId: 'ana'),
      items: const [],
      isOwner: true,
      isVerified: true,
      isMembership: true,
      isMembershipEvent: true,
      timestamp: DateTime.utc(2026, 6, 10),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: message)),
        ),
      ),
    );

    expect(find.text('Propietario'), findsOneWidget);
    expect(find.text('Verificado'), findsOneWidget);
    expect(find.text('Actualización de membresía'), findsOneWidget);
    expect(find.text('Owner'), findsNothing);
    expect(find.text('Membership update'), findsNothing);
  });

  testWidgets('renders Twitch VIP, real badges and localized resubscriptions',
      (tester) async {
    final notifier = _TestSettingsNotifier(
      const SettingsModel(showBadges: true),
    );
    final message = ChatMessage(
      platform: Platform.twitch,
      id: 'resub',
      author: const ChatAuthor(
        name: 'Ana',
        channelId: 'ana',
        badges: [AuthorBadge(label: 'Bits 1000', kind: 'bits')],
      ),
      items: const [MessageItem.text('¡Un año!')],
      isMembership: true,
      isMembershipEvent: true,
      isVip: true,
      membershipEventKind: MembershipEventKind.resubscription,
      membershipMonths: 12,
      timestamp: DateTime.utc(2026, 6, 10),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: message)),
        ),
      ),
    );

    expect(find.text('VIP'), findsOneWidget);
    expect(find.text('Bits 1000'), findsOneWidget);
    expect(find.text('Renovó su suscripción por 12 meses'), findsOneWidget);
  });

  testWidgets('labels messages from the configured YouTube stream',
      (tester) async {
    final notifier = _TestSettingsNotifier(
      const SettingsModel(
        showBadges: true,
        showYoutubeStreamBadges: true,
      ),
    );
    final message = ChatMessage(
      platform: Platform.youtube,
      id: 'vertical',
      author: const ChatAuthor(name: 'Ana', channelId: 'ana'),
      items: const [MessageItem.text('Hola')],
      youtubeStreamOrientation: YoutubeStreamOrientation.vertical,
      timestamp: DateTime.utc(2026, 8, 26),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: message)),
        ),
      ),
    );

    expect(find.text('VERTICAL'), findsOneWidget);
  });

  testWidgets('shows preserved reply context without changing the message',
      (tester) async {
    final notifier = _TestSettingsNotifier(const SettingsModel());
    final message = ChatMessage(
      platform: Platform.twitch,
      id: 'reply',
      author: const ChatAuthor(name: 'Ana', channelId: 'ana'),
      items: const [MessageItem.text('My answer')],
      reply: const ChatReplyContext(
        messageId: 'parent',
        authorName: 'Bob',
        text: 'Original message',
      ),
      timestamp: DateTime.utc(2026, 9, 7),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: message)),
        ),
      ),
    );

    expect(find.text('↪ Bob: Original message'), findsOneWidget);
    expect(find.text('My answer'), findsOneWidget);
  });

  testWidgets('marks messages received from Twitch shared chat',
      (tester) async {
    final notifier = _TestSettingsNotifier(
      const SettingsModel(showBadges: true),
    );
    final message = ChatMessage(
      platform: Platform.twitch,
      id: 'shared',
      author: const ChatAuthor(name: 'Ana', channelId: 'ana'),
      items: const [MessageItem.text('From another channel')],
      sharedSource: const ChatSharedSource(channelId: 'source-channel'),
      timestamp: DateTime.utc(2026, 9, 7),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: message)),
        ),
      ),
    );

    expect(find.text('Compartido'), findsOneWidget);
  });

  testWidgets('shows anonymous Twitch chatter and reward indicators',
      (tester) async {
    final notifier = _TestSettingsNotifier(
      const SettingsModel(showBadges: true),
    );
    final message = ChatMessage(
      platform: Platform.twitch,
      id: 'contextual',
      author: const ChatAuthor(name: 'Ana', channelId: 'ana'),
      items: const [MessageItem.text('Hello')],
      isFirstMessage: true,
      isReturningChatter: true,
      rewardId: 'reward-42',
      timestamp: DateTime.utc(2026, 9, 7),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: message)),
        ),
      ),
    );

    expect(find.text('Primer mensaje'), findsOneWidget);
    expect(find.text('Regresó'), findsOneWidget);
    expect(find.text('Recompensa'), findsOneWidget);
  });

  testWidgets('layers zero-width emotes over the preceding emote',
      (tester) async {
    final notifier = _TestSettingsNotifier(const SettingsModel());
    final message = ChatMessage(
      platform: Platform.twitch,
      id: 'zero-width',
      author: const ChatAuthor(name: 'Ana', channelId: 'ana'),
      items: const [
        MessageItem.emoji(EmojiItem(url: '', alt: 'Pepe')),
        MessageItem.text(' '),
        MessageItem.emoji(
          EmojiItem(url: '', alt: 'Hat', isZeroWidth: true),
        ),
      ],
      timestamp: DateTime.utc(2026, 9, 7),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: message)),
        ),
      ),
    );

    expect(find.byKey(const Key('emoji-cluster')), findsOneWidget);
    expect(find.byKey(const Key('emoji-cluster-base')), findsOneWidget);
    expect(find.byKey(const Key('emoji-zero-width-Hat')), findsOneWidget);
  });

  testWidgets('renders an orphan zero-width emote visibly as a normal emote',
      (tester) async {
    final notifier = _TestSettingsNotifier(const SettingsModel());
    final message = ChatMessage(
      platform: Platform.twitch,
      id: 'orphan-zero-width',
      author: const ChatAuthor(name: 'Ana', channelId: 'ana'),
      items: const [
        MessageItem.emoji(
          EmojiItem(url: '', alt: 'Hat', isZeroWidth: true),
        ),
      ],
      timestamp: DateTime.utc(2026, 9, 7),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ChatBubble(message: message)),
        ),
      ),
    );

    expect(find.text('Hat'), findsOneWidget);
    expect(find.byKey(const Key('emoji-zero-width-Hat')), findsNothing);
  });

  testWidgets('shows message time in the local time zone', (tester) async {
    final notifier = _TestSettingsNotifier(
      const SettingsModel(showTimestamp: true),
    );
    final utc = DateTime.utc(2026, 5, 9, 23, 7);
    final local = utc.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ChatBubble(
              message: ChatMessage(
                platform: Platform.twitch,
                id: 'time',
                author: const ChatAuthor(name: 'viewer', channelId: 'viewer'),
                items: const [MessageItem.text('hola')],
                timestamp: utc,
              ),
            ),
          ),
        ),
      ),
    );

    expect(
        find.text('${two(local.hour)}:${two(local.minute)}'), findsOneWidget);
  });

  testWidgets('soft hyphens in chat text stay invisible', (tester) async {
    final notifier = _TestSettingsNotifier(const SettingsModel());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              width: 220,
              child: ChatBubble(
                message: ChatMessage(
                  platform: Platform.twitch,
                  id: 'soft-hyphen',
                  author: const ChatAuthor(
                    name: 'some­viewer',
                    channelId: 'viewer',
                  ),
                  items: const [
                    MessageItem.text('pala­bra muy­larga con gui­ones'),
                  ],
                  timestamp: DateTime.utc(2026, 11, 15),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final texts = tester.widgetList<RichText>(
      find.descendant(
        of: find.byType(ChatBubble),
        matching: find.byType(RichText),
      ),
    );
    final withText = texts.where(
      (text) => text.text.toPlainText().contains('­'),
    );
    expect(withText, isNotEmpty);
    expect(withText.every((text) => text.hyphens == Hyphens.hidden), isTrue);
  });

  testWidgets('mentions and highlight words outline the bubble',
      (tester) async {
    final notifier = _TestSettingsNotifier(const SettingsModel(
      twitchChannel: 'xqc',
      highlightWords: ['pregunta'],
    ));
    ChatMessage message(String id, String text) => ChatMessage(
          platform: Platform.twitch,
          id: id,
          author: const ChatAuthor(name: 'viewer', channelId: 'viewer'),
          items: [MessageItem.text(text)],
          timestamp: DateTime.utc(2026, 11, 15),
        );
    final mention = message('mention', '@xqc hola');
    final plain = message('plain', 'hola a todos');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                ChatBubble(message: mention),
                ChatBubble(message: plain),
              ],
            ),
          ),
        ),
      ),
    );

    expect(
        find.byKey(Key('chat-highlight-${mention.dedupeKey}')), findsOneWidget);
    expect(find.byKey(Key('chat-highlight-${plain.dedupeKey}')), findsNothing);
  });

  testWidgets('a viewer first message this stream is marked', (tester) async {
    Future<void> pump(SettingsModel settings, ChatMessage message) async {
      // A new scope for each case: overrides of a live scope do not change.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsProvider
                .overrideWith((ref) => _TestSettingsNotifier(settings)),
          ],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: ChatBubble(message: message)),
          ),
        ),
      );
    }

    final first = ChatMessage(
      platform: Platform.kick,
      id: 'first',
      author: const ChatAuthor(name: 'nuevo', channelId: 'nuevo'),
      items: const [MessageItem.text('hola')],
      isFirstInSession: true,
      timestamp: DateTime.utc(2026, 11, 15),
    );

    await pump(const SettingsModel(), first);
    expect(find.byKey(Key('chat-first-${first.dedupeKey}')), findsOneWidget);
    expect(find.text('First message this stream'), findsOneWidget);

    await pump(const SettingsModel(highlightFirstMessages: false), first);
    expect(find.byKey(Key('chat-first-${first.dedupeKey}')), findsNothing);
    expect(find.text('First message this stream'), findsNothing);

    // A mention keeps its own highlight.
    await pump(
      const SettingsModel(highlightWords: ['hola']),
      first,
    );
    expect(
        find.byKey(Key('chat-highlight-${first.dedupeKey}')), findsOneWidget);
    expect(find.byKey(Key('chat-first-${first.dedupeKey}')), findsNothing);
  });
}

class _TestSettingsNotifier extends SettingsNotifier {
  _TestSettingsNotifier(SettingsModel settings) {
    state = settings;
  }
}

ChatMessage _message() {
  return ChatMessage(
    platform: Platform.youtube,
    id: 'message',
    author: const ChatAuthor(
      name: 'Tester',
      channelId: 'tester',
    ),
    items: const [
      MessageItem.text('Hello '),
      MessageItem.emoji(EmojiItem(url: '', alt: ':wave:')),
    ],
    timestamp: DateTime.utc(2026, 6, 10),
  );
}
