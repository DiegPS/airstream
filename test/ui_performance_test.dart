import 'dart:async';

import 'package:airstream/application/app_providers.dart';
import 'package:airstream/application/live_clock.dart';
import 'package:airstream/l10n/generated/app_localizations.dart';
import 'package:airstream/main.dart';
import 'package:airstream/models/chat_message.dart';
import 'package:airstream/models/chat_view_filter.dart';
import 'package:airstream/services/obs_service.dart';
import 'package:airstream/settings/settings_model.dart';
import 'package:airstream/settings/settings_notifier.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _l = lookupAppLocalizations(const Locale('es'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
      'chat bursts reuse keys and both search results across buffer churn',
      (tester) async {
    final chat = StreamController<List<ChatMessage>>();
    addTearDown(chat.close);
    final container = await _pump(tester, _settings(), [
      chatProvider.overrideWith((_) => chat.stream),
    ]);
    container.read(chatViewFilterProvider.notifier).state =
        const ChatViewFilter(query: 'coincide');

    final hit = _CountedMessage('1', 'Sí coincide');
    final miss = _CountedMessage('2', 'Sin resultado');
    chat.add([_CountedMessage('0', 'Antiguo'), hit, miss]);
    await tester.pumpAndSettle();
    expect(find.text('Sí coincide'), findsOneWidget);
    expect(find.text('Sin resultado'), findsNothing);
    expect(hit.textReads, 1);
    expect(miss.textReads, 1);
    final keyReads = hit.keyReads;

    for (var i = 0; i < 5; i++) {
      chat.add([hit, miss, _CountedMessage('new-$i', 'Otro resultado')]);
      await tester.pump();
    }
    expect(hit.textReads, 1);
    expect(miss.textReads, 1);
    expect(hit.keyReads, keyReads);

    final edited = _CountedMessage('2', 'Ahora coincide');
    chat.add([hit, edited]);
    await tester.pumpAndSettle();
    expect(find.text('Ahora coincide'), findsOneWidget);
    expect(edited.textReads, 1);
    container.read(chatViewFilterProvider.notifier).state =
        const ChatViewFilter(query: 'ahora');
    await tester.pumpAndSettle();
    expect(find.text('Sí coincide'), findsNothing);
    expect(find.text('Ahora coincide'), findsOneWidget);
    expect(hit.textReads, 2);
    expect(edited.textReads, 2);
  });

  testWidgets('only settings that affect a row rebuild its bubble',
      (tester) async {
    final settings = _settings();
    await _pump(tester, settings, [
      chatProvider.overrideWith(
        (_) => Stream.value([_CountedMessage('1', 'Hola')]),
      ),
    ]);
    final builds = _countBuilds();
    settings.change((s) => s.copyWith(obsShowRecordingSize: true));
    await tester.pump();
    settings.change((s) => s.copyWith(highlightWords: ['adiós']));
    await tester.pump();
    expect(builds['ChatBubble'], isNull);

    settings.change((s) => s.copyWith(highlightWords: ['hola']));
    await tester.pump();
    expect(builds['ChatBubble'], 1);
    expect(find.byKey(const Key('chat-highlight-twitch:default:id:1')),
        findsOneWidget);
    settings.change((s) => s.copyWith(showBubble: false));
    await tester.pump();
    expect(builds['ChatBubble'], 2);
  });

  testWidgets('chat bursts and unchanged OBS output skip OBS card builds',
      (tester) async {
    final obs = StreamController<ObsState>();
    final chat = StreamController<List<ChatMessage>>();
    addTearDown(obs.close);
    addTearDown(chat.close);
    await _pump(tester, _settings(obsEnabled: true), [
      obsStateProvider.overrideWith((_) => obs.stream),
      chatProvider.overrideWith((_) => chat.stream),
    ]);
    const initial = ObsState(connected: true, fps: 60, bitrateKbps: 5000);
    obs.add(initial);
    final first = _CountedMessage('start', 'Inicio');
    chat.add([first]);
    await tester.pumpAndSettle();
    expect(find.text('60 FPS'), findsOneWidget);

    final builds = _countBuilds();
    for (var i = 0; i < 5; i++) {
      chat.add([first, _CountedMessage('$i', 'Mensaje $i')]);
      obs.add(initial.copyWith(fps: 59.9, recordingBytes: 1024 * i));
      await tester.pumpAndSettle();
    }
    expect(find.text('Mensaje 4'), findsOneWidget);
    expect(builds['_ObsStatusCard'], isNull);

    obs.add(initial.copyWith(fps: 30));
    await tester.pumpAndSettle();
    expect(builds['_ObsStatusCard'], 1);
    expect(find.text('30 FPS'), findsOneWidget);
  });

  testWidgets(
      'OBS polls rebuild the status view but leave settings forms alone',
      (tester) async {
    final obs = StreamController<ObsState>();
    addTearDown(obs.close);
    await _pump(
        tester,
        _settings(obsEnabled: true),
        [
          obsStateProvider.overrideWith((_) => obs.stream),
        ],
        width: 900);
    const initial = ObsState(connected: true, outputActive: true);
    obs.add(initial);
    await tester.pumpAndSettle();
    final obsTab = '${_l.obsAndOverlay} · ${_l.sidebarStatusConnected}';
    await _tab(tester, obsTab);
    final hostField = find.byWidgetPredicate((widget) =>
        widget is TextField && widget.decoration?.hintText == 'localhost:4455');
    final host = tester.widget<TextField>(hostField);
    final builds = _countBuilds();
    for (var i = 1; i <= 5; i++) {
      obs.add(initial.copyWith(bitrateKbps: 5000.0 + i));
      await tester.pumpAndSettle();
    }
    expect(find.text('5005 kbps'), findsNWidgets(2));
    expect(builds['_ObsStatusCard'], 10);
    expect(builds['TextField'], isNull);
    expect(tester.widget<TextField>(hostField), same(host));

    await _tab(tester, _l.systemTab);
    await _tab(tester, _l.connections);
    builds.clear();
    obs.add(initial.copyWith(bitrateKbps: 6000));
    await tester.pumpAndSettle();
    expect(builds['_ObsStatusCard'], 1);
    expect(builds['DiagnosticsCard'], isNull);
    await _tab(tester, obsTab);
    expect(find.text('6000 kbps'), findsNWidgets(2));
    await _tab(tester, _l.systemTab);
    expect(find.textContaining('6000 kbps'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('live timer ticks stop in collapsed inline settings and resume',
      (tester) async {
    await _pump(
        tester, _settings(clock: const LiveClock(mode: ClockMode.clock)), [],
        width: 900);
    await _tab(tester, _l.liveTab);
    final builds = _countBuilds();
    await tester.pump(const Duration(milliseconds: 500));
    expect(builds['ClockCard'], 1);
    await tester.tap(find.byTooltip(_l.hideSidebarTooltip));
    await tester.pumpAndSettle();
    builds.clear();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(builds['ClockCard'], isNull);
    await tester.tap(find.byTooltip(_l.showSidebarTooltip));
    await tester.pumpAndSettle();
    builds.clear();
    await tester.pump(const Duration(milliseconds: 500));
    expect(builds['ClockCard'], 1);
  });
}

Map<String, int> _countBuilds() {
  final builds = <String, int>{};
  widgets.debugOnRebuildDirtyWidget = (element, _) {
    builds.update(element.widget.runtimeType.toString(), (n) => n + 1,
        ifAbsent: () => 1);
  };
  addTearDown(() => widgets.debugOnRebuildDirtyWidget = null);
  return builds;
}

Future<void> _tab(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip(label));
  await tester.pumpAndSettle();
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  _TestSettings settings,
  List<Override> overrides, {
  double width = 360,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 600);
  addTearDown(tester.view.reset);
  const channel = MethodChannel('window_manager');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (_) async => false);
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  await tester.pumpWidget(ProviderScope(
    overrides: [settingsProvider.overrideWith((_) => settings), ...overrides],
    child: const AirstreamApp(),
  ));
  await tester.pump();
  await tester.pump();
  return ProviderScope.containerOf(tester.element(find.byType(AirstreamApp)));
}

_TestSettings _settings({bool obsEnabled = false, LiveClock? clock}) =>
    _TestSettings(SettingsModel(
      appLanguageCode: 'es',
      overlayEnabled: false,
      obsEnabled: obsEnabled,
      clock: clock ?? const LiveClock(),
    ));

class _TestSettings extends SettingsNotifier {
  _TestSettings(SettingsModel model) : super(systemLanguageCode: () => '') {
    state = model;
  }

  void change(SettingsModel Function(SettingsModel) update) =>
      state = update(state);
}

class _CountedMessage extends ChatMessage {
  _CountedMessage(String id, String text)
      : super(
          platform: Platform.twitch,
          id: id,
          author: const ChatAuthor(name: 'Ana', channelId: 'ana'),
          items: [MessageItem.text(text)],
          timestamp: DateTime.utc(2026, 5, 9),
        );

  int textReads = 0;
  int keyReads = 0;

  @override
  String get plainText {
    textReads++;
    return super.plainText;
  }

  @override
  String get dedupeKey {
    keyReads++;
    return super.dedupeKey;
  }
}
