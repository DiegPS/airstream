part of 'package:airstream/ui/chat_screen.dart';

String _channelConnectingText(
    AppLocalizations l, String label, String? detail) {
  if (detail == youtubeWaitingForLiveStatus) {
    return l.youtubeWaitingForLiveDetail;
  }
  return detail == null || detail.isEmpty
      ? l.platformStatusConnecting(label)
      : l.channelReconnecting(label);
}

class _ConnectionDots extends ConsumerWidget {
  const _ConnectionDots();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final status = ref.watch(connectionStatusProvider);
    // Rebuilds only when the channels change, not on every setting.
    final settings = ref.watch(
      settingsProvider.select(
        (s) => (
          youtubeConfigured: hasConfiguredYoutubeChat(s),
          youtubeDualStreamEnabled: s.youtubeDualStreamEnabled,
          twitchEnabled: s.twitchEnabled,
          twitchChannel: s.twitchChannel,
          kickEnabled: s.kickEnabled,
          kickSlug: s.kickSlug,
        ),
      ),
    );
    final metadata = ref.watch(youtubeMetadataProvider);
    final kickViewers = ref.watch(platformMetadataProvider.select(
      (metadata) => metadata.valueOrNull?[Platform.kick]?.viewerCount,
    ));
    final platforms = <(String, bool, String, String)>[
      ('YT', settings.youtubeConfigured, 'youtube', 'YouTube'),
      (
        'TW',
        settings.twitchEnabled && settings.twitchChannel.trim().isNotEmpty,
        'twitch',
        'Twitch',
      ),
      (
        'KK',
        settings.kickEnabled && settings.kickSlug.trim().isNotEmpty,
        'kick',
        'Kick',
      ),
    ];

    final statusMap = status.valueOrNull ?? {};

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: platforms.where((p) => p.$2).map((p) {
          final s = p.$3 == 'youtube' && settings.youtubeDualStreamEnabled
              ? combineYoutubeChatStatuses(
                  statusMap['youtubeHorizontal'],
                  statusMap['youtubeVertical'],
                )
              : statusMap[p.$3];
          final serviceStatus = s?.$1 ?? ServiceStatus.idle;
          // Dual YouTube with one stream up and the other failed.
          final partial = p.$3 == 'youtube' &&
              serviceStatus == ServiceStatus.connected &&
              s?.$2 != null;
          final color = switch (serviceStatus) {
            ServiceStatus.connected when partial => settingsWarningColor,
            ServiceStatus.connected => settingsSuccessColor,
            ServiceStatus.connecting => settingsWarningColor,
            ServiceStatus.error => settingsErrorColor,
            ServiceStatus.idle || ServiceStatus.ended => Colors.white24,
          };
          final icon = switch (serviceStatus) {
            ServiceStatus.connected when partial => Icons.warning_amber_rounded,
            ServiceStatus.connected => Icons.check_rounded,
            ServiceStatus.connecting => Icons.more_horiz_rounded,
            ServiceStatus.error => Icons.error_outline_rounded,
            ServiceStatus.idle => Icons.circle_outlined,
            ServiceStatus.ended => Icons.stop_circle_outlined,
          };
          return Tooltip(
            message: switch (serviceStatus) {
              ServiceStatus.connected when partial => switch (s?.$2) {
                  youtubeVerticalWaitingStatus =>
                    l.diagnosticsMessage('verticalWaiting', ''),
                  youtubeHorizontalWaitingStatus =>
                    l.diagnosticsMessage('horizontalWaiting', ''),
                  _ => l.youtubePartiallyConnected,
                },
              ServiceStatus.connected => l.platformStatusConnected(p.$4),
              ServiceStatus.connecting =>
                _channelConnectingText(l, p.$4, s?.$2),
              ServiceStatus.error => l.platformConnectionFailed(p.$4),
              ServiceStatus.idle => l.platformStatusIdle(p.$4),
              ServiceStatus.ended => l.youtubeBroadcastEnded,
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 10, color: color),
                  const SizedBox(width: 2),
                  Text(
                    p.$1,
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (p.$3 == 'youtube' &&
                      (metadata.hasError ||
                          metadata.valueOrNull?.hasData == true ||
                          serviceStatus == ServiceStatus.connecting ||
                          serviceStatus == ServiceStatus.connected)) ...[
                    const SizedBox(width: 4),
                    YoutubeLiveStats(
                      summary: metadata.valueOrNull ??
                          const YoutubeLiveMetadataSummary(),
                      compact: true,
                      dualStream: settings.youtubeDualStreamEnabled,
                      loading: metadata.isLoading,
                      failed: metadata.hasError,
                    ),
                  ],
                  if (p.$3 == 'kick' && kickViewers != null) ...[
                    const SizedBox(width: 4),
                    Tooltip(
                      message: l.youtubeViewers('$kickViewers'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.visibility_outlined,
                            key: Key('kick-viewers-icon'),
                            size: 11,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            compactViewerCount(context, kickViewers),
                            key: const Key('kick-viewer-count'),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
