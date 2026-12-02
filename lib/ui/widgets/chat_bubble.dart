import 'package:airstream/application/name_colors.dart';
import 'package:airstream/settings/chat_fonts.dart';
import 'package:airstream/application/app_providers.dart';
import 'package:airstream/models/chat_message.dart';
import 'package:airstream/models/chat_media.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:airstream/ui/widgets/author_avatar.dart';
import 'package:airstream/ui/widgets/chat_alignment.dart';
import 'package:airstream/ui/widgets/chat_network_image.dart';
import 'package:airstream/ui/widgets/platform_badge.dart';
import 'package:extended_image/extended_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Bidi;

/// Outline of messages that mention the streamer or a highlight word.
const chatHighlightColor = Color(0xFFFFC83D);

/// Outline of a viewer's first message in the current stream.
const chatFirstMessageColor = Color(0xFF2F7DE1);

/// Chat text keeps soft hyphens (U+00AD) invisible, as before Flutter 3.50.
///
/// Since 3.50 Flutter draws a hyphen where a line breaks at a soft hyphen,
/// and sometimes where it does not break. Viewers paste text with soft
/// hyphens (often to dodge filters), which would show stray hyphens.
const chatTextHyphens = Hyphens.hidden;

class ChatBubble extends ConsumerWidget {
  const ChatBubble({
    super.key,
    required this.message,
    this.keyboardSelected = false,
  });

  final ChatMessage message;
  final bool keyboardSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    // These are the inputs to the row and the shared name-color calculation.
    ref.watch(settingsProvider.select((s) => (
          s.bgOpacity,
          s.borderRadius,
          s.chatFontFamily,
          s.chatFontWeight,
          s.chatLineHeight,
          s.chatMaxMessageWidth,
          s.chatTextAlign,
          s.chatTextShadow,
          s.chatTextStroke,
          s.fontSize,
          s.highlightFirstMessages,
          s.messageGap,
          s.messageOpacity,
          s.nameColorMode,
          s.nameColorSingle,
          s.nameReadability,
          s.nameRoleColors,
          s.overlayKickBubbleAccent,
          s.overlayMessageOpacity,
          s.overlayShowBubble,
          s.overlayTwitchBubbleAccent,
          s.showAvatars,
          s.showBadges,
          s.showBubble,
          s.showBubbleShadow,
          s.showPlatformIcons,
          s.showTimestamp,
          s.showYoutubeStreamBadges,
        )));
    final s = ref.read(settingsProvider);
    final highlighted = ref.watch(
      chatHighlighterProvider
          .select((highlighter) => highlighter.matches(message)),
    );
    final firstInSession =
        !highlighted && s.highlightFirstMessages && message.isFirstInSession;
    final bubbleOpacity = s.messageOpacity.clamp(0.0, 1.0);
    final isSuperChat = message.superChat != null;
    final isMembershipEvent = message.isMembershipEvent;
    final baseBubbleColor = chatBubbleBackground(message, s);
    final fontFamily = ChatFonts.normalize(s.chatFontFamily);
    final bubbleColor = highlighted && s.showBubble
        ? Color.alphaBlend(
            chatHighlightColor.withValues(alpha: 0.14 * bubbleOpacity),
            baseBubbleColor,
          )
        : baseBubbleColor;
    final superChatAccentColor = isSuperChat
        ? _superChatAccentColor(
            showBubble: s.showBubble,
            bubbleOpacity: bubbleOpacity,
            superChatColor: _parseColor(message.superChat!.color),
          )
        : null;

    final bubbleBorder = highlighted
        ? Border.all(color: chatHighlightColor, width: 2)
        : firstInSession
            ? Border.all(color: chatFirstMessageColor, width: 2)
            : _bubbleBorder(
                showBubble: s.showBubble,
                bubbleOpacity: bubbleOpacity,
              );

