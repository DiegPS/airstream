import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/models/chat_message.dart';
import 'package:airstream/models/youtube_live_metadata.dart';
import 'package:airstream/ui/widgets/settings_controls.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class YoutubeLiveStats extends StatelessWidget {
  const YoutubeLiveStats({
    super.key,
    required this.summary,
    this.compact = false,
    this.loading = false,
    this.failed = false,
    this.dualStream = false,
  });

  final YoutubeLiveMetadataSummary summary;
  final bool compact;
  final bool loading;
  final bool failed;
  final bool dualStream;

  @override
  Widget build(BuildContext context) {
    final total = loading || failed ? null : summary.totalViewerCount;
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final number = NumberFormat.decimalPattern(locale);
    final status = failed
        ? l.youtubeAudienceFailed
        : loading
            ? l.youtubeAudienceLoading
            : l.youtubeAudienceUnavailable;
    final style = settingsItemTitleStyle.copyWith(
      color: failed
          ? const Color(0xFFFF6B6B)
          : loading
              ? const Color(0xFFFFB15C)
              : Colors.white,
    );
    final tooltip = total == null ? status : _tooltip(l, number);
    if (compact) {
      return Tooltip(
        message: tooltip,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.visibility_rounded,
              key: Key('youtube-viewers-icon'),
              size: 11,
              color: Color(0xFFAAAAAA),
            ),
            const SizedBox(width: 3),
            Text(
              total != null
                  ? compactViewerCount(context, total)
                  : failed
                      ? '!'
                      : loading
                          ? '…'
                          : '—',
              key: const Key('youtube-total-viewers'),
              style: style.copyWith(fontSize: 9),
            ),
          ],
        ),
      );
    }

    final displayCount = NumberFormat.compact(locale: locale).format;
    return Container(
      key: const Key('youtube-live-stats'),
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF2C2C2C)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.visibility_rounded,
                size: 14,
                color: Color(0xFFFF5A5F),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l.youtubeLiveAudience,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Tooltip(
                  message: tooltip,
                  child: Text(
                    total == null ? status : _totalText(l, displayCount(total)),
                    style: style.copyWith(fontSize: 11),
                    textAlign: TextAlign.end,
                  ),
                ),
              ),
            ],
          ),
          for (final stream in summary.streams) ...[
            const SizedBox(height: 7),
            _streamRow(l, stream, number, displayCount, status),
          ],
        ],
      ),
    );
  }

  Widget _streamRow(
    AppLocalizations l,
    YoutubeLiveMetadata metadata,
    NumberFormat number,
    String Function(int) displayCount,
    String status,
  ) {
    final label = switch (metadata.streamOrientation) {
      YoutubeStreamOrientation.horizontal => l.youtubeHorizontal,
      YoutubeStreamOrientation.vertical => l.youtubeVertical,
      null => 'YouTube',
    };
    final count = loading || failed ? null : metadata.viewerCount;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: settingsHintStyle),
              if (metadata.title.isNotEmpty)
                Text(
                  metadata.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: settingsBodyStyle,
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message:
              count == null ? status : l.youtubeViewers(number.format(count)),
          child: Text(
            count == null ? '—' : displayCount(count),
            key: Key(
                'youtube-viewers-${metadata.streamOrientation?.name ?? 'primary'}'),
            style: settingsItemTitleStyle,
          ),
        ),
      ],
    );
  }

  String _tooltip(AppLocalizations l, NumberFormat number) {
    final lines = summary.streams.map((metadata) {
      final label = switch (metadata.streamOrientation) {
        YoutubeStreamOrientation.horizontal => l.youtubeHorizontal,
        YoutubeStreamOrientation.vertical => l.youtubeVertical,
        null => 'YouTube',
      };
      final count = metadata.viewerCount;
      final audience = count == null
          ? l.youtubeAudienceUnavailable
          : l.youtubeViewers(number.format(count));
      final title = metadata.title.trim();
      return title.isEmpty ? '$label: $audience' : '$label: $audience\n$title';
    }).toList(growable: true);
    final total = summary.totalViewerCount;
    if ((dualStream || lines.length > 1) && total != null) {
      lines.add(_totalText(l, number.format(total)));
    }
    return lines.join('\n');
  }

  /// A sum that misses a stream without data is not the total audience.
  String _totalText(AppLocalizations l, String count) {
    return (dualStream &&
                (summary.horizontal == null || summary.vertical == null)) ||
            summary.streams.any((metadata) => metadata.viewerCount == null)
        ? l.youtubeTotalViewersPartial(count)
        : l.youtubeTotalViewers(count);
  }
}

String compactViewerCount(BuildContext context, int value) {
  if (value < 1000) return value.toString();
  if (value >= 1000000000) {
    return NumberFormat.compact(
      locale: Localizations.localeOf(context).toLanguageTag(),
    ).format(value);
  }
  final divisor = value >= 1000000 ? 1000000 : 1000;
  final suffix = value >= 1000000 ? 'M' : 'K';
  final scaled = value / divisor;
  final fraction = scaled >= 100 || scaled == scaled.roundToDouble() ? 0 : 1;
  var text = scaled.toStringAsFixed(fraction);
  if (Localizations.localeOf(context).languageCode == 'es') {
    text = text.replaceFirst('.', ',');
  }
  return '$text$suffix';
}
