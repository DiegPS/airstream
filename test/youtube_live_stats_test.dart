import 'package:airstream/l10n/app_localization_delegates.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/models/chat_message.dart';
import 'package:airstream/models/youtube_live_metadata.dart';
import 'package:airstream/ui/widgets/youtube_live_stats.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const summary = YoutubeLiveMetadataSummary(
    horizontal: YoutubeLiveMetadata(
      liveId: 'horizontal',
      streamOrientation: YoutubeStreamOrientation.horizontal,
      viewerCount: 1200,
      title: 'Noticias horizontal',
    ),
    vertical: YoutubeLiveMetadata(
      liveId: 'vertical',
      streamOrientation: YoutubeStreamOrientation.vertical,
      viewerCount: 550,
      title: 'Noticias vertical',
    ),
  );

  test('total ignores streams whose audience is not available yet', () {
    const partial = YoutubeLiveMetadataSummary(
      horizontal: YoutubeLiveMetadata(liveId: 'horizontal', viewerCount: 42),
      vertical: YoutubeLiveMetadata(liveId: 'vertical'),
    );

    expect(partial.totalViewerCount, 42);
  });

  testWidgets('shows each YouTube audience and their total', (tester) async {
    await tester.pumpWidget(_app(
      locale: const Locale('es'),
      child: const YoutubeLiveStats(summary: summary),
    ));

    expect(find.byKey(const Key('youtube-live-stats')), findsOneWidget);
    expect(find.text('Horizontal'), findsOneWidget);
    expect(find.text('Vertical'), findsOneWidget);
    expect(find.text('Noticias horizontal'), findsOneWidget);
    expect(find.text('Noticias vertical'), findsOneWidget);
    expect(find.textContaining('1,2'), findsOneWidget);
    expect(find.text('550'), findsOneWidget);
    expect(find.textContaining('en total'), findsOneWidget);
    expect(find.byTooltip('1.200 espectadores'), findsOneWidget);
    expect(
        find.byWidgetPredicate((widget) =>
            widget is Tooltip && widget.message!.contains('1.750 en total')),
        findsOneWidget);
  });

  testWidgets('a sum missing one stream is not called the total',
      (tester) async {
    await tester.pumpWidget(_app(
      locale: const Locale('es'),
      child: const YoutubeLiveStats(
        summary: YoutubeLiveMetadataSummary(
          horizontal: YoutubeLiveMetadata(
              liveId: 'horizontal',
              streamOrientation: YoutubeStreamOrientation.horizontal,
              viewerCount: 42),
          vertical: YoutubeLiveMetadata(
              liveId: 'vertical',
              streamOrientation: YoutubeStreamOrientation.vertical),
        ),
      ),
    ));

    expect(find.text('42 con datos disponibles'), findsOneWidget);
    expect(find.textContaining('en total'), findsNothing);
  });

  testWidgets('shows a compact combined audience in the title bar',
      (tester) async {
    await tester.pumpWidget(_app(
      locale: const Locale('en'),
      child: const YoutubeLiveStats(summary: summary, compact: true),
    ));

    expect(find.byKey(const Key('youtube-viewers-icon')), findsOneWidget);
    expect(find.byKey(const Key('youtube-total-viewers')), findsOneWidget);
    expect(find.text('1.8K'), findsOneWidget);
  });

  testWidgets('a dual stream with only one metadata record is partial',
      (tester) async {
    const partial = YoutubeLiveMetadataSummary(
      horizontal: YoutubeLiveMetadata(
        liveId: 'horizontal',
        streamOrientation: YoutubeStreamOrientation.horizontal,
        viewerCount: 42,
      ),
    );
    await tester.pumpWidget(_app(
      locale: const Locale('es'),
      child: const Column(children: [
        YoutubeLiveStats(summary: partial, dualStream: true),
        YoutubeLiveStats(summary: partial, dualStream: true, compact: true),
      ]),
    ));
    expect(find.text('42 con datos disponibles'), findsOneWidget);
    expect(
        find.byTooltip('Horizontal: 42 espectadores\n42 con datos disponibles'),
        findsNWidgets(2));
    expect(find.textContaining('en total'), findsNothing);
  });

  testWidgets('distinguishes missing, loading, failed and zero counts',
      (tester) async {
    for (final (loading, failed, count, label) in [
      (false, false, null, 'Audience unavailable'),
      (true, false, null, 'Loading viewer count…'),
      (false, true, null, 'Could not load the viewer count.'),
      (false, false, 0, '0 total'),
    ]) {
      await tester.pumpWidget(_app(
        locale: const Locale('en'),
        child: YoutubeLiveStats(
          loading: loading,
          failed: failed,
          summary: YoutubeLiveMetadataSummary(
            primary: YoutubeLiveMetadata(liveId: 'live', viewerCount: count),
          ),
        ),
      ));
      expect(find.byKey(const Key('youtube-live-stats')), findsOneWidget);
      expect(find.text(label), findsOneWidget);
    }
  });
}

Widget _app({required Locale locale, required Widget child}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}