    final shadow = s.showBubble && s.showBubbleShadow
        ? const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ]
        : const <BoxShadow>[];

    final showPlatformBadge = s.showPlatformIcons;
    final textAlign = _textAlign(s.chatTextAlign);
    final alignment = chatHorizontalAlignment(s.chatTextAlign);
    final contentCrossAxisAlignment =
        _contentCrossAxisAlignment(s.chatTextAlign);
    final contentTextStyle = _chatTextStyle(
      fontFamily: fontFamily,
      color: Colors.white,
      fontSize: s.fontSize,
      lineHeight: s.chatLineHeight,
      fontWeight: s.chatFontWeight,
      textShadow: s.chatTextShadow,
    );
    final textStrokeStyle = _strokeTextStyle(
      fontFamily: fontFamily,
      color: Colors.black,
      fontSize: s.fontSize,
      lineHeight: s.chatLineHeight,
      fontWeight: s.chatFontWeight,
      strokeWidth: s.chatTextStroke,
      textShadow: s.chatTextShadow,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxBubbleWidth =
            constraints.maxWidth * s.chatMaxMessageWidth.clamp(0.4, 1);
        final narrow = maxBubbleWidth < 140;
        final avatarGap = SizedBox(width: narrow ? 6 : 14);

        return Padding(
          padding: EdgeInsets.symmetric(vertical: s.messageGap / 2),
          child: Align(
            alignment: alignment,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: Container(
                key: highlighted
                    ? Key('chat-highlight-${message.dedupeKey}')
                    : firstInSession
                        ? Key('chat-first-${message.dedupeKey}')
                        : null,
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.circular(s.borderRadius),
                  border: bubbleBorder,
                  boxShadow: shadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(s.borderRadius),
                  child: Stack(
                    children: [
                      Padding(
                        padding: s.showBubble
                            ? EdgeInsets.symmetric(
                                horizontal: narrow ? 6 : 18,
                                vertical: 12,
                              )
                            : const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (s.showAvatars &&
                                s.chatTextAlign != 'right') ...[
                              AuthorAvatar(
                                name: message.author.name,
                                platform: message.platform,
                                url: message.author.avatarUrl,
                                channelId: message.author.channelId,
                                color: message.author.color,
                                showPlatformBadge: showPlatformBadge,
                              ),
                              avatarGap,
                            ],
                            Flexible(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: contentCrossAxisAlignment,
                                children: [
                                  _AuthorRow(
                                    message: message,
                                    nameColor: resolveNameColor(message, s),
                                    fontFamily: fontFamily,
                                    fontSize: s.fontSize,
                                    lineHeight: s.chatLineHeight,
                                    fontWeight: s.chatFontWeight,
                                    textShadow: s.chatTextShadow,
                                    textStroke: s.chatTextStroke,
                                    textAlign: textAlign,
                                    showPlatformIcons: s.showPlatformIcons,
                                    showBadges: s.showBadges,
                                    showYoutubeStreamBadges:
                                        s.showYoutubeStreamBadges,
                                    showAvatars: s.showAvatars,
                                    showTimestamp: s.showTimestamp,
                                    showFirstInSession: firstInSession,
                                  ),
                                  if (message.reply != null &&
                                      (message.reply!.authorName.isNotEmpty ||
                                          message.reply!.text.isNotEmpty)) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      _replyLabel(message.reply!),
                                      key: Key('chat-reply-${message.id}'),
                                      hyphens: chatTextHyphens,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: textAlign,
                                      style: contentTextStyle.copyWith(
                                        color: Colors.white70,
                                        fontSize: s.fontSize * 0.78,
                                      ),
                                    ),
                                  ],
                                  if (message.items.isNotEmpty ||
                                      isMembershipEvent ||
                                      message.superChat?.stickerUrl != null)
                                    const SizedBox(height: 4),
                                  if (message.items.isNotEmpty)
                                    _MessageContent(
                                      items: message.items,
                                      textAlign: textAlign,
                                      textStyle: message.isAction
                                          ? contentTextStyle.copyWith(
                                              fontStyle: FontStyle.italic,
                                            )
                                          : contentTextStyle,
                                      strokeStyle: message.isAction
                                          ? textStrokeStyle?.copyWith(
                                              fontStyle: FontStyle.italic,
                                            )
                                          : textStrokeStyle,
                                    ),
                                  if (isMembershipEvent)
                                    Padding(
                                      padding: EdgeInsets.only(
                                          top:
                                              message.items.isNotEmpty ? 6 : 0),
                                      child: _OutlinedText(
                                        _membershipFlair(l, message),
                                        textAlign: textAlign,
                                        style: _chatTextStyle(
                                          fontFamily: fontFamily,
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                          fontSize: s.fontSize * 0.92,
                                          lineHeight: s.chatLineHeight,
                                          fontWeight: s.chatFontWeight,
                                          textShadow: s.chatTextShadow,
                                        ).copyWith(fontStyle: FontStyle.italic),
                                        strokeStyle: _strokeTextStyle(
                                          fontFamily: fontFamily,
                                          color: Colors.black,
                                          fontSize: s.fontSize * 0.92,
                                          lineHeight: s.chatLineHeight,
                                          fontWeight: s.chatFontWeight,
                                          strokeWidth: s.chatTextStroke,
                                          textShadow: s.chatTextShadow,
                                        )?.copyWith(
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  if (message.superChat?.stickerUrl != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: ChatNetworkImage(
                                          imageUrl:
                                              message.superChat!.stickerUrl!,
                                          cacheKey: ChatImageCache.key(
                                            kind: 'sticker',
                                            identity: message.id,
                                            url: message.superChat!.stickerUrl!,
                                          ),
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (s.showAvatars &&
                                s.chatTextAlign == 'right') ...[
                              avatarGap,
                              AuthorAvatar(
                                name: message.author.name,
                                platform: message.platform,
                                url: message.author.avatarUrl,
                                channelId: message.author.channelId,
                                color: message.author.color,
                                showPlatformBadge: showPlatformBadge,
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (superChatAccentColor != null)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            height: 4,
                            color: superChatAccentColor,
                          ),
                        ),
                      if (keyboardSelected)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(s.borderRadius),
                                border: Border.all(
                                  color: const Color(0xFF53FC18),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static Border? _bubbleBorder({
    required bool showBubble,
    required double bubbleOpacity,
  }) {
    if (!showBubble) return null;

    final baseSide = BorderSide(
      color: Colors.white.withValues(alpha: 0.1 * bubbleOpacity),
    );

    return Border.fromBorderSide(baseSide);
  }

  static Color? _superChatAccentColor({
    required bool showBubble,
    required double bubbleOpacity,
    required Color superChatColor,
  }) {
    if (!showBubble) return null;
    return superChatColor
        .withAlpha((255 * bubbleOpacity).round().clamp(0, 255));
  }

  static Color _parseColor(String hex) {
    try {
      return Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));
    } catch (_) {
      return Colors.white;
    }
  }

  static String _membershipFlair(
    AppLocalizations l,
    ChatMessage message,
  ) {
    switch (message.membershipEventKind) {
      case MembershipEventKind.subscription:
        return l.newSubscriberEvent;
      case MembershipEventKind.resubscription:
        return l.resubscriptionEvent(message.membershipMonths ?? 0);
      case MembershipEventKind.gift:
        return l.giftSubscriptionEvent;
      case null:
        break;
    }
    if (message.author.allBadges case [final first, ...]) {
      if (first.label.trim().isNotEmpty) return first.label.trim();
    }

    return switch (message.platform) {
      Platform.twitch => l.newSubscriberEvent,
      Platform.kick => l.subscriptionUpdateEvent,
      Platform.youtube => l.membershipUpdateEvent,
    };
  }

  static String _replyLabel(ChatReplyContext reply) {
    final author = reply.authorName.trim();
    final text = reply.text.trim();
    if (author.isEmpty) return '↪ $text';
    if (text.isEmpty) return '↪ $author';
    return '↪ $author: $text';
  }

  static CrossAxisAlignment _contentCrossAxisAlignment(String value) {
    return switch (value) {
      'center' => CrossAxisAlignment.center,
      'right' => CrossAxisAlignment.end,
      _ => CrossAxisAlignment.start,
    };
  }

  static TextAlign _textAlign(String value) {
    return switch (value) {
      'center' => TextAlign.center,
      'right' => TextAlign.right,
      _ => TextAlign.left,
    };
  }

  static FontWeight _fontWeight(double value) {
    final normalized = ((value / 100).round() * 100).clamp(100, 900);
    return FontWeight.values[(normalized ~/ 100) - 1];
  }

  static List<Shadow>? _textShadows(bool enabled) {
    if (!enabled) return null;
    return const [
      Shadow(
        color: Color(0xCC000000),
        blurRadius: 4,
        offset: Offset(1, 1),
      ),
    ];
  }

  static TextStyle _chatTextStyle({
    required Color color,
    required String fontFamily,
    required double fontSize,
    required double lineHeight,
    required double fontWeight,
    required bool textShadow,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: const [ChatFonts.defaultFamily],
      color: color,
      fontSize: fontSize,
      fontWeight: _fontWeight(fontWeight),
      height: lineHeight,
      shadows: _textShadows(textShadow),
    );
  }

  static TextStyle? _strokeTextStyle({
    required Color color,
    required String fontFamily,
    required double fontSize,
    required double lineHeight,
    required double fontWeight,
    required double strokeWidth,
    required bool textShadow,
  }) {
    if (strokeWidth <= 0) return null;
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: const [ChatFonts.defaultFamily],
      fontSize: fontSize,
      fontWeight: _fontWeight(fontWeight),
      height: lineHeight,
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = color,
      shadows: _textShadows(textShadow),
    );
  }
}

class _AuthorRow extends StatelessWidget {
  const _AuthorRow({
    required this.message,
    required this.nameColor,
    required this.fontFamily,
    required this.fontSize,
    required this.lineHeight,
    required this.fontWeight,
    required this.textShadow,
    required this.textStroke,
    required this.textAlign,
    required this.showPlatformIcons,
    required this.showBadges,
    required this.showYoutubeStreamBadges,
    required this.showAvatars,
    required this.showTimestamp,
    this.showFirstInSession = false,
  });

  final ChatMessage message;
  final Color nameColor;
  final String fontFamily;
  final double fontSize;
  final double lineHeight;
  final double fontWeight;
  final bool textShadow;
  final double textStroke;
  final TextAlign textAlign;
  final bool showPlatformIcons;
  final bool showBadges;
  final bool showYoutubeStreamBadges;
  final bool showAvatars;
  final bool showTimestamp;
  final bool showFirstInSession;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isMembershipEvent = message.isMembershipEvent;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        if (showPlatformIcons && !showAvatars)
          PlatformBadge(
            platform: message.platform,
            mode: PlatformBadgeMode.inline,
          ),
        _OutlinedText(
          message.author.name,
          maxLines: 1,
          textAlign: textAlign,
          style: ChatBubble._chatTextStyle(
            fontFamily: fontFamily,
            color: nameColor,
            fontSize: fontSize * 0.95,
            lineHeight: lineHeight,
            fontWeight: 700,
            textShadow: textShadow,
          ),
          strokeStyle: ChatBubble._strokeTextStyle(
            fontFamily: fontFamily,
            color: Colors.black,
            fontSize: fontSize * 0.95,
            lineHeight: lineHeight,
            fontWeight: 700,
            strokeWidth: textStroke,
            textShadow: textShadow,
          ),
        ),
        if (showBadges && message.isOwner)
          _LabelBadge(
            text: l.badgeOwner,
            backgroundColor: const Color(0xFFFFD700),
            foregroundColor: const Color(0xFF111111),
          ),
        if (showBadges && message.isModerator)
          _LabelBadge(
            text: l.badgeModerator,
            backgroundColor: const Color(0xFF5E84F1),
          ),
        if (showBadges && message.isVip)
          const _LabelBadge(
            text: 'VIP',
            backgroundColor: Color(0xFFE919C2),
          ),
        if (showBadges && message.isVerified)
          _LabelBadge(
            text: l.badgeVerified,
            backgroundColor: const Color(0xFF1D9BF0),
          ),
        if (showFirstInSession)
          _LabelBadge(
            text: l.badgeFirstInSession,
            backgroundColor: chatFirstMessageColor,
          ),
        if (showBadges && message.isFirstMessage)
          _LabelBadge(
            text: l.badgeFirstMessage,
            backgroundColor: const Color(0xFF6441A5),
          ),
        if (showBadges && message.isReturningChatter)
          _LabelBadge(
            text: l.badgeReturningChatter,
            backgroundColor: const Color(0xFF3B6E8F),
          ),
        if (showBadges && message.rewardId != null)
          _LabelBadge(
            text: l.badgeReward,
            backgroundColor: const Color(0xFF9146FF),
          ),
        if (showBadges && message.sharedSource != null)
          _LabelBadge(
            text: l.chatSharedSource,
            backgroundColor: const Color(0xFF454545),
          ),
        if (showBadges &&
            showYoutubeStreamBadges &&
            message.youtubeStreamOrientation != null)
          _StreamOrientationBadge(
            orientation: message.youtubeStreamOrientation!,
          ),
        if (showBadges && message.isMembership && !isMembershipEvent)
          _LabelBadge(
            text: _membershipBadgeLabel(l, message.platform),
            backgroundColor: _membershipBadgeColor(message.platform),
            foregroundColor: message.platform == Platform.kick
                ? const Color(0xFF101010)
                : Colors.white,
          ),
        if (showBadges && message.superChat != null)
          _LabelBadge(
            text: message.superChat!.amount,
            backgroundColor: const Color(0xFF0F9D58),
          ),
        if (showBadges)
          for (final badge in message.author.allBadges)
            if (!_isBuiltInBadge(badge.kind))
              badge.imageUrl != null
                  ? _CustomImageBadge(
                      imageUrl: badge.imageUrl!, label: badge.label)
                  : _LabelBadge(
                      text: badge.label,
                      backgroundColor: const Color(0xFF454545),
                    ),
        if (showTimestamp)
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: _OutlinedText(
              _formatTime(message.timestamp),
              textAlign: textAlign,
              style: ChatBubble._chatTextStyle(
                fontFamily: fontFamily,
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: fontSize * 0.8,
                lineHeight: lineHeight,
                fontWeight: fontWeight,
                textShadow: textShadow,
              ),
              strokeStyle: ChatBubble._strokeTextStyle(
                fontFamily: fontFamily,
                color: Colors.black,
                fontSize: fontSize * 0.8,
                lineHeight: lineHeight,
                fontWeight: fontWeight,
                strokeWidth: textStroke,
                textShadow: textShadow,
              ),
            ),
          ),
      ],
    );
  }

  static String _formatTime(DateTime timestamp) {
    // Platforms send UTC; the viewer reads local time.
    timestamp = timestamp.toLocal();
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static bool _isBuiltInBadge(String? kind) => const {
        'broadcaster',
        'owner',
        'channel_owner',
        'moderator',
        'mod',
        'vip',
        'subscriber',
        'sub',
        'founder',
      }.contains(kind);

  static String _membershipBadgeLabel(
    AppLocalizations l,
    Platform platform,
  ) {
    return switch (platform) {
      Platform.youtube => l.badgeMember,
      Platform.twitch => l.badgeSubscriber,
      Platform.kick => l.badgeSubscriber,
    };
  }

  static Color _membershipBadgeColor(Platform platform) {
    return switch (platform) {
      Platform.youtube => const Color(0xFF0F9D58),
      Platform.twitch => const Color(0xFF9146FF),
      Platform.kick => const Color(0xFF53FC18),
    };
  }
}

class _LabelBadge extends StatelessWidget {
  const _LabelBadge({
    required this.text,
    required this.backgroundColor,
    this.foregroundColor = Colors.white,
  });

  final String text;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: foregroundColor,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.6,
          height: 1,
        ),
      ),
    );
  }
}

class _StreamOrientationBadge extends StatelessWidget {
  const _StreamOrientationBadge({required this.orientation});

  final YoutubeStreamOrientation orientation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final vertical = orientation == YoutubeStreamOrientation.vertical;
    return _LabelBadge(
      text: (vertical ? l.youtubeVertical : l.youtubeHorizontal).toUpperCase(),
      backgroundColor: const Color(0xFFB3261E),
    );
  }
}

class _CustomImageBadge extends StatelessWidget {
  const _CustomImageBadge({required this.imageUrl, required this.label});

  final String imageUrl;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      image: true,
      child: ChatNetworkImage(
        imageUrl: imageUrl,
        cacheKey: ChatImageCache.key(
          kind: 'badge',
          identity: imageUrl,
          url: imageUrl,
        ),
        width: 16,
        height: 16,
        fit: BoxFit.contain,
        errorWidget: const Icon(Icons.verified_outlined,
            size: 14, color: Colors.white54),
      ),
    );
  }
}

class _MessageContent extends StatelessWidget {
  const _MessageContent({
    required this.items,
    required this.textAlign,
    required this.textStyle,
    required this.strokeStyle,
  });

  final List<MessageItem> items;
  final TextAlign textAlign;
  final TextStyle textStyle;
  final TextStyle? strokeStyle;

  @override
  Widget build(BuildContext context) {
    final visualItems = _composeEmojiClusters(items);
    final direction = _messageDirection(visualItems);
    final fill =
        _buildText(visualItems, direction, textStyle, renderEmojis: true);
    final stroke = strokeStyle == null
        ? null
        : _buildText(visualItems, direction, strokeStyle!, renderEmojis: false);

    if (stroke == null) return fill;

    return Stack(
      children: [
        stroke,
        fill,
      ],
    );
  }

  static TextDirection _messageDirection(List<_InlineMessageItem> items) {
    for (final item in items) {
      if (item case _InlineText(:final value)) {
        if (Bidi.startsWithRtl(value)) return TextDirection.rtl;
        if (Bidi.startsWithLtr(value)) break;
      }
    }
    return TextDirection.ltr;
  }

  Text _buildText(
    List<_InlineMessageItem> visualItems,
    TextDirection direction,
    TextStyle style, {
    required bool renderEmojis,
  }) {
    final emojiSize = (style.fontSize ?? 14) * 1.5;

    return Text.rich(
      hyphens: chatTextHyphens,
      TextSpan(
        style: style,
        children: [
          for (final item in visualItems)
            if (item case final _InlineEmojiCluster cluster)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: renderEmojis
                      ? _EmojiClusterWidget(
                          emojis: cluster.emojis,
                          size: emojiSize,
                        )
                      : SizedBox.square(dimension: emojiSize),
                ),
              )
            else if (item case final _InlineText text)
              TextSpan(text: text.value),
        ],
      ),
      textAlign: textAlign,
      textDirection: direction,
      softWrap: true,
      overflow: TextOverflow.clip,
    );
  }
}

List<_InlineMessageItem> _composeEmojiClusters(List<MessageItem> items) {
  final result = <_InlineMessageItem>[];
  for (final item in items) {
    if (!item.isEmoji) {
      if (item.text.isEmpty) continue;
      if (result.isNotEmpty && result.last is _InlineText) {
        final previous = result.removeLast() as _InlineText;
        result.add(_InlineText(previous.value + item.text));
      } else {
        result.add(_InlineText(item.text));
      }
      continue;
    }

    final emoji = item.emoji!;
    if (emoji.isZeroWidth) {
      _InlineEmojiCluster? base;
      if (result.isNotEmpty && result.last is _InlineEmojiCluster) {
        base = result.last as _InlineEmojiCluster;
      } else if (result.length >= 2) {
        final whitespace = result.last;
        if (whitespace is _InlineText &&
            whitespace.value.trim().isEmpty &&
            result[result.length - 2] is _InlineEmojiCluster) {
          result.removeLast();
          base = result.last as _InlineEmojiCluster;
        }
      }
      if (base != null && !base.emojis.first.isZeroWidth) {
        base.emojis.add(emoji);
        continue;
      }
    }
    result.add(_InlineEmojiCluster([emoji]));
  }
  return result;
}

sealed class _InlineMessageItem {}

final class _InlineText extends _InlineMessageItem {
  _InlineText(this.value);
  final String value;
}

final class _InlineEmojiCluster extends _InlineMessageItem {
  _InlineEmojiCluster(this.emojis);
  final List<EmojiItem> emojis;
}

class _EmojiClusterWidget extends StatelessWidget {
  const _EmojiClusterWidget({required this.emojis, required this.size});

  final List<EmojiItem> emojis;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        key: const Key('emoji-cluster'),
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            for (var index = 0; index < emojis.length; index++)
              KeyedSubtree(
                key: Key(index == 0
                    ? 'emoji-cluster-base'
                    : 'emoji-zero-width-${emojis[index].alt}'),
                child: _EmojiWidget(emoji: emojis[index], size: size),
              ),
          ],
        ),
      );
}

class _OutlinedText extends StatelessWidget {
  const _OutlinedText(
    this.text, {
    required this.style,
    required this.strokeStyle,
    required this.textAlign,
    this.maxLines,
  });

  final String text;
  final TextStyle style;
  final TextStyle? strokeStyle;
  final TextAlign textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final fill = Text(
      text,
      textAlign: textAlign,
      style: style,
      hyphens: chatTextHyphens,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
    if (strokeStyle == null) return fill;

    return Stack(
      children: [
        ExcludeSemantics(
          child: Text(
            text,
            textAlign: textAlign,
            style: strokeStyle,
            hyphens: chatTextHyphens,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
          ),
        ),
        fill,
      ],
    );
  }
}

class _EmojiWidget extends StatelessWidget {
  const _EmojiWidget({
    required this.emoji,
    required this.size,
  });

  final EmojiItem emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Text(
      emoji.alt,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: TextStyle(color: Colors.white, fontSize: size * 0.65),
    );
    if (emoji.url.isEmpty) return fallback;

    if (emoji.isAnimated && emoji.url.endsWith('.webp')) {
      return ExtendedImage.network(
        normalizeChatImageUrl(emoji.url),
        width: size,
        height: size,
        fit: BoxFit.contain,
        // Decode animated emotes at their on-screen size (keeping their
        // aspect ratio): every frame is decoded while they play.
        cacheHeight: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
        loadStateChanged: (state) =>
            state.extendedImageLoadState == LoadState.failed ? fallback : null,
      );
    }

    return ChatNetworkImage(
      imageUrl: emoji.url,
      cacheKey: ChatImageCache.key(
        kind: 'emoji',
        identity: emoji.alt,
        url: emoji.url,
      ),
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorWidget: fallback,
    );
  }
}
